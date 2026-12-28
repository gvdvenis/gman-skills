#!/usr/bin/env bash
# Usage: start.sh [--check] [run folder]   (default: the folder this script stands in)
# Checks a run folder made by /big-build and starts the run. A second start continues the session.
set -euo pipefail
check=; [ "${1:-}" = --check ] && { check=1; shift; }
dir=$(cd "${1:-$(dirname "${BASH_SOURCE[0]}")}" && pwd -P)
bad() { echo "not ready: $*" >&2; exit 1; }
for f in idea.md brief.md goal.txt run.env; do [ -s "$dir/$f" ] || bad "$f is missing or empty in $dir"; done
REPO= BASE= BRANCH= WORKTREE= MODEL= EFFORT=
. "$dir/run.env" || bad "run.env has an error; put values with a space in quotes"
[[ $REPO == /* && -d $REPO ]] || bad "REPO must be the full path of a folder: $REPO"
[ -n "$MODEL" ] || bad "MODEL is empty in run.env"
case $EFFORT in low|medium|high|xhigh|max) ;; *) bad "EFFORT must be low, medium, high, xhigh or max" ;; esac
goal=$(cat "$dir/goal.txt")
[[ $goal == "/goal "* ]] || bad 'goal.txt must start with "/goal "'
n=$(LC_ALL=C.UTF-8; echo $((${#goal} - 6))); [ "$n" -le 4000 ] || bad "the goal has $n characters; /goal takes 4000"
[[ $goal == *"$dir/brief.md"* ]] || bad "goal.txt does not name $dir/brief.md"
# `{{ x }}` with a space is real text (GitHub Actions, Vue); the templates write {{x}}
! grep -nE '(^|[^$])\{\{[^ ]' "$dir/brief.md" "$dir/goal.txt" >&2 || bad "the lines above still hold a {{placeholder}}"
settings=()
if [ -e "$dir/settings.json" ]; then
  node -e 'const d=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8")).permissions?.deny; if(!Array.isArray(d)||!d.length) throw 1' "$dir/settings.json" 2>/dev/null || bad "settings.json is not valid JSON with a permissions.deny list"
  settings=(--settings "$dir/settings.json")
fi
command -v claude >/dev/null || bad "claude is not on the PATH"

# an id without a saved conversation: the first start died early, so start again with the same id
id=$(cat "$dir/started" 2>/dev/null || true); resume=
[ -n "$id" ] && compgen -G "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/*/$id.jsonl" >/dev/null && resume=1

work=$REPO
if [ -n "$BASE" ]; then
  [ -n "$BRANCH" ] && [[ $WORKTREE == /* ]] || bad "BASE needs BRANCH, and WORKTREE as a full path"
  work=$WORKTREE
  if [ -n "$id" ]; then [ -d "$WORKTREE" ] || bad "this run was started, but its worktree is gone: $WORKTREE"
  else
    git -C "$REPO" rev-parse -q --verify "$BASE^{commit}" >/dev/null || bad "no branch or commit $BASE in $REPO"
    ! git -C "$REPO" rev-parse -q --verify "refs/heads/$BRANCH" >/dev/null || bad "branch $BRANCH exists already"
    [ ! -e "$WORKTREE" ] || bad "$WORKTREE exists already"
  fi
elif [ -z "$id" ] && git -C "$REPO" rev-parse -q --verify HEAD >/dev/null 2>&1; then
  bad "$REPO is a git repo; set BASE, BRANCH and WORKTREE, so the run stays out of your own checkout"
fi
[ -z "$check" ] || { echo "ready: $n of 4000 characters, $MODEL on $EFFORT, in $work, blocks: $([ ${#settings[@]} -gt 0 ] && echo yes || echo none)"; exit 0; }

if [ -n "$resume" ]; then cd "$work"; exec claude --resume "$id" --permission-mode auto "${settings[@]}"; fi
if [ -z "$id" ]; then
  [ -z "$BASE" ] || git -C "$REPO" worktree add "$WORKTREE" -b "$BRANCH" "$BASE"
  id=$(cat /proc/sys/kernel/random/uuid 2>/dev/null || uuidgen); echo "$id" > "$dir/started"
fi
cd "$work"
exec claude --session-id "$id" --model "$MODEL" --effort "$EFFORT" --permission-mode auto "${settings[@]}" --name "$(basename "$dir")" "$goal"
