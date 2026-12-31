class_name Swing
extends Thing
## Ljuljaska: sediste se njise kao klatno i na njemu moze da se stoji. Kad skoci sa nje, nosi je zalet.

const FRAME := preload("res://assets/day04/swing_frame.png")
const SEAT := preload("res://assets/day04/swing_seat.png")
const LONG := 146.0
const WIDE := 0.74              # najveci ugao
const PACE := 2.1

var seat := Vector2.ZERO
var _phase := 0.0
var _time := 0.0
var _body := AnimatableBody2D.new()


## Tacka je osa o koju je okacena.
func _init(x: float, y: float, phase: float) -> void:
	position = Vector2(x, y)
	_phase = phase
	z_index = 4
	reach = 120.0
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(72, 10)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	add_child(_body)
	_place()


## Gde ce sediste biti za t sekundi.
func at(t: float) -> Vector2:
	var a := WIDE * sin((_time + t) * PACE + _phase)
	return position + Vector2(sin(a), cos(a)) * LONG


func _place() -> void:
	seat = at(0.0)
	_body.position = seat + Vector2(0, 5)


func tick(delta: float) -> void:
	_time += delta
	_place()
	queue_redraw()


func _draw() -> void:
	draw_texture(FRAME, Vector2(-116, -7))
	var s := seat - position
	for x: float in [-30.0, 30.0]:
		draw_line(Vector2(x, 2), s + Vector2(x, 1), Art.INK, 3.0)
		draw_line(Vector2(x, 2), s + Vector2(x, 1), Color("b9bccb"), 1.0)
	draw_texture(SEAT, (s + Vector2(-38, -1)).round())
