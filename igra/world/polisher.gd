class_name Polisher
extends Foe
## Masina za glancanje poda. Ide tamo-amo i ne gleda koga cisti.

const PIC := preload("res://assets/day12/polisher.png")

var x0 := 0.0
var x1 := 0.0
var speed := 74.0
var _dir := -1.0
var _time := 0.0


func _init(a: float, b: float, y := Level.BASE) -> void:
	super(b, y)
	x0 = a
	x1 = b
	wide = 46.0
	tall = 34.0


func move(delta: float) -> void:
	_time += delta
	position.x += _dir * speed * delta
	if position.x < x0 or position.x > x1:
		position.x = clampf(position.x, x0, x1)
		_dir = -_dir


func _draw() -> void:
	strip(PIC, 56, 2 if beaten > 0.0 else int(_time * 10.0) % 2, Vector2(-28, -35), _dir < 0.0)
