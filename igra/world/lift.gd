class_name Lift
extends Thing
## Platforma na sajli: ide od jedne do druge tacke i nazad. Miruje dok se ne pusti u rad.

const PIC := preload("res://assets/day01/gantry.png")

var on := false
var _a := Vector2.ZERO
var _b := Vector2.ZERO
var _speed := 70.0
var _k := 0.0
var _dir := 1.0
var _wait := 0.0
var _body := AnimatableBody2D.new()


## a i b su gornji levi ugao platforme na pocetku i na kraju.
func _init(a: Vector2, b: Vector2, speed := 70.0) -> void:
	_a = a
	_b = b
	_speed = speed
	always = true
	z_index = 8
	position = a
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(94, 10)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	_body.position = a + Vector2(48, 5)
	add_child(_body)


func tick(delta: float) -> void:
	if on:
		_wait -= delta
		if _wait <= 0.0:
			_k = clampf(_k + _dir * _speed * delta / _a.distance_to(_b), 0.0, 1.0)
			if _k in [0.0, 1.0]:
				_dir = -_dir
				_wait = 1.1
	position = _a.lerp(_b, _k)
	_body.global_position = position + Vector2(48, 5)
	queue_redraw()


func _draw() -> void:
	var top := level.view.position.y - position.y - 20
	for x: int in [14, 81]:
		draw_line(Vector2(48, minf(-60, top + 40)), Vector2(x, 1), Art.INK, 1.0)
	draw_rect(Rect2(47, top, 2, -60 - top), Art.INK)
	draw_rect(Rect2(43, -66, 10, 8), Color("d9b154"))
	draw_rect(Rect2(43, -66, 10, 8), Art.INK, false, 1.0)
	draw_texture(PIC, Vector2.ZERO)
