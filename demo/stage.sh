#!/usr/bin/env bash
# Start Copilot CLI in a clean room for the demo.
#
# - COPILOT_HOME is a throwaway folder, so your personal skills, agents,
#   plugins, MCP servers and settings never show up on screen.
# - COPILOT_PLUGIN_DIR_ONLY stops other plugin skill folders from loading.
# - This repo is pre-trusted, the banner is hidden and auto-update is off.
# - Staff features are switched off, so you see what a customer sees.
# - Sign-in comes from your gh login, or COPILOT_GITHUB_TOKEN if you set it.
# - DEMO_DISABLE_MCP="name1 name2" hides MCP servers that fail to connect.
#   Account-level connectors load from your GitHub login, so a broken one
#   shows a red "Failed to connect" line. Put its name in this variable.
#
# Usage: demo/stage.sh [copilot args]
#   demo/stage.sh                                          skill beat
#   demo/stage.sh --agent release-captain                  agent beats
#   demo/stage.sh -p "Draft the release notes for v1.1.0"  one shot, no UI
#
# Each run gets its own throwaway home, so --resume does not carry over.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
home="$(mktemp -d "${TMPDIR:-/tmp}/rc-demo-home.XXXXXX")"
trap 'rm -rf "$home"' EXIT

printf '{"trustedFolders":["%s"],"staff":false}\n' "$repo" >"$home/config.json"
printf '{"banner":"never"}\n' >"$home/settings.json"

export COPILOT_HOME="$home"
export COPILOT_PLUGIN_DIR_ONLY=true
export COPILOT_AUTO_UPDATE=false
export COPILOT_GITHUB_TOKEN="${COPILOT_GITHUB_TOKEN:-$(gh auth token)}"

mcp_flags=()
for name in ${DEMO_DISABLE_MCP:-}; do
  mcp_flags+=(--disable-mcp-server "$name")
done

cd "$repo"
echo "demo/stage.sh: clean room, tools auto-approved, git push denied." >&2
copilot --allow-all-tools --deny-tool='shell(git push)' \
  ${mcp_flags[@]+"${mcp_flags[@]}"} "$@"
