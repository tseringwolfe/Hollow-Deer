extends SceneTree
## Project checker. Run it through tools/validate.sh, which imports the project
## first. It can also be run directly:
##   godot --headless --path hollow-deer --script ../tools/validate_project.gd
##
## Checks:
##   1. The main scene and every autoload exist.
##   2. Every scene and resource loads, and every file it depends on exists.
##   3. Every GDScript file compiles.
##   4. File and folder names follow the snake_case rule in docs/conventions.md.
##   5. No leftover .uid or .import files whose source file was deleted.
## Exits with code 1 if anything in 1-3 or 5 fails. Naming problems in assets/
## are warnings only, since outside asset packs keep their own file names.

## Folders not checked: third-party plugins and Godot's cache.
const SKIP_DIRS: Array[String] = ["res://addons", "res://.godot"]
## Under these folders, bad names are errors. Everywhere else they are warnings.
const STRICT_NAME_DIRS: Array[String] = [
	"res://scenes", "res://scripts", "res://resources", "res://test",
]
const RESOURCE_EXTS: Array[String] = ["tscn", "tres", "res"]
const SIDECAR_EXTS: Array[String] = ["uid", "import"]

var _errors: Array[String] = []
var _warnings: Array[String] = []
var _checked_resources := 0
var _checked_scripts := 0
## Autoload scripts are already running, so they can't be recompiled here.
var _autoload_paths: Array[String] = []
## Bad folder names already reported, so a whole asset pack gives one warning.
var _reported_names: Dictionary[String, bool] = {}


func _initialize() -> void:
	print("Validating %s" % ProjectSettings.globalize_path("res://"))
	_check_project_settings()
	var files := _collect_files("res://")
	for path: String in files:
		var ext := path.get_extension()
		if ext in RESOURCE_EXTS:
			_check_resource(path)
		elif ext == "gd":
			_check_script(path)
		if ext in SIDECAR_EXTS:
			_check_sidecar(path)
		else:
			_check_name(path)
	_report()
	quit(1 if not _errors.is_empty() else 0)


# --- Checks -------------------------------------------------------------------

func _check_project_settings() -> void:
	var main_scene := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	if main_scene == "":
		_error("project.godot", "no main scene set")
	elif not ResourceLoader.exists(main_scene):
		_error("project.godot", "main scene not found: %s" % main_scene)

	for prop: Dictionary in ProjectSettings.get_property_list():
		var key: String = prop.name
		if not key.begins_with("autoload/"):
			continue
		var path := str(ProjectSettings.get_setting(key)).trim_prefix("*")
		if path.begins_with("uid://") and ResourceLoader.exists(path):
			path = ResourceUID.get_id_path(ResourceUID.text_to_id(path))
		_autoload_paths.append(path)
		if not ResourceLoader.exists(path):
			_error("project.godot", "autoload %s points to a missing file: %s" % [key.get_slice("/", 1), path])


func _check_resource(path: String) -> void:
	_checked_resources += 1
	for dep: String in ResourceLoader.get_dependencies(path):
		# Each entry is "uid://...::Type::res://path" or just "res://path".
		var parts := dep.split("::")
		var dep_path := parts[parts.size() - 1]
		var uid := parts[0] if parts[0].begins_with("uid://") else ""
		if uid != "" and not ResourceUID.has_id(ResourceUID.text_to_id(uid)):
			if not ResourceLoader.exists(dep_path):
				_error(path, "missing dependency %s (%s)" % [dep_path, uid])
				continue
			_warn(path, "stale uid %s for %s (open and re-save the scene in Godot)" % [uid, dep_path])
		elif uid == "" and not ResourceLoader.exists(dep_path):
			_error(path, "missing dependency %s" % dep_path)
	if ResourceLoader.load(path) == null:
		_error(path, "failed to load")


func _check_script(path: String) -> void:
	_checked_scripts += 1
	if path in _autoload_paths:
		return  # Already compiled when the project started.
	var script := ResourceLoader.load(path, "GDScript", ResourceLoader.CACHE_MODE_IGNORE) as GDScript
	if script == null:
		_error(path, "failed to load")
		return
	var err := script.reload()
	if err != OK:
		_error(path, "does not compile (%s)" % error_string(err))


## A .uid or .import file left behind after its source file was moved or deleted.
func _check_sidecar(path: String) -> void:
	var source := path.get_basename()
	if not FileAccess.file_exists(source):
		_error(path, "orphaned: %s no longer exists. Delete this file." % source.get_file())


func _check_name(path: String) -> void:
	var rel := path.trim_prefix("res://")
	var strict := false
	for dir: String in STRICT_NAME_DIRS:
		if path.begins_with(dir + "/"):
			strict = true
	var parts := rel.split("/")
	for i: int in parts.size():
		var part := parts[i]
		if i == parts.size() - 1:
			# Check the file name without its extension(s): player.gd.uid -> player
			part = part.get_slice(".", 0)
		if part == "" or _is_snake_case(part) or _is_all_caps(part):
			continue
		var bad_path := "res://" + "/".join(parts.slice(0, i + 1))
		if _reported_names.has(bad_path):
			return
		_reported_names[bad_path] = true
		var msg := "'%s' is not snake_case" % parts[i]
		if strict:
			_error(bad_path, msg)
		else:
			_warn(bad_path, msg)
		return


func _is_snake_case(text: String) -> bool:
	for c: String in text:
		if not (c == "_" or (c >= "a" and c <= "z") or (c >= "0" and c <= "9")):
			return false
	return true


## README, CREDITS and LICENSE style names are allowed.
func _is_all_caps(text: String) -> bool:
	for c: String in text:
		if not (c == "_" or (c >= "A" and c <= "Z")):
			return false
	return true


# --- Helpers ------------------------------------------------------------------

func _collect_files(dir_path: String) -> Array[String]:
	var files: Array[String] = []
	if dir_path in SKIP_DIRS:
		return files
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return files
	dir.include_hidden = false
	if FileAccess.file_exists(dir_path.path_join(".gdignore")):
		return files
	for sub: String in dir.get_directories():
		files.append_array(_collect_files(dir_path.path_join(sub)))
	for file: String in dir.get_files():
		files.append(dir_path.path_join(file))
	return files


func _error(path: String, msg: String) -> void:
	_errors.append("%s: %s" % [path, msg])


func _warn(path: String, msg: String) -> void:
	_warnings.append("%s: %s" % [path, msg])


func _report() -> void:
	print("Checked %d scenes/resources and %d scripts." % [_checked_resources, _checked_scripts])
	for w: String in _warnings:
		print("  WARN  ", w)
	for e: String in _errors:
		printerr("  FAIL  ", e)
	if _errors.is_empty():
		print("Validation passed (%d warnings)." % _warnings.size())
	else:
		printerr("Validation FAILED: %d errors, %d warnings." % [_errors.size(), _warnings.size()])
