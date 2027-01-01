class_name VolumeBar
extends Control
## Jacina muzike na papiru: zvucnik (klik je stisa do kraja i vrati) i deset crtica po kojima se klikne ili prevuce.
## To je isto podesavanje kao Music u Settings, pa se i pamti.

const BARS := 14                # gde pocinju crtice
const PITCH := 6

var held := false               # prst ili mis je na crticama, pa pismo tada ne skroluje
var _before := 7                # jacina na koju se vraca kad se zvuk ponovo ukljuci


func _init(height := 14) -> void:
	size = Vector2(BARS + 10 * PITCH, height)
	custom_minimum_size = size


func _ready() -> void:
	_before = Settings.music if Settings.music else 7
	Settings.changed.connect(queue_redraw)


func step(by: int) -> void:
	_set_to(Settings.music + by)


func toggle() -> void:
	_set_to(0 if Settings.music else _before)


func _set_to(v: int) -> void:
	v = clampi(v, 0, 10)
	if v == Settings.music:
		return
	if v == 0:
		_before = Settings.music
	Settings.set_music(v)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		held = event.pressed and event.position.x >= BARS - 2
		if held:
			_slide(event.position.x)
		elif event.pressed:
			toggle()
		accept_event()
	elif event is InputEventMouseMotion and held:
		_slide(event.position.x)
		accept_event()


func _slide(x: float) -> void:
	_set_to(ceili((x - BARS) / PITCH))


func _draw() -> void:
	var y := floorf(size.y / 2)
	var on := Settings.music > 0
	var ink := Art.LILAC_D if on else Art.BROWN
	draw_rect(Rect2(0, y - 2, 2, 4), ink)                # zvucnik
	for i in 3:
		draw_rect(Rect2(2 + i, y - 2 - i, 1, 4 + 2 * i), ink)
	if on:
		draw_rect(Rect2(6, y - 1, 1, 2), ink)
		draw_rect(Rect2(8, y - 3, 1, 6), ink)
	else:
		for i in 4:
			draw_rect(Rect2(6 + i, y - 2 + i, 1, 1), ink)
			draw_rect(Rect2(9 - i, y - 2 + i, 1, 1), ink)
	for i in 10:
		var full := i < Settings.music
		var h := 9 if full else 3
		draw_rect(Rect2(BARS + 1 + i * PITCH, y + 5 - h, 4, h), Art.LILAC_D if full else Art.BROWN)
