#!/usr/bin/env bash
# Builds the game into build/. See docs/tools.md.
#
# Usage: tools/export.sh [web|windows|all] [--debug] [--fresh]
#   web       build/web/index.html (plus a zip for itch.io)
#   windows   build/windows/HollowDeer.exe (plus a zip to share)
#   all       both (default)
#   --debug   debug build: includes the F1 debug menu. Release builds don't.
#             Lands in build/web-debug / build/windows-debug with a -debug
#             zip so it never overwrites the release artifacts.
#   --fresh   build from a clean clone of the last commit, not your working copy.
#             Use this for the graded release.
#
# Needs the Godot 4.7 export templates (Editor > Manage Export Templates > Download).
# Godot is found from $GODOT, or from "godot" / "godot4" on your PATH.
set -uo pipefail

EXPECTED_VERSION="4.7"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$REPO_ROOT/build"

TARGET="all"
MODE="--export-release"
MODE_LABEL="release"
MODE_SUFFIX=""
FRESH=0
for arg in "$@"; do
	case "$arg" in
		web|windows|all) TARGET="$arg" ;;
		--debug) MODE="--export-debug"; MODE_LABEL="debug"; MODE_SUFFIX="-debug" ;;
		--fresh) FRESH=1 ;;
		-h|--help) sed -n '2,13p' "$0"; exit 0 ;;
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
	echo "Godot not found. Set GODOT to your Godot $EXPECTED_VERSION executable."
	exit 2
fi
VERSION="$("$GODOT_BIN" --version 2>/dev/null | head -n 1)"
echo "Using Godot $VERSION"
case "$VERSION" in
	"$EXPECTED_VERSION".*) ;;
	*) echo "WARNING: this project uses Godot $EXPECTED_VERSION. Templates must match your editor." ;;
esac

PROJECT="$REPO_ROOT/hollow-deer"
COMMIT="$(git -C "$REPO_ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"
if [ "$FRESH" -eq 1 ]; then
	TMP="$(mktemp -d)"
	trap 'rm -rf "$TMP"' EXIT
	echo "Cloning the last commit ($COMMIT) into $TMP ..."
	git clone --quiet "$REPO_ROOT" "$TMP/repo" || exit 1
	PROJECT="$TMP/repo/hollow-deer"
elif [ -n "$(git -C "$REPO_ROOT" status --porcelain 2>/dev/null)" ]; then
	COMMIT="$COMMIT-dirty"
	echo "NOTE: building your working copy, which has uncommitted changes."
fi

# A fresh clone has no import cache, so import first or textures can be missing.
echo "Importing assets ..."
"$GODOT_BIN" --headless --path "$PROJECT" --import >/dev/null 2>&1

FAILED=0

# export_one <preset name> <platform dir> <output file inside that dir> <zip base name>
# Debug builds land in a sibling folder (e.g. build/web-debug) and get a
# -debug suffix on the zip, so a debug build never overwrites a release.
export_one() {
	local preset="$1" platform_dir="$2" out_file="$3" zip_base="$4"
	local out_dir="$BUILD_DIR/${platform_dir}${MODE_SUFFIX}"
	local out="$out_dir/$out_file"
	local zip_name="${zip_base}${MODE_SUFFIX}.zip"
	rm -rf "$out_dir"
	rm -f "$BUILD_DIR/$zip_name"
	mkdir -p "$out_dir"
	echo
	echo "== Exporting $preset ($MODE_LABEL) -> ${out#"$REPO_ROOT"/}"
	local log status
	log="$("$GODOT_BIN" --headless --path "$PROJECT" "$MODE" "$preset" "$out" 2>&1)"
	status=$?
	if [ "$status" -ne 0 ] || [ ! -f "$out" ] || echo "$log" | grep -qE '^ERROR: (Cannot export|Project export)'; then
		echo "$log" | grep -E 'ERROR|template' | sort -u
		if echo "$log" | grep -qi 'template'; then
			echo "Missing export templates? In Godot: Editor > Manage Export Templates > Download and Install."
		fi
		echo "$preset export FAILED (status $status)"
		FAILED=1
		return
	fi
	printf 'commit: %s\nmode: %s\n' "$COMMIT" "$MODE_LABEL" > "$out_dir/BUILD_COMMIT.txt"
	if command -v zip >/dev/null 2>&1; then
		if (cd "$out_dir" && zip -qr "$BUILD_DIR/$zip_name" .); then
			echo "Zipped -> build/$zip_name"
		else
			echo "zip failed for $preset"
			rm -f "$BUILD_DIR/$zip_name"
			FAILED=1
			return
		fi
	fi
	echo "$preset OK"
}

case "$TARGET" in
	web) export_one "Web" "web" "index.html" "hollow-deer-web" ;;
	windows) export_one "Windows" "windows" "HollowDeer.exe" "hollow-deer-windows" ;;
	all)
		export_one "Web" "web" "index.html" "hollow-deer-web"
		export_one "Windows" "windows" "HollowDeer.exe" "hollow-deer-windows"
		;;
esac

echo
if [ "$FAILED" -ne 0 ]; then
	echo "EXPORT FAILED"
	exit 1
fi
echo "EXPORT DONE (commit $COMMIT)"
if [ "$TARGET" != "windows" ]; then
	echo "To play the web build locally: cd build/web && python -m http.server 8000, then open http://localhost:8000"
fi
