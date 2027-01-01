class_name FlakeFloor
extends Thing
## Ispucala uljana boja: pod nogama naprsne i otpadne, a posle nekoliko sekundi se slika sama zakrpi.

const PIC := preload("res://assets/day12/flake.png")
const HOLD := 0.55
const BACK := 3.0

var _clock := -1.0              # od kad je stala na njega
var _shape := CollisionShape2D.new()


func _init(x: float, y: float) -> void:
	position = Vector2(x, y)
	z_index = 12
	var b := StaticBody2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(32, 8)
	_shape.shape = s
	_shape.position = Vector2(0, 4)
	_shape.one_way_collision = true
	b.add_child(_shape)
	add_child(b)


func tick(delta: float) -> void:
	var p := level.player
	if _clock < 0.0:
		if p.is_on_floor() and absf(p.position.x - position.x) < 20.0 and absf(p.position.y - position.y) < 4.0:
			_clock = 0.0
			Sound.play("crack", 0.35)
		return
	var was := _clock
	_clock += delta
	if was < HOLD and _clock >= HOLD:
		_shape.disabled = true
		Sound.play("flake", 0.5)
		level.fx.burst(position + Vector2(0, 8), 6, Color("a8a462"), 70.0, 420.0, 3, 0.6)
	if _clock > BACK:
		_clock = -1.0
		_shape.disabled = false
	queue_redraw()


func _draw() -> void:
	if _clock < HOLD:
		strip(PIC, 34, 0 if _clock < 0.0 else 1 if _clock < HOLD * 0.5 else 2, Vector2(-17 + (roundf(sin(_clock * 70.0)) if _clock > 0.25 else 0.0), -1))
	elif _clock < HOLD + 0.7:
		var t := _clock - HOLD
		strip(PIC, 34, 3, Vector2(-17, -1 + 420.0 * t * t), false, Color(1, 1, 1, 1.0 - t / 0.7))
	elif _clock > BACK - 0.6:
		strip(PIC, 34, 2, Vector2(-17, -1), false, Color(1, 1, 1, (_clock - BACK + 0.6) / 0.6 * 0.6))
