---
name: ccommit
description: Write and create git commits that follow the ccommit rules (Conventional Commits v1.0.0, multi-line with a required body) from the currently staged changes. Use when the user asks to commit, write or suggest a commit message, "ccommit", make a conventional commit, or review whether a commit message is valid.
license: MIT
compatibility: Any agent harness that supports Agent Skills (SKILL.md) or can read this file as instructions. Requires git and a POSIX shell (sh) for the optional validator.
---

# ccommit — Conventional Commit messages from staged changes

This skill reproduces the behavior of the [ccommit](https://github.com/sabinm677/ccommit) CLI: read the staged diff, write a Conventional Commit message that passes ccommit's validator, show it, and commit only after confirmation.

It is harness-agnostic: it works in any coding agent that can run shell commands (Claude Code, Codex, OpenCode, pi, Gemini CLI, Antigravity, Deep Code, and others). Paths below are relative to the directory that contains this `SKILL.md`, called `<skill-dir>`. If your harness cannot run commands, do the same steps by asking the user to run them and paste the output.

## Workflow

1. **Check preconditions.**
   - `git rev-parse --is-inside-work-tree` must succeed. If not, stop: "Not a git repository."
   - `git diff --cached --no-ext-diff` must not be empty. If it is, stop: "No staged changes. Stage files with `git add` first." Do not stage files yourself unless the user asked you to.
2. **Read the staged diff.** Look only at the staged diff, not unstaged or untracked files. Also run `git diff --cached --name-only` to get the list of paths.
3. **Pick the type** (see "Choosing the type"). If every staged path is documentation, the type **must** be `docs`.
4. **Write the message** following every rule under "Format rules".
5. **Validate** the message with the bundled script before showing or committing it:
   ```bash
   printf '%s\n' "$MSG" | sh <skill-dir>/scripts/validate-commit-msg.sh
   ```
   If it fails, fix the message and validate again. If `sh` is not available (e.g. plain Windows without Git Bash), check the message by hand against the "Final checklist".
6. **Show the message** to the user under the heading `Generated commit message:`.
7. **Confirm, then commit.**
   - Default: ask `Create commit? [y/N]` in the chat (or with your harness's question/confirmation tool, if it has one). Commit only on an explicit yes.
   - The user asked to "just commit", "commit without asking", or `--yes`/`-y`: commit without asking.
   - The user asked to only "show", "suggest", or `--show`/`-s`: never commit.
   - The user supplied their own first line (`-m`/`--message "..."`): replace the header with that text verbatim and keep the generated body.
   - Commit by passing the message on stdin so newlines are preserved:
     ```bash
     printf '%s\n' "$MSG" | git commit -F -
     ```
   - If the commit fails (for example a hook rejects it), report the error. Do not retry with `--no-verify`.

## Format rules

```
<type>[(scope)][!]: <description>
<blank line>
<body: one or more lines of plain prose>
<blank line>
[BREAKING CHANGE: <explanation>]
```

1. **Conventional Commits v1.0.0.**
2. **Allowed types only:** `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`. Write them in lowercase. Never use `update:`, `feature:`, `wip:` or other types.
3. **Header** must match `^(feat|fix|docs|style|refactor|perf|test|build|ci|chore)(\([a-z0-9._-]+\))?(!)?: .+`
   - The scope is optional, goes in parentheses, and uses only lowercase letters, digits, `.`, `_` and `-` (e.g. `(parser)`, `(api-v2)`, `(config.loader)`).
   - Put exactly one colon and one space between the type/scope/`!` and the description.
4. **Description:** concise and in the imperative mood ("add", "fix", "remove", not "added" or "adds"). It starts with a lowercase letter and has **no trailing period**. Use single spaces only. Aim for 72 characters or fewer for the whole header.
5. **Body is required.** After the header, add a blank line, then at least one non-empty body line. Explain *what* changed and *why*, in plain sentences that start with a capital letter and end with a period.
6. **No markdown in the body:** no `-`/`*`/`+` bullets, no numbered lists, no headings, no code fences.
7. **Be truthful.** Describe only changes that are present in the staged diff. Do not invent motivations, tickets, or files.
8. **Breaking changes:** mark them with `!` before the colon (`feat(api)!: ...`), with a `BREAKING CHANGE: <explanation>` footer, or with both. The footer goes after the body, separated by a blank line, with the token in uppercase exactly as written.
9. **Output only the message.** No code fences around it, no `Commit message:` prefix, no commentary, and no `Co-authored-by:` trailers (ccommit strips them). If the user's or the repository's instructions require other trailers, add them after the body.
10. **Fallback:** if no type clearly fits, use `chore`.

## Choosing the type

Choose strictly from what the staged diff actually changes:

| Type | Use when the staged change… |
|---|---|
| `feat` | adds a new user-facing capability |
| `fix` | corrects a bug or wrong behavior |
| `docs` | changes documentation only (**required** when every staged path is under `docs/` or ends in `.md`, `.mdx`, `.rst`, `.txt`, `.adoc`) |
| `style` | changes formatting, whitespace, or semicolons with no behavior change |
| `refactor` | restructures code with no behavior change and no fix |
| `perf` | improves performance |
| `test` | adds or changes tests only |
| `build` | changes the build system, dependencies, or packaging (`package.json`, lockfiles, bundler config) |
| `ci` | changes CI configuration (`.github/workflows`, pipeline files) |
| `chore` | does maintenance that fits nothing above |

When a diff mixes kinds of change, pick the type of the most significant change (e.g. a feature plus its tests is `feat`). Pick a scope from the main module or directory the change touches, or leave the scope out.

## Examples

Valid:

```
feat(parser): support nested scopes in headers

Allow scope names that contain dots so module paths such as
config.loader can be used directly as scopes.
```

```
docs: document provider configuration

Describe the config file locations and the provider precedence order.
```

```
refactor(api)!: rename generate to generateMessage

Rename the exported function to make its purpose explicit.

BREAKING CHANGE: callers must import generateMessage instead of generate.
```

Invalid:

| Message | Why it fails |
|---|---|
| `feat: add login` (header only) | missing body |
| `update: tweak readme\n\nTweak.` | `update` is not an allowed type |
| `feat(API): add x\n\nAdd x.` | scope must be lowercase |
| `fix:missing space\n\nFix.` | needs `: ` (colon + space) |
| `Fix: Added handler.\n\nBody.` | type must be lowercase; description must be imperative, start lowercase, and have no period |
| `feat: add x\n\n- did a\n- did b` | markdown bullets in the body |

More cases are in [references/examples.md](references/examples.md).

## Final checklist

- [ ] The header uses an allowed lowercase type, an optional lowercase scope, an optional `!`, and then `: `.
- [ ] The description is imperative, starts lowercase, has no trailing period, and is short.
- [ ] A blank line follows the header, then at least one body line of plain prose (no bullets).
- [ ] Every claim matches the staged diff; a docs-only diff uses `docs`.
- [ ] A breaking change is marked with `!` and/or a `BREAKING CHANGE:` footer.
- [ ] There are no fences, prefixes, or `Co-authored-by:` trailers, unless the repository requires trailers.
- [ ] `scripts/validate-commit-msg.sh` passes.
- [ ] The user confirmed the commit (unless they asked for yes/show-only mode).
