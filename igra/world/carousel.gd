class_name Carousel
extends Thing
## Ringispil, bos 11. dana. Konji idu ukrug: napred su platforme, pozadi su iza stuba. Profesor jase ljubicastog konja.
## Skokom sa susednog konja treba tri puta da mu se doskoci na glavu. Posle svakog udarca ringispil promeni smer i ubrza.

signal hit(left: int)
signal beaten

const HORSE := preload("res://assets/day11/horse.png")
const RIDER := preload("res://assets/day11/rider.png")
const CANOPY := preload("res://assets/day11/canopy.png")
const BASE_PIC := preload("res://assets/day11/base.png")
const COLUMN := preload("res://assets/day11/column.png")
const R := 206.0
const SLOTS := 6                # 0 je Profesor
const SADDLE := 56.0
const HEAD := 128.0             # vrh Profesorove kape iznad postolja

var hp := 3
var state := "idle"             # idle (prazan, stoji), ride, hurt, fly
var speed := 0.0
var aim := 0.5
var turn := 1.0
var _time := 0.0
var _clock := 0.0
var _throw := 1.6
var _bodies: Array[AnimatableBody2D] = []
var _shapes: Array[CollisionShape2D] = []
var _back := Node2D.new()
var _fly := Vector2.ZERO
var _tune := 0.0


## position je sredina postolja, na vrhu dasaka.
func _init(at: Vector2) -> void:
	position = at
	always = true
	z_index = 29
	_back.z_index = -21                             # iza Jovane, ispred pozadine
	_back.draw.connect(_draw_back)
	add_child(_back)
	for i in SLOTS:
		var b := AnimatableBody2D.new()
		var c := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(54, 8)
		c.shape = s
		c.one_way_collision = true
		b.add_child(c)
		b.top_level = true
		add_child(b)
		_bodies.append(b)
		_shapes.append(c)


func angle(i: int) -> float:
	return turn + i * TAU / SLOTS


## Mesto kopita konja i. depth > 0 znaci da je napred.
func at(i: int) -> Vector2:
	return Vector2(cos(angle(i)) * R, -10.0 - 9.0 * sin(_time * 2.6 + i * 2.1) + 6.0 * sin(angle(i)))


func depth(i: int) -> float:
	return sin(angle(i))


func front(i: int) -> bool:
	return depth(i) > 0.12


func start() -> void:
	state = "ride"
	_clock = 0.0


func tick(delta: float) -> void:
	_time += delta
	_clock += delta
	speed = move_toward(speed, aim if state in ["ride", "hurt"] else signf(aim) * 5.0 if state == "fly" and _clock < 3.0 else 0.0, 1.2 * delta if state != "fly" else 5.0 * delta)
	turn += speed * delta
	_tune -= delta * clampf(absf(speed) * 1.8, 0.0, 1.6)
	if _tune <= 0.0 and state == "ride":
		_tune = 1.95
		Sound.play("organ", 0.5)
	for i in SLOTS:
		_bodies[i].global_position = position + at(i) + Vector2(-6, 4.0 - SADDLE)
		_shapes[i].disabled = i == 0 or not front(i)
	if state == "hurt" and _clock > 1.6:
		state = "ride"
		_clock = 0.0
		_throw = 1.0
	if state == "ride":
		_throw -= delta
		if _throw <= 0.0 and absf(level.player.position.x - head().x) > 110.0:      # sasvim blizu ne gadja
			_throw = 2.5 - 0.35 * (3 - hp)
			_toss()
	if state == "fly":
		_fly += Vector2(260, -330) * delta
	_back.queue_redraw()
	queue_redraw()


func _toss() -> void:
	var from := position + at(0) + Vector2(0, -96)
	var d := level.player.position.x - from.x
	var v := clampf(d * 0.9, -210.0, 210.0)
	if absf(v) < 90.0:
		v = 90.0 * (1.0 if d >= 0.0 else -1.0)
	Sound.play("swish", 0.7)
	level.add_thing(FairBall.new(from, Vector2(v, -260.0), position.y))


## Gde mu je glava.
func head() -> Vector2:
	return position + at(0) + Vector2(-6, -HEAD)


func touch(p: Jovana) -> void:
	if state != "ride" or not front(0):
		return
	var h := head()
	if absf(p.position.x - h.x) < 32.0 and p.velocity.y > 0.0 and p.prev_y <= h.y + 16.0 and p.position.y >= h.y:
		p.position.y = h.y
		p.fling(520.0)
		hp -= 1
		Sound.play("stomp")
		Sound.play("crunch", 0.6)
		level.shake(3.0, 0.25)
		level.fx.burst(h, 16, Color("f8dd8b"), 140.0, 220.0, 3, 0.7)
		_clock = 0.0
		if hp > 0:
			state = "hurt"
			aim = -signf(aim) * (0.5 + 0.14 * (3 - hp))
			hit.emit(hp)
		else:
			state = "fly"
			beaten.emit()
	elif Rect2(h.x - 13, h.y + 26, 26, 62).intersects(p.rect()):
		level.lose()


func _mount(ci: CanvasItem, i: int, shade: Color) -> void:
	var o := at(i)
	var flip := speed * depth(i) > 0.0              # napred idu na jednu stranu, pozadi na drugu
	ci.draw_line(Vector2(o.x - 6, -214), Vector2(o.x - 6, 0), Art.INK, 6.0)
	ci.draw_line(Vector2(o.x - 6, -214), Vector2(o.x - 6, 0), Color("f0bd55") * shade, 3.0)
	if i == 0 and state != "fly":
		var f := 2 if state == "hurt" else 1 if _throw < 0.35 or _throw > 2.0 and hp < 3 else 0
		Thing.paint(ci, RIDER, 120, f, o + Vector2(-60, -149), flip, shade)
	else:
		Thing.paint(ci, HORSE, 96, 3 if i == 0 else i % 3, o + Vector2(-54 if not flip else -42, -77), flip, shade)


func _draw_back() -> void:
	_back.draw_texture(COLUMN, Vector2(-60, -200))
	for i in SLOTS:
		if not front(i):
			_mount(_back, i, Color(0.62, 0.58, 0.78))


func _draw() -> void:
	draw_texture(BASE_PIC, Vector2(-256, -1))
	for i in SLOTS:
		if front(i):
			_mount(self, i, Color.WHITE)
	draw_texture(CANOPY, Vector2(-256, -306))
	for i in 16:                                    # lampice na krovu
		if (i + int(_time * 6.0)) % 3 == 0:
			draw_circle(Vector2(-233 + i * 31, -219), 5.0, Color("fff6d0"))
	if state == "fly" and _fly.y > -700.0:
		draw_set_transform(Vector2(0, -120) + _fly, _time * 9.0)
		draw_texture_rect_region(RIDER, Rect2(-54, -60, 108, 84), Rect2(360, 0, 108, 84))
		draw_set_transform(Vector2.ZERO)
