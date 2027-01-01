class_name HangingArt
extends Thing
## Viseca skulptura: ploca na dve zice koja se ljulja preko rupe u podu. Na njoj se stoji.

const PIC := preload("res://assets/day12/hang.png")

var far := 70.0                 # koliko ide levo i desno
var _phase := 0.0
var _home := Vector2.ZERO
var _body := AnimatableBody2D.new()


func _init(x: float, y: float, swing := 70.0, phase := 0.0) -> void:
	_home = Vector2(x, y)
	far = swing
	_phase = phase
	position = _home
	reach = swing + 50.0
	z_index = 12
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(88, 8)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	add_child(_body)
	_place()


func _place() -> void:
	var a := sin(_phase)
	position = _home + Vector2(a * far, -(1.0 - cos(a * 0.9)) * far * 0.35)
	_body.global_position = position + Vector2(0, 4)


## Brzina levo-desno u ovom trenutku.
func rate() -> float:
	return cos(_phase) * far * 1.5


func tick(delta: float) -> void:
	_phase += 1.5 * delta
	_place()
	queue_redraw()


func _draw() -> void:
	var top := Vector2(_home.x - position.x, -position.y - 150.0)
	for s: float in [-1.0, 1.0]:
		draw_line(top + Vector2(s * 20.0, 0), Vector2(s * 40.0, 2), Art.INK, 3.0)
		draw_line(top + Vector2(s * 20.0, 0), Vector2(s * 40.0, 2), Color("c49a52"), 1.0)
	draw_texture(PIC, Vector2(-46, -2))
