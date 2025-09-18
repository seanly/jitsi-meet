-- Password Manager Plugin with SQLite Database
-- This plugin manages meeting passwords using SQLite database
-- Provides admin interface for password management

local json = require 'cjson.safe';
local sqlite3 = require 'lsqlite3';
local util = module:require 'util';
local async_handler_wrapper = util.async_handler_wrapper;
local process_host_module = util.process_host_module;

-- Configuration
local DB_PATH = module:get_option_string('password_db_path', '/var/lib/prosody/passwords.db');
local ADMIN_PASSWORD = module:get_option_string('admin_password', 'admin123');
local JSON_CONTENT_TYPE = "application/json";

-- Database connection
local db = nil;

-- Initialize database
local function init_database()
    db = sqlite3.open(DB_PATH);
    
    if not db then
        module:log('error', 'Failed to open database: %s', DB_PATH);
        return false;
    end
    
    -- Create tables if they don't exist
    local create_passwords_table = [[
        CREATE TABLE IF NOT EXISTS passwords (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            password TEXT UNIQUE NOT NULL,
            description TEXT,
            is_active INTEGER DEFAULT 1,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
    ]];
    
    local create_admin_logs_table = [[
        CREATE TABLE IF NOT EXISTS admin_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            action TEXT NOT NULL,
            details TEXT,
            admin_ip TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
    ]];
    
    if db:exec(create_passwords_table) ~= sqlite3.OK then
        module:log('error', 'Failed to create passwords table: %s', db:errmsg());
        return false;
    end
    
    if db:exec(create_admin_logs_table) ~= sqlite3.OK then
        module:log('error', 'Failed to create admin_logs table: %s', db:errmsg());
        return false;
    end
    
    -- Insert default passwords if table is empty
    local stmt = db:prepare("SELECT COUNT(*) FROM passwords");
    if stmt then
        if stmt:step() == sqlite3.ROW then
            local count = stmt:get_value(0);
            if count == 0 then
                insert_default_passwords();
            end
        end
        stmt:finalize();
    end
    
    module:log('info', 'Database initialized successfully');
    return true;
end

-- Insert default passwords
local function insert_default_passwords()
    local default_passwords = {
        {password = "meet123", description = "Default meeting password 1"},
        {password = "jitsi456", description = "Default meeting password 2"},
        {password = "video789", description = "Default meeting password 3"},
        {password = "room2024", description = "Default meeting password 4"},
        {password = "secure001", description = "Default meeting password 5"},
        {password = "access002", description = "Default meeting password 6"},
        {password = "join003", description = "Default meeting password 7"},
        {password = "enter004", description = "Default meeting password 8"},
        {password = "start005", description = "Default meeting password 9"},
        {password = "open006", description = "Default meeting password 10"}
    };
    
    local stmt = db:prepare("INSERT INTO passwords (password, description) VALUES (?, ?)");
    if stmt then
        for _, pwd in ipairs(default_passwords) do
            stmt:bind(1, pwd.password);
            stmt:bind(2, pwd.description);
            stmt:step();
            stmt:reset();
        end
        stmt:finalize();
        module:log('info', 'Inserted %d default passwords', #default_passwords);
    end
end

-- Get all active passwords
local function get_active_passwords()
    local passwords = {};
    local stmt = db:prepare("SELECT password, description FROM passwords WHERE is_active = 1 ORDER BY id");
    
    if stmt then
        while stmt:step() == sqlite3.ROW do
            table.insert(passwords, {
                password = stmt:get_value(0),
                description = stmt:get_value(1)
            });
        end
        stmt:finalize();
    end
    
    return passwords;
end

-- Check if password is valid
local function is_valid_password(password)
    if not password then return false; end
    
    local stmt = db:prepare("SELECT 1 FROM passwords WHERE password = ? AND is_active = 1");
    if stmt then
        stmt:bind(1, password);
        local result = stmt:step() == sqlite3.ROW;
        stmt:finalize();
        return result;
    end
    
    return false;
end

-- Log admin action
local function log_admin_action(action, details, admin_ip)
    local stmt = db:prepare("INSERT INTO admin_logs (action, details, admin_ip) VALUES (?, ?, ?)");
    if stmt then
        stmt:bind(1, action);
        stmt:bind(2, details or '');
        stmt:bind(3, admin_ip or '');
        stmt:step();
        stmt:finalize();
    end
end

-- Verify admin password
local function verify_admin_password(password)
    return password == ADMIN_PASSWORD;
end

-- Get random password for room
local function get_random_password()
    local passwords = get_active_passwords();
    if #passwords == 0 then
        return nil;
    end
    
    local random_index = math.random(1, #passwords);
    return passwords[random_index].password;
end

-- Handle room creation
function on_room_created(event)
    local room = event.room;
    local room_name = jid.node(room.jid);
    
    local password = get_random_password();
    if password then
        room:set_password(password);
        module:log('info', 'Room %s created with password: %s', room_name, password);
    else
        module:log('warn', 'No active passwords available for room %s', room_name);
    end
end

-- Handle room join attempts
function on_occupant_pre_join(event)
    local occupant = event.occupant;
    local room = event.room;
    local stanza = event.stanza;
    
    if ends_with(occupant.nick, '/focus') or is_healthcheck_room(room.jid) then
        return;
    end
    
    local join = stanza:get_child('x', MUC_NS);
    if not join then
        return;
    end
    
    local password = join:get_child_text('password', MUC_NS);
    
    if not password then
        module:log('warn', 'Join attempt to %s without password from %s', room.jid, occupant.nick);
        local error_stanza = st.error_reply(stanza, 'auth', 'not-authorized', 'This meeting requires a password to join');
        event.origin.send(error_stanza);
        return true;
    end
    
    if not is_valid_password(password) then
        module:log('warn', 'Invalid password attempt to %s from %s', room.jid, occupant.nick);
        local error_stanza = st.error_reply(stanza, 'auth', 'not-authorized', 'Invalid password');
        event.origin.send(error_stanza);
        return true;
    end
    
    module:log('info', 'Valid password provided for %s by %s', room.jid, occupant.nick);
end

-- HTTP request handlers
function on_http_request(event)
    local request = event.request;
    local path = request.path;
    local method = request.method;
    local admin_ip = request.headers['x-forwarded-for'] or request.headers['x-real-ip'] or 'unknown';
    
    -- Admin login
    if path:match('^/admin/login$') and method == 'POST' then
        return handle_admin_login(event, admin_ip);
    end
    
    -- Password validation
    if path:match('^/validate-password/(.+)') and method == 'POST' then
        return handle_password_validation(event);
    end
    
    -- Get room password info
    if path:match('^/room-password-info/(.+)') and method == 'GET' then
        return handle_room_password_info(event);
    end
    
    -- Admin password management
    if path:match('^/admin/passwords') then
        return handle_admin_passwords(event, admin_ip);
    end
    
    -- Admin logs
    if path:match('^/admin/logs$') and method == 'GET' then
        return handle_admin_logs(event, admin_ip);
    end
    
    return nil;
end

-- Handle admin login
function handle_admin_login(event, admin_ip)
    local request = event.request;
    
    if request.headers.content_type ~= JSON_CONTENT_TYPE then
        return { status_code = 400 };
    end
    
    local params, error = json.decode(request.body);
    if not params or not params.password then
        return { status_code = 400 };
    end
    
    if verify_admin_password(params.password) then
        log_admin_action('LOGIN', 'Admin logged in successfully', admin_ip);
        return {
            status_code = 200,
            headers = { content_type = JSON_CONTENT_TYPE },
            body = json.encode({ success = true, message = 'Login successful' })
        };
    else
        log_admin_action('LOGIN_FAILED', 'Failed login attempt', admin_ip);
        return {
            status_code = 401,
            headers = { content_type = JSON_CONTENT_TYPE },
            body = json.encode({ success = false, message = 'Invalid admin password' })
        };
    end
end

-- Handle password validation
function handle_password_validation(event)
    local request = event.request;
    
    if request.headers.content_type ~= JSON_CONTENT_TYPE then
        return { status_code = 400 };
    end
    
    local params, error = json.decode(request.body);
    if not params or not params.password then
        return { status_code = 400 };
    end
    
    local valid = is_valid_password(params.password);
    local response = {
        valid = valid,
        message = valid and "Password is valid" or "Invalid password"
    };
    
    return {
        status_code = 200,
        headers = { content_type = JSON_CONTENT_TYPE },
        body = json.encode(response)
    };
end

-- Handle room password info
function handle_room_password_info(event)
    local passwords = get_active_passwords();
    local response = {
        requiresPassword = true,
        message = "This meeting requires a password to join",
        passwordCount = #passwords
    };
    
    return {
        status_code = 200,
        headers = { content_type = JSON_CONTENT_TYPE },
        body = json.encode(response)
    };
end

-- Handle admin password management
function handle_admin_passwords(event, admin_ip)
    local request = event.request;
    local method = request.method;
    
    -- Check admin authentication
    local auth_header = request.headers['authorization'];
    if not auth_header or not auth_header:match('^Bearer (.+)$') then
        return { status_code = 401 };
    end
    
    local token = auth_header:match('^Bearer (.+)$');
    if not verify_admin_password(token) then
        return { status_code = 401 };
    end
    
    if method == 'GET' then
        -- Get all passwords
        local passwords = {};
        local stmt = db:prepare("SELECT id, password, description, is_active, created_at, updated_at FROM passwords ORDER BY id");
        
        if stmt then
            while stmt:step() == sqlite3.ROW do
                table.insert(passwords, {
                    id = stmt:get_value(0),
                    password = stmt:get_value(1),
                    description = stmt:get_value(2),
                    is_active = stmt:get_value(3) == 1,
                    created_at = stmt:get_value(4),
                    updated_at = stmt:get_value(5)
                });
            end
            stmt:finalize();
        end
        
        return {
            status_code = 200,
            headers = { content_type = JSON_CONTENT_TYPE },
            body = json.encode({ passwords = passwords })
        };
        
    elseif method == 'POST' then
        -- Add new password
        if request.headers.content_type ~= JSON_CONTENT_TYPE then
            return { status_code = 400 };
        end
        
        local params, error = json.decode(request.body);
        if not params or not params.password then
            return { status_code = 400 };
        end
        
        local stmt = db:prepare("INSERT INTO passwords (password, description) VALUES (?, ?)");
        if stmt then
            stmt:bind(1, params.password);
            stmt:bind(2, params.description or '');
            local result = stmt:step();
            stmt:finalize();
            
            if result == sqlite3.DONE then
                log_admin_action('ADD_PASSWORD', 'Added password: ' .. params.password, admin_ip);
                return {
                    status_code = 201,
                    headers = { content_type = JSON_CONTENT_TYPE },
                    body = json.encode({ success = true, message = 'Password added successfully' })
                };
            else
                return {
                    status_code = 400,
                    headers = { content_type = JSON_CONTENT_TYPE },
                    body = json.encode({ success = false, message = 'Password already exists' })
                };
            end
        end
        
    elseif method == 'PUT' then
        -- Update password
        if request.headers.content_type ~= JSON_CONTENT_TYPE then
            return { status_code = 400 };
        end
        
        local params, error = json.decode(request.body);
        if not params or not params.id then
            return { status_code = 400 };
        end
        
        local stmt = db:prepare("UPDATE passwords SET password = ?, description = ?, is_active = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?");
        if stmt then
            stmt:bind(1, params.password);
            stmt:bind(2, params.description or '');
            stmt:bind(3, params.is_active and 1 or 0);
            stmt:bind(4, params.id);
            local result = stmt:step();
            stmt:finalize();
            
            if result == sqlite3.DONE then
                log_admin_action('UPDATE_PASSWORD', 'Updated password ID: ' .. params.id, admin_ip);
                return {
                    status_code = 200,
                    headers = { content_type = JSON_CONTENT_TYPE },
                    body = json.encode({ success = true, message = 'Password updated successfully' })
                };
            else
                return {
                    status_code = 404,
                    headers = { content_type = JSON_CONTENT_TYPE },
                    body = json.encode({ success = false, message = 'Password not found' })
                };
            end
        end
        
    elseif method == 'DELETE' then
        -- Delete password
        local id = request.url.query and request.url.query:match('id=(%d+)');
        if not id then
            return { status_code = 400 };
        end
        
        local stmt = db:prepare("DELETE FROM passwords WHERE id = ?");
        if stmt then
            stmt:bind(1, id);
            local result = stmt:step();
            stmt:finalize();
            
            if result == sqlite3.DONE then
                log_admin_action('DELETE_PASSWORD', 'Deleted password ID: ' .. id, admin_ip);
                return {
                    status_code = 200,
                    headers = { content_type = JSON_CONTENT_TYPE },
                    body = json.encode({ success = true, message = 'Password deleted successfully' })
                };
            else
                return {
                    status_code = 404,
                    headers = { content_type = JSON_CONTENT_TYPE },
                    body = json.encode({ success = false, message = 'Password not found' })
                };
            end
        end
    end
    
    return { status_code = 405 }; -- Method Not Allowed
end

-- Handle admin logs
function handle_admin_logs(event, admin_ip)
    local request = event.request;
    
    -- Check admin authentication
    local auth_header = request.headers['authorization'];
    if not auth_header or not auth_header:match('^Bearer (.+)$') then
        return { status_code = 401 };
    end
    
    local token = auth_header:match('^Bearer (.+)$');
    if not verify_admin_password(token) then
        return { status_code = 401 };
    end
    
    local logs = {};
    local stmt = db:prepare("SELECT action, details, admin_ip, created_at FROM admin_logs ORDER BY created_at DESC LIMIT 100");
    
    if stmt then
        while stmt:step() == sqlite3.ROW do
            table.insert(logs, {
                action = stmt:get_value(0),
                details = stmt:get_value(1),
                admin_ip = stmt:get_value(2),
                created_at = stmt:get_value(3)
            });
        end
        stmt:finalize();
    end
    
    return {
        status_code = 200,
        headers = { content_type = JSON_CONTENT_TYPE },
        body = json.encode({ logs = logs })
    };
end

-- Initialize database on module load
if not init_database() then
    module:log('error', 'Failed to initialize database');
    return;
end

-- Hook into room lifecycle events
module:hook('muc-room-created', on_room_created);
module:hook('muc-occupant-pre-join', on_occupant_pre_join, -1);
module:hook('http-request', on_http_request);

-- Configure HTTP routes
local muc_domain_base = module:get_option_string("muc_mapper_domain_base");
if muc_domain_base then
    process_host_module(muc_domain_base, function(host_module, host)
        module:log("info","Adding http handler for password manager endpoints on %s", host_module.host);
        host_module:depends("http");
        host_module:provides("http", {
            default_path = "/";
            route = {
                ["POST admin/login"] = function (event) return async_handler_wrapper(event, on_http_request) end;
                ["GET room-password-info/*"] = function (event) return async_handler_wrapper(event, on_http_request) end;
                ["POST validate-password/*"] = function (event) return async_handler_wrapper(event, on_http_request) end;
                ["GET admin/passwords"] = function (event) return async_handler_wrapper(event, on_http_request) end;
                ["POST admin/passwords"] = function (event) return async_handler_wrapper(event, on_http_request) end;
                ["PUT admin/passwords"] = function (event) return async_handler_wrapper(event, on_http_request) end;
                ["DELETE admin/passwords"] = function (event) return async_handler_wrapper(event, on_http_request) end;
                ["GET admin/logs"] = function (event) return async_handler_wrapper(event, on_http_request) end;
            };
        });
    end);
end

-- Cleanup on module unload
module:hook('module-unloaded', function()
    if db then
        db:close();
    end
end);

module:log('info', 'Password manager plugin loaded with SQLite database');
