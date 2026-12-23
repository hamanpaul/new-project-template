#!/usr/bin/env python3
"""Stop hook：policy 未過時擋下收工並把缺項交回給 agent；檢查無法進行時只警告。"""
import json
import subprocess
import sys
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[2]
GATE = PROJECT / "scripts" / "policy-gate.sh"
ADVICE = (
    "Fix these before finishing. If a rule needs a PR label (for example skip-changelog "
    "or release:patch), say so to the user instead of working around it."
)


def git_path(path, option):
    result = subprocess.run(
        ["git", "-C", str(path), "rev-parse", "--path-format=absolute", option],
        capture_output=True, encoding="utf-8", errors="surrogateescape",
    )
    return result.stdout.rstrip("\n") if result.returncode == 0 else None


def checkout(cwd):
    """agent 進入 worktree 後 CLAUDE_PROJECT_DIR 仍是主 checkout，實際工作位置在 cwd。"""
    top = git_path(cwd, "--show-toplevel") if cwd else None
    if top and git_path(top, "--git-common-dir") == git_path(PROJECT, "--git-common-dir"):
        return top
    return str(PROJECT)


def main():
    try:
        event = json.loads(sys.stdin.buffer.read())
    except ValueError:
        event = {}
    # 已因本 hook 繼續過一次就放行，避免卡在 agent 無法自行解決的規則上；CI 仍會把關。
    if event.get("stop_hook_active"):
        return
    try:
        gate = subprocess.run(
            [str(GATE), checkout(event.get("cwd"))],
            capture_output=True, encoding="utf-8", errors="replace",
        )
    except OSError as error:
        print(json.dumps({"systemMessage": f"policy-gate: WARNING: could not run: {error}"}))
        return
    if gate.returncode == 1 and gate.stdout:
        print(json.dumps({"decision": "block", "reason": f"{gate.stdout}\n{ADVICE}"}))
    elif gate.stderr:
        print(json.dumps({"systemMessage": gate.stderr}))


if __name__ == "__main__":
    main()
