class_name SnowPile
extends Thing
## Smet na ledu: ne povredi, ali ko naleti na njega stane u mestu.

const PIC := preload("res://assets/day10/pile.png")


func _init(x: float, y := Level.BASE) -> void:
	position = Vector2(x, y)
	z_index = 28


func touch(p: Jovana) -> void:
	if absf(p.position.x - position.x) < 24.0 and p.position.y > position.y - 20.0 and p.position.y < position.y + 8.0:
		p.stop()
		p.velocity.x = 0.0
		burst()


func burst() -> void:
	gone = true
	Sound.play("poof", 0.7)
	level.fx.burst(position + Vector2(0, -12), 18, Color.WHITE, 130.0, 240.0, 4, 0.7)


func _draw() -> void:
	draw_texture(PIC, Vector2(-23, -29))
