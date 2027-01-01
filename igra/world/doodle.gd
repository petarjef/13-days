class_name Doodle
extends Foe
## Zvrljotina sa nogama: seta po nacrtanoj platformi.

const PIC := preload("res://assets/day12/doodle.png")

var x0 := 0.0
var x1 := 0.0
var _dir := 1.0
var _time := 0.0


func _init(a: float, b: float, y: float) -> void:
	super((a + b) / 2, y)
	x0 = a
	x1 = b
	wide = 26.0
	tall = 32.0


func touch(p: Jovana) -> void:
	if visible:
		super(p)


func move(delta: float) -> void:
	_time += delta
	position.x += _dir * 42.0 * delta
	if position.x < x0 or position.x > x1:
		_dir = -_dir
		position.x = clampf(position.x, x0, x1)


func _draw() -> void:
	strip(PIC, 44, 2 if beaten > 0.0 else int(_time * 7.0) % 2, Vector2(-22, -40))
