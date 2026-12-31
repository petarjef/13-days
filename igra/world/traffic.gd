class_name Traffic
extends Thing
## Vozila izlaze iz jednog tunela i nestaju u drugom. Pred naletom semafor svetli crveno i cuje se truba.
## Krov je platforma (moze da se vozi), a sve ostalo na vozilu je opasno.

const VANS: Array[Texture2D] = [preload("res://assets/day01/van_yellow.png"), preload("res://assets/day01/van_blue.png"),
	preload("res://assets/day01/van_coffee.png"), preload("res://assets/day01/van_red.png")]
const WHEEL := preload("res://assets/day01/wheel_small.png")
const TUNNEL := preload("res://assets/day01/tunnel.png")
const LONG := 108.0
const ROOF := 45.0

var x0 := 0.0
var x1 := 0.0
var dir := -1.0
var speed := 170.0
var wave := 3                   # koliko vozila u naletu
var gap := 1.7                  # razmak izmedju vozila u naletu
var rest := 3.4                 # pauza izmedju naleta
var _vans: Array[Dictionary] = []
var _clock := 1.0
var _left := 0
var _next := 0
var _warned := false
var _mouths := Node2D.new()
var _clip := Control.new()      # vozilo se vidi samo izmedju tunela
var _cars := Node2D.new()
var _lights: Array[Sprite2D] = []


func _init(from: float, to: float, direction: float, v := 170.0) -> void:
	x0 = from
	x1 = to
	dir = direction
	speed = v
	position = Vector2((from + to) / 2, Level.BASE)
	reach = (to - from) / 2 + 200
	z_index = 22                                    # iznad crno-belog: ono sto je opasno ostaje u boji
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.position = Vector2(x0 - position.x, -90)
	_clip.size = Vector2(x1 - x0, 120)
	_cars.position = Vector2(-_clip.position.x, 90)
	_cars.draw.connect(_draw_cars)
	_clip.add_child(_cars)
	add_child(_clip)
	_mouths.z_index = 2
	_mouths.draw.connect(_draw_mouths)
	add_child(_mouths)


func add_light(x: float, y: float) -> void:
	var s := Sprite2D.new()
	s.centered = false
	s.position = Vector2(x, y - 45) - position
	add_child(s)
	_lights.append(s)
	_set_light()


## Crveno za pesake: vozila idu ili samo sto nisu.
func red() -> bool:
	return _left > 0 or _clock < 0.9 or not _vans.is_empty() and wave > 0


func _set_light() -> void:
	for s in _lights:
		s.texture = level_tex("light_red" if red() else "light_green")


func level_tex(n: String) -> Texture2D:
	return load("res://assets/day01/%s.png" % n)


func tick(delta: float) -> void:
	_clock -= delta
	if _left == 0 and _clock < 0.7 and not _warned:
		_warned = true
		if _near():
			Sound.play("honk", 0.45)
	if _clock <= 0.0:
		if _left == 0:
			_left = wave
		_spawn()
		_left -= 1
		_clock = gap if _left > 0 else rest
		_warned = _left > 0
	for v in _vans:
		v.x += dir * speed * delta
		v.roll += speed * delta
		(v.body as AnimatableBody2D).global_position = Vector2(v.x, Level.BASE - ROOF + 5)
	for i in range(_vans.size() - 1, -1, -1):
		var v := _vans[i]
		if v.x < x0 - LONG or v.x > x1 + LONG:
			(v.body as Node).queue_free()
			_vans.remove_at(i)
	_set_light()
	_cars.queue_redraw()


## Da igrac ne ceka prvi nalet predugo: vozila su vec na putu kad dodje.
func prefill() -> void:
	var step := gap * speed
	var x := x0 + 60.0 if dir > 0.0 else x1 - 60.0
	while x > x0 and x < x1:
		_spawn(x)
		x += dir * step


func _near() -> bool:
	return absf(level.player.position.x - position.x) < (x1 - x0) / 2 + 200


func _spawn(at := INF) -> void:
	var b := AnimatableBody2D.new()
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(LONG - 6, 10)
	c.shape = s
	c.one_way_collision = true
	b.add_child(c)
	b.top_level = true
	var x := at if at != INF else x0 - LONG / 2 if dir > 0.0 else x1 + LONG / 2
	b.position = Vector2(x, Level.BASE - ROOF + 5)
	add_child(b)
	_vans.append({"x": x, "body": b, "pic": _next % VANS.size(), "roll": 0.0})
	_next += 1


func touch(p: Jovana) -> void:
	var r := p.rect()
	if p.position.x < x0 - 8 or p.position.x > x1 + 8:
		return
	for v in _vans:
		var danger := Rect2(v.x - LONG / 2 + 5, Level.BASE - ROOF + 13, LONG - 10, ROOF - 18)
		if danger.intersects(r):
			level.lose()
			return


func _draw_cars() -> void:
	for v in _vans:
		var at := Vector2(roundf(v.x) - 56, -46) - Vector2(position.x, 0)
		paint(_cars, VANS[v.pic], 112, 0, at, dir > 0.0)
		for wx: float in [24.0, 88.0]:
			var x := wx if dir < 0.0 else 112 - wx
			paint(_cars, WHEEL, 16, posmod(int(v.roll / 4.0) * int(dir), 4), at + Vector2(x - 8, 32))


## Usta tunela su preko vozila, da izranjaju iz mraka.
func _draw_mouths() -> void:
	var h := TUNNEL.get_height()
	_mouths.draw_texture(TUNNEL, Vector2(x0 - position.x, -h))
	_mouths.draw_set_transform(Vector2((x1 - position.x) * 2 - 40, 0), 0.0, Vector2(-1, 1))
	_mouths.draw_texture(TUNNEL, Vector2(x1 - position.x - 40, -h))
	_mouths.draw_set_transform(Vector2.ZERO)
