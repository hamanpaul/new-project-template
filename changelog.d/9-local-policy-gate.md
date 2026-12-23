---
type: feat
scope: hooks
issue: 9
---
新增本機 policy 關卡：Claude Code `Stop` hook 與 `pre-commit` 共用 `scripts/policy-gate.sh`，以 `policy_check --worktree` 在收工或 commit 前檢查未 commit 的變更；`pre-commit` 另擋直接 commit 到 `main`。引擎未安裝、版本不符或無法執行時只警告，CI 仍為最終判定。Stop hook 檢查 agent 實際工作的 worktree
