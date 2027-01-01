class_name Dodgem
extends Thing
## Autic na struju: vozi se tamo-amo po areni, a na krovu moze da se stoji. Pod arene je pod strujom.

const PIC := preload("res://assets/day11/dodgem.png")
const TALL := 40.0

var x0 := 0.0
var x1 := 0.0
var speed := 90.0
var dir := 1.0
var kind := 0
var _wait := 0.0
var _time := 0.0
var _body := AnimatableBody2D.new()


## y je pod arene. x0 i x1 su krajnja mesta sredine autica.
func _init(a: float, b: float, y: float, k: int, v := 90.0, phase := 0.0) -> void:
	x0 = a
	x1 = b
	kind = k
	speed = v
	position = Vector2(lerpf(a, b, phase), y)
	reach = absf(b - a) + 60.0
	z_index = 26
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(80, 8)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	_body.position = position + Vector2(0, 4 - TALL)
	add_child(_body)


func tick(delta: float) -> void:
	_time += delta
	if _wait > 0.0:
		_wait -= delta
	else:
		position.x = clampf(position.x + dir * speed * delta, x0, x1)
		if position.x <= x0 and dir < 0.0 or position.x >= x1 and dir > 0.0:
			dir = -dir
			_wait = 0.45
			if absf(level.player.position.x - position.x) < 320.0:
				Sound.play("bump", 0.35)
	_body.global_position = position + Vector2(0, 4 - TALL)
	queue_redraw()


func _draw() -> void:
	strip(PIC, 92, kind, Vector2(-46 + (roundf(sin(_time * 60.0)) if _wait > 0.25 else 0.0), -62), dir < 0.0)
	if int(_time * 9.0 + kind * 3) % 7 == 0:        # iskra gde sipka dodiruje mrezu
		var x := 36.0 * dir
		for i in 4:
			draw_rect(Rect2(x + randf_range(-5, 5), -64 + randf_range(-5, 4), 2, 2), Color("fff2b0"))
