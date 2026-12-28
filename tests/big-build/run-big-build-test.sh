#!/usr/bin/env bash
#
# Shell test for skills/big-build/scripts/start.sh, with a stub `claude`, so no session is started.
# Run: bash tests/big-build/run-big-build-test.sh
set -uo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/skills/big-build"
TMP=$(mktemp -d)/"with space"; trap 'rm -rf "$(dirname "$TMP")"' EXIT
FAILS=0; RUN="$TMP/run"; REPO="$TMP/repo"; WT="$TMP/wt"
mkdir -p "$TMP/bin" "$RUN" "$TMP/plain" "$TMP/cfg/projects/x"
printf '#!/bin/sh\necho "claude in $(basename "$(pwd)") LC_ALL=${LC_ALL:-unset}"; for a in "$@"; do echo "[$a]"; done\n' > "$TMP/bin/claude"
chmod +x "$TMP/bin/claude"; export PATH="$TMP/bin:$PATH" CLAUDE_CONFIG_DIR="$TMP/cfg"; unset LC_ALL
git init -q -b main "$REPO"; git -C "$REPO" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m x
cp "$SRC/scripts/start.sh" "$RUN/"

expect() { # name, text that must be in the output, command...
  local name=$1 want=$2 out; shift 2; out=$("$@" 2>&1)
  if grep -qF -- "$want" <<<"$out"; then echo "  [PASS] $name"; else FAILS=$((FAILS + 1)); echo "  [FAIL] $name"; echo "$out" | sed 's/^/         /'; fi
}
env_() { printf 'REPO="%s"\nBASE=%s\nBRANCH=t/all\nWORKTREE="%s"\nMODEL=m\nEFFORT=%s\n' "$1" "$2" "$3" "$4" > "$RUN/run.env"; }
goal() { printf '/goal see %s/brief.md %s' "$(cd "$RUN" && pwd -P)" "$1" > "$RUN/goal.txt"; }
echo x > "$RUN/idea.md"; echo 'real text: ${{ secrets.X }} and {{ msg }}' > "$RUN/brief.md"; goal "it's \"é\""
S="$RUN/start.sh"

env_ "$REPO" main "$WT" medium;  expect "a complete folder is ready" "ready: " "$S" --check
env_ "$REPO" main wt medium;     expect "a relative worktree is refused" "full path" "$S" --check
env_ "$REPO" main "$WT" bogus;   expect "an unknown effort is refused" "EFFORT must be" "$S" --check
env_ "$REPO" nope "$WT" medium;  expect "an unknown base is refused" "no branch or commit nope" "$S" --check
env_ "$REPO" "" "" medium;       expect "a git repo needs its own worktree" "is a git repo" "$S" --check
env_ "$TMP/plain" "" "" medium;  expect "a folder without git is fine" "ready: " "$S" --check
echo 'REPO=/tmp/my proj' > "$RUN/run.env"; expect "an unquoted space is explained" "in quotes" "$S" --check
env_ "$REPO" main "$WT" medium
goal "$(head -c 4100 /dev/zero | tr '\0' a)"; expect "a goal over 4000 characters is refused" "/goal takes 4000" "$S" --check; goal ok
cp "$RUN/brief.md" "$TMP/b"; cp "$SRC/templates/brief.md" "$RUN/brief.md"; expect "placeholders are found" "placeholder" "$S" --check; cp "$TMP/b" "$RUN/brief.md"
echo '{bad' > "$RUN/settings.json"; expect "broken blocks are refused" "not valid JSON" "$S" --check
echo '{"permissions":{"deny":["Bash(git push *main*)"]}}' > "$RUN/settings.json"; expect "blocks are reported" "blocks: yes" "$S" --check
expect "the first start makes the worktree and passes the goal" "[/goal see" "$S"
id=$(cat "$RUN/started")
expect "a start that died early starts again with the same id" "[--session-id]" "$S"
expect "the locale is left alone" "LC_ALL=unset" "$S"
touch "$TMP/cfg/projects/x/$id.jsonl"
expect "a saved conversation is resumed" "[--resume]" "$S"
expect "a resume keeps the blocks" "[--settings]" "$S"
[ "$FAILS" -eq 0 ] && echo "all passed" || { echo "$FAILS failed"; exit 1; }
