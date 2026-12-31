class_name Slam
extends Thing
## Vrata u hodniku koja promaja zalupi. Otvorena su uz zid, a dok duva stoje preko hodnika.

const OPEN := preload("res://assets/day02/slam_open.png")
const SHUT := preload("res://assets/day02/slam_shut.png")
const JAMB := preload("res://assets/day02/jamb.png")

var draft: Draft
var shut := false
var _shape := CollisionShape2D.new()
var _back := Node2D.new()
var _time := 0.0


func _init(x: float, d: Draft) -> void:
	draft = d
	position = Vector2(x, Level.BASE)
	z_index = 7
	reach = 200.0
	var s := RectangleShape2D.new()
	s.size = Vector2(14, 112)
	_shape.shape = s
	_shape.position = Vector2(0, -56)
	_shape.disabled = true
	var b := StaticBody2D.new()
	b.add_child(_shape)
	var top := CollisionShape2D.new()               # zid iznad vrata, da ne moze preko njih
	var t := RectangleShape2D.new()
	t.size = Vector2(16, 400)
	top.shape = t
	top.position = Vector2(0, -312)
	b.add_child(top)
	add_child(b)
	_back.z_index = -9
	_back.draw.connect(func() -> void:
		if not shut:                                    # dovratak iza nje i prag, da se vidi da su tu vrata
			_back.draw_rect(Rect2(-7, -114, 14, 114), Color("2c2f48"))
			_back.draw_rect(Rect2(-7, -114, 3, 114), Color("4d5673"))
			_back.draw_texture(OPEN, Vector2(6 + (int(_time * 30.0) % 2 if draft.warning() else 0), -111)))
	add_child(_back)


func tick(delta: float) -> void:
	_time += delta
	var now := draft.blow > 0.4
	if now != shut:
		shut = now
		_shape.set_deferred("disabled", not shut)
		var p := level.player
		var near := absf(p.position.x - position.x)
		if shut:
			Sound.play("slam", clampf(1.0 - near / 420.0, 0.0, 1.0))
			if near < 300.0:
				level.shake(2.0, 0.15)
			if near < 18.0 and not p.dead:              # zatekla se u vratima: samo je odgurnu
				p.position.x = position.x + (18.0 if p.position.x > position.x else -18.0)
	queue_redraw()
	_back.queue_redraw()


func _draw() -> void:
	for i in 9:
		draw_texture(JAMB, Vector2(-16, -144 - i * 32))
	draw_rect(Rect2(-11, -114, 22, 3), Art.INK)
	if shut:
		draw_texture(SHUT, Vector2(-9, -111))
