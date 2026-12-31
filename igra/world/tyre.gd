class_name Tyre
extends Foe
## Guma od autobusa: kotrlja se, pada u rupe, a kad se nagazi odbaci Jovanu visoko.

const PIC := preload("res://assets/day01/tyre.png")

var vel := Vector2.ZERO
var _roll := 0.0


func _init(x: float, y: float, vx: float, vy := 0.0) -> void:
	super(x, y)
	vel = Vector2(vx, vy)
	wide = 24.0
	tall = 27.0
	strong_bounce = true


func move(delta: float) -> void:
	vel.y += 1300.0 * delta
	var before := position.y
	position += vel * delta
	_roll += vel.x * delta
	var f := level.floor_y(position.x, before)
	if position.y >= f:
		position.y = f
		vel.y = -vel.y * 0.45 if vel.y > 120.0 else 0.0
	if position.y > Level.BOTTOM + 60 or absf(position.x - level.view.get_center().x) > level.view.size.x / 2 + 300:
		gone = true


func stomped() -> void:
	super()
	beaten = 0.2


func _draw() -> void:
	if beaten > 0.0:
		draw_set_transform(Vector2(0, -7), 0.0, Vector2(1.15, 0.5))
		draw_texture_rect_region(PIC, Rect2(-16, -16, 32, 32), Rect2(0, 0, 32, 32))
		return
	strip(PIC, 32, posmod(int(_roll / 5.0), 4), Vector2(-16, -31))
