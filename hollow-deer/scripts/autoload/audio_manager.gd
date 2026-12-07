extends Node
## Autoload that plays sound effects and music on the SFX and Music buses.
## Gameplay code doesn't call this directly: nodes like WolfSounds and
## EnemySounds listen to an actor's signals and decide what to play.
## Sounds live here rather than on the actor, so a death sound isn't cut off
## when the actor is freed, and music carries on between levels.

const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
const SILENT_DB := -60.0
## A path, loaded when needed: preloading here breaks the first import of a
## fresh checkout, because autoloads compile before the audio is imported.
const DUNGEON_MUSIC := "res://assets/audio/music/dungeon.ogg"
## music for ending cutscene
const ENDING_MUSIC := "res://assets/audio/music/ending_music.mp3"
## music for opening cutscene
const OPENING_MUSIC := "res://assets/audio/music/opening_music.mp3"
## Music for each scene. A scene that isn't listed has none.
const SCENE_MUSIC: Dictionary[String, String] = {
	"res://scenes/ui/title_screen.tscn": DUNGEON_MUSIC,
	"res://scenes/cutscenes/opening.tscn": OPENING_MUSIC,
	"res://scenes/levels/tutorial.tscn": DUNGEON_MUSIC,
	"res://scenes/levels/level_1.tscn": DUNGEON_MUSIC,
	"res://scenes/levels/level_2.tscn": DUNGEON_MUSIC,
	"res://scenes/cutscenes/ending.tscn": ENDING_MUSIC,
}

@export var music_fade_time: float = 1.0
## Each sound's pitch varies by up to this much, so repeats don't sound identical.
@export var pitch_variation: float = 0.06

var _track: AudioStream = null
var _music_player: AudioStreamPlayer = null


func _ready() -> void:
	# SceneManager pauses the game during fades; audio should carry on.
	process_mode = Node.PROCESS_MODE_ALWAYS
	SceneManager.scene_changed.connect(func(_scene: Node) -> void: play_scene_music())
	# The first scene isn't loaded by SceneManager.
	play_scene_music.call_deferred()


## Plays a one-shot sound at a point in the level, fading out to silence at
## max_distance pixels from the centre of the screen.
func play_sfx(
	stream: AudioStream, position: Vector2, max_distance: float = 400.0, volume_db: float = 0.0
) -> void:
	if stream == null:
		return
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = SFX_BUS
	player.max_distance = max_distance
	player.volume_db = volume_db
	player.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	player.position = position
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


## Crossfades to a looping track. Null fades to silence. Asking for the track
## that is already playing does nothing, so it carries on between levels.
func play_music(stream: AudioStream) -> void:
	if stream == _track:
		return
	_track = stream
	if _music_player != null:
		var fade_out := create_tween()
		fade_out.tween_property(_music_player, "volume_db", SILENT_DB, music_fade_time)
		fade_out.tween_callback(_music_player.queue_free)
		_music_player = null
	if stream == null:
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	_music_player = AudioStreamPlayer.new()
	_music_player.stream = stream
	_music_player.bus = MUSIC_BUS
	_music_player.volume_db = SILENT_DB
	add_child(_music_player)
	_music_player.play()
	create_tween().tween_property(_music_player, "volume_db", 0.0, music_fade_time) \
			.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)


## Goes back to the current scene's own music, for example after a boss fight.
func play_scene_music() -> void:
	var scene := get_tree().current_scene
	var path: String = SCENE_MUSIC.get(scene.scene_file_path, "") if scene != null else ""
	play_music(load(path) as AudioStream if path != "" else null)


func get_music() -> AudioStream:
	return _track
