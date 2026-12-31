class_name Hud
extends CanvasLayer
## Preko nivoa: novcici, mesto za artefakt, zivot bosa, poruke i dugmad za telefon.

const COIN := preload("res://assets/day01/coin.png")
const LAMP_ON := preload("res://assets/ui/lamp_on.png")
const LAMP_OFF := preload("res://assets/ui/lamp_off.png")
const SCALE := 2.0

var level: Level
var boss: Bus
## Brojac u sredini vrha: natpis i koliko lampica jos gori (od meter_max). Prazan natpis: nema ga.
var meter := ""
var meter_left := 0
var meter_max := 3
var touch: TouchPad
var _ui := Control.new()
var _icon: Texture2D
var _over := Node2D.new()
var _toast := ""
var _toast_time := 0.0
var _card: Array = []
var _card_time := 0.0


func _init(l: Level) -> void:
	level = l
	layer = 10


func _ready() -> void:
	scale = Vector2(SCALE, SCALE)
	_icon = load("res://assets/ui/artifact_%02d.png" % DayCard.day)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.draw.connect(_draw_ui)
	add_child(_ui)
	# sitnice koje idu iznad mraka, ali u svetu (taster kod prolaza, zvonjava)
	_over.z_index = 65
	_over.draw.connect(func() -> void:
		for t in level.things:
			if t is Alley:
				t.draw_over(_over))
	level.add_child(_over)
	Settings.device_changed.connect(_show_touch)
	_show_touch()


## Dugmad na ekranu postoje samo dok se igra prstima.
func _show_touch() -> void:
	if Settings.is_phone() == (touch != null):
		return
	if touch:
		touch.queue_free()
		touch = null
	else:
		touch = TouchPad.new(level)
		add_child(touch)


func size() -> Vector2:
	return get_viewport().get_visible_rect().size / SCALE


## Kratka poruka pri vrhu.
func toast(text: String, seconds := 2.4) -> void:
	_toast = text
	_toast_time = seconds


## Natpis na sredini na kraju dana: [naslov, red ispod].
func card(title: String, line: String) -> void:
	_card = [title, line]
	_card_time = 0.0


func _process(delta: float) -> void:
	_toast_time -= delta
	_card_time += delta
	_ui.size = size()
	_ui.queue_redraw()
	_over.queue_redraw()


func _draw_ui() -> void:
	var w := _ui.size.x
	_ui.draw_texture_rect_region(COIN, Rect2(6, 5, 14, 14), Rect2(0, 0, 14, 14))
	_label(23, 8, str(level.coin_count))
	var x := 6 + 17 + 26
	if level.has_artifact:
		_ui.draw_texture(_icon, Vector2(x, 5))
	else:
		_ui.draw_rect(Rect2(x + 0.5, 5.5, 9, 13), Color(Art.INK, 0.65), false, 1.0)
		_label(x + 5, 8, "?", 1)
	if boss:
		meter = "BUS 13" if boss.state != "done" else ""
		meter_left = boss.hp
	if meter:
		_label(w / 2, 8, meter, 1)
		for i in meter_max:
			_ui.draw_texture(LAMP_ON if i < meter_left else LAMP_OFF, Vector2(floorf(w / 2) + 3 - meter_max * 6 + i * 12, 19))
	if _toast_time > 0.0 and _card.is_empty():
		var k := minf(minf(_toast_time * 5.0, 1.0), 1.0)
		var tw := Art.text_width(_toast, true) + 18
		var y := roundf(lerpf(-18, 32 if meter else 24, k))
		_ui.draw_rect(Rect2(floorf(w / 2 - tw / 2), y, tw, 15), Art.INK)
		_ui.draw_rect(Rect2(floorf(w / 2 - tw / 2) + 1, y + 1, tw - 2, 13), Art.WARM)
		Art.text(_ui, w / 2, y + 4, _toast, Art.ON_WARM, true, 1)
	if not _card.is_empty():
		var k := 1.0 - pow(1.0 - minf(_card_time * 2.2, 1.0), 3.0)
		var h := roundf(38 * k)
		var y := _ui.size.y - 19.0
		_ui.draw_rect(Rect2(0, y - h / 2, w, h), Color(Art.INK, 0.9))
		if k > 0.9:
			Art.text(_ui, w / 2, y - 12, _card[0], Art.WARM, true, 1)
			Art.text(_ui, w / 2, y + 4, _card[1], Art.TEXT, false, 1)


func _label(x: float, y: float, s: String, align := 0) -> void:
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(1, 1)]:
		Art.text(_ui, x + d.x, y + d.y, s, Art.INK, true, align)
	Art.text(_ui, x, y, s, Art.PAPER, true, align)
