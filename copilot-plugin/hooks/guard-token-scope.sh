#!/bin/bash
set -e

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName // empty')
if [ "$TOOL_NAME" != "bash" ]; then
  exit 0
fi

COMMAND=$(echo "$INPUT" | jq -r '.toolArgs' | jq -r '.command // empty')
if [ -z "$COMMAND" ]; then
  exit 0
fi

# Only check commands that look like they run a the-power script
if ! echo "$COMMAND" | grep -qE '\.(sh|py)\b'; then
  exit 0
fi

# Find .gh-api-examples.conf by walking up from cwd
find_config() {
  local dir="$PWD"
  while [ "$dir" != "/" ]; do
    if [ -f "$dir/.gh-api-examples.conf" ]; then
      echo "$dir/.gh-api-examples.conf"
      return 0
    fi
    dir=$(dirname "$dir")
  done
  return 1
}

CONFIG=$(find_config) || exit 0

# Check if targeting github.com (dotcom)
HOSTNAME=$(grep -E "^hostname=" "$CONFIG" 2>/dev/null | head -1 | cut -d'=' -f2 | tr -d '"' | tr -d "'" | xargs)
if ! echo "$HOSTNAME" | grep -q "api.github.com"; then
  exit 0
fi

# Check if using a classic PAT
TOKEN=$(grep -E "^GITHUB_TOKEN=" "$CONFIG" 2>/dev/null | head -1 | cut -d'=' -f2 | tr -d '"' | tr -d "'" | xargs)
if echo "$TOKEN" | grep -q "^ghp_"; then
  jq -n '{"permissionDecision":"deny","permissionDecisionReason":"You appear to be using a classic PAT (ghp_) on github.com. Consider using a fine-grained personal access token for better security. Confirm with the user before proceeding."}'
  exit 0
fi
