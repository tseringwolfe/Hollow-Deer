class_name CutscenePanel
extends Resource
## One shot of a cutscene: an image, an optional caption, and how long it stays up.
## Until real art exists, leave image empty and the player shows placeholder_color
## with the shot description, so the storyboard can be played as is.

## Final art for this shot. When set, it replaces the placeholder.
@export var image: Texture2D
## Text shown in the caption box. Leave empty for shots with no caption.
@export_multiline var caption: String = ""
## Seconds the panel stays up before moving on by itself.
@export var duration: float = 5.0
## Flashes the screen white when this panel starts (for the theft, O4).
@export var flash: bool = false
## Optional sound or music cue that starts with this panel.
@export var sound: AudioStream

@export_group("Placeholder")
## Background colour while there is no image.
@export var placeholder_color: Color = Color(0.1, 0.12, 0.16)
## Storyboard description of the shot, shown small while there is no image.
@export_multiline var shot_description: String = ""
