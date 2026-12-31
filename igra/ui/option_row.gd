class_name OptionRow
extends Control
## Red u podesavanjima: naziv levo, vrednost desno. Menja se strelicama levo/desno ili klikom na strelice.

signal picked(index: int)

enum Kind { TEXT, KEYS, VOLUME }

const BAR := preload("res://assets/ui/bar.png")
const LEFT := preload("res://assets/ui/arrow_left.png")
const RIGHT := preload("res://assets/ui/arrow_right.png")
const VALUE_W := 98

var label := ""
var kind := Kind.TEXT
var options: Array[String] = []
var index := 0:
	set(v):
		index = v
		queue_redraw()
## Siv red: prikazuje vrednost, ali ne moze da se menja.
var locked := false:
	set(v):
		locked = v
		focus_mode = FOCUS_NONE if v else FOCUS_ALL
		queue_redraw()
var _quiet := false


func _init(text := "", width := 216, k := Kind.TEXT, opts: Array[String] = [], i := 0) -> void:
	label = text
	kind = k
	options = opts
	index = i
	size = Vector2(width + 2, 17)
	custom_minimum_size = size
	focus_mode = FOCUS_ALL


func _ready() -> void:
	mouse_entered.connect(func() -> void:
		if not locked and not has_focus():
			grab_focus())
	focus_entered.connect(func() -> void:
		if not _quiet:
			Sound.play("move")
		queue_redraw())
	focus_exited.connect(queue_redraw)


func focus_quietly() -> void:
	_quiet = true
	grab_focus()
	_quiet = false


func _gui_input(event: InputEvent) -> void:
	if locked:
		return
	if event.is_action_pressed("ui_left", true):
		_step(-1)
		accept_event()
	elif event.is_action_pressed("ui_right", true) or (kind != Kind.VOLUME and event.is_action_pressed("ui_accept")):
		_step(1)
		accept_event()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var x: float = event.position.x - _value_x()
		if x >= -8:
			_step(-1 if x < VALUE_W / 2.0 else 1)
		accept_event()


func _step(dir: int) -> void:
	var count := 11 if kind == Kind.VOLUME else options.size()
	var next := clampi(index + dir, 0, 10) if kind == Kind.VOLUME else posmod(index + dir, count)
	if next == index:
		return
	index = next
	picked.emit(index)
	Sound.play("select" if kind == Kind.VOLUME else "move")


func _value_x() -> float:
	return size.x - 105


func _draw() -> void:
	var on := has_focus()
	if on:
		Art.frame(self, BAR, Rect2(Vector2(1, 1), size - Vector2(2, 2)), 2, 2, 2, 2)
		Art.sprig(self, -1, 8)
	var ink := Art.GREY if locked else Art.ON_WARM if on else Art.TEXT
	Art.text(self, 11, 5, label, ink, true)
	var vx := _value_x()
	var mid := vx + VALUE_W / 2
	if not locked:
		var c := Art.BROWN if on else Art.WARM
		if kind != Kind.VOLUME or index > 0:
			draw_texture(LEFT, Vector2(vx, 5), c)
		if kind != Kind.VOLUME or index < 10:
			draw_texture(RIGHT, Vector2(vx + VALUE_W - 4, 5), c)
	match kind:
		Kind.TEXT:
			Art.text(self, mid, 5, options[index], ink, false, 1)
		Kind.VOLUME:
			for i in 10:
				var full := i < index
				var h := 9 if full else 3
				draw_rect(Rect2(mid - 30 + i * 6, 12 - h, 4, h), (Art.ON_WARM if on else Art.WARM) if full else Art.BROWN if on else Art.GREY)
		Kind.KEYS:
			for i in 4:
				if index == 0:
					Art.key(self, mid - 24 + i * 12, 3, "WASD"[i])
				else:
					Art.arrow_key(self, mid - 24 + i * 12, 3, ["up", "left", "down", "right"][i])
