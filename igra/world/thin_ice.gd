class_name ThinIce
extends Thing
## Tanak led: pukne malo posto se na njega stane, potone, pa se ponovo zaledi.

const PIC := preload("res://assets/day10/thin.png")
const HOLDS := 0.5
const WIDE := 104.0
const DEEP := 36.0              # kad toliko potone, nema ga
const SINK := 74.0

var _y := 0.0
var _on := 0.0
var _away := 0.0
var _grow := 1.0
var _body := AnimatableBody2D.new()
var _shape := CollisionShape2D.new()


## x je leva ivica.
func _init(x: float, y: float) -> void:
	position = Vector2(x + WIDE / 2, y)
	_y = y
	reach = WIDE / 2
	z_index = 5
	var s := RectangleShape2D.new()
	s.size = Vector2(WIDE - 4, 8)
	_shape.shape = s
	_shape.one_way_collision = true
	_body.add_child(_shape)
	_body.top_level = true
	_body.position = position + Vector2(0, 4)
	add_child(_body)


func tick(delta: float) -> void:
	queue_redraw()
	if _away > 0.0:
		_away -= delta
		if _away <= 0.0:
			position.y = _y
			_shape.disabled = false
			_body.global_position = position + Vector2(0, 4)
			_on = 0.0
			_grow = 0.0
		return
	_grow = minf(_grow + delta * 3.0, 1.0)
	var p := level.player
	if _on == 0.0 and p.is_on_floor() and absf(p.position.x - position.x) < WIDE / 2 + 6.0 and absf(p.position.y - position.y) < 8.0:
		_on = 0.001
		Sound.play("icecrack", 0.5)
	if _on > 0.0:
		_on += delta
	if _on > HOLDS:
		position.y += SINK * delta
		_body.global_position = position + Vector2(0, 4)
		if position.y > _y + DEEP:
			_away = 1.7
			_shape.disabled = true
			Sound.play("splash", 0.4)
			level.fx.burst(position, 12, Color("e2f6ff"), 90.0, 260.0, 3, 0.6)


## Hoce li ga biti i za toliko sekundi.
func holds(soon := 0.0) -> bool:
	return _away <= 0.0 and (_on == 0.0 or HOLDS + DEEP / SINK - _on > soon)


func _draw() -> void:
	if _away > 0.0:
		return
	var f := 0 if _on == 0.0 else 1 if _on < HOLDS * 0.6 else 2
	var shake := roundf(sin(_on * 70.0)) if _on > 0.0 and _on < HOLDS else 0.0
	strip(PIC, 104, f, Vector2(-52 + shake, -2), false, Color(1, 1, 1, _grow))
