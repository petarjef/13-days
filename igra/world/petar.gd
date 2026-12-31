class_name Petar
extends Thing
## Petar na nogama: stoji, hoda do neke tacke, mase i okrene se ka igracu.

const PIC := preload("res://assets/petar/petar.png")

var goal := INF
var flip := false
var front := false
var waving := false
var _time := 0.0


func _init(x: float, y := Level.BASE) -> void:
	position = Vector2(x, y)
	z_index = 29
	always = true


func tick(delta: float) -> void:
	_time += delta
	if goal != INF:
		flip = goal < position.x
		position.x = move_toward(position.x, goal, 130.0 * delta)
		if is_equal_approx(position.x, goal):
			goal = INF
	queue_redraw()


func _draw() -> void:
	var blink := fmod(_time, 3.4) > 3.25
	var f := 1 if blink else 0
	if goal != INF:
		f = 6 + int(_time * 8.5) % 4
	elif waving:
		f = 4 + int(_time * 5.0) % 2
	elif front:
		f = 3 if blink else 2
	strip(PIC, 48, f, Vector2(-24, -75), flip and not front and not waving)
