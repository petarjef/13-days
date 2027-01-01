class_name Ferris
extends Thing
## Veliki tocak: osam korpi koje se voze u krug. Na ivici korpe se stoji.

const PIC := preload("res://assets/day11/gondola.png")
const SEAT := 32.0              # koliko je ivica korpe ispod ose

var radius := 210.0
var speed := -0.4
var count := 8
var _turn := 0.0
var _time := 0.0
var _bodies: Array[AnimatableBody2D] = []


func _init(at: Vector2, r := 210.0) -> void:
	position = at
	radius = r
	reach = r + 60.0
	always = true
	z_index = 4
	for i in count:
		var b := AnimatableBody2D.new()
		var c := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(80, 8)
		c.shape = s
		c.one_way_collision = true
		b.add_child(c)
		b.top_level = true
		add_child(b)
		_bodies.append(b)
	_place()


## Osa korpe i, u odnosu na sredinu tocka.
func hub(i: int) -> Vector2:
	return Vector2.from_angle(_turn + i * TAU / count) * radius


func _place() -> void:
	for i in count:
		_bodies[i].global_position = position + hub(i) + Vector2(0, SEAT + 4.0)


func tick(delta: float) -> void:
	_time += delta
	_turn += speed * delta
	_place()
	queue_redraw()


func _draw() -> void:
	var near := Rect2(level.view).grow(60.0)
	if not near.intersects(Rect2(position - Vector2(radius, radius), Vector2(radius, radius) * 2.0).grow(60.0)):
		return
	var leg := Level.BASE - position.y
	for s: float in [-1.0, 1.0]:                    # noge
		draw_line(Vector2.ZERO, Vector2(s * 84.0, leg), Color("3a3262"), 11.0)
		draw_line(Vector2.ZERO, Vector2(s * 84.0, leg), Color("6a5f9c"), 7.0)
	for i in count:
		var h := hub(i)
		draw_line(Vector2.ZERO, h, Color("4d447c"), 4.0)
		draw_line(h, hub(i + 1), Color("4d447c"), 3.0)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color("3a3262"), 8.0)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color("8f82c4"), 4.0)
	draw_arc(Vector2.ZERO, radius * 0.55, 0.0, TAU, 48, Color("6a5f9c"), 3.0)
	for i in 32:                                    # lampice trce ukrug
		var on := (i + int(_time * 5.0)) % 4 == 0
		draw_rect(Rect2(Vector2.from_angle(_turn + i * TAU / 32.0) * radius - Vector2(2, 2), Vector2(4, 4)), Color("fff0b8") if on else Color("e889a8") if i % 2 else Color("7fd0c4"))
	draw_circle(Vector2.ZERO, 15.0, Color("3a3262"))
	draw_circle(Vector2.ZERO, 11.0, Color("f0bd55"))
	for i in count:
		strip(PIC, 84, i % 4, hub(i) + Vector2(-42, -4))
