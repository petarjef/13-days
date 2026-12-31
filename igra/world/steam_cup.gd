class_name SteamCup
extends Thing
## Ogromna solja. Kad stane na penu, kafa prokljuca i para je baci uvis. Ako je manual, ceka da neko povuce polugu.

const PIC := preload("res://assets/day07/cup.png")
const PUFF := preload("res://assets/day07/puff.png")
const RIM := 50.0               # koliko je pena iznad dna
const WAIT := 0.34

signal thrown

var power := 860.0
var kind := 0
var manual := false
var charge := -1.0              # >= 0 dok kljuca
var _time := 0.0
var _steam := 0.0
var _puffs: Array[Vector3] = []  # x, y (od ruba), starost
var _front := Node2D.new()


## at je sredina dna, v brzina kojom je baca.
func _init(at: Vector2, v: float, k := 0) -> void:
	position = at
	power = v
	kind = k
	z_index = 7
	reach = 60.0
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(62, 8)
	c.shape = s
	c.one_way_collision = true
	c.position = Vector2(0, 4 - RIM)
	var b := StaticBody2D.new()
	b.add_child(c)
	add_child(b)
	_front.z_index = 24                             # para ide preko nje: 7 + 24 = 31
	_front.draw.connect(_draw_steam)
	add_child(_front)


func rim() -> float:
	return position.y - RIM


func holds(p: Jovana) -> bool:
	return p.is_on_floor() and absf(p.position.x - position.x) < 40.0 and absf(p.position.y - rim()) < 5.0


func tick(delta: float) -> void:
	_time += delta
	_steam = maxf(_steam - delta, 0.0)
	var p := level.player
	if charge < 0.0 and not manual and holds(p) and not p.dead:
		start()
	if charge >= 0.0:
		charge += delta
		if charge >= WAIT:
			charge = -1.0
			_steam = 0.75
			Sound.play("steam")
			if holds(p) and not p.dead:
				p.fling(power)
				level.fx.burst(Vector2(position.x, rim()), 16, Color("e9f0f4"), 150.0, -60.0, 3, 0.8)
				thrown.emit()
	if _steam > 0.0 or int(_time * 60.0) % 34 == 0:
		_puffs.append(Vector3(randf_range(-20, 20), 0, 0))
	for i in range(_puffs.size() - 1, -1, -1):
		var q := _puffs[i]
		q.y -= (330.0 if _steam > 0.0 else 46.0) * delta
		q.z += delta
		_puffs[i] = q
		if q.z > 0.75:
			_puffs.remove_at(i)
	queue_redraw()
	_front.queue_redraw()


func start() -> void:
	charge = 0.0
	Sound.play("bubble")


func _draw() -> void:
	var off := roundf(sin(_time * 70.0)) if charge >= 0.0 else 0.0
	strip(PIC, 92, kind, Vector2(-41 + off, -58))
	for i in 3:                                     # mehurici na peni
		var k := fposmod(_time * (3.0 if charge >= 0.0 else 0.7) + i * 0.37, 1.0)
		draw_rect(Rect2(-20 + i * 17 + off, -50 - roundf(k * 3.0), 3, 2), Color("e7c08c", 1.0 - k * 0.6))


func _draw_steam() -> void:
	for q in _puffs:
		var f := clampi(int(q.z / 0.22), 0, 2)
		_front.draw_texture_rect_region(PUFF, Rect2(roundf(q.x) - 18, roundf(q.y) - RIM - 30, 36, 36), Rect2(f * 36, 0, 36, 36), Color(1, 1, 1, 0.75 * (1.0 - q.z / 0.75)))
