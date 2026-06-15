#!/usr/bin/env bash
# Tests for `link config set`.
#
# Regression coverage for the BSD/macOS bug where `sed -i "..."` (no backup
# suffix) silently failed, so updating an already-present config key never
# persisted the new value.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINK="${SCRIPT_DIR}/../link"

fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "PASS: $1"; }

# Sandbox HOME and cwd so we never read or write the real ~/.link/config
# (and so no stray project-level .link/config leaks into the results).
TMP_HOME="$(mktemp -d)"
trap 'rm -rf "${TMP_HOME}"' EXIT
export HOME="${TMP_HOME}"
cd "${TMP_HOME}"

# Read a value back through the script itself.
get() { bash "${LINK}" config show | grep "^$1 " | sed -E 's/^[^:]*: //'; }

# 1. Brand-new key → append path.
bash "${LINK}" config set LINK_SLACK_USERNAME "Robbie" >/dev/null
[[ "$(get LINK_SLACK_USERNAME)" == "Robbie" ]] || fail "new key not persisted"
pass "new key persisted (append path)"

# 2. Existing key → the regression: must actually update.
bash "${LINK}" config set LINK_SLACK_USERNAME "Renamed" >/dev/null
[[ "$(get LINK_SLACK_USERNAME)" == "Renamed" ]] \
  || fail "existing key not updated — sed -i regression"
pass "existing key updated (sed path)"

# 3. Value with slashes and a sed-special char (&), set twice so the second
#    write hits the update path. Webhook-shaped to mirror real usage.
URL='https://hooks.slack.com/services/T0/B0/aA1&bB2'
bash "${LINK}" config set LINK_SLACK_WEBHOOK_URL "${URL}" >/dev/null
bash "${LINK}" config set LINK_SLACK_WEBHOOK_URL "${URL}" >/dev/null
[[ "$(get LINK_SLACK_WEBHOOK_URL)" == "${URL}" ]] \
  || fail "special-char value mangled: got '$(get LINK_SLACK_WEBHOOK_URL)'"
pass "special-char value preserved through update"

# 4. Symlinked config file should stay a symlink after updating an existing key.
rm -rf "${HOME}/.link"
mkdir -p "${HOME}/dotfiles"
cat > "${HOME}/dotfiles/config" <<'EOF'
LINK_SLACK_USERNAME="SymlinkedOld"
EOF
mkdir -p "${HOME}/.link"
ln -s "${HOME}/dotfiles/config" "${HOME}/.link/config"
bash "${LINK}" config set LINK_SLACK_USERNAME "SymlinkedNew" >/dev/null
[[ -L "${HOME}/.link/config" ]] || fail "symlinked config was replaced with regular file"
[[ "$(get LINK_SLACK_USERNAME)" == "SymlinkedNew" ]] || fail "symlinked config key not updated"
pass "symlinked config preserved and updated"

echo "All tests passed."
