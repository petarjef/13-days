class_name Laser
extends Thing
## Laserski zrak od plafona do poda: gori, pa se ugasi. Pred paljenje zatreperi. way je koliko se pomera levo-desno.

const PIC := preload("res://assets/day12/laser.png")
const ON := 1.25
const OFF := 1.35
const WARN := 0.45

var way := 0.0
var _clock := 0.0
var _time := 0.0
var _x := 0.0


func _init(x: float, phase := 0.0, sway := 0.0) -> void:
	position = Vector2(x, Level.BASE)
	_x = x
	_clock = phase
	way = sway
	reach = sway
	z_index = 22


func lit() -> bool:
	return _clock < ON


func tick(delta: float) -> void:
	_time += delta
	_clock += delta
	if _clock >= ON + OFF:
		_clock = 0.0
		if absf(level.player.position.x - position.x) < 300.0:
			Sound.play("laser", 0.5)
	position.x = _x + sin(_time * 1.1) * way
	queue_redraw()


func touch(p: Jovana) -> void:
	if lit() and absf(p.position.x - position.x) < 11.0:
		Sound.play("buzz", 0.7)
		level.lose()


func _draw() -> void:
	var top := -340.0
	if lit():
		draw_rect(Rect2(-5, top, 10, -top), Color(1.0, 0.25, 0.3, 0.25))
		draw_rect(Rect2(-2, top, 4, -top), Color("ff5a5f"))
		draw_rect(Rect2(-1, top, 2, -top), Color("ffe0d8"))
	elif _clock > ON + OFF - WARN and int(_time * 24.0) % 2 == 0:
		draw_rect(Rect2(-1, top, 2, -top), Color(1.0, 0.4, 0.4, 0.6))
	draw_texture(PIC, Vector2(-9, -12))
