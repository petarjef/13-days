class_name Person
extends Thing
## Neznanac koji pomaze. Stoji, mase i ume da hoda do neke tacke.

var pic: Texture2D
var waving := false
var flip := false
var goal := INF
var leave := false              # nestane kad stigne do goal
var _time := 0.0
var _hop := 0.0


func _init(t: Texture2D, x: float, y := Level.BASE) -> void:
	pic = t
	position = Vector2(x, y)
	z_index = 27


func tick(delta: float) -> void:
	_time += delta
	_hop = maxf(_hop - delta, 0.0)
	if goal != INF:
		var step := 90.0 * delta
		flip = goal < position.x
		position.x = move_toward(position.x, goal, step)
		if is_equal_approx(position.x, goal):
			goal = INF
			gone = leave
	queue_redraw()


func hop() -> void:
	_hop = 0.5


func _draw() -> void:
	var walking := goal != INF
	var y := -roundf(absf(sin(_time * 9.0)) * 3.0) if walking else -roundf(sin(_hop * TAU) * 10.0) if _hop > 0.25 else 0.0
	var f := 1 + int(_time * 5.0) % 2 if waving and not walking else 0
	strip(pic, 48, f, Vector2(-24, -71 + y), flip)
