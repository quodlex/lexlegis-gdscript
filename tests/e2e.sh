#!/usr/bin/env bash
# Runs every case in tests/cases/ through bin/lexlegis, in one scratch Godot project, and checks the exit code and the report.
# Usage: tests/e2e.sh [case ...]      GODOT=<binary> to choose Godot.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
project=$scratch/project
mkdir -p "$project"
printf 'config_version=5\n[application]\nconfig/name="lexlegis-e2e"\n' >"$project/project.godot"
ln -s "$root/addons" "$project/addons"
export LEXLEGIS_PROJECT=$project
failures=0

fail() { echo "  FAIL: $*"; failures=$((failures + 1)); }
expect_exit() { [ "$code" = "$1" ] || fail "exit code $code, want $1"; }
expect_no_json() { [ ! -e "$json" ] || fail "a JSON file was written"; }
expect_jq() { jq -e "$1" "$json" >/dev/null 2>&1 || fail "jq: $1"; }
expect_text() { grep -qF -- "$1" "$text" || fail "the text report has no: $1"; }
run_again() { (cd "$project" && "$root/bin/lexlegis" --json="$json" "${args[@]}" >"$text" 2>&1); code=$?; }

cases=("$@")
[ ${#cases[@]} -eq 0 ] && cases=($(ls "$root/tests/cases"))
for name in "${cases[@]}"; do
  echo "== $name"
  unset LEXLEGIS_SEED HOOK_LOG
  rm -rf "$project/laws"
  cp -r "$root/tests/cases/$name/laws" "$project/laws" 2>/dev/null || mkdir "$project/laws"
  json=$scratch/report.json
  text=$scratch/report.txt
  args=()
  rm -f "$json"
  # shellcheck disable=SC1090
  [ -f "$root/tests/cases/$name/setup.sh" ] && . "$root/tests/cases/$name/setup.sh"
  [ ${#args[@]} -eq 0 ] && args=()
  run_again
  # shellcheck disable=SC1090
  . "$root/tests/cases/$name/check.sh"
done
[ "$failures" -eq 0 ] && echo "all cases passed" || { echo "$failures failure(s)"; exit 1; }
