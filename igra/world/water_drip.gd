class_name WaterDrip
extends Thing
## Cetka iz koje kaplje cista voda. Kap ispere boju sa Jovane.

const BRUSH := preload("res://assets/day12/brush.png")
const DROP := preload("res://assets/day12/drip.png")
const EVERY := 2.1

var coat: WetPaint
var _clock := 0.0
var _tip := 0.0


func _init(x: float, tip: float, paint_coat: WetPaint, phase := 0.0) -> void:
	position = Vector2(x, Level.BASE)
	_tip = tip
	coat = paint_coat
	_clock = phase
	z_index = 31


func _y() -> float:
	var t := _clock - 0.7
	return _tip + 30.0 * t + 300.0 * t * t


func tick(delta: float) -> void:
	_clock += delta
	if _clock > EVERY:
		_clock = 0.0
	queue_redraw()


func touch(p: Jovana) -> void:
	if _clock > 0.7 and coat.colour >= 0 and Rect2(position.x - 7, _y() - 14, 14, 18).intersects(p.rect()):
		level.fx.burst(Vector2(position.x, _y()), 12, Color("a9d8f0"), 120.0, 260.0, 3, 0.5)
		_clock = EVERY
		coat.wash()


func _draw() -> void:
	draw_texture(BRUSH, Vector2(-20, _tip - 150 - position.y))
	if _clock < 0.7:
		var k := _clock / 0.7
		draw_set_transform(Vector2(0, _tip - position.y), 0.0, Vector2(k, k))
		draw_texture(DROP, Vector2(-9, -4))
		draw_set_transform(Vector2.ZERO)
	elif _y() < Level.BOTTOM + 40.0:
		draw_texture(DROP, Vector2(-9, _y() - position.y - 18))
