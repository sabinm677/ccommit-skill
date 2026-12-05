# ccommit-skill

An [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills) that teaches an AI coding agent to write git commits the way [ccommit](https://github.com/sabinm677/ccommit) does: Conventional Commits generated from the **staged** diff, with a required body, validated before committing.

## Contents

```
skills/ccommit/
├── SKILL.md                       # workflow + format rules the agent follows
├── scripts/validate-commit-msg.sh # POSIX validator for the rules
└── references/examples.md         # valid / invalid examples
```

## Rules (from ccommit's source)

| Rule | ccommit source |
|---|---|
| Allowed types: `feat fix docs style refactor perf test build ci chore` | `src/commit/types.js` |
| Header `<type>[(scope)][!]: <description>`, scope `[a-z0-9._-]` | `src/commit/validator.js` |
| At least one non-empty body line | `src/commit/validator.js` |
| Imperative, concise description; no markdown bullets; nothing that isn't in the diff; docs-only diffs use `docs`; `BREAKING CHANGE:` footer | `src/ai/prompt-builder.js` |
| Description starts lowercase, no trailing period; `chore` fallback | `src/commit/normalizer.js` |
| No code fences, `Commit message:` prefixes, or `Co-authored-by:` trailers | `src/ai/response-parser.js` |
| Confirm before committing; show-only, yes, and override-first-line modes; `git commit -F -` | `README.md`, `src/git/create-commit.js` |

The skill is a little stricter than ccommit's validator, which matches the header case-insensitively. The skill also requires lowercase type and scope, a blank line after the header, and no list markers in the body.

## Install

Claude Code, for every project:
```bash
cp -r skills/ccommit ~/.claude/skills/
```

For one project only:
```bash
mkdir -p .claude/skills && cp -r skills/ccommit .claude/skills/
```

Then stage your changes and ask the agent to "commit" or "write a commit message".

## Validator

```bash
printf 'feat(cli): add flag\n\nAdd a flag.\n' | sh skills/ccommit/scripts/validate-commit-msg.sh
sh skills/ccommit/scripts/validate-commit-msg.sh .git/COMMIT_EDITMSG
```

The validator exits with `0` when the message is valid and `1` otherwise, and prints the reasons on stderr. You can also use it as a `commit-msg` hook:
```bash
cp skills/ccommit/scripts/validate-commit-msg.sh .git/hooks/commit-msg && chmod +x .git/hooks/commit-msg
```
