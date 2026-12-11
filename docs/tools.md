# Developer Tools

Three tools for testing and releasing Hollow Deer:

| Tool | What it's for |
| --- | --- |
| Debug menu (F1 in game) | Skip to any level, checkpoint, or Wolf phase. God mode. Collision shapes and an FPS counter. |
| `tools/validate.sh` | Checks that the project opens cleanly. Run it before opening a PR. |
| `tools/export.sh` | Builds the Web and Windows versions into `build/`. |

## Setup (once)

The scripts need to know where Godot 4.7 is.

- **macOS / Linux:** put `godot` on your PATH, or set `GODOT`:
  `export GODOT=/Applications/Godot.app/Contents/MacOS/Godot`
- **Windows:** run the scripts from **Git Bash** (it comes with Git for Windows). Use the *console* exe so output shows up:
  `export GODOT="/c/path/to/Godot_v4.7-stable_win64_console.exe"`

`export.sh` also needs the export templates. In Godot: **Editor > Manage Export Templates > Download and Install**.

## Debug menu

Works when you run the game from the editor (F5) or from a debug export. **Release exports leave it out**, so playtesters never see it.

| Key | Action |
| --- | --- |
| F1 | Open or close the menu. The game pauses while it's open. |
| F2 | God mode. The player ignores all damage. It stays on across scene changes. |
| F3 | Show collision shapes, including tilemap collision. |
| F4 | FPS counter. |

The menu also has:

- **Teleport:** jump to any checkpoint or spawn point in the current level.
- **Wolf:** skip to the next phase, or kill the Wolf in phase 3. It follows the boss's own rules, so nothing happens while the Wolf is asleep or roaring. Walk into the arena first.
- **Warp to scene:** load any level or cutscene. The main game comes first, in play order, then test scenes.

**It finds things by naming convention, so new content shows up automatically:**

- The player node must be named `Player`.
- Checkpoints are children of a node named `Checkpoints`.
- Spawn points are `Marker2D` nodes whose names start with `Spawn`.
- New `.tscn` files in `scenes/levels/`, `scenes/cutscenes/` or `scenes/ui/` appear in the warp list. Add helper scenes that can't run on their own to `WARP_SKIP` in `debug_menu.gd`.

Files: `hollow-deer/scripts/autoload/debug_menu.gd` (autoload `DebugMenu`). Tests are in `hollow-deer/test/debug_menu_test.gd`.

## validate.sh

```bash
tools/validate.sh            # check your working copy
tools/validate.sh --tests    # also run the gdUnit4 tests
tools/validate.sh --fresh    # check a clean clone of your last commit
```

It runs three steps:

1. **Import.** A headless import of every asset, the same way a fresh checkout opens.
2. **Check.** Runs `tools/validate_project.gd`, which:
   - checks the main scene and every autoload exist
   - loads every scene and resource and checks that each file it depends on exists
   - compiles every script
   - flags leftover `.uid` and `.import` files whose source was deleted
   - checks file names against the snake_case rule in [conventions.md](conventions.md). Bad names in `scenes/`, `scripts/`, `resources/` and `test/` fail the check. Bad names in `assets/` are only warnings, since outside asset packs keep their own names.
3. **Tests** (with `--tests`). Runs the gdUnit4 suite in `hollow-deer/test/`. The full report goes to `hollow-deer/reports/`, which Git ignores. With `--fresh`, it is copied to `hollow-deer/reports/fresh-<commit>/` before the temporary clone is deleted.

It exits with code 1 if anything fails.

**Use `--fresh` before you merge anything big.** It clones your last commit into a temp folder and validates that copy. This catches the classic "works on my machine" bug: a scene that depends on a file you never committed.

## export.sh

```bash
tools/export.sh               # Web + Windows release builds
tools/export.sh web           # just Web
tools/export.sh windows       # just Windows
tools/export.sh --debug       # debug builds (include the F1 menu)
tools/export.sh --fresh       # build from a clean clone of the last commit
```

Output:

| Mode | Platform | Folder | Zip |
| --- | --- | --- | --- |
| Release (default) | Web | `build/web/index.html` | `build/hollow-deer-web.zip` (upload to itch.io as an HTML game) |
| Release (default) | Windows | `build/windows/HollowDeer.exe` (single file, game data built in) | `build/hollow-deer-windows.zip` |
| `--debug` | Web | `build/web-debug/index.html` | `build/hollow-deer-web-debug.zip` |
| `--debug` | Windows | `build/windows-debug/HollowDeer.exe` | `build/hollow-deer-windows-debug.zip` |

Zips are made with `zip` if it is installed. Git Bash on Windows doesn't include `zip`, so there the script uses the `tar.exe` built into Windows 10 and later instead. Nothing extra to install.

Debug builds land in a sibling folder so they never overwrite the release artifacts. Each build folder has a `BUILD_COMMIT.txt` with the commit and the build mode (release or debug). A `-dirty` suffix on the commit means the build included uncommitted changes. `build/` is ignored by Git.

**To play the web build locally**, browsers won't run it straight from the file. Serve it instead:

```bash
cd build/web && python -m http.server 8000
```

Then open <http://localhost:8000>.

**Settings are in `hollow-deer/export_presets.cfg`:**

- The web build is single-threaded, so it runs on itch.io and GitHub Pages without special server headers.
- Tests and the gdUnit4 plugin are left out of the Windows build. The Web preset includes them (about 1 MB extra).

## Release checklist

All three tool steps print the commit SHA they ran against. Make sure the same SHA appears in every step and in the tag, so what you ship is what you validated. Do not commit or push to `main` between steps.

1. `tools/validate.sh --fresh --tests` passes. Note the commit SHA in the final line (`VALIDATION PASSED (commit <sha>)`).
2. `tools/export.sh --fresh` succeeds against the same SHA (`EXPORT DONE (commit <sha>, mode release)`). Check `build/web/BUILD_COMMIT.txt` and `build/windows/BUILD_COMMIT.txt` both read `commit: <sha>` and `mode: release`.
3. Play the web build from title to ending.
4. Tag the same commit (`git tag v1.0 <sha> && git push --tags`) and put the tag and build link in the README under **Graded release**.
