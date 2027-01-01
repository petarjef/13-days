class_name FrameBoss
extends Thing
## Profesorov portret, bos 12. dana. Seli se iz rama u ram: ram se zatrese, on proviri i gadja bojom.
## Dok viri, treba odozgo doskociti na taj ram. Uzica pukne, ram padne na njega. Tri rama, tri udarca, a poslednji ram bezi po sini.

signal hit(left: int)
signal beaten

const PIC := preload("res://assets/day12/frame_p.png")
const LEAN := preload("res://assets/day12/lean.png")
const W := 96.0
const H := 104.0
const RAIL := 16.0

var hp := 3
var state := "idle"             # idle, hide, rattle, out, hurt, stuck
var now := 1                    # u kom je ramu
var spots: Array[Vector2] = []  # sredina gornje ivice svakog rama
var broken: Array[bool] = [false, false, false]
var x0 := 0.0
var x1 := 0.0
var _fall: Array[float] = [-1.0, -1.0, -1.0]      # koliko je vec pao ram
var _fake := -1
var _clock := 0.0
var _time := 0.0
var _shots := 0
var _dir := 1.0
var _away := 0.0
var _bodies: Array[AnimatableBody2D] = []
var _shapes: Array[CollisionShape2D] = []


func _init(list: Array[Vector2], left: float, right: float) -> void:
	spots = list
	position = Vector2(list[1].x, Level.BASE)
	x0 = left
	x1 = right
	always = true
	z_index = 21
	for p in spots:
		var b := AnimatableBody2D.new()
		var c := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(W - 6.0, 8)
		c.shape = s
		c.one_way_collision = true
		b.add_child(c)
		b.top_level = true
		b.position = p + Vector2(0, 4)
		add_child(b)
		_bodies.append(b)
		_shapes.append(c)


## Gde je Profesor, za oblacic.
func mouth() -> Vector2:
	return spots[now] + Vector2(_away, _drop(now) if _fall[now] >= 0.0 else 0.0)


func start() -> void:
	_go("rattle")


func _go(to: String) -> void:
	state = to
	_clock = 0.0
	_shots = 0


## Kad baca, od trenutka kad proviri. Posle poslednjeg bacanja jos malo ostane da zuri.
func shots() -> Array[float]:
	return [0.95, 1.9] if hp == 3 else [0.9, 1.65, 2.4]


func whole() -> Array[int]:
	var out: Array[int] = []
	for i in 3:
		if not broken[i]:
			out.append(i)
	return out


func tick(delta: float) -> void:
	_time += delta
	_clock += delta
	for i in 3:
		if _fall[i] >= 0.0:
			var was := _drop(i)
			_fall[i] += delta
			var low := Level.BASE - H + 4.0 - spots[i].y
			if was < low and _drop(i) >= low:
				Sound.play("frame_fall")
				level.shake(4.0, 0.3)
				level.fx.burst(Vector2(spots[i].x, Level.BASE - 10), 22, Color("f0bd55"), 190.0, 300.0, 3, 0.7)
	match state:
		"hide":
			if _clock > 0.8:
				var free := whole()
				if free.size() > 1:
					free.erase(now)
				now = free[randi() % free.size()]
				_fake = -1
				if hp == 2:                             # dva rama se tresu, a on je samo u jednom
					for i in whole():
						if i != now:
							_fake = i
				_go("rattle")
				Sound.play("rattle")
		"rattle":
			if int(_clock / 0.3) != int((_clock - delta) / 0.3):
				Sound.play("rattle", 0.7)
			if _clock > 0.85:
				_go("out")
				Sound.play("swish", 0.7)
		"out":
			if _shots < shots().size() and _clock > shots()[_shots]:
				_shots += 1
				_toss()
			if _clock > 3.4:
				_go("hide")
		"hurt":
			if _clock > 1.5:
				_go("hide")
		"stuck":
			if _clock > 2.6 and _away < 900.0:
				var was := _away
				_away += 190.0 * delta
				if int(was / 62.8) != int(_away / 62.8):
					Sound.play("thud", 0.4)
	if hp == 1 and state in ["hide", "rattle", "out"]:      # poslednji ram bezi po sini
		var i: int = whole()[0]
		spots[i].y = move_toward(spots[i].y, Level.BASE - 112.0, 40.0 * delta)
		spots[i].x += _dir * 78.0 * delta
		if spots[i].x < x0 or spots[i].x > x1:
			spots[i].x = clampf(spots[i].x, x0, x1)
			_dir = -_dir
		_bodies[i].global_position = spots[i] + Vector2(0, 4)
	queue_redraw()


## Ko mu stoji ispod nosa, dobije visok luk, pa ima vremena da se skloni.
func _toss() -> void:
	var from := spots[now] + Vector2(34, 46)
	var d := level.player.position.x - from.x
	Sound.play("swish", 0.6)
	var up := 430.0 if absf(d) < 100.0 else 240.0
	var fly := (up + sqrt(up * up + 2.0 * PaintBlob.G * (Level.BASE - from.y))) / PaintBlob.G
	level.add_thing(PaintBlob.new(from, Vector2(clampf(d / fly, -270.0, 270.0), -up), randi() % 3))


func _drop(i: int) -> float:
	return minf(700.0 * _fall[i] * _fall[i], Level.BASE - H + 4.0 - spots[i].y)


func touch(p: Jovana) -> void:
	if state != "out" or _clock < 0.1:
		return
	var s := spots[now]
	if p.just_landed and absf(p.position.x - s.x) < W / 2 + 6.0 and absf(p.position.y - s.y) < 8.0:
		hp -= 1
		broken[now] = true
		_shapes[now].set_deferred("disabled", true)
		_fall[now] = 0.0
		p.fling(430.0)
		Sound.play("snap")
		level.fx.burst(s + Vector2(0, -6), 14, Color("fbe3a0"), 140.0, 240.0, 3, 0.6)
		if hp > 0:
			_go("hurt")
			hit.emit(hp)
		else:
			_go("stuck")
			beaten.emit()


func _draw() -> void:
	var order: Array[int] = [0, 1, 2]
	order.erase(now)
	order.append(now)                               # njegov ram je uvek ispred ostalih
	for i in order:
		var at := spots[i] - position
		var turn := 0.0
		if _fall[i] < 0.0:                          # visi na dve uzice
			for s: float in [-1.0, 1.0]:
				draw_line(Vector2(at.x + s * 8.0, RAIL - position.y), at + Vector2(s * 36.0, 2), Art.INK, 3.0)
				draw_line(Vector2(at.x + s * 8.0, RAIL - position.y), at + Vector2(s * 36.0, 2), Color("e9c987"), 1.0)
			if state == "rattle" and (i == now or i == _fake):
				turn = sin(_time * 50.0) * 0.05
				at.x += roundf(sin(_time * 43.0) * 2.0)
		else:
			at.y += _drop(i)
			turn = clampf(_fall[i] * 0.5, 0.0, 0.1) * (1.0 if i % 2 else -1.0)
		var f := 2 if broken[i] else 1 if state == "idle" and i == now else 0
		if i == now and state == "stuck":           # zarobljen je u sopstvenoj slici, pa odskakuce sa sve ramom
			f = 1
			at += Vector2(_away, -absf(sin(_away * 0.05)) * 22.0)
			turn = sin(_away * 0.05) * 0.12
		draw_set_transform(at + Vector2(0, H / 2), turn)
		draw_texture_rect_region(PIC, Rect2(-W / 2, -H / 2, W, H), Rect2(f * W, 0, W, H))
		draw_set_transform(Vector2.ZERO)
	if state == "out" or state == "hurt" and _clock < 0.9:
		var at := spots[now] - position + Vector2(0, _drop(now) if _fall[now] >= 0.0 else 0.0)
		var k := minf(_clock / 0.14, 1.0) if state == "out" else 1.0
		var near := 1.0
		for t in shots():
			near = minf(near, absf(_clock - t - 0.08))
		var f := 2 if state == "hurt" else 1 if near < 0.16 else 0
		draw_set_transform(at + Vector2(0, 98), 0.0, Vector2(1.0, k))
		draw_texture_rect_region(LEAN, Rect2(-56, -98, 112, 96), Rect2(f * 112, 0, 112, 96))
		draw_set_transform(Vector2.ZERO)
