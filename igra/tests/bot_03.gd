extends "res://tests/bot.gd"
## Bot za 3. dan. Isti argumenti kao bot.gd, a --nophone znaci da ne ide po knjigu 13.5.

## Putanje: Vector3 je obican pod (polje od, polje do, red), a Vector2 nesto sto se pomera (polozaj u fazi 0).
const DESK := [Vector3(0, 23, 9), Vector2(19.4, 6.7), Vector3(23, 30, 4.5), Vector2(30.9, 4.9), Vector2(35.3, 4.9), Vector3(39.6, 44, 5)]
const SHELVES := [Vector3(44, 74, 9), Vector2(75.4, 8.2), Vector2(79.4, 4.8), Vector2(83.4, 7.6), Vector2(87.4, 4.8), Vector3(91.4, 97, 6)]
const BOOKS := [Vector3(97, 110, 9), Vector2(110.9, 7.4), Vector2(115.0, 5.9), Vector2(119.1, 5.9), Vector3(123.2, 132, 9)]
const TOWER := [Vector3(140, 164, 9), Vector3(146.6, 149.6, 6.4), Vector2(151, 4), Vector2(155.4, 1.6), Vector3(160.2, 163.2, -0.6), Vector2(155.8, -3),
	Vector2(151.2, -5.4), Vector3(146.4, 149.4, -7.6), Vector2(150.6, -9.8), Vector3(158, 164, -12.6)]
const SLIDE := [Vector3(172, 188, 9), Vector2(189, 8.6), Vector2(203, 8.6), Vector3(207, 224, 9)]
const LOW := [Vector3(207, 224, 9), Vector2(225, 8), Vector2(229.4, 7.2), Vector2(233.8, 8), Vector3(238.2, 257, 9)]
const HIGH := [Vector3(207, 224, 9), Vector2(217.6, 6.2), Vector2(221.8, 3.8), Vector3(226.4, 229.4, 1), Vector3(229.4, 232.4, 1), Vector3(236, 239, 4.4), Vector3(238.2, 257, 9)]
const LAST := [Vector3(238.2, 257, 9), Vector2(258.4, 8.2), Vector2(261.6, 5.4), Vector2(266, 5.4), Vector2(269.4, 5.6), Vector3(274, 292, 9)]

var _wait := 0.0
var _land := INF


func _init() -> void:
	_day = 3
	_to = 9999.0


func _place() -> void:
	_wait = randf() * 2.5
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.zone = l.call("zone_at", _from)
	var y := 288.0
	for f in l.floors:
		if _from * T >= f.x0 and _from * T < f.x1:
			y = f.y
	l.player.position = Vector2(_from * T, y)
	if _from > 12.0 and _from < 330.0:
		_beat().on = true
		l._said["professor"] = true
	l._snap_camera()


func _beat() -> Clockwork:
	return l.get("clock")


func _arrived(x: float) -> bool:
	return x >= _to


func _doors(sign_text: String) -> Alley:
	for t in l.things:
		if t is Alley and t.sign_text == sign_text:
			return t
	return null


func _up_at(door: Alley, p: Jovana) -> void:
	var d := door.position.x - p.position.x
	_go(signf(d) if absf(d) > 9.0 else 0.0)
	_dodge(p)
	if absf(d) <= 9.0 and door.near:
		_press("move_up", Engine.get_physics_frames() % 10 == 5)


func _think(x: float) -> void:
	var p := l.player
	_wait -= get_physics_process_delta_time()
	if _wait > 0.0:
		return
	_rest -= 1
	_hold -= 1
	_press("jump", _hold > 0)
	if Engine.get_physics_frames() % 10 == 0:
		_press("move_up", false)
	if x < 44.0:
		if not _route(p, DESK):
			_run_right(p, x)
	elif x < 97.0:
		if not _route(p, SHELVES):
			_run_right(p, x)
	elif x < 135.0:
		if not _route(p, BOOKS):
			_up_at(_doors("UPPER FLOOR"), p)
	elif x < 170.0:
		if not _route(p, TOWER):
			for t in l.things:
				if t is Alley and t.sign_text == "GALLERY" and t.position.x < 170 * T:
					_up_at(t, p)
	elif x < 207.0:
		if not _route(p, SLIDE):
			_run_right(p, x)
	elif x < 296.0:
		_gallery(p, x)
	elif x < 328.0:
		_section(p)
	elif x > 456.0:
		_up_at(l.get("exit_door"), p)
	else:
		_run_right(p, x)


func _gallery(p: Jovana, x: float) -> void:
	var fetch: bool = _phone and not l.has_artifact and not l.get("carrying")
	if x < 238.2 or p.position.y < 8.5 * T and x < 242.0:
		_route(p, HIGH if fetch or l.get("carrying") else LOW)
	elif l.get("carrying"):
		_up_at(_doors("SECTION 13"), p)
	elif not _route(p, LAST):
		_up_at(_doors("MAIN HALL"), p)


func _section(p: Jovana) -> void:
	if l.has_artifact:
		for t in l.things:
			if t is Alley and t.sign_text == "GALLERY" and t.position.x > 300 * T:
				_up_at(t, p)
	elif l.get("carrying"):
		_up_at(l.get("place"), p)
	else:
		_go(1.0 if p.position.x < (l.get("austen") as Sprite2D).position.x + 14 else 0.0)


## Gde je sada ovaj deo putanje: x0, x1, y u pikselima, i da li na njega moze da se skoci.
func _spot(e: Variant) -> Dictionary:
	if e is Vector3:
		return {"x0": e.x * T, "x1": e.y * T, "y": e.z * T, "ready": true, "stay": INF}
	var c := _beat()
	for t in l.things:
		if t is PopBook and t.position.distance_to(e * T) < 4.0:
			return {"x0": t.position.x + 2, "x1": t.position.x + 94, "y": t.position.y, "ready": t.out and not t.leaving(), "stay": c.until_ring() + PopBook.GRACE if not t.leaving() else PopBook.GRACE - c.since_ring}
		if (t is Shelf or t is Cart) and (t._spots[0] as Vector2).distance_to(e * T) < 4.0:
			return {"x0": t.position.x + 2, "x1": t.position.x + 62, "y": t.position.y, "ready": not t.moving() and c.until_ring() > 0.7, "stay": INF}
	return {}


## Ide sa jednog mesta na drugo: stane na ivicu, saceka da sledece bude tu, pa skoci. Vraca false kad je stigla na poslednje.
func _route(p: Jovana, route: Array) -> bool:
	if not p.is_on_floor():
		if _land != INF:
			_go(signf(_land - p.position.x) if absf(_land - p.position.x) > 6.0 else 0.0)
		return true
	var at := -1
	for i in route.size():
		var s := _spot(route[i])
		if absf(p.position.y - s.y) < 7.0 and p.position.x > s.x0 - 10 and p.position.x < s.x1 + 10:
			at = i
	if at == route.size() - 1:
		_land = INF
		return false
	if at < 0:
		_land = INF
		_run_right(p, p.position.x / T)
		return true
	var here := _spot(route[at])
	var next := _spot(route[at + 1])
	var dir := signf((next.x0 + next.x1) / 2 - (here.x0 + here.x1) / 2)
	var edge: float = here.x1 - 3 if dir > 0 else here.x0 + 3
	if next.x0 < here.x1 and next.x1 > here.x0:             # sledece je iznad ovoga: sa strane
		edge = next.x0 - 26 if p.position.x < (next.x0 + next.x1) / 2 else next.x1 + 26
		dir = signf((next.x0 + next.x1) / 2 - edge)
	var d := edge - p.position.x
	_go(signf(d) if absf(d) > 7.0 else 0.0)
	_dodge(p)
	var gap: float = next.x0 - p.position.x if dir > 0 else p.position.x - next.x1
	var up: float = p.position.y - next.y
	if absf(d) < 16.0 and next.ready and next.stay > 1.35 and up < 108.0 and gap < (128.0 if up < 40.0 else 112.0):
		_land = next.x0 + 26 if dir > 0 else next.x1 - 26
		_rest = 0
		_jump(24)
		_go(dir)
	return true


## Preskoci budilnik i sacekaj da knjiga padne.
func _dodge(p: Jovana) -> void:
	if not p.is_on_floor():
		return
	for t in l.things:
		if t is FallBook:
			var d := (t.position.x - p.position.x) * _dir
			if (t.falling() or t.about_to_fall()) and d > 14.0 and d < 60.0 and t._home.y < p.position.y - 30.0:
				_go(0.0)
		elif t is Foe and t.beaten <= 0.0:
			var d := t.position.x - p.position.x
			if _book_above(p):
				continue
			if absf(d) < 66.0 and absf(t.position.y - p.position.y) < 50.0 and (d * _dir >= -6.0 or absf(d) < 40.0):
				_land = INF
				_jump(18)


func _book_above(p: Jovana) -> bool:
	for t in l.things:
		if t is FallBook and (t.falling() or t.about_to_fall()) and absf(t.position.x - p.position.x) < 90.0 and t.position.y < p.position.y - 50.0:
			return true
	return false


func _run_right(p: Jovana, x: float) -> void:
	super(p, x)
	_dodge(p)
