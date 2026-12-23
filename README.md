# new-project-template

> GitHub template skeleton for repositories that follow `hamanpaul/paulsha-conventions`. After generating a new repository, replace the project title and tailor the metadata for that project.

## Install

Use GitHub template creation or `gh repo create --template hamanpaul/new-project-template` to start a new repository. After generation:

1. Review `.project-policy.yml`, `README.md`, `CHANGELOG.md`, and `VERSION` before the first pull request.
2. Install the policy engine at the version `.project-policy.yml` pins: the matching [release bundle](https://github.com/hamanpaul/paulsha-conventions/releases), or `pip install git+https://github.com/hamanpaul/paulsha-conventions@v<policy_version>`. Doc checks also need `universal-ctags`.
3. Enable the commit hook once per clone: `pipx install pre-commit && pre-commit install`.

## Usage

The same engine runs at three points, so a problem is caught as early as possible:

| When | What runs it | Covers | Blocks |
|---|---|---|---|
| An agent wants to finish | `.claude/settings.json` Stop hook | Claude Code only | Once, with the failing rules handed back to the agent |
| `git commit` | `.pre-commit-config.yaml` | Everyone and every tool that ran `pre-commit install` | The commit; also refuses commits to `main` |
| Pull request | `Policy Check` workflow | Everyone | The merge check; this is the authority |

The two local points call `scripts/policy-gate.sh`, which runs `python3 -m policy_check --repo . --worktree` and holds no rules of its own. If the engine is missing or has another version, it warns and lets you continue.

- A pull request that will carry a label needs the label locally too: `POLICY_GATE_LABELS=release:patch git commit ...`.
- PR title, body, and branch rules cannot be judged before the PR exists. Run the `preflight-ci` skill before opening it.
- Each code change adds `changelog.d/<issue>-<slug>.md`; do not edit `CHANGELOG.md` directly.

Replace or extend the bootstrap metadata as the real project tooling becomes clear.

## Version

`VERSION` is the single source of truth for repository versioning. Update it together with `CHANGELOG.md` according to the selected `policy_profile`.
