#!/usr/bin/env bash
# Claude Code Stop hook — fires when Claude finishes its turn.
# Reads the JSON payload from stdin and delegates to `link send`.
#
# Wire up via ~/.claude/settings.json:
#   "Stop": [{ "matcher": "", "hooks": [{ "type": "command", "command": "~/.local/bin/link send --hook Stop" }] }]
#
# Or just use `link config install-hooks --write` to do it automatically.

set -euo pipefail

exec "${HOME}/.local/bin/link" send --hook Stop
