class_name Nut
extends Thing
## Kesten koji je bacila veverica: leti u luku i pogodi mesto na kom je Jovana bila.

const PIC := preload("res://assets/day04/nut.png")
const G := 620.0

var _v := Vector2.ZERO
var _life := 0.0
var _time := 0.0


func _init(at: Vector2, target: Vector2) -> void:
	position = at
	z_index = 28
	always = true
	var t := clampf(absf(target.x - at.x) / 190.0, 0.75, 1.5)
	_v = Vector2((target.x - at.x) / t, (target.y - at.y - 0.5 * G * t * t) / t)
	_life = t + 0.9


func tick(delta: float) -> void:
	_time += delta
	_v.y += G * delta
	position += _v * delta
	_life -= delta
	if _life <= 0.0 or position.y > Level.BASE - 4.0:
		gone = true
		level.fx.burst(position, 5, Color("b0744a"), 50.0, 160.0, 2, 0.3)
	queue_redraw()


func touch(p: Jovana) -> void:
	if p.rect().grow(-3).intersects(Rect2(position - Vector2(5, 5), Vector2(10, 10))):
		level.lose()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, snappedf(_time * 9.0, PI / 4))
	draw_texture(PIC, Vector2(-7, -7))
	draw_set_transform(Vector2.ZERO)
