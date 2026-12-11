#!/usr/bin/env bash
# Runs every gdUnit4 suite in hollow-deer/test, each in its own Godot process.
#
# Usage, from anywhere: tools/ci/run_tests.sh <path to godot binary>
#
# Why one process per suite: some tests leave state behind for the next suite.
# For example, player.gd keeps HP between scenes in "static var
# _carried_health", and no test resets it. In a single run, which tests fail
# then depends on the order the suite files happen to be listed in. That order
# is different on Windows and Linux, and changes when a test file is added. A
# fresh process per suite gives the same result on every machine, the same as
# running one suite from the editor's gdUnit4 panel.
#
# Tests listed in tools/ci/known_failing_tests.txt are skipped (-i).
# Each suite writes its report to hollow-deer/reports/<suite>/.
# Exits 0 if every suite passed (orphan-node warnings allowed), 1 otherwise.
set -uo pipefail

godot="${1:?Usage: $0 <path to godot binary>}"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
on_ci="${GITHUB_ACTIONS:-false}"

# Known failing tests -> "-i <suite:test>" arguments.
mapfile -t known < <(grep -v -e '^#' -e '^[[:space:]]*$' "$repo_root/tools/ci/known_failing_tests.txt")
skip_args=()
for test in "${known[@]}"; do
  skip_args+=(-i "$test")
done
if [ "${#known[@]}" -gt 0 ]; then
  [ "$on_ci" = "true" ] && echo "::warning title=Known failing tests skipped::${#known[@]} test(s) from tools/ci/known_failing_tests.txt were not run. They are missing from the report."
  printf 'Skipping (known failing): %s\n' "${known[@]}"
fi

cd "$repo_root/hollow-deer" || exit 1

# A suite is any script under test/ that extends GdUnitTestSuite.
mapfile -t suites < <(grep -rl --include='*.gd' '^extends GdUnitTestSuite' test | sort)
echo "Found ${#suites[@]} test suites"

failed=()
for suite in "${suites[@]}"; do
  name="$(basename "$suite" .gd)"
  [ "$on_ci" = "true" ] && echo "::group::$name"

  # Flags are explained in .github/workflows/ci.yml.
  bash addons/gdUnit4/runtest.sh --godot_binary "$godot" \
    --headless --ignoreHeadlessMode -c \
    -a "res://$suite" -rd "res://reports/$name" "${skip_args[@]}" 2>&1 | tee "/tmp/gdunit_$name.log"
  code=${PIPESTATUS[0]}

  [ "$on_ci" = "true" ] && echo "::endgroup::"

  # gdUnit exit codes: 0 pass, 100 failures/errors, 101 orphan-node warnings
  # only, 103/104/105 runner problems (headless, version, script errors).
  case "$code" in
    0) echo "PASS  $name" ;;
    101)
      echo "PASS  $name (with orphan-node warnings)"
      [ "$on_ci" = "true" ] && echo "::warning title=Orphan nodes in $name::Tests passed but leaked nodes. See reports/$name."
      ;;
    *)
      echo "FAIL  $name (gdUnit exit code $code)"
      failed+=("$name")
      # One annotation per failed test, so it shows on the PR's Checks tab.
      if [ "$on_ci" = "true" ]; then
        sed 's/\x1b\[[0-9;]*[A-Za-z]//g' "/tmp/gdunit_$name.log" \
          | grep -E ' FAILED [0-9]' \
          | sed -E 's/^ *(.*) FAILED .*/::error title=Test failed::\1/' || true
        [ "$code" -ne 100 ] && echo "::error title=gdUnit runner problem::$name exited with code $code"
      fi
      ;;
  esac
done

echo "------------------------------------------------------------------"
if [ "${#failed[@]}" -gt 0 ]; then
  echo "${#failed[@]} of ${#suites[@]} suites failed: ${failed[*]}"
  echo "Open hollow-deer/reports/<suite>/report_1/index.html for details."
  exit 1
fi
echo "All ${#suites[@]} suites passed."
