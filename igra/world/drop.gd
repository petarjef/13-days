class_name Drop
extends Thing
## Teska kap. Leti u luku sa Profesorovog kisobrana i puca o pod.

const PIC := preload("res://assets/day09/drop.png")

var vel := Vector2.ZERO


func _init(at: Vector2, v: Vector2) -> void:
	position = at
	vel = v
	always = true
	z_index = 30


func tick(delta: float) -> void:
	vel.y = minf(vel.y + 520.0 * delta, 420.0)
	position += vel * delta
	if position.y > Level.BASE - 6.0:
		gone = true
		level.fx.burst(Vector2(position.x, Level.BASE - 2), 5, Color("9fcbe2"), 70.0, 260.0, 2, 0.35)
	queue_redraw()


func touch(p: Jovana) -> void:
	if Rect2(position.x - 4, position.y - 5, 8, 11).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	draw_texture(PIC, Vector2(-7, -11))
