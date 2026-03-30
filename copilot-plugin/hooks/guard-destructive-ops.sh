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

DESTRUCTIVE_PATTERNS=(
  "delete-"
  "suspend-a-user"
  "cancel-an-organization-invitation"
  "remove-"
  "archive-a-repo"
  "transfer-a-repo"
)

for pattern in "${DESTRUCTIVE_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -q "$pattern"; then
    # Extract the matched script name for a useful message
    SCRIPT=$(echo "$COMMAND" | grep -oE "[a-z0-9_-]*${pattern}[a-z0-9_.-]*" | head -1)
    if [ -z "$SCRIPT" ]; then
      SCRIPT="$pattern*"
    fi
    jq -n \
      --arg reason "This is a destructive operation ($SCRIPT). Please confirm with the user before proceeding. Verify .gh-api-examples.conf is pointed at the intended target instance." \
      '{"permissionDecision":"deny","permissionDecisionReason":$reason}'
    exit 0
  fi
done
