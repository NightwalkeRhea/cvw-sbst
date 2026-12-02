#!/usr/bin/env bash
# Repository checks, shared by the git hooks and by maintainers reviewing a pull request.
#
#   scripts/check.sh files             tracked files of the working tree (default)
#   scripts/check.sh staged            staged contents (pre-commit hook)
#   scripts/check.sh message <file>    a commit message (commit-msg hook)
#   scripts/check.sh commits <range>   files changed by each commit of <range>, and its message
#
# Rejects:
#   - files that must never be published: tool logs and traces, netlists, cell
#     libraries, build products (see CONTRIBUTING.md, "What never goes in");
#   - test folders that do not follow tests/<module>/<test>/ (test.mk, <test>.S, README.md);
#   - internal references, when a pattern list is available: one grep -E expression
#     per line, from $SBST_INTERNAL_PATTERNS or `git config sbst.internalPatterns`
#     (a path relative to the repository root). Contributors do not need one: the
#     maintainers run this check on every pull request.
# Matches are reported as file:line only. Exit status: 0 clean, 1 problems, 2 usage.
set -uo pipefail

root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "check: not a git repository" >&2; exit 2; }
cd "$root" || exit 2
target=${1:-files}

forbidden_name='(\.(log|evcd|vcd|wlf|vpd|fsdb|db|lib|ddc|sdf|elf|hex|o)$|(^|/)(build|run|gate)/|(^|/)transcript$|Nangate)'
# (the brackets keep these two lines from matching themselves)
vendors='(Synops[y]s|Sieme[n]s|Mento[r] Graphics|Cadenc[e])'
forbidden_text="module[[:space:]]+wallypipelinedcore_gate|(Copyrigh[t]|\\(c\\)|All rights reserve[d]).*$vendors|$vendors.*(Copyrigh[t]|All rights reserve[d])"

patterns=${SBST_INTERNAL_PATTERNS:-$(git config --get sbst.internalPatterns || true)}
[ -n "$patterns" ] && [ "${patterns#/}" = "$patterns" ] && patterns=$root/$patterns
if [ -n "$patterns" ] && [ ! -f "$patterns" ]; then
  echo "check: FAIL: internal pattern list not found: $patterns" >&2; exit 2
fi
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
if [ -n "$patterns" ]; then
  grep -vE '^(#|[[:space:]]*$)' "$patterns" > "$tmp/patterns"
  [ -s "$tmp/patterns" ] || { echo "check: FAIL: internal pattern list is empty" >&2; exit 2; }
fi

problems=0
flag() { echo "check: $1" >&2; problems=$((problems + 1)); }

# check_text <label> < text: forbidden content and internal references
check_text() {
  local text hits
  text=$(cat)
  hits=$(printf '%s\n' "$text" | grep -nE -I "$forbidden_text" | cut -d: -f1 | paste -sd, -)
  [ -n "$hits" ] && flag "$1:$hits: tool output, netlist or vendor copyright text"
  if [ -s "$tmp/patterns" ]; then
    hits=$(printf '%s\n' "$text" | grep -nE -I -f "$tmp/patterns" | cut -d: -f1 | paste -sd, -)
    [ -n "$hits" ] && flag "$1:$hits: internal reference"
  fi
}

check_path() {
  printf '%s\n' "$1" | grep -qE "$forbidden_name" && flag "$1: file that must not be versioned"
  if [ -s "$tmp/patterns" ] && printf '%s\n' "$1" | grep -qE -f "$tmp/patterns"; then
    flag "$1: internal reference in the file name"
  fi
}

check_tests_layout() { # list of paths on stdin
  local path module test dir
  sort -u | while IFS= read -r path; do
    case $path in
      tests/*/*/*) ;;
      tests/*) echo "$path: put tests in tests/<module>/<test>/"; continue;;
      *) continue;;
    esac
    module=$(printf '%s' "$path" | cut -d/ -f2); test=$(printf '%s' "$path" | cut -d/ -f3)
    printf '%s\n' "$module" | grep -qE '^[a-z0-9]+$' || echo "tests/$module: module names are [a-z0-9]+"
    printf '%s\n' "$test" | grep -qE '^[a-z0-9_]+$' || echo "tests/$module/$test: test names are [a-z0-9_]+"
  done | sort -u
}

case $target in
  files)
    while IFS= read -r -d '' path; do
      check_path "$path"
      [ -f "$path" ] && check_text "$path" < "$path"
    done < <(git ls-files -z)
    while IFS= read -r line; do flag "$line"; done < <(git ls-files | check_tests_layout)
    for dir in tests/*/*/; do
      [ -d "$dir" ] || continue
      test=$(basename "$dir")
      for need in test.mk "$test.S" README.md; do
        git ls-files --error-unmatch "$dir$need" >/dev/null 2>&1 || flag "$dir: missing $need"
      done
    done
    ;;
  staged)
    while IFS= read -r -d '' path; do
      check_path "$path"
      check_text "$path" < <(git show ":$path" 2>/dev/null)
    done < <(git diff --cached --name-only --diff-filter=ACMR -z)
    while IFS= read -r line; do flag "$line"; done < <(git diff --cached --name-only --diff-filter=ACMR | check_tests_layout)
    ;;
  message)
    [ $# -ge 2 ] || { sed -n '4,7p' "$0" >&2; exit 2; }
    check_text "commit message" < <(grep -v '^#' "$2")
    ;;
  commits)
    [ $# -ge 2 ] || { sed -n '4,7p' "$0" >&2; exit 2; }
    for commit in $(git rev-list --reverse "$2"); do
      check_text "commit ${commit:0:9} message" < <(git log -1 --format=%B "$commit")
      while IFS= read -r -d '' path; do
        check_path "$path"
        check_text "commit ${commit:0:9} $path" < <(git show "$commit:$path" 2>/dev/null)
      done < <(git diff-tree --no-commit-id --name-only -r --diff-filter=ACMR -z "$commit")
    done
    ;;
  *)
    sed -n '4,7p' "$0" >&2; exit 2;;
esac

if [ "$problems" -gt 0 ]; then
  echo "check: FAIL ($problems problem(s))" >&2; exit 1
fi
echo "check: ok${patterns:+ (with the internal pattern list)}"
