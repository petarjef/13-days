class_name PencilPath
extends Thing
## Put koji olovka crta pred Jovanom, a gumica ga brise za njom. Platforme su iste svaki put, samo nastaju dok ide.

const PENCIL := preload("res://assets/day12/pencil.png")
const ERASER := preload("res://assets/day12/eraser.png")
const AHEAD := 3                # koliko platformi unapred crta
const QUICK := 620.0
const LAG := 400.0              # gumica nikad ne zaostane vise od ovoga

## Platforme: levi kraj, desni kraj, visina (u pikselima).
var spans: Array[Vector3] = []
var rubber := 0.0               # dokle je gumica stigla
var rubber_speed := 128.0
var running := false
var tip := Vector2.ZERO         # vrh olovke
var foes: Array[Doodle] = []
var _ink := 0.0                 # dokle je nacrtano
var _wait := 0.0
var _time := 0.0
var _noise := 0.0
var _bodies: Array[StaticBody2D] = []
var _shapes: Array[RectangleShape2D] = []
var _spots: Array[CollisionShape2D] = []


func _init(list: Array[Vector3]) -> void:
	spans = list
	position = Vector2((list[0].x + list[-1].y) / 2, Level.BASE)
	reach = (list[-1].y - list[0].x) / 2 + 300.0
	z_index = 11
	for q in list:
		var b := StaticBody2D.new()
		var c := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		c.shape = s
		c.one_way_collision = true
		c.disabled = true
		b.add_child(c)
		b.top_level = true
		add_child(b)
		_bodies.append(b)
		_shapes.append(s)
		_spots.append(c)
	reset()


## Prazan papir, kao na pocetku.
func reset() -> void:
	running = false
	_ink = spans[0].x
	rubber = spans[0].x - 260.0
	_wait = 1.4
	tip = Vector2(spans[0].x, spans[0].z)


func tick(delta: float) -> void:
	_time += delta
	var p := level.player
	if not running:
		running = p.position.x > spans[0].x - 190.0 and p.position.x < spans[0].x
	if running:
		var at := 0
		while at < spans.size() - 1 and p.position.x > spans[at].y:
			at += 1
		var goal := spans[mini(at + AHEAD, spans.size() - 1)].y
		if _ink < goal:
			_ink = minf(_ink + QUICK * delta, goal)
			_noise -= delta
			if _noise <= 0.0:
				_noise = 0.24
				Sound.play("scribble", 0.5)
		_wait -= delta
		if _wait <= 0.0:
			rubber = maxf(rubber + rubber_speed * delta, p.position.x - LAG)
			if int(_time / 0.4) != int((_time - delta) / 0.4) and p.position.x - rubber < 340.0:
				Sound.play("erase", 0.45)
	for i in spans.size():
		var a := maxf(spans[i].x, rubber)
		var b := minf(spans[i].y, _ink)
		_spots[i].disabled = b - a < 10.0
		if b - a >= 10.0:
			_shapes[i].size = Vector2(b - a, 8)
			_bodies[i].global_position = Vector2((a + b) / 2, spans[i].z + 4)
	for f in foes:
		if is_instance_valid(f):
			f.visible = f.position.x < _ink - 10.0
			if f.visible and f.position.x < rubber and not f.gone:
				f.gone = true
				level.fx.burst(f.position + Vector2(0, -16), 8, Color("a9acb8"), 80.0, 200.0, 2, 0.4)
	tip = tip.lerp(Vector2(_ink, _height(_ink)), 1.0 - exp(-22.0 * delta))
	queue_redraw()


func _height(x: float) -> float:
	for i in spans.size():
		if x <= spans[i].y:
			if x >= spans[i].x or i == 0:
				return spans[i].z
			var k := (x - spans[i - 1].y) / (spans[i].x - spans[i - 1].y)
			return lerpf(spans[i - 1].z, spans[i].z, k)
	return spans[-1].z


func _wob(x: float, k: float) -> float:
	return roundf(sin(x * 0.31 + k * 4.0) * 1.1 + sin(x * 0.13 + k) * 0.9)


func _draw() -> void:
	var o := -position
	for i in spans.size():
		var a := maxf(spans[i].x, rubber)
		var b := minf(spans[i].y, _ink)
		if b - a < 4.0 or b < level.view.position.x - 20.0 or a > level.view.end.x + 20.0:
			continue
		var y := spans[i].z
		draw_rect(Rect2(o + Vector2(a, y + 1), Vector2(b - a, 11)), Color("faf6ea"))
		var x := a
		while x < b - 1.0:
			var n := minf(x + 9.0, b)
			draw_line(o + Vector2(x, y + 1 + _wob(x, i)), o + Vector2(n, y + 1 + _wob(n, i)), Art.INK, 2.0)
			draw_line(o + Vector2(x, y + 12 + _wob(x, i + 9)), o + Vector2(n, y + 12 + _wob(n, i + 9)), Color("5c5f6e"), 1.0)
			if n - x > 7.0:
				draw_line(o + Vector2(x + 6, y + 3), o + Vector2(x + 1, y + 11), Color("8d909e"), 1.0)
			x = n
		for e: float in ([a, b] as Array[float]):
			draw_line(o + Vector2(e, y + 1), o + Vector2(e, y + 12), Color("5c5f6e"), 1.0)
	if running:
		if _ink < spans[-1].y:
			var shake := Vector2(0, sin(_time * 40.0) * 2.0) if _noise > 0.0 else Vector2(0, sin(_time * 3.0) * 3.0 - 10.0)
			draw_texture(PENCIL, (o + tip + Vector2(-6, -98) + shake).round())
		if rubber > spans[0].x - 200.0 and rubber < spans[-1].y + 60.0:
			var y := _height(maxf(rubber, spans[0].x))
			draw_texture(ERASER, (o + Vector2(rubber - 66 + sin(_time * 18.0) * 7.0, y - 52)).round())


## Zvrljotine se crtaju sa platformom na kojoj su.
func add_foe(f: Doodle) -> void:
	foes.append(f)
