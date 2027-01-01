class_name DuckRow
extends Thing
## Streljana: limene patke klize ulevo preko rupe i na njima se stoji. Nisan stalno trazi patku na kojoj je Jovana i obori je.

const PIC := preload("res://assets/day11/duck.png")
const AIM := preload("res://assets/day11/target.png")
const STEP := 112.0
const SPEED := 46.0
const LOCK := 1.15              # koliko sme da stoji na jednoj

var x0 := 0.0
var x1 := 0.0
var _off := 0.0
var _on := -1
var _lock := 0.0
var _down: Dictionary[int, float] = {}
var _aim := Vector2.ZERO
var _bodies: Array[AnimatableBody2D] = []
var _shapes: Array[CollisionShape2D] = []


func _init(a: float, b: float, y: float) -> void:
	position = Vector2((a + b) / 2, y)
	x0 = a
	x1 = b
	reach = (b - a) / 2 + 40.0
	z_index = 12
	_aim = Vector2(0, -90)
	for i in int((b - a) / STEP) + 2:
		var body := AnimatableBody2D.new()
		var c := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(46, 8)
		c.shape = s
		c.one_way_collision = true
		body.add_child(c)
		body.top_level = true
		add_child(body)
		_bodies.append(body)
		_shapes.append(c)
	_place()


func duck_x(i: int) -> float:
	var span := _bodies.size() * STEP
	return x0 - STEP / 2 + fposmod(i * STEP - _off, span)


func up(i: int) -> bool:
	var x := duck_x(i)
	return not _down.has(i) and x > x0 - 20.0 and x < x1 + 20.0


func _place() -> void:
	for i in _bodies.size():
		_bodies[i].global_position = Vector2(duck_x(i), position.y + 4.0)
		_shapes[i].disabled = not up(i)


func tick(delta: float) -> void:
	_off += SPEED * delta
	for i: int in _down.keys():
		_down[i] -= delta
		if _down[i] <= 0.0:
			_down.erase(i)
	_place()
	var p := level.player
	var at := -1
	if p.is_on_floor() and absf(p.position.y - position.y) < 8.0 and not p.dead:
		for i in _bodies.size():
			if up(i) and absf(duck_x(i) - p.position.x) < 36.0:
				at = i
	if at != _on:
		if at >= 0:
			Sound.play("quack", 0.4)
		_on = at
		_lock = 0.0
	if _on >= 0:
		_lock += delta
		if _lock > LOCK:
			_down[_on] = 1.8
			Sound.play("pop", 0.9)
			level.fx.burst(Vector2(duck_x(_on), position.y + 10), 12, Color("fbe08a"), 130.0, 300.0, 3, 0.5)
			_on = -1
	var to := Vector2(p.position.x - position.x, clampf(p.position.y - position.y - 40.0, -170.0, 0.0))
	if _on >= 0:
		to = Vector2(duck_x(_on) - position.x, 14.0)
	_aim = _aim.lerp(to, 1.0 - exp(-(9.0 if _on >= 0 else 2.0) * delta))
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(x0 - position.x, 36, x1 - x0, 5), Art.INK)          # sina po kojoj idu
	draw_rect(Rect2(x0 - position.x, 37, x1 - x0, 3), Color("8a90b0"))
	for i in _bodies.size():
		var x := duck_x(i)
		if x > x0 - 20.0 and x < x1 + 20.0:
			strip(PIC, 52, 1 if _down.has(i) else 0, Vector2(x - position.x - 26, -14 + roundf(sin(_off * 0.1 + i) * 1.0)), true)
	var p := level.player
	if p.position.x > x0 - 120.0 and p.position.x < x1 + 60.0:
		var k := 1.0 - 0.45 * clampf(_lock / LOCK, 0.0, 1.0) if _on >= 0 else 1.0
		draw_set_transform(_aim, 0.0, Vector2(k, k))
		draw_texture(AIM, Vector2(-20, -20), Color(1, 1, 1, 1.0 if _on >= 0 else 0.55))
		draw_set_transform(Vector2.ZERO)
