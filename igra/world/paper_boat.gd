class_name PaperBoat
extends Thing
## Brod od ispitnog papira. Kad Jovana stane na njega, krene i vozi je do kraja vode. Ko sidje, brod se vrati po njega.

const PIC := preload("res://assets/day09/boat.png")

var x0 := 0.0
var x1 := 0.0
var speed := 96.0
var riding := false
var _empty := 0.0
var _time := 0.0
var _body := AnimatableBody2D.new()


func _init(a: float, b: float, y: float) -> void:
	x0 = a
	x1 = b
	position = Vector2(a, y)
	always = true
	z_index = 12
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(112, 8)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	_body.position = position + Vector2(0, 4)
	add_child(_body)


func tick(delta: float) -> void:
	_time += delta
	var p := level.player
	var above := absf(p.position.x - position.x) < 74.0 and p.position.y < position.y + 12.0
	riding = above and p.is_on_floor() and absf(p.position.y - position.y) < 8.0
	_empty = 0.0 if above else _empty + delta
	if riding or above and position.x > x0 + 4.0:
		position.x = minf(position.x + speed * delta, x1)
	elif _empty > 1.0 and p.position.x < position.x and not p.dead:
		position.x = maxf(position.x - speed * 1.6 * delta, x0)
	_body.global_position = position + Vector2(0, 4)
	queue_redraw()


func _draw() -> void:
	draw_texture(PIC, Vector2(-64, -20 + roundf(sin(_time * 2.6) * 1.0)))
