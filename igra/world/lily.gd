class_name Lily
extends Thing
## List lokvanja. Drzi je pola sekunde, pa tone; kad ode sa njega, polako se vrati.

const PIC := preload("res://assets/day04/lily.png")
const HOLDS := 0.55

var _y := 0.0
var _on := 0.0                  # koliko dugo stoji na njemu
var _rest := 0.0
var _time := 0.0
var _body := AnimatableBody2D.new()


## x je leva ivica, u pikselima.
func _init(x: float, y := Level.BASE + 8.0) -> void:
	position = Vector2(x + 40, y)
	_y = y
	_time = x
	z_index = 5
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(76, 8)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	_body.position = position + Vector2(0, 4)
	add_child(_body)


func floats() -> bool:
	return position.y < _y + 3.0


func tick(delta: float) -> void:
	_time += delta
	var p := level.player
	var stands := p.is_on_floor() and absf(p.position.x - position.x) < 47.0 and absf(p.position.y - position.y) < 8.0
	if stands:
		if _on == 0.0:
			Sound.play("paddle", 0.35)
		_on += delta
		_rest = 0.5
	else:
		_rest -= delta
		if _rest <= 0.0:
			_on = 0.0
	if _on > HOLDS:
		position.y = minf(position.y + 62.0 * delta, _y + 56.0)
	elif _on == 0.0:
		position.y = move_toward(position.y, _y, 60.0 * delta)
	_body.global_position = position + Vector2(0, 4)
	queue_redraw()


func _draw() -> void:
	var warn := _on > 0.0 or position.y > _y + 2.0
	var bob := roundf(sin(_time * 1.8)) if not warn else float(int(_time * 24.0) % 2) if _on > 0.25 else 0.0
	var k := clampf((position.y - _y - 8.0) / 26.0, 0.0, 1.0)
	strip(PIC, 80, 1 if warn else 0, Vector2(-40, -3 + bob), false, Color(1.0 - k * 0.5, 1.0 - k * 0.3, 1.0, 1.0 - k * 0.75))
