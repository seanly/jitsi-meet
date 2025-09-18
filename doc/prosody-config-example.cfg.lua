-- Example Prosody configuration for Meeting Link Invalidation
-- Add this to your existing Prosody configuration file

modules_enabled = {
    -- ... your existing modules ...
    "meeting_link_invalidation";
    -- ... other modules ...
}

-- Optional: Configure the plugin settings
meeting_link_invalidation_cleanup_interval = 3600; -- seconds
meeting_link_invalidation_max_age = 86400; -- seconds
meeting_link_invalidation_end_reason = "Meeting ended by host - link invalidated";
