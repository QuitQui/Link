#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="${HOME}/.local/bin"
CONFIG_DIR="${HOME}/.link"
CONFIG_FILE="${CONFIG_DIR}/config"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing link..."

# Create install dir if needed
mkdir -p "${INSTALL_DIR}"

# Copy the link binary
cp "${SCRIPT_DIR}/link" "${INSTALL_DIR}/link"
chmod +x "${INSTALL_DIR}/link"
echo "  ✓ Installed to ${INSTALL_DIR}/link"

# Create config dir and template if not already present
mkdir -p "${CONFIG_DIR}"
if [[ ! -f "${CONFIG_FILE}" ]]; then
  cat > "${CONFIG_FILE}" <<'EOF'
# Link configuration
# https://github.com/quitqui/link

# --- Required ---
# Get your webhook URL at: https://api.slack.com/apps
# Create App → Incoming Webhooks → Add New Webhook to Workspace
LINK_SLACK_WEBHOOK_URL=""

# --- Optional ---
LINK_SLACK_CHANNEL=""        # override the webhook's default channel, e.g. "#alerts"
LINK_SLACK_USERNAME="Link"   # display name in Slack
LINK_SLACK_ICON=":link:"     # emoji icon
LINK_BACKENDS="slack"        # comma-separated backends
LINK_DEBUG="false"           # set to "true" for verbose output
EOF
  echo "  ✓ Created config template at ${CONFIG_FILE}"
else
  echo "  ✓ Config already exists at ${CONFIG_FILE} (not overwritten)"
fi

# Check if INSTALL_DIR is on PATH
if ! printf '%s\n' "${PATH}" | tr ':' '\n' | grep -Fxq "${INSTALL_DIR}"; then
  echo ""
  echo "  ⚠ ${INSTALL_DIR} is not on your PATH."
  echo "  Add this to your ~/.bashrc or ~/.zshrc:"
  echo "    export PATH=\"\${HOME}/.local/bin:\${PATH}\""
fi

echo ""
echo "Done. Next steps:"
echo "  1. Add your Slack webhook URL:"
echo "     link config set LINK_SLACK_WEBHOOK_URL \"https://hooks.slack.com/...\""
echo "  2. Test it:"
echo "     link test"
echo "  3. Wire up Claude Code hooks:"
echo "     link config install-hooks --write"
