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

# Only check bulk creation scripts
if ! echo "$COMMAND" | grep -qE "(create-many-|python-create-many-)"; then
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

# Check scaling variables in the config
SCALING_VARS=(
  "number_of_repos"
  "number_of_orgs"
  "number_of_users_to_create_on_ghes"
  "number_of_teams"
)

for var in "${SCALING_VARS[@]}"; do
  VALUE=$(grep -E "^${var}=" "$CONFIG" 2>/dev/null | head -1 | cut -d'=' -f2 | tr -d '"' | tr -d "'" | xargs)
  if [ -n "$VALUE" ] && [ "$VALUE" -gt 100 ] 2>/dev/null; then
    jq -n \
      --arg reason "Bulk creation with high count detected (${var}=${VALUE}). Please confirm with the user before creating this many resources." \
      '{"permissionDecision":"deny","permissionDecisionReason":$reason}'
    exit 0
  fi
done
