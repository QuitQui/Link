# Hooks

These scripts are called by Claude Code's hook system. They are thin wrappers
that delegate to the `link` binary — all real logic lives there.

## stop.sh

Fires when Claude finishes its turn (`Stop` event). Reads the JSON payload
from stdin, extracts session context, and sends a Slack notification.

Claude Code injects JSON on stdin:
```json
{
  "session_id": "abc123...",
  "transcript_path": "/path/to/transcript.jsonl",
  "stop_hook_active": false,
  "hook_event_name": "Stop"
}
```

The script checks `stop_hook_active` to prevent notification loops.

## Wiring up

The easiest way:
```bash
link config install-hooks --write
```

Or manually add to `~/.claude/settings.json`:
```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          { "type": "command", "command": "~/.local/bin/link send --hook Stop" }
        ]
      }
    ]
  }
}
```
