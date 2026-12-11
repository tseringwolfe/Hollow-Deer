extends SceneTree
## Loads every scene, resource, and script in the project once, so broken
## references show up as errors in the log.
##
## "godot --import" only scans files. It never opens a .tscn, so a scene that
## points at a missing script imports cleanly and exits 0. Loading each file
## makes Godot resolve every dependency, and prints errors such as
## "Cannot open file" or "Parse Error" that tools/ci/check_godot_log.sh fails on.
##
## Usage, from the repo root:
##   godot --headless --path hollow-deer --script ../tools/ci/load_all_resources.gd
##
## Exits 1 if any file fails to load, so a broken reference fails the CI step
## even if no error text reaches the log.

## Files that can hold references to other files.
const EXTENSIONS: PackedStringArray = ["tscn", "scn", "tres", "res", "gd"]

## Third-party code is not ours to check.
const SKIP_DIRS: PackedStringArray = ["res://addons", "res://.godot"]


func _initialize() -> void:
	var paths: PackedStringArray = []
	_collect("res://", paths)
	var failed: PackedStringArray = []
	for path in paths:
		if ResourceLoader.load(path) == null:
			failed.append(path)
	print("load_all_resources: loaded %d files, %d failed" % [paths.size(), failed.size()])
	for path in failed:
		printerr("load_all_resources: Failed to load %s" % path)
	quit(1 if failed.size() > 0 else 0)


func _collect(dir_path: String, out: PackedStringArray) -> void:
	if dir_path.trim_suffix("/") in SKIP_DIRS:
		return
	for file in DirAccess.get_files_at(dir_path):
		if file.get_extension() in EXTENSIONS:
			out.append(dir_path.path_join(file))
	for sub in DirAccess.get_directories_at(dir_path):
		_collect(dir_path.path_join(sub), out)
