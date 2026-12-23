#!/usr/bin/env bash
# 本機 policy 關卡，pre-commit 與 Claude Code Stop hook 共用；規則全部來自 policy_check。
#   exit 1：有規則 FAIL。
#   exit 0：通過，或引擎無法使用（只警告；CI 的 Policy Check 仍會把關）。
# POLICY_GATE_LABELS：PR 將帶的 labels（逗號分隔），例如 release:patch、skip-changelog。
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -nE 's/^policy_version:[[:space:]]*"?([0-9][^"[:space:]#]*).*/\1/p' "$ROOT/.project-policy.yml")"
RUNTIME="${PSC_CONVENTIONS_ROOT:-${XDG_DATA_HOME:-$HOME/.local/share}/paulsha-conventions}"

# 已安裝的 runtime bundle 可多版並存，優先取 repo 所 pin 的版本；否則用目前環境的套件。
ENGINE=("$RUNTIME/releases/$VERSION/venv/bin/python" -I)
[[ -x "${ENGINE[0]}" ]] || ENGINE=(python3)
if ! "${ENGINE[@]}" -c 'import policy_check' >/dev/null 2>&1; then
  echo "policy-gate: WARNING: policy_check $VERSION is not installed; skipped, CI will check." >&2
  exit 0
fi

ARGS=(-m policy_check --repo "$ROOT" --worktree)
[[ -z "${POLICY_GATE_LABELS:-}" ]] || ARGS+=(--pr-labels "$POLICY_GATE_LABELS")
REPORT="$(env -u GITHUB_EVENT_PATH -u CI_MERGE_REQUEST_IID "${ENGINE[@]}" "${ARGS[@]}" 2>&1)"
STATUS=$?

case "$STATUS" in
  0) ;;
  1)
    echo "policy-gate: these policy rules fail on the current working tree:"
    awk '/^#/ { show = /^## :x:/ } show && NF' <<<"$REPORT"
    exit 1
    ;;
  *)
    echo "policy-gate: WARNING: policy_check could not run; skipped, CI will check." >&2
    tail -n 3 <<<"$REPORT" >&2
    ;;
esac
