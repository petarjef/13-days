class_name Geyser
extends Thing
## Poklopac sahta koji voda na mahove podigne uvis. Na njemu se stoji.

const LID := preload("res://assets/day09/lid.png")
const JET := preload("res://assets/day09/jet.png")
const LOW := 0.9
const UP := 0.55
const HIGH := 1.35
const DOWN := 1.0

var low := 0.0
var high := 0.0
var _clock := 0.0
var _body := AnimatableBody2D.new()


func _init(x: float, bottom: float, top: float, phase := 0.0) -> void:
	low = bottom
	high = top
	_clock = phase
	position = Vector2(x, bottom)
	z_index = 5
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(56, 8)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	_body.position = position + Vector2(0, 4)
	add_child(_body)


func tick(delta: float) -> void:
	var was := _clock
	_clock = fmod(_clock + delta, LOW + UP + HIGH + DOWN)
	var k := 0.0
	if _clock < LOW:
		k = 0.0
	elif _clock < LOW + UP:
		k = smoothstep(0.0, 1.0, (_clock - LOW) / UP)
	elif _clock < LOW + UP + HIGH:
		k = 1.0
	else:
		k = 1.0 - smoothstep(0.0, 1.0, (_clock - LOW - UP - HIGH) / DOWN)
	if was < LOW and _clock >= LOW and absf(level.player.position.x - position.x) < 330.0:
		Sound.play("geyser", 0.5)
	position.y = lerpf(low, high, k)
	_body.global_position = position + Vector2(0, 4)
	if k > 0.1 and Engine.get_physics_frames() % 5 == 0:
		level.fx.burst(position + Vector2(randf_range(-20, 20), 8), 1, Color("e8f6fb"), 70.0, 300.0, 2, 0.5)
	queue_redraw()


func _draw() -> void:
	var bottom := Level.BASE + 20.0 - position.y
	var f := int(_clock * 12.0) % 3
	var y := 8.0
	while y < bottom:
		var h := minf(32.0, bottom - y)
		draw_texture_rect_region(JET, Rect2(-18, y, 36, h), Rect2(f * 36, 0, 36, h))
		y += 32.0
	if _clock > LOW - 0.45 and _clock < LOW:
		draw_texture(LID, Vector2(-30 + roundf(sin(_clock * 60.0) * 2.0), -1))
	else:
		draw_texture(LID, Vector2(-30, -1))
