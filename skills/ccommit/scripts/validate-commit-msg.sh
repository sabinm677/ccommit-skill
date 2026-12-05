#!/bin/sh
# Validate a commit message against the ccommit rules.
# Usage: validate-commit-msg.sh [FILE]   (reads stdin when FILE is omitted)
# Exit 0 = valid, 1 = invalid (reasons on stderr).

set -u

if [ $# -ge 1 ]; then
  [ -r "$1" ] || { echo "error: cannot read $1" >&2; exit 1; }
  msg=$(cat "$1")
else
  msg=$(cat)
fi

# Drop git comment lines (when used as a commit-msg hook).
msg=$(printf '%s\n' "$msg" | sed -e '/^#/d')

# Trim leading and trailing blank lines (like message.trim()).
msg=$(printf '%s\n' "$msg" | sed -e '/./,$!d')

errors=0
fail() { echo "invalid: $1" >&2; errors=$((errors + 1)); }
warn() { echo "warning: $1" >&2; }

if [ -z "$(printf '%s' "$msg" | tr -d '[:space:]')" ]; then
  fail "message is empty"
  exit 1
fi

header=$(printf '%s\n' "$msg" | sed -n '1p')
line2=$(printf '%s\n' "$msg" | sed -n '2p')
body=$(printf '%s\n' "$msg" | sed '1d')

types='feat|fix|docs|style|refactor|perf|test|build|ci|chore'

if ! printf '%s\n' "$header" | grep -Eq "^($types)(\([a-z0-9._-]+\))?(!)?: .+"; then
  fail "header must match '<type>[(scope)][!]: <description>' with type in {${types}} and lowercase scope [a-z0-9._-]: '$header'"
else
  desc=$(printf '%s\n' "$header" | sed -E 's/^[^:]*: //')
  case "$desc" in
    [A-Z]*) fail "description must start with a lowercase letter" ;;
  esac
  case "$desc" in
    *.) fail "description must not end with a period" ;;
  esac
  case "$desc" in
    " "*|*"  "*|*" ") fail "description must not contain extra spaces" ;;
  esac
fi

if [ "${#header}" -gt 72 ]; then
  warn "header is ${#header} characters; keep it to 72 or fewer"
fi

if [ -z "$(printf '%s' "$body" | tr -d '[:space:]')" ]; then
  fail "a non-empty body is required after the header"
elif [ -n "$(printf '%s' "$line2" | tr -d '[:space:]')" ]; then
  fail "the header must be followed by a blank line"
fi

if printf '%s\n' "$body" | grep -Eq '^[[:space:]]*([-*+]|[0-9]+[.)])[[:space:]]'; then
  fail "body must not use markdown bullets or numbered lists"
fi

if printf '%s\n' "$msg" | grep -Eq '^[[:space:]]*```'; then
  fail "message must not contain code fences"
fi

if printf '%s\n' "$msg" | grep -Eq '^(commit )?message:'; then
  fail "remove the 'Commit message:' prefix"
fi

if printf '%s\n' "$msg" | grep -Eiq '^breaking[ -]change:' && \
   ! printf '%s\n' "$msg" | grep -Eq '^BREAKING CHANGE:'; then
  fail "write the breaking-change footer as 'BREAKING CHANGE:' in uppercase"
fi

if [ "$errors" -gt 0 ]; then
  exit 1
fi
echo "ok: commit message is valid"
exit 0
