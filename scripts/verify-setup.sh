#!/usr/bin/env bash
# Sanity-check the environment before a live demo. Read-only; changes nothing.
set -uo pipefail

echo "== cloud-agent-starter :: setup check =="

check() { if "$@" >/dev/null 2>&1; then echo "  OK   : $*"; else echo "  MISS : $*"; fi; }

echo "-- tooling --"
check command -v claude
check command -v uvx
check command -v npx
check command -v aws
check command -v gcloud

echo "-- Claude Code on Vertex (this team) --"
if [ "${CLAUDE_CODE_USE_VERTEX:-}" = "1" ]; then
  echo "  OK   : CLAUDE_CODE_USE_VERTEX=1"
  echo "         region=${CLOUD_ML_REGION:-UNSET} project=${ANTHROPIC_VERTEX_PROJECT_ID:-UNSET}"
else
  echo "  NOTE : CLAUDE_CODE_USE_VERTEX not set (fine if using an API key / subscription instead)"
fi

echo "-- AWS auth (read-only check) --"
if aws sts get-caller-identity >/dev/null 2>&1; then
  echo "  OK   : aws identity -> $(aws sts get-caller-identity --query Arn --output text 2>/dev/null)"
else
  echo "  MISS : aws not authenticated (run: aws configure / aws sso login)"
fi

echo "-- GCP auth (read-only check) --"
if gcloud auth list --filter=status:ACTIVE --format='value(account)' 2>/dev/null | grep -q .; then
  echo "  OK   : gcloud active -> $(gcloud auth list --filter=status:ACTIVE --format='value(account)' 2>/dev/null | head -1)"
  echo "         project=$(gcloud config get-value project 2>/dev/null)"
else
  echo "  MISS : gcloud not authenticated (run: gcloud auth application-default login)"
fi

echo
echo "Reminder: verify MCP package/connector names against live AWS + GCP docs before presenting."
echo "Then start the agent with:  claude"
