# ccommit-skill

An [Agent Skill](https://agentskills.io) that teaches **any** AI coding agent to write git commits the way [ccommit](https://github.com/sabinm677/ccommit) does: Conventional Commits generated from the **staged** diff, with a required body, validated before committing.

The skill is a plain `SKILL.md` (open Agent Skills format) plus a POSIX shell validator. It is not tied to any single harness, and works with Claude Code, OpenAI Codex, OpenCode, pi, Gemini CLI, Google Antigravity (`agy`), DeepSeek harnesses (Deep Code, Deepy, Reasonix, DeepSeek TUI) and anything else that loads `SKILL.md` files or can read instructions from a file.

## Contents

```
install.sh                         # installs the skill for one or more harnesses
skills/ccommit/
├── SKILL.md                       # workflow + format rules the agent follows
├── scripts/validate-commit-msg.sh # POSIX validator for the rules
└── references/examples.md         # valid / invalid examples
```

## Install

### Quick: the shared `.agents/skills` location

Most harnesses now read the shared `~/.agents/skills/` (user) and `.agents/skills/` (project) folders, so this one install covers Codex, OpenCode, pi, Gemini CLI, Antigravity, Deep Code and Deepy:

```bash
git clone https://github.com/sabinm677/ccommit-skill.git
cd ccommit-skill
./install.sh
```

### Pick harnesses

```bash
./install.sh --list                                # show supported harnesses and paths
./install.sh --agent claude --agent opencode       # specific harnesses
./install.sh --agent all                           # every known location
./install.sh --project --agent agents              # into ./.agents/skills of the current project
./install.sh --link                                # symlink so `git pull` updates the skill
./install.sh --agent all --dry-run                 # preview, change nothing
```

Run `--project` from the root of the repository you want the skill in, e.g. `/path/to/ccommit-skill/install.sh --project`.

Some harnesses read several of these folders (OpenCode reads `.opencode`, `.claude` and `.agents`). Install only for the harnesses you use, so the skill isn't loaded twice.

### Skills CLI

If you use the cross-agent [`skills` CLI](https://github.com/vercel-labs/skills):

```bash
npx skills add sabinm677/ccommit-skill
```

### Manual copy

Copy `skills/ccommit/` into the folder your harness reads:

| Harness | User (global) | Project |
|---|---|---|
| Shared standard (`.agents`) | `~/.agents/skills/` | `.agents/skills/` |
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| OpenAI Codex | `~/.agents/skills/` | `.agents/skills/` |
| OpenCode | `~/.config/opencode/skills/` (also `~/.agents`, `~/.claude`) | `.opencode/skills/` (also `.agents`, `.claude`) |
| pi | `~/.pi/agent/skills/` or `~/.agents/skills/` | `.agents/skills/` |
| Gemini CLI | `~/.gemini/skills/` | `.gemini/skills/` or `.agents/skills/` |
| Google Antigravity (`agy`) | `~/.gemini/config/skills/` (legacy `~/.gemini/antigravity/skills/`) | `.agents/skills/` |
| Deep Code (DeepSeek) | `~/.agents/skills/` | `.deepcode/skills/` or `.agents/skills/` |
| DeepSeek Reasonix | `~/.claude/skills/` | `.claude/skills/` |

These paths change between harness versions. If the skill doesn't show up, check your harness's skills docs.

### Harnesses without skill support

Any agent that reads a project instructions file (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.github/copilot-instructions.md`, ...) can still use the rules. Copy `skills/ccommit/` into your repo (e.g. `tools/ccommit/`) and add this to the instructions file:

```markdown
## Commits
When asked to commit or write a commit message, read and follow
`tools/ccommit/SKILL.md`. Validate with `sh tools/ccommit/scripts/validate-commit-msg.sh`.
```

## Use

Stage your changes, then ask the agent to "commit", "write a commit message", or "ccommit". In harnesses that support explicit invocation, you can also call it by name (e.g. `/ccommit` or `$ccommit`). It supports:

- **default:** show the message, ask `Create commit? [y/N]`, and commit on yes
- **show only:** "just show the message" / `-s`
- **yes:** "commit without asking" / `-y`
- **override header:** "use `ABC-1: message` as the first line" / `-m`, which keeps the generated body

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

## Validator

The validator needs only `sh`, `sed` and `grep`. On Windows, use Git Bash or WSL.

```bash
printf 'feat(cli): add flag\n\nAdd a flag.\n' | sh skills/ccommit/scripts/validate-commit-msg.sh
sh skills/ccommit/scripts/validate-commit-msg.sh .git/COMMIT_EDITMSG
```

The validator exits with `0` when the message is valid and `1` otherwise, and prints the reasons on stderr. You can also use it as a `commit-msg` hook, so the rules apply no matter which agent or person writes the commit:

```bash
cp skills/ccommit/scripts/validate-commit-msg.sh .git/hooks/commit-msg && chmod +x .git/hooks/commit-msg
```
