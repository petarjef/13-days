class_name PaintBlob
extends Thing
## Gruda boje koju Profesor baca cetkom iz rama.

const PIC := preload("res://assets/day12/blob.png")
const G := 900.0

var vel := Vector2.ZERO
var kind := 0
var _splat := 0.0


func _init(at: Vector2, v: Vector2, k: int) -> void:
	position = at
	vel = v
	kind = k
	always = true
	z_index = 31


func tick(delta: float) -> void:
	queue_redraw()
	if _splat > 0.0:
		_splat -= delta
		gone = _splat <= 0.0
		return
	vel.y += G * delta
	position += vel * delta
	if position.y > Level.BASE - 8.0:
		position.y = Level.BASE
		_splat = 1.1
		Sound.play("slap", 0.3)
		level.fx.burst(position, 10, WetPaint.INKS[kind], 120.0, 300.0, 3, 0.4)


func touch(p: Jovana) -> void:
	if _splat <= 0.0 and Rect2(position.x - 9, position.y - 9, 18, 18).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	if _splat > 0.0:
		var c := WetPaint.INKS[kind]
		c.a = clampf(_splat * 2.0, 0.0, 1.0)
		draw_rect(Rect2(-20, -3, 40, 3), c)
		draw_rect(Rect2(-12, -5, 22, 2), c)
	else:
		draw_set_transform(Vector2.ZERO, vel.angle())
		draw_texture_rect_region(PIC, Rect2(-13, -13, 26, 26), Rect2(kind * 26, 0, 26, 26))
		draw_set_transform(Vector2.ZERO)
