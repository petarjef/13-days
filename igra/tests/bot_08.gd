extends "res://tests/bot.gd"
## Bot za 8. dan. Isti argumenti kao bot.gd, a --nophone znaci da ne juri kravicu.

var _last := -1
var _leg := 0
var _route: Array = []
var _glide := false
var _leap := false              # skocila je sa ivice, dakle ide na sledece ostrvo


func _init() -> void:
	_day = 8
	_to = 9999.0


func _place() -> void:
	_last = -1
	_leg = 0
	if _from <= 0.0 or Progress.checkpoint:
		return
	var y := l.floor_y(_from * T, -900.0)
	while y == INF:
		_from += 0.5
		y = l.floor_y(_from * T, -900.0)
	l.player.position = Vector2(_from * T, y - 4)
	l.set("_floated", 9.0)
	l._said["professor"] = true
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to and x < 380.0


## Mesta na kojima moze da stoji: x0, x1, y, mek ili ne.
func _stops() -> Array:
	var out := []
	for f in l.floors:
		if f.x0 < 380.0 * T:
			out.append([f.x0, f.x1, f.y, false])
	for t in l.things:
		if t is SoftCloud and not (t.position.y < -3.0 * T and t.position.x > 172.0 * T and t.position.x < 202.0 * T):
			out.append([t.position.x - t.width / 2 + 6, t.position.x + t.width / 2 - 6, t._y, true])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return out


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	_glide = false
	if _phone and not l.has_artifact and x > 171.0 and x < 205.0:
		_chase_cow(p)
	else:
		_travel_stops(p)
	_press("jump", _hold > 0 or _glide)


func _travel_stops(p: Jovana) -> void:
	var stops := _stops()
	var here := -1
	for i in stops.size():
		if p.position.x > stops[i][0] - 14.0 and p.position.x < stops[i][1] + 14.0 and absf(stops[i][2] - p.position.y) < (40.0 if stops[i][3] else 6.0):
			here = i
	if p.is_on_floor() and here >= 0:
		_last = here
	elif p.velocity.y < -700.0:                     # ovca je odbacila: krece se dalje sa njenog oblaka
		for i in stops.size():
			if p.position.x > stops[i][0] and p.position.x < stops[i][1] and stops[i][2] > p.position.y and stops[i][2] < p.position.y + 120.0:
				_last = maxi(_last, i)
				_leap = true
	if _last < 0:
		_go(1.0)
		return
	var goal: Array = stops[mini(_last + 1, stops.size() - 1)]
	if p.is_on_floor():
		_ground_move(p, stops, goal)
	elif not _leap and p.position.x < stops[_last][1] - 8.0 and p.position.y < stops[_last][2] + 4.0:
		_go(1.0 if p.position.x < stops[_last][1] - 60.0 else 0.0)      # preskocila je ljutka: prvo sleti
	else:
		_air_move(p, goal)


func _ground_move(p: Jovana, stops: Array, goal: Array) -> void:
	_go(1.0)
	_leap = false
	var edge: float = stops[_last][1]
	var soft: bool = stops[_last][3]
	for t in l.things:
		if t is Grump and t.beaten <= 0.0 and absf(t.position.y - p.position.y) < 50.0:
			var d: float = t.position.x - p.position.x
			var c := fmod(t._clock, Grump.CALM + Grump.SPARK)
			if d > -24.0 and d < 120.0:
				if c > Grump.CALM - 0.75:
					_go(-1.0 if d < 90.0 and p.position.x > stops[_last][0] + 20.0 else 0.0)
				elif d < 64.0:
					_jump(14)
				return
		if t is Bolt and not soft:
			var d: float = t.position.x - p.position.x
			if d > 14.0 and d < 56.0 and t.low >= p.position.y - 4.0:
				if t.striking() or t._clock + 0.62 > t.period - Bolt.STRIKE:
					_go(-1.0 if d < 30.0 else 0.0)
					return
	if goal[2] < p.position.y - 110.0:
		for t in l.things:
			if t is Sheep and absf(t._y - p.position.y) < 8.0 and t._x > stops[_last][0] and t._x < stops[_last][1]:
				var d: float = t.position.x - p.position.x
				_go(signf(d) if absf(d) > 6.0 else 0.0)
				if absf(d) < 46.0:
					_leap = true
					_jump(18)
				return
	if edge - p.position.x < 16.0:
		for t in l.things:                          # u letu kroz munje: krene kad ce proci izmedju udara
			if t is Bolt and t.position.x > edge and t.position.x < goal[0]:
				var at: float = (t.position.x - p.position.x - 78.0) / 350.0 + 0.39
				var c := fmod(t._clock + at, t.period)
				if c > t.period - Bolt.STRIKE - 0.16 or c < 0.12:
					_go(0.0)
					return
		_leap = true
		_jump(24)


func _air_move(p: Jovana, goal: Array) -> void:
	var up: Draft = null
	for t in l.things:
		if t is Draft and t.push.y < 0.0 and t.position.x > p.position.x - 80.0 and t.position.x < goal[0] and p.position.x < goal[0] and t.area.position.y < goal[2]:
			up = t
	if up and p.position.y > goal[2] - 6.0:
		var d := up.position.x - p.position.x
		_go(signf(d) if absf(d) > 10.0 else 0.0)
		_glide = p.velocity.y > 0.0 or p.gliding
		return
	for t in l.things:
		if t is Sheep and p.velocity.y > -100.0 and goal[2] < t._y - 110.0 and absf(t.position.x - p.position.x) < 60.0 and p.position.y < t.position.y - 20.0:
			var d: float = t.position.x - p.position.x
			_go(signf(d) if absf(d) > 4.0 else 0.0)
			return
	if p.position.y > goal[2] + 10.0 and p.velocity.y > 0.0 and _last >= 0:
		var back: Array = _stops()[_last]          # promasila je ovcu: nazad na isti oblak
		if p.position.y < back[2] + 4.0 and p.position.x < back[1] + 60.0:
			_go(-1.0 if p.position.x > back[1] - 40.0 else 0.0)
			return
	if p.position.x < goal[0] + 16.0:
		_go(1.0)
		_glide = p.velocity.y > 0.0 or p.gliding
	elif p.position.x > goal[1] - 16.0:
		_go(-1.0)
		_glide = true
	else:
		_go(1.0 if goal[1] - p.position.x > 60.0 else 0.0)


## Za kravicom: [x, red, vrsta] s, stub, mek oblak. Redom kojim je vetar nosi.
const COW := [[197.7, -6.5, "up"], [191.9, -5.4, "soft"], [187.2, -5.4, "soft"], [182.4, -5.4, "soft"], [175.1, -13.6, "up"], [181.6, -12.4, "soft"], [186.4, -12.4, "soft"], [191.2, -12.4, "soft"], [196.0, -12.4, "soft"], [201.0, -10.0, "soft"]]


func _chase_cow(p: Jovana) -> void:
	var c: Cow = l.get("cow")
	var x := p.position.x / T
	var row := p.position.y / T
	if c.state != "fly":
		_leg = 0
		var d := 187.0 - x
		_go(signf(d) if absf(d) > 0.3 else 0.0)
		return
	if p.is_on_floor() and row > 1.0 and _leg > 0 and x < 194.0:
		_leg = 0
	var g: Array = COW[mini(_leg, COW.size() - 1)]
	var d: float = g[0] - x
	_go(signf(d) if absf(d) > 0.4 else 0.0)
	if g[2] == "up":
		if p.is_on_floor():
			if absf(d) < 3.4:
				_jump(24)
		else:
			_glide = p.velocity.y > 0.0 or p.gliding
			if absf(d) < 2.0 and row < g[1] + 0.3:
				_leg += 1
	else:
		if p.is_on_floor():
			if absf(d) < 1.2 and absf(row - g[1]) < 1.2:
				_leg += 1
			else:
				_jump(20)
		else:
			_glide = absf(d) > 0.9 and (p.velocity.y > 0.0 or p.gliding)
