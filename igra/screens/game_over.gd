class_name GameOver
extends Control
## Game over: blok tog dana pukne i padne u reku. Try again vraca na checkpoint ako je dostignut, inace na pocetak dana.

const TITLE := preload("res://assets/ui/game_over.png")
const MAIN := "res://screens/main.tscn"

var night := Night.new()
var menu := Control.new()
var buttons: Array[PixelButton] = []
var _words := Control.new()
var _drop := 0.0
var _day := DayCard.day


## Nivo ovo zove kad Jovana izgubi zivot.
static func lose() -> void:
	Wipe.to_scene("res://screens/game_over.tscn")


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(night)
	night.show_progress(Progress.days_done, Progress.artifacts)
	# Dan koji je vec presla ostaje njen: tada se most ne rusi.
	var falls := _day == Progress.days_done + 1
	if falls:
		night.done = _day
	else:
		night.current = _day
	_words.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_words.mouse_filter = MOUSE_FILTER_IGNORE
	_words.draw.connect(_draw_words)
	add_child(_words)
	menu.mouse_filter = MOUSE_FILTER_IGNORE
	menu.visible = false
	add_child(menu)
	var h := 18 if Settings.is_phone() else 14
	for i in 2:
		var b := PixelButton.new(["Try again", "Back to menu"][i], 92, h)
		b.position = Vector2(114, 77 + i * (h + 4))
		b.pressed.connect([_try_again, _back][i])
		menu.add_child(b)
		buttons.append(b)
	resized.connect(_place)
	_place()
	await get_tree().create_timer(0.55).timeout
	if falls:
		Sound.play("crack")
		night.break_block(_day)
		await get_tree().create_timer(0.55).timeout
	Sound.play("lose")
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		_drop = v
		_words.queue_redraw(), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await t.finished
	menu.visible = true
	buttons[0].focus_quietly()


func _try_again() -> void:
	Wipe.to_scene(DayCard.scene_for(_day))


func _back() -> void:
	Wipe.to_scene(MAIN)


func _unhandled_input(event: InputEvent) -> void:
	if menu.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Sound.play("back")
		_back()


func _corner() -> Vector2:
	return ((size - Vector2(320, 180)) / 2).floor()


func _place() -> void:
	menu.position = _corner()
	_words.queue_redraw()


func _draw_words() -> void:
	if _drop <= 0.0:
		return
	var o := _corner()
	_words.draw_texture(TITLE, Vector2(o.x + 45, roundf(lerpf(-45, o.y + 13, _drop))))
	if _drop >= 1.0:
		Art.text(_words, o.x + 160, o.y + 58, "Day %d, from the %s" % [_day, "last checkpoint" if Progress.checkpoint == _day else "start"], Color("b4b8ca"), false, 1)
