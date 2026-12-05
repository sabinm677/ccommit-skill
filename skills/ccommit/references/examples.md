# ccommit message examples

## Valid

Scoped feature:
```
feat(cli): add --show flag to print without committing

Print the generated message and exit so users can review it before
creating a commit.
```

Docs-only change (every staged path is in `docs/` or is `.md/.mdx/.rst/.txt/.adoc`):
```
docs(readme): explain provider precedence

Document that CLI flags override environment variables, which override
the config file and built-in defaults.
```

Bug fix:
```
fix(parser): strip code fences from provider output

Some providers wrap the message in a fenced block, which made the
header fail validation.
```

Breaking change with both markers:
```
feat(config)!: move config file to XDG config directory

Read config from $XDG_CONFIG_HOME/ccommit/config.json instead of the
home directory.

BREAKING CHANGE: existing ~/.ccommit.json files are no longer read.
```

Build / CI / test / chore:
```
build: bump node engine requirement to 18

Raise the minimum runtime so native fetch is available.
```
```
ci: run tests on windows and macos

Add the two platforms to the workflow matrix.
```
```
test(validator): cover missing body case

Add a unit test asserting that header-only messages are rejected.
```
```
chore: remove unused release script

Delete a script that is no longer referenced by package.json.
```

## Invalid

| Message | Problem | Fix |
|---|---|---|
| `feat: add login` | no body | add a blank line and a sentence |
| `feature: add login\n\nAdd login.` | `feature` is not an allowed type | `feat: add login` |
| `feat(Auth): add login\n\nAdd login.` | uppercase scope | `feat(auth): ...` |
| `feat(auth) : add login\n\nAdd login.` | space before colon | `feat(auth): ...` |
| `feat: Added login.\n\nAdd login.` | not imperative, capitalized, trailing period | `feat: add login` |
| `feat: add login\nAdd login.` | no blank line after header | insert a blank line |
| `feat: add login\n\n- add form\n- add route` | markdown bullets | rewrite as prose sentences |
| `fix: handle empty diff\n\nbreaking change: x` | lowercase breaking footer | `BREAKING CHANGE: x` |
| `` ```\nfeat: x\n\nY.\n``` `` | wrapped in a code fence | output the raw message only |
| `Commit message: feat: x\n\nY.` | prefix text | remove the prefix |
| `chore: update readme\n\nUpdate readme.` (only README.md staged) | docs-only diff must use `docs` | `docs: update readme` |
