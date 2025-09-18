#!/bin/bash

# Password Manager Installation Script
# This script installs the password management system with SQLite database

set -e

echo "🔐 Installing Password Manager System..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROSODY_MODULES_DIR="/usr/lib/prosody/modules"
PROSODY_DATA_DIR="/var/lib/prosody"
PROSODY_CONFIG_FILE="/etc/prosody/prosody.cfg.lua"
PLUGIN_NAME="mod_password_manager.lua"
DB_NAME="passwords.db"

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root"
        exit 1
    fi
}

# Check if Prosody is installed
check_prosody() {
    print_status "Checking Prosody installation..."
    
    if ! command -v prosody &> /dev/null; then
        print_error "Prosody is not installed. Please install Prosody first."
        exit 1
    fi
    
    print_success "Prosody is installed"
}

# Install dependencies
install_dependencies() {
    print_status "Installing dependencies..."
    
    # Update package list
    apt-get update
    
    # Install SQLite3 and Lua SQLite3 binding
    apt-get install -y sqlite3 lua-sqlite3
    
    # Check if lua-sqlite3 is available
    if ! lua -e "require('lsqlite3')" 2>/dev/null; then
        print_warning "lua-sqlite3 not found, trying alternative installation..."
        apt-get install -y lua-sqlite3-dev
        
        # Try to install via luarocks if available
        if command -v luarocks &> /dev/null; then
            luarocks install lsqlite3
        fi
    fi
    
    print_success "Dependencies installed"
}

# Create necessary directories
create_directories() {
    print_status "Creating necessary directories..."
    
    # Create Prosody data directory if it doesn't exist
    mkdir -p "$PROSODY_DATA_DIR"
    
    # Set proper permissions
    chown prosody:prosody "$PROSODY_DATA_DIR"
    chmod 755 "$PROSODY_DATA_DIR"
    
    print_success "Directories created"
}

# Install the plugin
install_plugin() {
    print_status "Installing password manager plugin..."
    
    # Check if plugin file exists
    if [[ ! -f "resources/prosody-plugins/$PLUGIN_NAME" ]]; then
        print_error "Plugin file not found: resources/prosody-plugins/$PLUGIN_NAME"
        exit 1
    fi
    
    # Copy plugin to Prosody modules directory
    cp "resources/prosody-plugins/$PLUGIN_NAME" "$PROSODY_MODULES_DIR/"
    
    # Set proper permissions
    chown root:root "$PROSODY_MODULES_DIR/$PLUGIN_NAME"
    chmod 644 "$PROSODY_MODULES_DIR/$PLUGIN_NAME"
    
    print_success "Plugin installed"
}

# Configure Prosody
configure_prosody() {
    print_status "Configuring Prosody..."
    
    # Backup original config
    if [[ -f "$PROSODY_CONFIG_FILE" ]]; then
        cp "$PROSODY_CONFIG_FILE" "$PROSODY_CONFIG_FILE.backup.$(date +%Y%m%d_%H%M%S)"
        print_status "Backed up original config to $PROSODY_CONFIG_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    fi
    
    # Generate secure admin password
    ADMIN_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-16)
    
    # Add configuration to Prosody config
    cat >> "$PROSODY_CONFIG_FILE" << EOF

-- Password Manager Configuration
modules_enabled = {
    -- ... existing modules ...
    "password_manager";
}

-- Password management settings
password_db_path = "$PROSODY_DATA_DIR/$DB_NAME";
admin_password = "$ADMIN_PASSWORD";

EOF
    
    print_success "Prosody configured"
    print_warning "Admin password: $ADMIN_PASSWORD"
    print_warning "Please save this password securely!"
}

# Initialize database
initialize_database() {
    print_status "Initializing database..."
    
    # Create database file
    touch "$PROSODY_DATA_DIR/$DB_NAME"
    
    # Set proper permissions
    chown prosody:prosody "$PROSODY_DATA_DIR/$DB_NAME"
    chmod 600 "$PROSODY_DATA_DIR/$DB_NAME"
    
    # Initialize with default data
    sqlite3 "$PROSODY_DATA_DIR/$DB_NAME" << EOF
CREATE TABLE IF NOT EXISTS passwords (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    password TEXT UNIQUE NOT NULL,
    description TEXT,
    is_active INTEGER DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS admin_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    action TEXT NOT NULL,
    details TEXT,
    admin_ip TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Insert default passwords
INSERT OR IGNORE INTO passwords (password, description) VALUES 
('meet123', 'Default meeting password 1'),
('jitsi456', 'Default meeting password 2'),
('video789', 'Default meeting password 3'),
('room2024', 'Default meeting password 4'),
('secure001', 'Default meeting password 5'),
('access002', 'Default meeting password 6'),
('join003', 'Default meeting password 7'),
('enter004', 'Default meeting password 8'),
('start005', 'Default meeting password 9'),
('open006', 'Default meeting password 10');

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_passwords_active ON passwords(is_active);
CREATE INDEX IF NOT EXISTS idx_logs_created_at ON admin_logs(created_at);
EOF
    
    print_success "Database initialized with default passwords"
}

# Test installation
test_installation() {
    print_status "Testing installation..."
    
    # Check if plugin file exists
    if [[ ! -f "$PROSODY_MODULES_DIR/$PLUGIN_NAME" ]]; then
        print_error "Plugin file not found after installation"
        exit 1
    fi
    
    # Check if database exists and has data
    if [[ ! -f "$PROSODY_DATA_DIR/$DB_NAME" ]]; then
        print_error "Database file not found after installation"
        exit 1
    fi
    
    # Check database content
    PASSWORD_COUNT=$(sqlite3 "$PROSODY_DATA_DIR/$DB_NAME" "SELECT COUNT(*) FROM passwords;")
    if [[ "$PASSWORD_COUNT" -eq 0 ]]; then
        print_error "Database is empty"
        exit 1
    fi
    
    print_success "Installation test passed ($PASSWORD_COUNT passwords in database)"
}

# Restart services
restart_services() {
    print_status "Restarting Prosody service..."
    
    # Check if Prosody is running
    if systemctl is-active --quiet prosody; then
        systemctl restart prosody
        print_success "Prosody restarted"
    else
        print_warning "Prosody is not running, starting it..."
        systemctl start prosody
        print_success "Prosody started"
    fi
    
    # Wait a moment for service to start
    sleep 2
    
    # Check if service is running
    if systemctl is-active --quiet prosody; then
        print_success "Prosody is running"
    else
        print_error "Failed to start Prosody"
        systemctl status prosody
        exit 1
    fi
}

# Create admin access script
create_admin_script() {
    print_status "Creating admin access script..."
    
    cat > "/usr/local/bin/jitsi-password-admin" << 'EOF'
#!/bin/bash

# Jitsi Password Admin Access Script
# This script provides easy access to the password management interface

ADMIN_PASSWORD_FILE="/etc/prosody/password-admin.txt"

if [[ -f "$ADMIN_PASSWORD_FILE" ]]; then
    ADMIN_PASSWORD=$(cat "$ADMIN_PASSWORD_FILE")
    echo "Admin Password: $ADMIN_PASSWORD"
    echo "Access the admin interface at: https://your-domain.com/#admin"
    echo "Or add ?admin=true to your Jitsi Meet URL"
else
    echo "Admin password file not found. Please check Prosody configuration."
fi
EOF
    
    chmod +x "/usr/local/bin/jitsi-password-admin"
    
    # Save admin password to file
    echo "$ADMIN_PASSWORD" > "/etc/prosody/password-admin.txt"
    chmod 600 "/etc/prosody/password-admin.txt"
    
    print_success "Admin access script created at /usr/local/bin/jitsi-password-admin"
}

# Main installation function
main() {
    echo "🚀 Starting Password Manager installation..."
    echo
    
    check_root
    check_prosody
    install_dependencies
    create_directories
    install_plugin
    configure_prosody
    initialize_database
    test_installation
    restart_services
    create_admin_script
    
    echo
    print_success "🎉 Password Manager installation completed successfully!"
    echo
    echo "📋 Installation Summary:"
    echo "  • Plugin installed: $PROSODY_MODULES_DIR/$PLUGIN_NAME"
    echo "  • Database created: $PROSODY_DATA_DIR/$DB_NAME"
    echo "  • Admin script: /usr/local/bin/jitsi-password-admin"
    echo
    echo "🔑 Admin Access:"
    echo "  • Password: $ADMIN_PASSWORD"
    echo "  • Access script: jitsi-password-admin"
    echo
    echo "📖 Next Steps:"
    echo "  1. Access the admin interface at your Jitsi Meet URL + #admin"
    echo "  2. Login with the admin password shown above"
    echo "  3. Manage passwords through the web interface"
    echo "  4. Check the documentation: doc/password-manager-config.md"
    echo
    print_warning "⚠️  Please save the admin password securely!"
    print_warning "⚠️  The password is also saved in /etc/prosody/password-admin.txt"
}

# Run main function
main "$@"
