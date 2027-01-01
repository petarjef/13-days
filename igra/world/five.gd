class_name Five
extends Foe
## Petica na nogama: pada na ispitu i gazi po hodniku. S vremena na vreme poskoci.

const PIC := preload("res://assets/day13/five.png")

var x0 := 0.0
var x1 := 0.0
var _dir := -1.0
var _time := 0.0
var _floor := 0.0
var _up := 0.0
var _v := 0.0


func _init(left: float, right: float, y := Level.BASE) -> void:
	super(right, y)
	x0 = left
	x1 = right
	_floor = y
	wide = 26.0
	tall = 36.0


func move(delta: float) -> void:
	var was := _time
	_time += delta
	position.x += _dir * 62.0 * delta
	if position.x < x0 or position.x > x1:
		position.x = clampf(position.x, x0, x1)
		_dir = -_dir
	if int(was / 2.3) != int(_time / 2.3):
		_v = 250.0
	if _v != 0.0 or _up > 0.0:
		_up += _v * delta
		_v -= 900.0 * delta
		if _up <= 0.0:
			_up = 0.0
			_v = 0.0
	position.y = _floor - _up


func _draw() -> void:
	strip(PIC, 40, 2 if beaten > 0.0 else int(_time * 6.0) % 2, Vector2(-20, -41), _dir > 0.0)
