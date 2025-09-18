# Meeting Link Invalidation Plugin

## Overview

The Meeting Link Invalidation Plugin prevents meeting links from being reused after the meeting has been ended by the host. This ensures that once a meeting is terminated, the shared meeting link becomes invalid and cannot be used to rejoin the meeting.

## Features

- **Link Invalidation**: Automatically marks meeting links as invalid when the host ends the meeting
- **Access Blocking**: Prevents new participants from joining ended meetings
- **Automatic Cleanup**: Removes old ended meeting records after 24 hours
- **HTTP API**: Provides an endpoint to check meeting status
- **Logging**: Comprehensive logging for debugging and monitoring

## Installation

1. Copy the plugin file to your Prosody plugins directory:
   ```bash
   cp resources/prosody-plugins/mod_meeting_link_invalidation.lua /etc/prosody/plugins/
   ```

2. Add the plugin to your Prosody configuration file (e.g., `/etc/prosody/conf.d/meet.example.com.cfg.lua`):
   ```lua
   modules_enabled = {
       -- ... other modules ...
       "meeting_link_invalidation";
   }
   ```

3. Restart Prosody:
   ```bash
   systemctl restart prosody
   ```

## Configuration

The plugin uses the following default settings:

- **Cleanup Interval**: 3600 seconds (1 hour)
- **Max Age**: 86400 seconds (24 hours)
- **Meeting End Reason**: "Meeting ended by host - link invalidated"

These can be customized by adding configuration options to your Prosody config:

```lua
meeting_link_invalidation_cleanup_interval = 3600; -- seconds
meeting_link_invalidation_max_age = 86400; -- seconds
meeting_link_invalidation_end_reason = "Meeting ended by host - link invalidated";
```

## How It Works

1. **Meeting End Detection**: The plugin monitors room destruction events and identifies when a meeting is ended by the host
2. **Link Marking**: When a host-initiated meeting end is detected, the meeting link is marked as invalid
3. **Access Prevention**: Any attempt to create a room with an invalidated link is blocked
4. **Cleanup**: Old invalidated links are automatically removed after 24 hours

## API Endpoint

The plugin provides an HTTP endpoint to check meeting status:

```
GET /meeting-status/{room_name}
```

**Response Codes:**
- `200 OK`: Meeting is active
- `410 Gone`: Meeting has been ended

**Example:**
```bash
curl http://your-jitsi-domain/meeting-status/test-meeting
```

## Logging

The plugin logs important events:

- Meeting link invalidation
- Access attempts to ended meetings
- Cleanup operations
- Plugin initialization

Check your Prosody logs for these messages:
```bash
tail -f /var/log/prosody/prosody.log | grep "meeting_link_invalidation"
```

## Integration with Existing Plugins

This plugin works alongside existing Jitsi Meet plugins:

- **mod_end_conference**: Detects when meetings are ended by moderators
- **mod_room_destroy**: Receives notifications about room destruction
- **mod_muc**: Handles room creation and management

## Troubleshooting

### Plugin Not Loading
- Check that the plugin file is in the correct location
- Verify the plugin is listed in `modules_enabled`
- Check Prosody logs for loading errors

### Links Not Being Invalidated
- Ensure the plugin is loaded and active
- Check that room destruction events are being fired
- Verify the meeting end detection logic

### Performance Issues
- Adjust the cleanup interval if needed
- Monitor memory usage for large numbers of ended meetings
- Consider reducing the max age for ended meeting records

## Security Considerations

- The plugin maintains a list of ended meetings in memory
- Old records are automatically cleaned up
- No sensitive data is stored beyond room names and timestamps
- The HTTP API endpoint should be protected if exposed publicly

## Compatibility

- Compatible with Jitsi Meet 2.0+
- Requires Prosody 0.11+
- Works with existing Jitsi Meet configurations
