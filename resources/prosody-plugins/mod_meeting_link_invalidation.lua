-- Meeting Link Invalidation Plugin
-- This plugin prevents meeting links from being reused after the meeting has been ended by the host
-- It maintains a list of ended meetings and blocks access to them

local util = module:require 'util';
local get_room_by_name_and_subdomain = util.get_room_by_name_and_subdomain;

-- Store for ended meetings: room_name -> timestamp
local ended_meetings = {};

-- Configuration
local MEETING_END_REASON = 'Meeting ended by host - link invalidated';
local CLEANUP_INTERVAL = 3600; -- Clean up old entries every hour (in seconds)
local MAX_AGE = 86400; -- Keep ended meeting records for 24 hours (in seconds)

-- Clean up old ended meeting records
local function cleanup_ended_meetings()
    local current_time = os.time();
    local cleaned_count = 0;
    
    for room_name, end_time in pairs(ended_meetings) do
        if current_time - end_time > MAX_AGE then
            ended_meetings[room_name] = nil;
            cleaned_count = cleaned_count + 1;
        end
    end
    
    if cleaned_count > 0 then
        module:log('info', 'Cleaned up %d old ended meeting records', cleaned_count);
    end
end

-- Check if a meeting has been ended
local function is_meeting_ended(room_name)
    return ended_meetings[room_name] ~= nil;
end

-- Mark a meeting as ended
local function mark_meeting_ended(room_name)
    ended_meetings[room_name] = os.time();
    module:log('info', 'Meeting %s marked as ended and link invalidated', room_name);
end

-- Handle room creation attempts - block if meeting was ended
function on_room_created(event)
    local room = event.room;
    local room_name = jid.node(room.jid);
    
    if is_meeting_ended(room_name) then
        module:log('warn', 'Blocking access to ended meeting: %s', room_name);
        
        -- Destroy the room immediately
        room:set_persistent(false);
        room:destroy(nil, MEETING_END_REASON);
        
        return true; -- Stop further processing
    end
end

-- Handle room destruction - mark as ended if destroyed by host
function on_room_destroyed(event)
    local room = event.room;
    local reason = event.reason;
    local room_name = jid.node(room.jid);
    
    -- Check if this was a host-initiated destruction
    if reason and (reason:find('terminated') or reason:find('ended')) then
        mark_meeting_ended(room_name);
    end
end

-- Handle room being destroyed - mark meeting as ended if it's a host-initiated destruction
function on_room_being_destroyed(event)
    local room = event.room;
    local reason = event.reason;
    local caller = event.caller;
    local room_name = jid.node(room.jid);
    
    -- Check if this was a host-initiated destruction (end conference)
    if reason and (reason:find('terminated') or reason:find('ended')) then
        mark_meeting_ended(room_name);
    elseif caller and caller:find('end_conference') then
        -- Also mark as ended if called by end_conference module
        mark_meeting_ended(room_name);
    end
end

-- Periodic cleanup task
local cleanup_timer = module:add_timer(CLEANUP_INTERVAL, function()
    cleanup_ended_meetings();
    return CLEANUP_INTERVAL; -- Reschedule
end);

-- Hook into room lifecycle events
module:hook('muc-room-created', on_room_created, -1); -- High priority to block early
module:hook('muc-room-destroyed', on_room_destroyed);
module:hook_global('room-being-destroyed', on_room_being_destroyed);

-- API endpoint to check meeting status (optional)
function on_http_request(event)
    local request = event.request;
    local path = request.path;
    
    if path:match('^/meeting-status/(.+)') then
        local room_name = path:match('^/meeting-status/(.+)$');
        
        if is_meeting_ended(room_name) then
            return { status_code = 410, body = 'Meeting ended' }; -- 410 Gone
        else
            return { status_code = 200, body = 'Meeting active' };
        end
    end
end

module:hook('http-request', on_http_request);

module:log('info', 'Meeting link invalidation plugin loaded');
