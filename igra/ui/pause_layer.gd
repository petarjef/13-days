class_name PauseLayer
extends CanvasLayer
## Pauza u nivou (Esc): nastavi, pokusaj ponovo od checkpointa ili nazad u meni.

var _box: Screen


func _init() -> void:
	layer = 50
	process_mode = PROCESS_MODE_ALWAYS


func _ready() -> void:
	scale = Vector2(Hud.SCALE, Hud.SCALE)
	Settings.page_hidden.connect(open)


func _unhandled_input(event: InputEvent) -> void:
	if not _box and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		open()


## Kad igrac ode u drugi prozor, igra ga saceka.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree() and not Settings.test_mode:
		open()


func open() -> void:
	var level := get_parent() as Level
	if _box or level.over or Wipe.busy:
		return
	get_tree().paused = true
	if level.hud.touch:
		level.hud.touch.release_all()
	Sound.play("select", 0.7)
	_box = Screen.new()
	_box.closed.connect(close)
	_fit()                          # pre dodavanja, da tabla odmah zna gde je sredina
	add_child(_box)
	if not get_viewport().size_changed.is_connected(_fit):
		get_viewport().size_changed.connect(_fit)


func close() -> void:
	get_tree().paused = false
	_box.queue_free()
	_box = null


func _fit() -> void:
	if _box and is_inside_tree():
		_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_box.size = get_viewport().get_visible_rect().size / Hud.SCALE


class Screen extends MenuScreen:
	func _init() -> void:
		super("Paused", Vector2(172, 92))

	func _build() -> void:
		draw.connect(func() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(Art.INK, 0.6)))
		var h := 18 if Settings.is_phone() else 14
		var defs := [["Resume", close], ["Try again", _again], ["Back to menu", _menu]]
		for i in 3:
			var b := PixelButton.new(defs[i][0], 128, h, true)
			b.pressed.connect(defs[i][1])
			add(b, 22, 26 + i * (h + 4))
			if i == 0:
				_first = b

	func _again() -> void:
		get_tree().paused = false
		Wipe.to_scene(DayCard.scene_for(DayCard.day))

	func _menu() -> void:
		get_tree().paused = false
		Wipe.to_scene("res://screens/main.tscn")
