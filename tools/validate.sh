#!/usr/bin/env bash
# Checks that the Godot project opens cleanly. See docs/tools.md.
#
# Usage: tools/validate.sh [--fresh] [--tests]
#   --fresh   Validate a clean clone of the last commit instead of your working
#             copy. Catches files that work on your machine but were never committed.
#   --tests   Also run the gdUnit4 tests in hollow-deer/test.
#
# Godot is found from $GODOT, or from "godot" / "godot4" on your PATH.
# On Windows, run this from Git Bash, for example:
#   GODOT="/c/Godot/Godot_v4.7-stable_win64_console.exe" tools/validate.sh
set -uo pipefail

EXPECTED_VERSION="4.7"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHECKER="$REPO_ROOT/tools/validate_project.gd"

FRESH=0
TESTS=0
for arg in "$@"; do
	case "$arg" in
		--fresh) FRESH=1 ;;
		--tests) TESTS=1 ;;
		-h|--help) sed -n '2,11p' "$0"; exit 0 ;;
		*) echo "Unknown option: $arg"; exit 2 ;;
	esac
done

find_godot() {
	if [ -n "${GODOT:-}" ]; then echo "$GODOT"; return; fi
	for name in godot godot4; do
		if command -v "$name" >/dev/null 2>&1; then command -v "$name"; return; fi
	done
}

GODOT_BIN="$(find_godot)"
if [ -z "$GODOT_BIN" ]; then
	echo "Godot not found. Set GODOT to your Godot $EXPECTED_VERSION executable, e.g."
	echo "  GODOT=/path/to/godot tools/validate.sh"
	exit 2
fi
VERSION="$("$GODOT_BIN" --version 2>/dev/null | head -n 1)"
echo "Using Godot $VERSION ($GODOT_BIN)"
case "$VERSION" in
	"$EXPECTED_VERSION".*) ;;
	*) echo "WARNING: this project uses Godot $EXPECTED_VERSION." ;;
esac

PROJECT="$REPO_ROOT/hollow-deer"
if [ "$FRESH" -eq 1 ]; then
	TMP="$(mktemp -d)"
	trap 'rm -rf "$TMP"' EXIT
	echo "Cloning the last commit into $TMP ..."
	git clone --quiet "$REPO_ROOT" "$TMP/repo" || exit 1
	# Both the project and the checker come from the clone so the reported
	# commit and the code that produced the verdict match, even if HEAD
	# moves or the checker is edited while the clone is running.
	PROJECT="$TMP/repo/hollow-deer"
	CHECKER="$TMP/repo/tools/validate_project.gd"
	COMMIT="$(git -C "$TMP/repo" rev-parse --short HEAD 2>/dev/null || echo unknown)"
	if [ -n "$(git -C "$REPO_ROOT" status --porcelain)" ]; then
		echo "NOTE: you have uncommitted changes. They are NOT part of this check."
	fi
	echo "Validating commit: $COMMIT"
else
	COMMIT="$(git -C "$REPO_ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"
	if [ -n "$(git -C "$REPO_ROOT" status --porcelain 2>/dev/null)" ]; then
		COMMIT="$COMMIT-dirty"
	fi
	echo "Validating working copy at commit: $COMMIT"
fi

FAILED=0

echo
echo "== 1/3 Importing assets"
IMPORT_LOG="$(mktemp)"
"$GODOT_BIN" --headless --path "$PROJECT" --import >"$IMPORT_LOG" 2>&1
IMPORT_STATUS=$?
IMPORT_ERRORS="$(grep -E '^(ERROR|SCRIPT ERROR):' "$IMPORT_LOG" | sort -u)"
if [ -n "$IMPORT_ERRORS" ]; then
	echo "$IMPORT_ERRORS"
	echo "Import reported errors."
	FAILED=1
elif [ "$IMPORT_STATUS" -ne 0 ]; then
	echo "Godot import exited with status $IMPORT_STATUS."
	FAILED=1
else
	echo "Import OK."
fi
rm -f "$IMPORT_LOG"

echo
echo "== 2/3 Checking scenes, scripts, and names"
CHECK_OUT="$("$GODOT_BIN" --headless --path "$PROJECT" --script "$CHECKER" 2>&1)"
CHECK_STATUS=$?
echo "$CHECK_OUT" | grep -vE '^Godot Engine v'
if [ "$CHECK_STATUS" -ne 0 ]; then FAILED=1; fi

echo
if [ "$TESTS" -eq 1 ]; then
	echo "== 3/3 Running gdUnit4 tests"
	TEST_OUT="$("$GODOT_BIN" --headless --path "$PROJECT" -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd \
		-a res://test --ignoreHeadlessMode -c 2>&1)"
	TEST_STATUS=$?
	# Show only failures and the summary. The full report is in hollow-deer/reports/.
	echo "$TEST_OUT" | sed 's/\x1b\[[0-9;]*m//g' \
		| grep -E ' FAILED|^\s+(No |Expect|at )|Overall Summary' || true
	if [ "$TEST_STATUS" -ne 0 ]; then FAILED=1; fi
	# A fresh run writes its report inside the temporary clone, which the EXIT
	# trap deletes. Copy it into the working copy's (gitignored) reports folder.
	if [ "$FRESH" -eq 1 ] && [ -d "$PROJECT/reports" ]; then
		REPORT_DIR="$REPO_ROOT/hollow-deer/reports/fresh-$COMMIT"
		rm -rf "$REPORT_DIR"
		mkdir -p "$REPORT_DIR"
		if cp -R "$PROJECT/reports/." "$REPORT_DIR/"; then
			echo "Full test report: hollow-deer/reports/fresh-$COMMIT/"
		else
			echo "Could not copy the test report out of the temporary clone."
		fi
	fi
else
	echo "== 3/3 Tests skipped (add --tests to run them)"
fi

echo
if [ "$FAILED" -ne 0 ]; then
	echo "VALIDATION FAILED (commit $COMMIT)"
	exit 1
fi
echo "VALIDATION PASSED (commit $COMMIT)"
