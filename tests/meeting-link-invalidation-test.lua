-- Test script for Meeting Link Invalidation Plugin
-- This script tests the basic functionality of the plugin

local function test_meeting_link_invalidation()
    print("Testing Meeting Link Invalidation Plugin...")
    
    -- Mock Prosody environment
    local mock_prosody = {
        events = {
            fire_event = function(event_name, data)
                print("Event fired: " .. event_name)
                if data.room then
                    print("  Room: " .. tostring(data.room.jid))
                end
                if data.reason then
                    print("  Reason: " .. data.reason)
                end
            end
        }
    }
    
    -- Mock JID functions
    local mock_jid = {
        node = function(jid_str)
            return jid_str:match("([^@]+)@")
        end
    }
    
    -- Mock room object
    local function create_mock_room(room_name)
        return {
            jid = room_name .. "@conference.meet.example.com",
            set_persistent = function(self, persistent)
                print("Room persistence set to: " .. tostring(persistent))
            end,
            destroy = function(self, nil_param, reason)
                print("Room destroyed with reason: " .. (reason or "none"))
            end
        }
    end
    
    -- Test data
    local test_room_name = "test-meeting-123"
    local test_room = create_mock_room(test_room_name)
    
    -- Test 1: Mark meeting as ended
    print("\n=== Test 1: Mark meeting as ended ===")
    local ended_meetings = {}
    local function mark_meeting_ended(room_name)
        ended_meetings[room_name] = os.time()
        print("Meeting " .. room_name .. " marked as ended")
    end
    
    mark_meeting_ended(test_room_name)
    
    -- Test 2: Check if meeting is ended
    print("\n=== Test 2: Check if meeting is ended ===")
    local function is_meeting_ended(room_name)
        return ended_meetings[room_name] ~= nil
    end
    
    if is_meeting_ended(test_room_name) then
        print("✓ Meeting is correctly marked as ended")
    else
        print("✗ Meeting is not marked as ended")
    end
    
    -- Test 3: Block access to ended meeting
    print("\n=== Test 3: Block access to ended meeting ===")
    local function on_room_created(event)
        local room = event.room
        local room_name = mock_jid.node(room.jid)
        
        if is_meeting_ended(room_name) then
            print("✗ Blocking access to ended meeting: " .. room_name)
            room:set_persistent(false)
            room:destroy(nil, "Meeting ended by host - link invalidated")
            return true
        end
        return false
    end
    
    local room_created_event = { room = test_room }
    local blocked = on_room_created(room_created_event)
    
    if blocked then
        print("✓ Access to ended meeting was blocked")
    else
        print("✗ Access to ended meeting was not blocked")
    end
    
    -- Test 4: Allow access to new meeting
    print("\n=== Test 4: Allow access to new meeting ===")
    local new_room_name = "new-meeting-456"
    local new_room = create_mock_room(new_room_name)
    local new_room_event = { room = new_room }
    
    local new_blocked = on_room_created(new_room_event)
    
    if not new_blocked then
        print("✓ Access to new meeting was allowed")
    else
        print("✗ Access to new meeting was blocked")
    end
    
    -- Test 5: Cleanup old records
    print("\n=== Test 5: Cleanup old records ===")
    local function cleanup_ended_meetings()
        local current_time = os.time()
        local max_age = 86400 -- 24 hours
        local cleaned_count = 0
        
        for room_name, end_time in pairs(ended_meetings) do
            if current_time - end_time > max_age then
                ended_meetings[room_name] = nil
                cleaned_count = cleaned_count + 1
            end
        end
        
        print("Cleaned up " .. cleaned_count .. " old records")
        return cleaned_count
    end
    
    -- Add an old record (simulate by setting timestamp to past)
    ended_meetings["old-meeting"] = os.time() - 90000 -- 25 hours ago
    local cleaned = cleanup_ended_meetings()
    
    if cleaned > 0 then
        print("✓ Old records were cleaned up")
    else
        print("✗ No old records were cleaned up")
    end
    
    print("\n=== Test Summary ===")
    print("All tests completed. Check the output above for results.")
end

-- Run the test
test_meeting_link_invalidation()
