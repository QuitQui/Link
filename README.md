# Link

Get notified on Slack when Claude Code finishes a task — works in Claude Web, CLI, and Desktop.

Claude Code's built-in push notifications only work in the browser. Link fills the gap: a lightweight shell script wired into Claude Code's hook system that fires a Slack message the moment Claude finishes its turn.

## How it works

```
Claude Code finishes a turn
        ↓
Stop hook fires (shell script)
        ↓
link send --hook Stop
        ↓
curl POST → Slack Incoming Webhook
        ↓
Slack message in your channel
```

No daemon, no background process, no OAuth. Just a webhook URL and a shell script.

---

## Setup (5 minutes)

### 1. Install

```bash
git clone https://github.com/quitqui/link ~/Link
cd ~/Link
./install.sh
```

### 2. Get a Slack Webhook URL

1. Go to [https://api.slack.com/apps](https://api.slack.com/apps)
2. Click **Create New App** → **From scratch** → name it `Link`, pick your workspace
3. In the left sidebar → **Incoming Webhooks** → toggle **On**
4. Click **Add New Webhook to Workspace** → pick a channel → **Allow**
5. Copy the webhook URL (looks like `https://hooks.slack.com/services/T.../B.../...`)

### 3. Configure

```bash
link config set LINK_SLACK_WEBHOOK_URL "https://hooks.slack.com/services/..."
```

### 4. Test

```bash
link test
# → "Link test from hostname — everything is working!" appears in Slack
```

### 5. Wire up Claude Code hooks

```bash
link config install-hooks --write
```

This adds the Stop hook to `~/.claude/settings.json`. From now on, every time Claude finishes a turn you'll get a Slack ping.

---

## Claude Web setup

Claude Web runs in an ephemeral cloud container — `~/.link/config` won't persist across sessions. Use an environment variable instead:

1. In your Claude Web session settings, add:
   ```
   LINK_SLACK_WEBHOOK_URL=https://hooks.slack.com/services/...
   ```
2. Add a SessionStart hook to re-install `link` at container boot:
   ```json
   { "type": "command", "command": "~/Link/install.sh" }
   ```

---

## CLI reference

```
link send "message"                   Send a message
link send --hook Stop                 Hook mode: reads Claude Code JSON from stdin
link test                             Send a test ping
link config show                      Show resolved config
link config set KEY VALUE             Write a value to ~/.link/config
link config install-hooks             Print the settings.json fragment
link config install-hooks --write     Write hooks to ~/.claude/settings.json
link version                          Show version
link help                             Show help
```

---

## Configuration

Config file: `~/.link/config`

| Key | Default | Description |
|-----|---------|-------------|
| `LINK_SLACK_WEBHOOK_URL` | *(required)* | Slack Incoming Webhook URL |
| `LINK_SLACK_CHANNEL` | *(webhook default)* | Override channel, e.g. `#alerts` |
| `LINK_SLACK_USERNAME` | `Link` | Display name in Slack |
| `LINK_SLACK_ICON` | `:link:` | Emoji icon |
| `LINK_BACKENDS` | `slack` | Comma-separated backends |
| `LINK_DEBUG` | `false` | Verbose logging to stderr |

Environment variables override `~/.link/config`. A `.link/config` in the current directory overrides nothing (lowest priority).

**Priority order (highest first):**
1. Environment variables
2. `~/.link/config`
3. `.link/config` in current directory
4. Defaults

---

## Adding more backends (future)

Telegram, Discord, and others can be added by extending the `_link_send_to_backends` function in the `link` script. Each backend is ~15 lines of bash. The CLI interface stays identical.

---

## Requirements

- `bash` 4+
- `curl`
- A Slack workspace with Incoming Webhooks enabled
