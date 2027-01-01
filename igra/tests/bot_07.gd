extends "res://tests/bot.gd"
## Bot za 7. dan. Isti argumenti kao bot.gd, a --nophone znaci da ne bira kafu na traci.

## Penjanje: red na kome stoji, odakle skace, gde sleti, koliko drzi skok.
const STEPS: Array = [
	[9.0, 14.0, 17.0, 20], [2.0, 29.6, 32.4, 0], [9.0, 51.5, 51.5, 24], [6.2, 52.6, 55.5, 24], [3.3, 57.0, 60.2, 24], [0.4, 59.2, 56.0, 24],
	[-2.6, 50.3, 48.3, 22], [-10.0, 61.8, 63.7, 22], [-17.6, 48.7, 48.7, 26], [-20.8, 49.8, 53.0, 24], [-23.8, 52.0, 49.0, 24], [-26.6, 49.8, 52.6, 24],
	[-29.4, 53.2, 55.4, 22], [-50.0, 52.3, 55.0, 24], [-52.8, 54.3, 51.0, 24], [-55.6, 52.0, 55.2, 24], [-58.4, 56.4, 60.0, 24], [-61.2, 59.0, 56.0, 24],
	[-64.1, 56.8, 60.4, 24], [-66.9, 61.6, 65.4, 24]]
## Posle solje: x solje i kuda da skrene kad poleti.
const FLIGHTS: Dictionary = {17.0: [21.4, 1.4], 48.3: [52.8, -9.0], 63.7: [59.6, -16.6], 55.4: [51.4, -50.6]}

var _aim := INF
var _fly: Array = []
var _stuck := 0                 # koliko koraka vec ceka ispred saka


func _init() -> void:
	_day = 7
	_to = 9999.0


func _place() -> void:
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.zone = l.zone_at(_from)
	l._scene = "film" if _from >= 138.0 else "lobby" if _from >= 110.0 else "cafe"
	if _from >= 110.0:
		l.flood.gone = true
		l._said["leave"] = true
		l.petar = l.add_thing(Petar.new((_from - 1.5) * T))
	var y := l.floor_y(_from * T, -400.0)
	l.player.position = Vector2(_from * T, y - 4)
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	_press("jump", _hold > 0)
	match l.get("_scene"):
		"cafe", "tower":
			_climb(p, x)
		"top":
			_upstairs(p, x)
		"lobby":
			_go(1.0)
		"film":
			_film(p, x)
		"boss":
			_shadow(p)
		_:
			_go(0.0)


func _steer(p: Jovana, to: float) -> void:
	var d := to * T - p.position.x
	_go(signf(d) if absf(d) > 5.0 else 0.0)


func _climb(p: Jovana, x: float) -> void:
	var row := p.position.y / T
	for t in l.things:
		if t is SteamCup and t.holds(p):
			for k: float in FLIGHTS:
				if absf(t.position.x / T - k) < 1.0:
					_fly = [k, FLIGHTS[k]]
			_go(0.0)
			return
	if not p.is_on_floor():
		if not _fly.is_empty():
			_steer(p, _fly[1][0] if row < _fly[1][1] + 0.6 or _fly[0] == 17.0 and row < 4.0 else _fly[0])
		elif _aim != INF:
			_steer(p, _aim)
		else:
			_go(1.0)
		return
	_fly = []
	_aim = INF
	for s: Array in STEPS:
		if absf(s[0] - row) > 0.2 or s[0] == 9.0 and x > 18.0 and s[1] < 18.0:
			continue
		var d: float = s[1] - x
		var dir := signf(d)
		if absf(d) < 0.22 or s[0] == 9.0 and s[1] < 18.0 and x > s[1]:
			if _bean_near(p, s[2]):
				_go(0.0)
				return
			_aim = s[2]
			_steer(p, _aim)
			if s[3] > 0:
				_jump(s[3])
			return
		if not _safe(p, dir):
			_go(0.0 if _safe(p, 0.0) else -dir)
			return
		_go(dir)
		if s[0] == 2.0 and x > 29.0:
			_aim = s[2]
		for t in l.things:                          # kocka secera ispred: preko nje ili na nju
			if t is Sugar and t.beaten <= 0.0 and absf(t.position.y - p.position.y) < 20.0:
				var e: float = (t.position.x - p.position.x) * dir
				if e > 0.0 and e < 62.0:
					_aim = x + dir * 2.4
					_jump(14)
		if p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(dir * 24, 0)):
			_aim = x + dir * 3.6
			_jump(26)
		return
	_go(1.0)


## Da li je u narednih pola sekunde bezbedno da ide u smeru dir (kapi i sake).
func _safe(p: Jovana, dir: float, seconds := 0.55) -> bool:
	for t in l.things:
		if absf(t.position.x - p.position.x) > 200.0:
			continue
		for i in int(seconds * 30.0):
			var s := i / 30.0
			var r := p.rect()
			r.position.x += dir * 200.0 * s
			r = r.grow_individual(5, 5, 5, 0)
			if t is Drip:
				var y: float = t.drop_y(fposmod(t._t + s, t.period))
				if y != INF and Rect2(t.position.x - 4, y - 12, 8, 14).intersects(r):
					return false
			elif t is Jaw:
				var h: float = t.tall * t.out(t._t + s)
				if h > 12.0 and Rect2(t.position.x - 17, t.position.y - h, 34, h).intersects(r):
					return false
	return true


func _bean_near(p: Jovana, to: float) -> bool:
	for t in l.things:
		if t is Bean and t.beaten <= 0.0:
			var a := minf(p.position.x, to * T) - 26.0
			var b := maxf(p.position.x, to * T) + 26.0
			var dy: float = p.position.y - t.position.y
			if t.position.x > a and t.position.x < b and dy > -30.0 and dy < 260.0:
				return true
	return false


func _upstairs(p: Jovana, x: float) -> void:
	var belt: NameBelt = l.get("belt")
	if not _phone or l.has_artifact or not belt.on and not l.get("_latte"):
		_go(1.0)
		return
	if l.get("_latte"):
		_steer(p, (l.get("_latte").position.x + 17.0) / T)
		return
	_steer(p, 82.0)
	if absf(x - 82.0) < 0.3 and p.is_on_floor():
		var c := belt.position.x + belt.at(NameBelt.RIGHT) - NameBelt.SPEED * 0.13
		if absf(c - p.position.x) < 8.0 and belt.at(NameBelt.RIGHT) > 20.0:
			_jump(20)


func _on(p: Jovana) -> Puppet:
	for t in l.things:
		if t is Puppet and t.carries(p):
			return t
	return null


func _film(p: Jovana, x: float) -> void:
	if l.get("_clock") < 3.0 and x < 150.0:
		_go(0.0)
		return
	var ride := _on(p)
	if ride:
		_steer(p, ride.position.x / T)
		if absf(ride.position.x - ride.b.x) < 4.0 and absf(ride.position.y - ride.b.y) < 4.0:
			_aim = 0.0
			for f in l.floors:
				if f.x0 > ride.b.x and (_aim == 0.0 or f.x0 / T + 1.0 < _aim):
					_aim = f.x0 / T + 1.0
			_go(1.0)
			_jump(24)
			return
		if not _safe(p, 0.5, 0.45):                 # saka iz rupe: preskoci je
			_jump(24)
			_aim = -1.0
		return
	if not p.is_on_floor():
		if _aim == -1.0:                            # iznad ptice: sleti nazad na nju
			var best: Puppet = null
			for t in l.things:
				if t is Puppet and (not best or absf(t.position.x - p.position.x) < absf(best.position.x - p.position.x)):
					best = t
			_steer(p, best.position.x / T + 0.2)
		elif _aim == -2.0:
			for t in l.things:
				if t is Puppet and t.position.x > p.position.x - 60.0 and absf(t.position.x - p.position.x) < 170.0:
					_steer(p, t.position.x / T)
		else:
			_go(1.0)
		return
	var edge := INF
	for f in l.floors:
		if p.position.x > f.x0 - 10.0 and p.position.x < f.x1 + 10.0 and absf(f.y - p.position.y) < 6.0:
			edge = f.x1
	if edge - p.position.x < 16.0 and x < 203.0:
		_go(0.0)
		for t in l.things:
			if t is Puppet and t.a.x > edge and t.a.x < edge + 160.0 and t.position.distance_to(t.a) < 14.0 and t._dir > 0.0:
				_go(1.0)
				_aim = -2.0
				_jump(18)
		return
	# ako dugo nema trenutka za obe sake odjednom, prodje prvu i saceka izmedju njih, kao covek
	if not _safe(p, 1.0, 0.55 if _stuck < 180 else 0.36):
		_stuck += 1
		_go(0.0 if _safe(p, 0.0) else -1.0)
		return
	if p.position.x > 176.6 * T:
		_stuck = 0
	_go(1.0)


func _shadow(p: Jovana) -> void:
	var s: ShadowProf = l.get("prof")
	var side := -1.0 if p.position.x < s.position.x else 1.0
	match s.state:
		"aim":
			_steer(p, (s.position.x + side * 100.0) / T)
		"hold", "slam":
			var away := signf(p.position.x - s.hand.x)
			_go(away if away != 0.0 and absf(p.position.x - s.hand.x) > 6.0 else side)
		"down", "lift":
			if s.aboard(p):
				_steer(p, s.hand.x / T)
			else:
				_steer(p, s.hand.x / T)
				if p.is_on_floor() and absf(p.position.x - s.hand.x) < 90.0:
					_jump(20)
		"top":
			if s.aboard(p):
				_go(signf(s.position.x - p.position.x))
				_jump(26)
			else:
				_steer(p, s.position.x / T)
		_:
			_go(0.0)
