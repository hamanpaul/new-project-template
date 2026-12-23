---
type: change
scope: policy
---
同步 policy 1.0.7 → 1.0.20：設定檔改名為 `.project-policy.yml`，changelog 改用 `changelog.d/` fragment，`Policy Check` workflow 重新 pin 引擎並在 label、標題與內文變更時重評，`CLAUDE.md` 依 canonical 版本更新且不再具名雇主。另修正 `tests.yml` 在只有一種測試檔名、或測試只放在子目錄時會略過測試的問題
