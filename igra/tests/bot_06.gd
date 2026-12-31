extends "res://tests/bot.gd"
## Bot za 6. dan. Isti argumenti kao bot.gd, a --nophone znaci da ne skuplja sazvezdje.

var _tap := 0


func _init() -> void:
	_day = 6
	_to = 9999.0


func _place() -> void:
	if _from <= 0.0 or Progress.checkpoint:
		return
	var y := l.floor_y(_from * T, -400.0)
	while y == INF:                                 # iznad ulice: prvi krov desno
		_from += 0.5
		y = l.floor_y(_from * T, -400.0)
	l.player.position = Vector2(_from * T, y - 4)
	l.set("has_specs", true)
	l.set("_used", 9)
	for k: String in ["professor", "blind"]:
		l._said[k] = true
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to


func _wear(on: bool) -> void:
	if l.get("has_specs") and l.get("specs") != on and _tap <= 0:
		_press("move_up", true)
		_tap = 6


## Sve na cemu moze da stoji, s leva na desno: x0, x1, y, naocare (0 svejedno, 1 da, -1 ne).
func _stops() -> Array:
	var out := []
	for f in l.floors:
		out.append([f.x0, f.x1, f.y, 0])
	for t in l.things:
		if t is Glimpse and not (t.position.x > 190.0 * T and t.position.x < 203.0 * T):
			out.append([t.position.x - t.width / 2, t.position.x + t.width / 2, t.position.y, 1 if t.needs else -1])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return out


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	_tap -= 1
	_press("jump", _hold > 0)
	if _tap < 3:
		_press("move_up", false)
	if l.get("_scene") == "boss":
		_owl_fight(p)
		return
	if p.hang:
		_go(0.0)
		for t in l.things:
			if t is Bat and t.beaten <= 0.0:
				var d: float = t.position.x - p.position.x
				if d > 0.0 and d < p.hang.speed * 0.30 + 24.0 and p.hang.grip.x < p.hang.b.x - 70.0:
					_jump(20)
		return
	var map: StarMap = l.get("star_map")
	if _phone and not l.has_artifact and x > 189.0 and x < 206.0:
		if map.done:
			_go(signf(l.STARS.x * T - p.position.x) if absf(l.STARS.x * T - p.position.x) > 12.0 else 0.0)
			return
		_stars(p, map)
		return
	for t in l.things:                              # sajla polazi sa ovog krova
		if t is Cable and t.a.x > p.position.x - 70.0 and t.a.x < p.position.x + 200.0:
			if p.is_on_floor() and t.a.y > p.position.y - 200.0 and p.position.x > t.a.x - 30.0:
				_go(1.0)
				_jump(24)
				return
			if not p.is_on_floor() and p.position.x > t.a.x - 60.0:
				_go(1.0)
				return
	_travel_stops(p)


func _travel_stops(p: Jovana) -> void:
	var stops := _stops()
	var here := -1
	for i in stops.size():
		if p.position.x > stops[i][0] - 12.0 and p.position.x < stops[i][1] + 12.0 and absf(stops[i][2] - p.position.y) < 6.0:
			here = i
	if p.is_on_floor() and here >= 0:
		_last = here
	if _last < 0:
		_go(1.0)
		return
	var goal: Array = stops[mini(_last + 1, stops.size() - 1)]
	if p.is_on_floor():
		var edge: float = stops[_last][1] if here >= 0 else p.position.x
		var foe := false
		for t in l.things:
			if t is Bat and t.beaten <= 0.0:
				var d: float = t.position.x - p.position.x
				if d > -10.0 and d < 70.0 and absf(t.position.y - p.position.y + 20.0) < 50.0:
					foe = true
		if edge - p.position.x < 18.0:
			if goal[3] == 1 and not _dark(p):
				_go(0.0)                            # ceka da reflektor prodje
				if stops[_last][3] == 0:
					_wear(false)
				return
			_go(1.0)
			_jump(24)
		else:
			_go(1.0)
			if stops[_last][3] == 0 and _lit_soon(p):
				_wear(false)
			if foe or p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24, 0)):
				_jump(24 if p.position.x > 68.0 * T and p.position.x < 70.0 * T else 18)
	else:
		if goal[3] != 0 and (p.velocity.y > -250.0 or p.position.x > stops[_last][1] + 10.0):
			_wear(goal[3] == 1)
		var a := clampf(p.position.x, goal[0] + 14.0, goal[1] - 14.0)
		if p.position.x < goal[0] + 14.0:
			_go(1.0)
		elif p.position.x > goal[1] - 14.0:
			_go(-1.0)
		else:
			_go(0.0 if absf(a - p.position.x) < 2.0 and goal[3] != 0 else 1.0)


var _last := -1


## Moze li sa naocarima preko sledecih platformi a da je reflektor ne uhvati.
func _dark(p: Jovana) -> bool:
	for t in l.things:
		if t is Beam and t.on and absf(t.position.x - p.position.x) < 460.0:
			var was: float = t.angle
			var bad := 0.0
			for i in 26:
				var s := i * 0.1
				var k := 0.5 - 0.5 * cos((t._time + s) * TAU / t.period)
				t.angle = lerpf(t.from, t.to, k)
				if t.hits(p.position + Vector2(minf(200.0 * s, 230.0), -60)) or t.hits(p.position + Vector2(minf(200.0 * s, 230.0), -20)):
					bad += 0.1
			t.angle = was
			if bad > 0.15:
				return false
	return true


func _lit_soon(p: Jovana) -> bool:
	for t in l.things:
		if t is Beam and t.on and absf(t.position.x - p.position.x) < 460.0:
			return true
	return false


## Sazvezdje: za svaku zvezdu gde stoji i da li skace. Nivoi: 8 krov, 5.4 leva i desna, 3.4 gornja.
func _stars(p: Jovana, map: StarMap) -> void:
	_wear(true)
	var x := p.position.x / T
	var plan: Array = [[193.6, 8.0], [192.9, 5.4], [195.35, 3.4], [197.75, 3.4], [200.3, 5.4], [199.6, 5.4], [196.6, 3.4]][map.next]
	var row := p.position.y / T
	var d: float = plan[0] - x
	if not p.is_on_floor():
		if map.next in [3, 6] or absf(row - plan[1]) < 3.0:
			_go(signf(d) if absf(d) > 0.12 else 0.0)
		return
	if absf(row - plan[1]) < 0.3:
		if absf(d) > 0.14:
			_go(signf(d))
			if plan[1] < 6.0 and not _platform_under(p.position.x + signf(d) * 12.0, p.position.y):
				_jump(20)
		else:
			_go(0.0)
			_jump(18)
	elif row > 7.0:                                 # sa krova kroz bocnu platformu
		var up := 193.2 if plan[0] < 197.0 else 200.0
		_go(signf(up - x) if absf(up - x) > 0.3 else 0.0)
		if absf(up - x) < 0.3:
			_jump(20)
	elif plan[1] < 4.0:                             # sa bocne na gornju
		_go(signf(196.6 - x))
		_jump(20)
	else:                                           # sa gornje na bocnu
		_go(signf(d))
		if not _platform_under(p.position.x + signf(d) * 12.0, p.position.y):
			_jump(8)


func _owl_fight(p: Jovana) -> void:
	var o: Owl = l.get("owl")
	var mid := (o.left + o.right) / 2
	_wear(o.state == "fly" and _dark(p))
	if o.state == "fly":
		var d: float = (p.position.x - o.birds[o.real]) * o.dir
		if p.is_on_floor():
			_go(0.0)
			if d > 0.0 and d < o._speed() * 0.60:
				_jump(26)
		else:
			var e: float = o.birds[o.real] - p.position.x
			_go(signf(e) if absf(e) > 14.0 and p.velocity.y > 0.0 else 0.0)
	else:
		var e := mid - p.position.x
		_go(signf(e) if absf(e) > 12.0 else 0.0)
