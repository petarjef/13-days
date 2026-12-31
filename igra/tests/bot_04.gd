extends "res://tests/bot.gd"
## Bot za 4. dan. Isti argumenti kao bot.gd, a --nophone znaci da ne nosi kiflu gladnom golubu.

## Putanje: Vector3 je obican pod (polje od, polje do, red), a Vector2 lokvanj ili ljuljaska (levi kraj ili osa).
const START := [Vector3(0, 14, 9), Vector3(14, 16, 4), Vector3(16, 22, 9), Vector3(27.6, 49, 9), Vector3(49, 51, 7), Vector3(52, 59, 6.6), Vector3(59, 74, 9), Vector3(80.2, 90, 9),
	Vector2(94.6, 122), Vector2(101.5, 122), Vector2(108.4, 122), Vector3(112.4, 126.4, 9)]
const TREES := [Vector3(112.4, 169, 9), Vector3(127.6, 130.5, 4.5), Vector3(134.8, 137.7, 0.4), Vector3(127.8, 130.7, -3.7), Vector3(134.7, 140.1, -7), Vector3(144.7, 149.1, -6.2),
	Vector3(154.1, 157.5, -7.4), Vector3(161.9, 166.3, -6), Vector3(169, 171, -4), Vector3(171, 192, 9)]
const POND := [Vector3(171, 192, 9), Vector2(193, 0), Vector2(197.8, 0), Vector2(202.4, 0), Vector3(206.4, 211.6, 9)]
const POND2 := [Vector3(206.4, 211.6, 9), Vector2(213.4, 0), Vector2(218, 0), Vector2(222.6, 0), Vector3(226.6, 247, 9), Vector3(253, 262, 7.4), Vector3(262, 274, 9)]
const NEST := [Vector3(206.4, 211.6, 9), Vector3(207, 209.9, 4.6), Vector3(212.6, 215.5, 0.6), Vector3(204.7, 210.1, -3.4)]
const HOME := [Vector3(206.4, 211.6, 9), Vector2(202.4, 0), Vector2(197.8, 0), Vector2(193, 0), Vector3(171, 192, 9)]

var _wait := 0.0
var _land := INF
var _land_y := 0.0
var _second := false
var _cool := 0
var _swing: Swing               # na koju ljuljasku leti


func _init() -> void:
	_day = 4
	_to = 9999.0


func _place() -> void:
	_wait = randf() * 1.5
	if _from <= 0.0 or Progress.checkpoint:
		return
	var y := 288.0
	for f in l.floors:
		if _from * T >= f.x0 and _from * T < f.x1:
			y = f.y
	l.player.position = Vector2(_from * T, y)
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to


func _why() -> String:
	for t in l.things:
		if t is Nut and t.position.distance_to(l.player.position + Vector2(0, -28)) < 60:
			return "kesten"
	return super()


func _think(x: float) -> void:
	var p := l.player
	_wait -= get_physics_process_delta_time()
	if _wait > 0.0:
		return
	_rest -= 1
	_hold -= 1
	_press("jump", _hold > 0)
	if not p.is_on_floor():
		_fly(p)
		return
	_second = false
	_swing = null
	_land = p.position.x + 40.0 * _dir
	_land_y = p.position.y + 40.0
	if x < 124.0 and _route(p, START):
		return
	if x < 171.0:
		if not _route(p, TREES):
			_run_right(p, x)
	elif x > 262.0:
		_boat(p, x)
	else:
		_pond(p, x)


func _pond(p: Jovana, x: float) -> void:
	var little: Little = l.get("little")
	var hungry: bool = _phone and not l.has_artifact and is_instance_valid(little) and little.state == "sit"
	var busy: bool = _phone and not l.has_artifact and is_instance_valid(little) and little.state != "sit" and little.state != "sad"
	if busy:                                        # ceka kutiju, pa stane na nju
		var box := little.box_at.x
		_go(signf(box - p.position.x) if (l.get("box_art") as Sprite2D).visible and absf(box - p.position.x) > 8.0 else 0.0)
	elif hungry and l.get("carrying"):
		if p.position.y < 8.0 * T:
			_land = 211.0 * T                       # sidje sa desne strane krosnje pravo na ostrvo
			_land_y = 288.0
			_go(1.0 if x < 211.0 else -1.0)
		elif x < 192.0:
			_go(signf(little.position.x + 40 - p.position.x))
		else:
			_route(p, HOME)
	elif hungry and x > 206.0 and x < 216.0:
		if _route(p, NEST):
			return
		var r: Sprite2D = l.get("roll")
		_go(signf(r.position.x - p.position.x) if r.visible and absf(r.position.x - p.position.x) > 6.0 else 0.0)
	elif x < 206.6:
		_route(p, POND)
	elif not _route(p, POND2):
		_go(1.0)


## Camac: stoji malo iza sredine, preskace labudove i mostove, a golubove gazi ako moze.
func _boat(p: Jovana, x: float) -> void:
	var b: Boat = l.get("boat")
	if b.arrived() or x < 274.0:
		_go(1.0)
		if l.floor_y(p.position.x + 24.0, p.position.y) == INF and not _platform_under(p.position.x + 24.0, p.position.y) or x > 273.4 and x < 275.0 or x > 365.2 and x < 366.2:
			_land = p.position.x + 90.0
			_land_y = p.position.y - 8.0
			_jump(14)
		return
	var on := b.aboard(p)
	var want := b.position.x + (-10.0 if on else 40.0)
	_go(signf(want - p.position.x) if absf(want - p.position.x) > 12.0 else 0.0)
	for t in l.things:
		if t is Swan and t.beaten <= 0.0:
			var d := t.position.x - p.position.x
			if d > -10.0 and d < 74.0 + b.speed * 0.2:
				_land = p.position.x + 120.0
				_land_y = p.position.y
				_go(1.0)
				_jump(20)
	for bx: float in l.get("BRIDGES"):
		var d := bx * T - p.position.x
		if on and d > 0.0 and d < 70.0:
			_land = bx * T + 34.0
			_land_y = 218.0
			_go(1.0)
			_jump(24)
	if not on:                                      # na mostu: ka desnoj ivici, pa kad camac izadje, u njega
		var edge := 0.0
		for bx: float in l.get("BRIDGES"):
			if p.position.x > bx * T - 10.0 and p.position.x < bx * T + 236.0:
				edge = bx * T + 206.0
		var clear := b.position.x + 70.0 > edge + 40.0
		_go(1.0 if p.position.x < edge or clear else 0.0)
		if clear:
			_land = b.position.x + 70.0
			_land_y = b.position.y - 20.0
		for t in l.things:
			if t is Goose and t.beaten <= 0.0 and absf(t.position.y - p.position.y) < 20.0 and absf(t.position.x - p.position.x) < 82.0:
				_land = p.position.x + 130.0 * _dir
				_land_y = p.position.y
				_jump(20)


func _spot(e: Variant) -> Dictionary:
	if e is Vector3:
		return {"x0": e.x * T, "x1": e.y * T, "y": e.z * T, "ok": true}
	for t in l.things:
		if t is Swing and absf(t.position.x - e.x * T) < 4.0:
			var s: Vector2 = t.at(0.0)
			var next: Vector2 = t.at(0.85)
			return {"x0": s.x - 34, "x1": s.x + 34, "y": s.y, "ok": true, "next": next, "swing": t}
		if t is Lily and absf(t.position.x - 40 - e.x * T) < 4.0:
			return {"x0": t.position.x - 36, "x1": t.position.x + 36, "y": t.position.y, "ok": t.floats()}
	return {}


## Vraca false kad stoji na poslednjem delu putanje.
func _route(p: Jovana, route: Array) -> bool:
	var at := -1
	for i in route.size():
		var s := _spot(route[i])
		if absf(p.position.y - s.y) < 9.0 and p.position.x > s.x0 - 11 and p.position.x < s.x1 + 11:
			at = i
	if at == route.size() - 1:
		return false
	if at < 0:
		_run_right(p, p.position.x / T)
		return true
	var here := _spot(route[at])
	var next := _spot(route[at + 1])
	if next.has("next"):                            # ljuljaska: gleda gde ce biti kad doskoci
		next.x0 = next.next.x - 34
		next.x1 = next.next.x + 34
		next.y = next.next.y
	var mid_n: float = (next.x0 + next.x1) / 2
	var mid_h: float = (here.x0 + here.x1) / 2
	var dir := signf(mid_n - mid_h)
	var edge: float = here.x1 - 6 if dir > 0 else here.x0 + 6
	if next.y < here.y - 14.0 and next.x0 < here.x1 and next.x1 > here.x0:   # sledece je iznad: sa strane
		edge = next.x0 - 30 if p.position.x < mid_n else next.x1 + 30
		if edge < here.x0 or edge > here.x1:
			edge = next.x1 + 30 if edge < here.x0 else next.x0 - 30
		dir = signf(mid_n - edge)
	elif next.y >= here.y - 14.0 and absf(next.x0 - here.x1) < 12.0 and dir > 0:   # samo sidje
		_go(1.0)
		_foes(p)
		return true
	var d := edge - p.position.x
	_go(signf(d) if absf(d) > 8.0 else 0.0)
	_foes(p)
	var gap: float = next.x0 - p.position.x if dir > 0 else p.position.x - next.x1
	if absf(d) < 18.0 and next.ok and gap < (150.0 if next.has("next") else 205.0):
		_swing = next.get("swing")
		_land = next.x0 + 20 if dir > 0 else next.x1 - 20
		if next.has("next"):
			_land = mid_n
		_land_y = next.y
		_rest = 0
		_jump(24)
		_go(dir)
	return true


## U vazduhu: ide ka mestu doskoka, a drugi skok trosi kad vidi da ovim nece stici.
func _fly(p: Jovana) -> void:
	if _second:
		_second = false
		_rest = 0
		_jump(20)
		_press("jump", true)
		_cool = 5                                   # igra pritisak vidi tek u sledecem koraku
		return
	_cool -= 1
	if _cool > 0:
		return
	if _land == INF:
		return
	if _swing:                                      # ljuljaska se pomera dok leti: gadja gde ce biti
		var fall := sqrt(maxf(_swing.seat.y - p.position.y, 0.0) * 2.0 / 2800.0) + maxf(-p.velocity.y, 0.0) / 1578.0
		var spot := _swing.at(clampf(fall, 0.0, 0.6))
		_land = spot.x
		_land_y = spot.y
	var d := _land - p.position.x
	_go(signf(d) if absf(d) > 7.0 else 0.0)
	if p.velocity.y < -40.0 or p._air <= 0:
		return
	var drop := _land_y - p.position.y
	var t := sqrt(maxf(drop, 0.0) * 2.0 / 2800.0) + maxf(drop - 60.0, 0.0) * 0.0006
	if drop < 6.0 or absf(d) - 24.0 > t * 200.0:
		_press("jump", false)                       # pusti, pa u sledecem koraku opet pritisne
		_hold = 0
		_second = true


func _foes(p: Jovana) -> void:
	for t in l.things:
		if t is Foe and not t is Pigeon and t.beaten <= 0.0:
			var d := t.position.x - p.position.x
			var near := 96.0 if t is Goose and t.state == "run" else 74.0
			if absf(d) < near and absf(t.position.y - p.position.y) < 40.0 and (d * _dir >= -6.0 or absf(d) < 50.0):
				_land = t.position.x + (0.0 if t is Squirrel else 60.0 * _dir)
				_land_y = p.position.y
				_rest = 0
				_jump(18)
		elif t is Nut and t.position.distance_to(p.position + Vector2(0, -28)) < 70.0:
			_jump(14)


func _run_right(p: Jovana, x: float) -> void:
	_land = INF
	_go(1.0)
	if p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24, 0)):
		_land = p.position.x + 120.0
		_land_y = p.position.y - 160.0
		_jump(24)
	_foes(p)
