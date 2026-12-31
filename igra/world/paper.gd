class_name Paper
extends Foe
## Kolokvijum na nogama: seta levo-desno izmedju dve tacke.

const PIC := preload("res://assets/day01/paper.png")

var speed := 44.0
var from := 0.0
var to := 0.0
var dir := -1.0
var _step := 0.0


func _init(x: float, a: float, b: float, y := Level.BASE) -> void:
	super(x, y)
	from = a
	to = b
	wide = 26.0
	tall = 32.0


func move(delta: float) -> void:
	position.x += dir * speed * delta
	_step += delta * speed / 7.0
	if position.x <= from:
		dir = 1.0
	elif position.x >= to:
		dir = -1.0


func _draw() -> void:
	strip(PIC, 36, 4 if beaten > 0.0 else int(_step) % 4, Vector2(-18, -39))
