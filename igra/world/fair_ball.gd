class_name FairBall
extends Thing
## Lopta koju baca Profesor sa ringispila: odskace po areni, pa pukne.

const PIC := preload("res://assets/day11/ball.png")
const G := 900.0

var vel := Vector2.ZERO
var floor_at := Level.BASE
var hops := 5
var _time := 0.0


func _init(at: Vector2, v: Vector2, low: float) -> void:
	position = at
	vel = v
	floor_at = low
	always = true
	z_index = 31


func tick(delta: float) -> void:
	_time += delta
	vel.y += G * delta
	position += vel * delta
	if position.y > floor_at - 16.0 and vel.y > 0.0:
		position.y = floor_at - 16.0
		vel.y = -275.0
		hops -= 1
		Sound.play("hop", 0.35)
		if hops <= 0:
			gone = true
			Sound.play("pop", 0.4)
			level.fx.burst(position, 10, Color("f7ecd6"), 110.0, 240.0, 3, 0.4)
	queue_redraw()


func touch(p: Jovana) -> void:
	if Rect2(position.x - 11, position.y - 11, 22, 22).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	strip(PIC, 34, int(_time * 10.0) % 4, Vector2(-17, -17))
