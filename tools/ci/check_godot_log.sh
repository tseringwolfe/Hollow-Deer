#!/usr/bin/env bash
# Fails if a Godot log contains an error that Godot did not turn into a
# non-zero exit code.
#
# Usage: tools/ci/check_godot_log.sh <log file>
#
# Godot often exits 0 when a scene points at a missing script or a script
# fails to parse. CI saves Godot's output to a file and runs this script on
# it. Every matching line is printed with its line number and the line after
# it (Godot puts the source location there). Exit codes: 0 means clean,
# 1 means a match was found, 2 means bad usage.
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <godot log file>" >&2
  exit 2
fi

log_file="$1"
if [ ! -f "$log_file" ]; then
  echo "check_godot_log: '$log_file' does not exist" >&2
  exit 2
fi

# Text that means the project is broken. Matched as plain text, not regex.
patterns=(
  "SCRIPT ERROR"
  "Parse Error"
  "Failed to load"
  "ERROR: Cannot open file"
)

grep_args=()
for pattern in "${patterns[@]}"; do
  grep_args+=(-e "$pattern")
done

# Godot colors its output with ANSI escape codes, and a code can sit in the
# middle of a message such as "ERROR: Cannot open file". Strip the codes
# before searching.
clean_log="$(sed 's/\x1b\[[0-9;]*[A-Za-z]//g' "$log_file")"

# grep exits 1 when nothing matches, so "|| true" keeps set -e from stopping here.
matches="$(printf '%s\n' "$clean_log" | grep -n -F "${grep_args[@]}" || true)"

if [ -z "$matches" ]; then
  echo "check_godot_log: no known Godot errors in $log_file"
  exit 0
fi

count="$(printf '%s\n' "$matches" | wc -l | tr -d ' ')"

echo "check_godot_log: found $count known Godot error line(s) in $log_file"
echo "Each match is shown with the line after it (usually the source location):"
echo "------------------------------------------------------------------------"
printf '%s\n' "$clean_log" | grep -n -F -A 1 "${grep_args[@]}"
echo "------------------------------------------------------------------------"
echo "Searched for: ${patterns[*]}"

# On GitHub Actions, also add each match as an error annotation so it shows
# up on the run summary and in the PR's Checks tab without opening the log.
if [ "${GITHUB_ACTIONS:-}" = "true" ]; then
  while IFS= read -r line; do
    # Annotation messages must escape %, CR and LF.
    line="${line//'%'/'%25'}"
    line="${line//$'\r'/'%0D'}"
    echo "::error title=Godot error in $(basename "$log_file")::$line"
  done <<< "$matches"
fi

exit 1
