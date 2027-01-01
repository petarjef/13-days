class_name Bars
extends Thing
## Resetka u galeriji. Podigne se kad je slika ispred nje resena.

const PIC := preload("res://assets/day12/bars.png")

var _up := 0.0
var _open := false
var _body := StaticBody2D.new()


func _init(x: float) -> void:
	position = Vector2(x, Level.BASE)
	z_index = 18
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(36, 700)
	c.shape = s
	c.position = Vector2(0, -350)
	_body.add_child(c)
	add_child(_body)


func open(now := false) -> void:
	if _open:
		return
	_open = true
	_body.queue_free()
	if now:
		_up = 400.0
	else:
		Sound.play("shutter")


func tick(delta: float) -> void:
	if _open and _up < 400.0:
		_up = minf(_up + 210.0 * delta, 400.0)
		queue_redraw()


func _draw() -> void:
	if _up < 400.0:
		draw_texture(PIC, Vector2(-22, -400 - _up))
