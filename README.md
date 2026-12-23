# new-project-template

> GitHub template skeleton for repositories that follow `hamanpaul/paulsha-conventions`. After generating a new repository, replace the project title and tailor the metadata for that project.

## Install

Use GitHub template creation or `gh repo create --template hamanpaul/new-project-template` to start a new repository. After generation:

1. Review `.project-policy.yml`, `README.md`, and `VERSION` before the first pull request. A changed `policy_profile` must also be changed in `.github/workflows/policy-check.yml` and `CLAUDE.md`.
2. Remove this template's own history: the entries in `CHANGELOG.md` and `changelog.d/*.md` (keep `.gitkeep`). Do it in the same commit as your first changelog fragment.
3. Install the policy engine at the version `.project-policy.yml` pins: the matching [release bundle](https://github.com/hamanpaul/paulsha-conventions/releases), or `pip install git+https://github.com/hamanpaul/paulsha-conventions@v<policy_version>`. It needs `universal-ctags`; without it the local check cannot run.
4. Enable the commit hook once per clone: `pipx install pre-commit && pre-commit install`.

## Usage

The same engine runs at three points, so a problem is caught as early as possible:

| When | What runs it | Covers | Blocks |
|---|---|---|---|
| An agent wants to finish | `.claude/settings.json` Stop hook | Claude Code only | Once, with the failing rules handed back to the agent |
| `git commit` | `.pre-commit-config.yaml` | Everyone and every tool that ran `pre-commit install` | The commit; also refuses commits to `main` |
| Pull request | `Policy Check` workflow | Everyone | The merge check; this is the authority |

The two local points call `scripts/policy-gate.sh`, which runs `python3 -m policy_check --repo . --worktree` and holds no rules of its own. If the engine is missing, has another version, or cannot run, it says that nothing was checked and lets you continue.

- A pull request that will carry a label needs the label locally too: `POLICY_GATE_LABELS=skip-changelog git commit ...`. The Stop hook does not see that; for it, set `{"env": {"POLICY_GATE_LABELS": "skip-changelog"}}` in `.claude/settings.local.json` and remove it after the pull request.
- Untracked files count as changes. Add generated directories to `.gitignore`.
- The local check cannot know the repository's visibility, so R-21 judges it as public. List legitimate references in `secret_scan.allow`.
- PR title, body, and branch rules cannot be judged before the PR exists. Run the `preflight-ci` skill before opening it.
- Each code change adds `changelog.d/<issue>-<slug>.md`; do not edit `CHANGELOG.md` directly.

Replace or extend the bootstrap metadata as the real project tooling becomes clear.

## Version

`VERSION` is the single source of truth for repository versioning. Bump it according to the selected `policy_profile`. A release pull request bumps `VERSION`, runs `python3 -m policy_check.changelog collate --version X.Y.Z --date YYYY-MM-DD` to move the fragments into `CHANGELOG.md`, and carries the labels `release:patch` (or `minor` / `major`) and `skip-changelog`.
