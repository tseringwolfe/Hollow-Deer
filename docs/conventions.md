# Hollow Deer Conventions

## Folder rules
- `scenes/X/foo.tscn` has its script at `scripts/X/foo.gd`. The two trees mirror each other exactly.
- Art goes in `assets/`, grouped by type.
- Prefix files with the scene name, for example `wolf_sheet.png` and `wolf_stats.tres`.
- Editor plugins go in `addons/`. Command-line scripts go in `tools/`.
- `.gd` resource definitions and the `.tres` files that use them live together in `resources/`.

## Scene rules
- One controller script per scene, on the root node, named after the scene.
- Extra scripts only go on their own subscenes (for example `health_component.tscn`). Don't stack scripts on one node.
- Signals go up, method calls go down. A scene references only its own children.
- External dependencies are wired up by a parent, through `@export`, public methods, or `event_bus`.
- At most one layer of scene inheritance (for example `enemy_base` → `slime`).
- Subscene children stay non-editable. Expose settings with `@export` instead.
- Script member order: signals, enums, constants, `@export` vars, public vars, private vars, `@onready` vars, `_ready`, other built-in methods, public methods, private methods.

## Workflow rules
- snake_case for all files and folders. PascalCase only for `class_name`.
- Move, rename, and delete files only in Godot's FileSystem dock. Use "View Owners" before deleting.
- Commit before any refactor, so `git restore .` can undo it.
- If the project breaks after a pull, delete `.godot/` and reload the project.
- Use `%UniqueName` node references. `assert` required exports in `_ready`.
- Prefer `.tres` over `.res`.
- Commit `.import` and `.uid` files.
- Don't edit a `.tscn` you don't own. Instance it instead.
- Credit every outside asset in `assets/CREDITS.md`.

## CI
Every pull request, and every push to `main`, runs [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) on GitHub Actions with Godot **4.7.2-stable**. It has three jobs. Each one starts only if the one before it passed.

| Job | What it does | Goes red when |
|---|---|---|
| **Import check** | Imports the project headless, then loads every scene, resource, and script once. | A scene or resource points at a missing file, or a script doesn't parse. It also goes red if Godot's log contains `SCRIPT ERROR`, `Parse Error`, `Failed to load`, or `ERROR: Cannot open file`. |
| **Unit tests** | Runs every gdUnit4 suite in `hollow-deer/test`, each in its own Godot process ([`tools/ci/run_tests.sh`](../tools/ci/run_tests.sh)). It skips the tests listed in [`tools/ci/known_failing_tests.txt`](../tools/ci/known_failing_tests.txt). | Any other test fails. |
| **Web export** | Exports the `Web` preset and uploads the playable build. | The export logs one of the errors above, or a build file is missing. |

Godot often exits "successfully" even when a scene points at a script that doesn't exist. So CI reads Godot's log with [`tools/ci/check_godot_log.sh`](../tools/ci/check_godot_log.sh) and doesn't rely on the exit code alone.

### Known failing tests
`tools/ci/known_failing_tests.txt` lists tests that already fail on `main`, with the reason for each. CI skips them so it can still catch new failures, and every run shows a yellow warning with how many tests it skipped. If you fix one of these tests, delete its line in the same PR so CI runs it again. Don't add a test to the list to get your own PR green. Fix the test, or ask Duran.

### Reading a red ❌
1. On the PR, find the checks box near the bottom. Click **Details** next to the job with the ❌.
2. Look at **Annotations** at the top of the run summary first. Each one is a broken file or a failed test, for example:
   `res://scenes/foo.tscn:6 - Parse Error: [ext_resource] referenced non-existent resource at: res://scripts/foo.gd`
3. For the full output, click the job and expand the step with the ❌. The log checker prints every bad line with its line number.

What to do for each job:
- **Import check**: open the file named in the error and fix the path or the script. This usually happens after a file was moved or renamed outside Godot's FileSystem dock.
- **Unit tests**: each failed test is its own annotation. In the log, each suite is a collapsible group. For assertion details, download the `test-report` artifact from the run's **Summary** page and open `<suite name>/report_1/index.html`.
- **Web export**: usually the same kind of log error as the import check. If it says templates are missing, ask Duran. A yellow "Godot crashed after exporting" warning on a green run is expected for now. Godot 4.7.2 crashes while quitting after it exports the gdUnit4 addon. CI then checks that the build is complete. Details are in the comments in `ci.yml`.
- **Grey "skipped" job**: an earlier job failed. Fix that one first.
- **Grey "cancelled" run**: you pushed a newer commit, and the newer run replaces it.

### Downloading the web build from a PR
1. On the PR, click **Details** next to **CI / Web export**, then click **Summary** at the top left.
2. Under **Artifacts**, click `hollow-deer-web-<commit>` to download a zip. Each build is kept for 7 days.
3. Unzip it. Browsers won't run the game from a double-clicked file, so serve the folder:
   ```bash
   cd hollow-deer-web-abc1234
   python -m http.server 8000
   ```
   Then open <http://localhost:8000>.

### Running the same checks locally
Run these from the repo root in Git Bash (Windows) or a terminal (macOS/Linux). Use your Godot 4.7.2 binary. On Windows, use the `_console.exe`, which prints output to the terminal. Logs go in `build/`, which git ignores.

```bash
GODOT="/c/path/to/Godot_v4.7.2-stable_win64_console.exe"
mkdir -p build

# 1. Import check
"$GODOT" --headless --path hollow-deer --import 2>&1 | tee build/import.log
"$GODOT" --headless --path hollow-deer --script "$(pwd)/tools/ci/load_all_resources.gd" 2>&1 | tee build/load.log
bash tools/ci/check_godot_log.sh build/import.log && bash tools/ci/check_godot_log.sh build/load.log

# 2. Unit tests, exactly as CI runs them. Reports go to hollow-deer/reports/<suite>/
bash tools/ci/run_tests.sh "$GODOT"

# 3. Web export. Needs the 4.7.2 export templates (Editor > Manage Export Templates)
"$GODOT" --headless --path hollow-deer --export-release "Web" build/web/index.html 2>&1 | tee build/export.log
bash tools/ci/check_godot_log.sh build/export.log
```

The `Web` preset exports to `hollow-deer/build/web/`, both in CI and from the editor.

To change the Godot version, update `GODOT_VERSION` at the top of `ci.yml`, the version in this file, and the README together. CI downloads the matching editor and export templates by itself.
