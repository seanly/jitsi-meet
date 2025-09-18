-- Built-in Passwords Plugin
-- This plugin provides a system of built-in passwords for meeting access
-- It maintains a list of 10 predefined passwords and validates them

local util = module:require 'util';
local get_room_by_name_and_subdomain = util.get_room_by_name_and_subdomain;

-- Built-in passwords (10 passwords as requested)
local BUILTIN_PASSWORDS = {
    "meet123",
    "jitsi456", 
    "video789",
    "room2024",
    "secure001",
    "access002",
    "join003",
    "enter004",
    "start005",
    "open006"
};

-- Configuration
local PASSWORD_REQUIRED_MESSAGE = 'This meeting requires a password to join';

-- Check if a password is valid (matches one of the built-in passwords)
local function is_valid_password(password)
    if not password then
        return false;
    end
    
    for _, valid_password in ipairs(BUILTIN_PASSWORDS) do
        if password == valid_password then
            return true;
        end
    end
    
    return false;
end

-- Get a random password from the built-in list
local function get_random_password()
    local random_index = math.random(1, #BUILTIN_PASSWORDS);
    return BUILTIN_PASSWORDS[random_index];
end

-- Handle room creation - set a random built-in password
function on_room_created(event)
    local room = event.room;
    local room_name = jid.node(room.jid);
    
    -- Set a random built-in password for the room
    local password = get_random_password();
    room:set_password(password);
    
    module:log('info', 'Room %s created with built-in password: %s', room_name, password);
end

-- Handle room join attempts - validate password
function on_occupant_pre_join(event)
    local occupant = event.occupant;
    local room = event.room;
    local stanza = event.stanza;
    
    -- Skip validation for focus and healthcheck rooms
    if ends_with(occupant.nick, '/focus') or is_healthcheck_room(room.jid) then
        return;
    end
    
    local join = stanza:get_child('x', MUC_NS);
    if not join then
        return;
    end
    
    local password = join:get_child_text('password', MUC_NS);
    
    -- If no password provided, reject the join
    if not password then
        module:log('warn', 'Join attempt to %s without password from %s', room.jid, occupant.nick);
        
        -- Send error response
        local error_stanza = st.error_reply(stanza, 'auth', 'not-authorized', PASSWORD_REQUIRED_MESSAGE);
        event.origin.send(error_stanza);
        
        return true; -- Block the join
    end
    
    -- Validate the password
    if not is_valid_password(password) then
        module:log('warn', 'Invalid password attempt to %s from %s', room.jid, occupant.nick);
        
        -- Send error response
        local error_stanza = st.error_reply(stanza, 'auth', 'not-authorized', 'Invalid password');
        event.origin.send(error_stanza);
        
        return true; -- Block the join
    end
    
    module:log('info', 'Valid password provided for %s by %s', room.jid, occupant.nick);
    -- Allow the join to proceed
end

-- API endpoint to check if room requires password
function on_http_request(event)
    local request = event.request;
    local path = request.path;
    
    if path:match('^/room-password-info/(.+)') then
        local room_name = path:match('^/room-password-info/(.+)$');
        
        local response = {
            requiresPassword = true,
            message = PASSWORD_REQUIRED_MESSAGE,
            passwordCount = #BUILTIN_PASSWORDS
        };
        
        local json_response = json.encode(response);
        
        return {
            status_code = 200,
            headers = { content_type = "application/json" },
            body = json_response
        };
    end
    
    if path:match('^/validate-password/(.+)') then
        local room_name = path:match('^/validate-password/(.+)$');
        
        -- Only accept POST requests for password validation
        if request.method ~= 'POST' then
            return { status_code = 405 }; -- Method Not Allowed
        end
        
        -- Check content type
        if request.headers.content_type ~= json_content_type then
            return { status_code = 400 };
        end
        
        -- Parse JSON body
        local params, error = json.decode(request.body);
        if not params then
            module:log('warn', 'Invalid JSON in password validation request: %s', error);
            return { status_code = 400 };
        end
        
        local password = params.password;
        if not password then
            return { status_code = 400 };
        end
        
        local valid = is_valid_password(password);
        
        local response = {
            valid = valid,
            message = valid and "Password is valid" or "Invalid password"
        };
        
        local json_response = json.encode(response);
        
        return {
            status_code = 200,
            headers = { content_type = "application/json" },
            body = json_response
        };
    end
end

-- Helper function to decode URL parameters
function url_decode(str)
    if not str then return nil end
    str = string.gsub(str, '%%(%x%x)', function(hex)
        return string.char(tonumber(hex, 16))
    end)
    return str
end

-- Hook into room lifecycle events
module:hook('muc-room-created', on_room_created);
module:hook('muc-occupant-pre-join', on_occupant_pre_join, -1); -- High priority
module:hook('http-request', on_http_request);

-- Configure HTTP routes for password validation
local muc_domain_base = module:get_option_string("muc_mapper_domain_base");
if muc_domain_base then
    process_host_module(muc_domain_base, function(host_module, host)
        module:log("info","Adding http handler for built-in password endpoints on %s", host_module.host);
        host_module:depends("http");
        host_module:provides("http", {
            default_path = "/";
            route = {
                ["GET room-password-info/*"] = function (event) return async_handler_wrapper(event, on_http_request) end;
                ["POST validate-password/*"] = function (event) return async_handler_wrapper(event, on_http_request) end;
            };
        });
    end);
end

module:log('info', 'Built-in passwords plugin loaded with %d passwords', #BUILTIN_PASSWORDS);
