class_name SnowRamp
extends Thing
## Skakaonica od snega: ko na nju naleti dovoljno brzo sa leve strane, odleti uvis.

const PIC := preload("res://assets/day10/ramp.png")

var power := 800.0


## x je leva ivica, y pod.
func _init(x: float, y: float, strength := 800.0) -> void:
	position = Vector2(x, y)
	power = strength
	reach = 76.0
	z_index = 7


func touch(p: Jovana) -> void:
	var d := p.position.x - position.x
	if d < 8.0 or d > 74.0 or p.position.y < position.y - 42.0 or p.velocity.y < 0.0 or p.position.y > position.y + 4.0:
		return
	var h := 40.0 * pow(maxf(d - 2.0, 0.0) / 70.0, 2.2)
	if p.position.y < position.y - h - 2.0:
		return
	if p.velocity.x > 170.0:
		if d > 52.0:
			p.position.y = position.y - h
			p.throw(Vector2(maxf(p.velocity.x, 290.0), -power * clampf(p.velocity.x / 300.0, 0.75, 1.0)))
			p.thrown = false
			Sound.play("boing", 0.6)
			level.fx.burst(position + Vector2(66, -36), 12, Color.WHITE, 110.0, 200.0, 3, 0.5)
		else:
			p.position.y = position.y - h
	elif d > 30.0 and p.velocity.x > 0.0:           # presporo: sklizne nazad
		p.stop()
		p.velocity.x = -60.0


func _draw() -> void:
	draw_texture(PIC, Vector2(0, -44))
