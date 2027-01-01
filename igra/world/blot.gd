class_name Blot
extends Thing
## Mrlja akvarela: nosi samo onoga ko je iste boje. Ostali propadnu kroz nju.

const PIC := preload("res://assets/day12/blot.png")

var colour := 0
var coat: WetPaint
var _home := 0.0
var _sag := 0.0
var _body := AnimatableBody2D.new()
var _shape := CollisionShape2D.new()


func _init(x: float, y: float, c: int, paint_coat: WetPaint) -> void:
	position = Vector2(x, y)
	_home = y
	colour = c
	coat = paint_coat
	z_index = 12
	var s := RectangleShape2D.new()
	s.size = Vector2(102, 8)
	_shape.shape = s
	_shape.one_way_collision = true
	_shape.disabled = true
	_body.add_child(_shape)
	_body.top_level = true
	_body.position = position + Vector2(0, 4)
	add_child(_body)


func solid() -> bool:
	return coat.colour == colour


func tick(delta: float) -> void:
	_shape.disabled = not solid()
	var p := level.player
	var on := solid() and p.is_on_floor() and absf(p.position.x - position.x) < 58.0 and absf(p.position.y - position.y) < 6.0
	_sag = move_toward(_sag, 40.0 if on else 0.0, (16.0 if on else 30.0) * delta)      # pod njom polako curi nadole
	position.y = _home + _sag
	_body.global_position = position + Vector2(0, 4)
	modulate.a = move_toward(modulate.a, 1.0 if solid() else 0.42, delta * 5.0)


func _draw() -> void:
	strip(PIC, 108, colour, Vector2(-54, -2))
