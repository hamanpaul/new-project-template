#!/usr/bin/env bash
# Stop hook：policy 未過時擋下收工並把缺項交回給 agent。
set -uo pipefail

INPUT="$(cat)"
# 已因本 hook 繼續過一次就放行，避免卡在 agent 無法自行解決的規則上；CI 仍會把關。
if grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true' <<<"$INPUT"; then
  exit 0
fi

ROOT="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
REASON="$("$ROOT/scripts/policy-gate.sh")" && exit 0
python3 -c 'import json, sys; print(json.dumps({"decision": "block", "reason": sys.stdin.read()}))' <<<"$REASON
Fix these before finishing. If a rule needs a PR label (for example skip-changelog or release:patch), say so to the user instead of working around it."
