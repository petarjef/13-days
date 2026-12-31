class_name Shelf
extends Thing
## Polica na sinama: na svako zvono predje iz jednog polozaja u drugi. Vrh joj je platforma i nosi Jovanu.

const PIC := preload("res://assets/day03/stack.png")
const WIDE := 64.0

var clock: Clockwork
var slide := 0.6                # koliko traje pomeranje
var _spots: Array[Vector2] = []
var _k := 0.0
var _from := 0.0
var _body := AnimatableBody2D.new()


## a je gornji levi ugao u fazi 0, b u fazi 1.
func _init(a: Vector2, b: Vector2, c: Clockwork, seconds := 0.6) -> void:
	clock = c
	slide = seconds
	_spots = [a, b]
	position = a
	always = true
	z_index = 21
	var shape := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(WIDE - 2, 384)
	shape.shape = s
	_body.add_child(shape)
	_body.top_level = true
	_body.position = a + Vector2(WIDE / 2, 192)
	add_child(_body)
	c.rang.connect(func() -> void:
		_from = _k
		if absf(position.x - level.player.position.x) < 420.0:
			Sound.play("shelf", 0.45))


## Gde ce biti kad se smiri.
func goal() -> Vector2:
	return _spots[clock.phase]


func moving() -> bool:
	return clock.since_ring < slide


func tick(_delta: float) -> void:
	var t := smoothstep(0.0, 1.0, clampf(clock.since_ring / slide, 0.0, 1.0))
	_k = lerpf(_from, float(clock.phase), t)
	position = _spots[0].lerp(_spots[1], _k)
	_body.global_position = position + Vector2(WIDE / 2, 192)
	queue_redraw()


func _draw() -> void:
	var shake := roundf(sin(level.time * 55.0)) if clock.warning() else 0.0
	draw_texture(PIC, Vector2(shake, 0))
	if clock.warning():                         # strelica ka sledecem mestu
		var to := (_spots[1 - clock.phase] - position).normalized()
		var at := Vector2(WIDE / 2, 24)
		draw_circle(at, 10, Art.INK)
		draw_circle(at, 8, Color("f6dc95"))
		var side := to.orthogonal()
		draw_colored_polygon([at + to * 6, at - to * 3 + side * 5, at - to * 3 - side * 5], Art.INK)
