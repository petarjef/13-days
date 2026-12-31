class_name DayCell
extends BaseButton
## Jedan dan u kolekciji: zakljucan, predjen bez artefakta (?) ili sa artefaktom.

const OPEN := preload("res://assets/ui/cell_open.png")
const SELECTED := preload("res://assets/ui/cell_selected.png")
const LOCKED := preload("res://assets/ui/cell_locked.png")
const LOCK := preload("res://assets/ui/lock.png")
const LAMP_ON := preload("res://assets/ui/lamp_on.png")
const LAMP_OFF := preload("res://assets/ui/lamp_off.png")

var day := 1
var _icon: Texture2D
var selected := false:
	set(v):
		selected = v
		queue_redraw()


func _init(d := 1) -> void:
	day = d
	size = Vector2(34, 42)
	custom_minimum_size = size


func _ready() -> void:
	disabled = not Progress.is_done(day)
	focus_mode = FOCUS_NONE if disabled else FOCUS_ALL
	if Progress.has_artifact(day):
		var path := "res://assets/ui/artifact_%02d.png" % day
		_icon = load(path if ResourceLoader.exists(path) else "res://assets/ui/artifact_01.png")
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _draw() -> void:
	Art.frame(self, LOCKED if disabled else SELECTED if selected else OPEN, Rect2(Vector2.ZERO, size))
	Art.text(self, 4, 4, str(day), Art.GREY if disabled else Art.ON_WARM if selected else Art.TEXT)
	if disabled:
		draw_texture(LOCK, Vector2(12, 19))
		return
	draw_texture(LAMP_ON if _icon else LAMP_OFF, Vector2(23, 4))
	if _icon:
		draw_texture(_icon, Vector2(17 - _icon.get_width() / 2, 28 - _icon.get_height() / 2))
	else:
		Art.text(self, 17, 24, "?", Art.BROWN if selected else Art.WARM, true, 1)
	if has_focus():
		draw_rect(Rect2(2.5, 2.5, 29, 37), Art.INK, false, 1)
