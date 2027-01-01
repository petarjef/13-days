class_name Snowball
extends Thing
## Grudva koju baca Sneska. Puca o led.

const PIC := preload("res://assets/day10/snowball.png")
const G := 620.0

var vel := Vector2.ZERO


func _init(at: Vector2, v: Vector2) -> void:
	position = at
	vel = v
	always = true
	z_index = 30


func tick(delta: float) -> void:
	vel.y += G * delta
	position += vel * delta
	var fy := level.floor_y(position.x, position.y - 20.0)
	if position.y > minf(fy, Level.BASE + 40.0) - 4.0:
		gone = true
		level.fx.burst(position, 6, Color.WHITE, 70.0, 260.0, 2, 0.35)
	queue_redraw()


func touch(p: Jovana) -> void:
	if Rect2(position.x - 4, position.y - 4, 8, 8).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	draw_texture(PIC, Vector2(-7, -7))
