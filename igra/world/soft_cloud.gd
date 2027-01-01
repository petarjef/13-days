class_name SoftCloud
extends Thing
## Mek oblak: drzi je kratko, pa tone i rasprsi se. Posle malo ponovo naraste.

const PICS: Dictionary[String, Texture2D] = {"s": preload("res://assets/day08/puff_s.png"), "l": preload("res://assets/day08/puff_l.png")}
const HOLDS := 0.75
const SINKS := 58.0
const AWAY := 1.5               # koliko ga nema

var width := 72.0
var _pic: Texture2D
var _y := 0.0
var _on := 0.0
var _away := 0.0
var _grow := 1.0
var _time := 0.0
var _body := AnimatableBody2D.new()
var _shape := CollisionShape2D.new()


## x je leva ivica, u pikselima.
func _init(x: float, y: float, kind := "l") -> void:
	_pic = PICS[kind]
	width = _pic.get_width() / 2.0
	position = Vector2(x + width / 2, y)
	reach = width / 2
	_y = y
	_time = x * 0.01
	z_index = 5
	var s := RectangleShape2D.new()
	s.size = Vector2(width - 10, 8)
	_shape.shape = s
	_shape.one_way_collision = true
	_body.add_child(_shape)
	_body.top_level = true
	_body.position = position + Vector2(0, 4)
	add_child(_body)


func solid() -> bool:
	return _away <= 0.0 and _on < HOLDS


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _away > 0.0:
		_away -= delta
		if _away <= 0.0:
			position.y = _y
			_body.global_position = position + Vector2(0, 4)
			_shape.disabled = false
			_on = 0.0
			_grow = 0.0
		return
	_grow = minf(_grow + delta * 3.0, 1.0)
	var p := level.player
	if p.is_on_floor() and absf(p.position.x - position.x) < width / 2 + 6.0 and absf(p.position.y - position.y) < 8.0:
		_on = maxf(_on, 0.001)
	if _on > 0.0:
		_on += delta
	if _on > HOLDS:
		position.y += SINKS * delta
		if position.y > _y + 50.0:
			_away = AWAY
			_shape.disabled = true
			Sound.play("poof", 0.4)
			level.fx.burst(position + Vector2(0, 14), 12, Color("fbd3dd"), 70.0, 20.0, 4, 0.6)
	_body.global_position = position + Vector2(0, 4)


func _draw() -> void:
	if _away > 0.0:
		return
	var bob := roundf(sin(_time * 1.8) * 1.2) if _on == 0.0 else roundf(sin(_time * 40.0)) if _on > HOLDS * 0.45 and _on < HOLDS else 0.0
	strip(_pic, int(width), 1 if _on > HOLDS * 0.45 else 0, Vector2(-width / 2, -8 + bob), false, Color(1, 1, 1, _grow))
