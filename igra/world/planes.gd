class_name Planes
extends Thing
## Papirni avioni koji idu istom putanjom, jedan za drugim. Na krilu moze da se stoji.
## Na kraju putanje avion zadrhti, pa ponire.

const PIC := preload("res://assets/day02/plane.png")
const LONG := 92.0
const WING := 11.0              # koliko je krilo ispod vrha slike
const DIVE := 46.0              # poslednji deo puta: vidi se da ce da padne

var x0 := 0.0
var x1 := 0.0
var y := 0.0
var speed := 115.0
var gap := 2.4
var _planes: Array[Dictionary] = []
var _clock := 0.0
var _time := 0.0


func _init(from: float, to: float, height: float, v := 115.0, seconds := 2.4) -> void:
	x0 = from
	x1 = to
	y = height
	speed = v
	gap = seconds
	position = Vector2((from + to) / 2, height)
	reach = (to - from) / 2 + 320.0
	z_index = -1


## Avioni su vec na putu kad ona stigne.
func prefill() -> void:
	var x := x0
	while x < x1 - DIVE:
		_spawn(x)
		x += gap * speed


func tick(delta: float) -> void:
	_time += delta
	_clock -= delta
	if _clock <= 0.0:
		_clock = gap
		_spawn(x0)
	var p := level.player
	for i in range(_planes.size() - 1, -1, -1):
		var v := _planes[i]
		var body: AnimatableBody2D = v.body
		if v.down > 0.0:
			v.down += delta
			v.x += speed * delta
			v.sink += v.down * 520.0 * delta
			if v.down > 0.9:
				body.queue_free()
				_planes.remove_at(i)
			continue
		v.x += speed * delta
		var stands: bool = p.is_on_floor() and absf(p.position.x - v.x) < LONG / 2 + 8.0 and absf(p.position.y - (y + v.sink)) < 10.0
		v.sink = move_toward(v.sink, 9.0 if stands else 0.0, 40.0 * delta)
		body.global_position = Vector2(v.x, y + v.sink + 4.0)
		if v.x > x1:
			v.down = 0.01
			(body.get_child(0) as CollisionShape2D).disabled = true
	queue_redraw()


func _spawn(x: float) -> void:
	var b := AnimatableBody2D.new()
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(LONG, 8)
	c.shape = s
	c.one_way_collision = true
	b.add_child(c)
	b.top_level = true
	b.position = Vector2(x, y + 4.0)
	add_child(b)
	_planes.append({"x": x, "sink": 0.0, "down": 0.0, "body": b})


func _draw() -> void:
	for v in _planes:
		var bob := roundf(sin(_time * 3.0 + v.x * 0.01))
		if v.x > x1 - DIVE and v.down == 0.0:
			bob = float(int(_time * 30.0) % 2) * 2.0
		draw_set_transform(Vector2(roundf(v.x), roundf(y + v.sink) + bob) - position, minf(v.down * 1.3, 0.9))
		draw_texture(PIC, Vector2(-56, -WING), Color(1, 1, 1, clampf(1.6 - v.down * 1.9, 0.0, 1.0)))
	draw_set_transform(Vector2.ZERO)
