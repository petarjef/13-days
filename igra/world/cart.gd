class_name Cart
extends Thing
## Kolica sa knjigama na sini uz zid: na svako zvono predju na drugu stranu i preveze Jovanu.

const PIC := preload("res://assets/day03/cart.png")

var clock: Clockwork
var slide := 0.9
var _spots: Array[Vector2] = []
var _k := 0.0
var _from := 0.0
var _body := AnimatableBody2D.new()


## a i b su gornji levi ugao u fazi 0 i u fazi 1.
func _init(a: Vector2, b: Vector2, c: Clockwork) -> void:
	clock = c
	_spots = [a, b]
	position = a
	always = true
	z_index = 21
	var shape := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(62, 8)
	shape.shape = s
	shape.one_way_collision = true
	_body.add_child(shape)
	_body.top_level = true
	_body.position = a + Vector2(32, 4)
	add_child(_body)
	c.rang.connect(func() -> void: _from = _k)


func goal() -> Vector2:
	return _spots[clock.phase]


func moving() -> bool:
	return clock.since_ring < slide


func tick(_delta: float) -> void:
	_k = lerpf(_from, float(clock.phase), smoothstep(0.0, 1.0, clampf(clock.since_ring / slide, 0.0, 1.0)))
	position = _spots[0].lerp(_spots[1], _k)
	_body.global_position = position + Vector2(32, 4)
	queue_redraw()


func _draw() -> void:
	var a := _spots[0] - position
	var b := _spots[1] - position
	draw_rect(Rect2(a.x - 4, 31, b.x - a.x + 72, 4), Art.INK)          # sina
	draw_rect(Rect2(a.x - 3, 32, b.x - a.x + 70, 1), Color("dcb05a"))
	draw_texture(PIC, Vector2(roundf(sin(level.time * 55.0)) if clock.warning() else 0.0, 0))
