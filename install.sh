#!/bin/sh
# Install the ccommit skill for one or more agent harnesses.
#
# Usage: ./install.sh [--agent NAME]... [--project] [--link] [--dry-run] [--list]
#
#   --agent NAME  Harness to install for (repeatable). Default: agents
#                 (the shared .agents/skills standard). Use "all" for every target.
#   --project     Install into the current directory's project folders
#                 instead of your home directory.
#   --link        Symlink instead of copy (updates follow `git pull`).
#   --dry-run     Print what would happen, change nothing.
#   --list        Show the supported harnesses and their paths.

set -eu

SRC_DIR=$(cd "$(dirname "$0")" && pwd)/skills/ccommit
SKILL_NAME=ccommit
SCOPE=user
MODE=copy
DRY=0
AGENTS=""

# name|user dir|project dir|harnesses
TARGETS='agents|$HOME/.agents/skills|.agents/skills|shared standard: Codex, OpenCode, pi, Gemini CLI, Antigravity, Deep Code, Deepy, ...
claude|$HOME/.claude/skills|.claude/skills|Claude Code (also read by OpenCode, DeepSeek Reasonix)
codex|$HOME/.agents/skills|.agents/skills|OpenAI Codex CLI
opencode|$HOME/.config/opencode/skills|.opencode/skills|OpenCode
pi|$HOME/.pi/agent/skills|.agents/skills|pi coding agent
gemini|$HOME/.gemini/skills|.gemini/skills|Gemini CLI
antigravity|$HOME/.gemini/config/skills|.agents/skills|Google Antigravity (agy)
deepcode|$HOME/.agents/skills|.deepcode/skills|Deep Code (DeepSeek)'

usage() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; }

list() {
  printf '%-12s %-32s %-20s %s\n' AGENT "USER DIR" "PROJECT DIR" HARNESSES
  printf '%s\n' "$TARGETS" | while IFS='|' read -r n u p d; do
    printf '%-12s %-32s %-20s %s\n' "$n" "$u" "$p" "$d"
  done
}

while [ $# -gt 0 ]; do
  case "$1" in
    --agent) [ $# -ge 2 ] || { echo "--agent needs a value" >&2; exit 1; }
             AGENTS="$AGENTS $2"; shift 2 ;;
    --agent=*) AGENTS="$AGENTS ${1#--agent=}"; shift ;;
    --project) SCOPE=project; shift ;;
    --link) MODE=link; shift ;;
    --dry-run) DRY=1; shift ;;
    --list) list; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

[ -f "$SRC_DIR/SKILL.md" ] || { echo "cannot find $SRC_DIR/SKILL.md" >&2; exit 1; }
[ -n "$AGENTS" ] || AGENTS=agents
case " $AGENTS " in
  *" all "*) AGENTS=$(printf '%s\n' "$TARGETS" | cut -d'|' -f1 | tr '\n' ' ') ;;
esac

run() { if [ "$DRY" = 1 ]; then echo "+ $*"; else "$@"; fi; }

DONE=" "
for a in $AGENTS; do
  line=$(printf '%s\n' "$TARGETS" | grep "^$a|" || true)
  [ -n "$line" ] || { echo "unknown agent: $a (see --list)" >&2; exit 1; }
  if [ "$SCOPE" = user ]; then
    dir=$(printf '%s' "$line" | cut -d'|' -f2)
    dir=$(eval "printf '%s' \"$dir\"")
  else
    dir=$(printf '%s' "$line" | cut -d'|' -f3)
  fi
  dest="$dir/$SKILL_NAME"
  case "$DONE" in *" $dest "*) continue ;; esac
  DONE="$DONE$dest "

  run mkdir -p "$dir"
  if [ -L "$dest" ]; then
    run rm -f "$dest"
  elif [ -e "$dest" ]; then
    grep -q '^name: ccommit$' "$dest/SKILL.md" 2>/dev/null || {
      echo "refusing to replace $dest: it is not a ccommit skill" >&2; exit 1; }
    run rm -rf "$dest"
  fi
  if [ "$MODE" = link ]; then
    run ln -s "$SRC_DIR" "$dest"
  else
    run cp -R "$SRC_DIR" "$dest"
  fi
  echo "installed ($MODE) for $a: $dest"
done
