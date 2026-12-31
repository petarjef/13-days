class_name Sugar
extends Foe
## Ljuta kocka secera: seta po polici izmedju dve tacke. Skok na nju je smrvi.

const PIC := preload("res://assets/day07/sugar.png")

var _a := 0.0
var _b := 0.0
var _dir := -1.0
var _time := 0.0


func _init(x: float, y: float, a: float, b: float) -> void:
	super(x, y)
	_a = a
	_b = b
	wide = 26.0
	tall = 30.0


func move(delta: float) -> void:
	_time += delta
	position.x += _dir * 48.0 * delta
	if position.x < _a or position.x > _b:
		position.x = clampf(position.x, _a, _b)
		_dir = -_dir


func stomped() -> void:
	super()
	Sound.play("crunch")
	level.fx.burst(position + Vector2(0, -14), 16, Color.WHITE, 120.0, 260.0, 2, 0.7)


func _draw() -> void:
	strip(PIC, 34, 2 if beaten > 0.0 else int(_time * 6.0) % 2, Vector2(-17, -33), _dir > 0.0)
