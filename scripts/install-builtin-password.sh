#!/bin/bash

# Installation script for Built-in Password System
# This script helps install and configure the built-in password feature

set -e

echo "Installing Built-in Password System..."

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run this script as root (use sudo)"
    exit 1
fi

# Detect Prosody installation
PROSODY_PLUGINS_DIR=""
if [ -d "/etc/prosody/plugins" ]; then
    PROSODY_PLUGINS_DIR="/etc/prosody/plugins"
elif [ -d "/usr/lib/prosody/modules" ]; then
    PROSODY_PLUGINS_DIR="/usr/lib/prosody/modules"
elif [ -d "/usr/local/lib/prosody/modules" ]; then
    PROSODY_PLUGINS_DIR="/usr/local/lib/prosody/modules"
else
    echo "Could not find Prosody plugins directory. Please install Prosody first."
    exit 1
fi

echo "Found Prosody plugins directory: $PROSODY_PLUGINS_DIR"

# Copy the plugin file
echo "Copying plugin file..."
cp resources/prosody-plugins/mod_builtin_passwords.lua "$PROSODY_PLUGINS_DIR/"

# Set proper permissions
chmod 644 "$PROSODY_PLUGINS_DIR/mod_builtin_passwords.lua"
chown root:root "$PROSODY_PLUGINS_DIR/mod_builtin_passwords.lua"

echo "Plugin file copied successfully."

# Find Prosody configuration files
echo "Looking for Prosody configuration files..."
CONFIG_FILES=$(find /etc/prosody -name "*.cfg.lua" -type f 2>/dev/null || true)

if [ -z "$CONFIG_FILES" ]; then
    echo "No Prosody configuration files found. Please configure manually."
    echo "Add 'builtin_passwords' to your modules_enabled list."
    exit 0
fi

# Backup and update configuration files
for config_file in $CONFIG_FILES; do
    echo "Processing configuration file: $config_file"
    
    # Create backup
    cp "$config_file" "$config_file.backup.$(date +%Y%m%d_%H%M%S)"
    
    # Check if plugin is already enabled
    if grep -q "builtin_passwords" "$config_file"; then
        echo "Plugin already enabled in $config_file"
        continue
    fi
    
    # Add plugin to modules_enabled
    if grep -q "modules_enabled" "$config_file"; then
        # Add to existing modules_enabled block
        sed -i '/modules_enabled = {/,/}/ s/}/    "builtin_passwords";\n}/' "$config_file"
        echo "Added plugin to modules_enabled in $config_file"
    else
        # Add modules_enabled block
        echo "" >> "$config_file"
        echo "-- Built-in Passwords Plugin" >> "$config_file"
        echo "modules_enabled = {" >> "$config_file"
        echo '    "builtin_passwords";' >> "$config_file"
        echo "}" >> "$config_file"
        echo "Added modules_enabled block to $config_file"
    fi
done

echo ""
echo "Installation completed successfully!"
echo ""
echo "Built-in Passwords:"
echo "1. meet123"
echo "2. jitsi456"
echo "3. video789"
echo "4. room2024"
echo "5. secure001"
echo "6. access002"
echo "7. join003"
echo "8. enter004"
echo "9. start005"
echo "10. open006"
echo ""
echo "Next steps:"
echo "1. Review the configuration files to ensure the plugin is properly enabled"
echo "2. Restart Prosody: systemctl restart prosody"
echo "3. Check Prosody logs: tail -f /var/log/prosody/prosody.log"
echo "4. Test the password functionality by creating a new meeting"
echo ""
echo "The built-in password system will now require users to enter one of the 10 passwords to join meetings."
