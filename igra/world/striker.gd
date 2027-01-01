class_name Striker
extends Thing
## Snagator: kad Jovana skoci na jastuk, odleti do zvona.

const PIC := preload("res://assets/day11/pad.png")

var power := 1120.0
var _push := 0.0


func _init(x: float, y := Level.BASE, strength := 1120.0) -> void:
	position = Vector2(x, y)
	power = strength
	z_index = 25


func tick(delta: float) -> void:
	if _push > 0.0:
		_push -= delta
		queue_redraw()


func touch(p: Jovana) -> void:
	if absf(p.position.x - position.x) < 30.0 and p.position.y > position.y - 20.0 and p.position.y <= position.y + 2.0 and p.velocity.y >= 0.0:
		p.position.y = position.y - 18.0
		p.fling(power)
		_push = 0.3
		queue_redraw()
		Sound.play("striker")
		level.shake(2.0, 0.15)
		level.fx.burst(position + Vector2(0, -14), 16, Art.WARM, 160.0, 260.0, 3, 0.5)


func _draw() -> void:
	strip(PIC, 64, 1 if _push > 0.0 else 0, Vector2(-32, -21))
