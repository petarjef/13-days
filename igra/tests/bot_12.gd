extends "res://tests/bot.gd"
## Bot za 12. dan: sala, skica, akvarel, Damina slika i Profesorov portret. --nophone: ne pomaze Dami.

## Putanja kroz Daminu sliku, levo pa desno: [polje, red].
const OIL := [[409.0, 9.0], [404.6, 7.5], [408.0, 5.5], [411.8, 4.1], [417.5, 9.0], [431.0, 9.0], [435.4, 7.5], [432.0, 5.5], [428.2, 4.1], [420.0, 9.0]]

var _want := INF
var _step := 0


func _init() -> void:
	_day = 12
	_to = 9999.0


func _place() -> void:
	_step = 0
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.player.position = Vector2(_from * T, 9 * T)
	l.zone = l.zone_at(_from)
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to


func _physics_process(delta: float) -> void:
	super(delta)
	if not l or not is_instance_valid(l) or l.player.dead:
		return
	var z: PortraitPuzzle = l.get("puzzle")
	if z and is_instance_valid(z) and not z.done:
		_since = _time
		var beat := Engine.get_physics_frames() % 12
		_press("jump", beat < 3 and z.turns[z.at] != 0)
		_press("move_right", beat >= 6 and beat < 9 and z.turns[z.at] == 0)


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	if Engine.get_physics_frames() % 10 == 0:
		_press("move_up", false)
	match l._room():
		"hall":
			_step = 0
			if l.get("_scene") == "boss":
				_fight(p)
			else:
				_hall(p, x)
		"sketch":
			_go(1.0)
			if not p.is_on_floor() and _bounced(p):
				_go(0.0)
			_edge_jump(p)
			_stomp(p)
		"water":
			_wet(p)
		"oil":
			_crack(p)
	_press("jump", _hold > 0)


func _edge_jump(p: Jovana) -> void:
	if p.is_on_floor() and not _platform_under(p.position.x + 15.0, p.position.y):
		_jump(24)


## Odskocila je sa zvrljotine i preletela bi kraj platforme.
func _bounced(p: Jovana) -> bool:
	if _rest > -6 or p.velocity.y < -60.0:
		return false
	for q: Vector3 in l.get("path").spans:
		if p.position.x > q.x and p.position.x < q.y:
			return p.position.x > q.y - 44.0
	return false


func _stomp(p: Jovana) -> void:
	for t in l.things:
		if t is Foe and t.beaten <= 0.0 and t.visible and p.is_on_floor():
			var d := t.position.x - p.position.x
			if d > -6.0 and d < 78.0 and absf(t.position.y - p.position.y) < 40.0:
				_jump(16)


func _up_at(p: Jovana, key: String) -> bool:
	var at: float = l.ROOMS[key][2] * T
	if l.solved.has(key) or p.position.x < at - 200.0 or p.position.x > at + 120.0:
		return false
	var d := at - p.position.x
	_go(signf(d) if absf(d) > 8.0 else 0.0)
	_press("move_up", absf(d) < 20.0 and Engine.get_physics_frames() % 20 < 4)
	return true


func _hall(p: Jovana, x: float) -> void:
	_go(1.0)
	if x > 48.0 and x < 66.0:
		_hang(p, x)
		return
	if x > 32.0 and _up_at(p, "sketch") or x > 78.6 and x < 86.0 and _up_at(p, "water") or _phone and x > 91.0 and x < 100.0 and _up_at(p, "oil"):
		return
	_stomp(p)
	for t in l.things:
		var d := t.position.x - p.position.x
		if t is Armour and d > 0.0 and d < 120.0:
			var open: bool = t._state == "back" and t._clock < 0.8 or t._state == "chop" and t._clock > 0.5
			if t._state == "calm":
				_go(1.0 if d > 100.0 else 0.0)
			elif not open and d > 60.0:
				_go(-1.0 if d < 112.0 else 0.0)
		elif t is Laser and d > 8.0 and d < 46.0:
			var left: float = Laser.ON + Laser.OFF - t._clock
			if t.lit() or left < (d + 30.0) / 200.0:
				_go(-1.0 if d < 26.0 else 0.0)


func _hang(p: Jovana, x: float) -> void:
	if not p.is_on_floor():
		if _want != INF:
			for t in l.things:
				if t is HangingArt and absf(t.position.x - _want) < 60.0:
					_want = t.position.x
			var d := _want - p.position.x
			_go(signf(d) if absf(d) > 8.0 else 0.0)
		return
	_want = INF
	for t in l.things:                              # na ploci ostani u sredini
		if t is HangingArt and absf(t.position.x - p.position.x) < 56.0 and absf(t.position.y - p.position.y) < 8.0:
			var d: float = t.position.x + 18.0 - p.position.x
			_go(signf(d) if absf(d) > 6.0 else 0.0)
	if x < 50.0:
		_go(1.0 if x < 48.6 else 0.0)
	if x > 60.0 and 65.2 * T - p.position.x < 110.0:
		_want = 66.2 * T
		_go(1.0)
		_jump(24)
		return
	for t in l.things:
		if t is HangingArt:
			var then: float = t._home.x + sin(t._phase + 1.5 * 0.6) * t.far - p.position.x
			if then > 76.0 and then < 122.0:
				_want = t.position.x
				_go(1.0)
				_jump(24)
				return


func _wet(p: Jovana) -> void:
	var coat: WetPaint = l.get("coat")
	_go(1.0)
	if not p.is_on_floor():
		if _want != INF:
			var d := _want - p.position.x
			_go(signf(d) if absf(d) > 6.0 else 0.0)
		return
	_want = INF
	if p.position.x > 360.0 * T and coat.colour == 0 and absf(p.position.x - 369.1 * T) < 8.0:
		_want = 372.9 * T                            # preko zute
		_jump(24)
		return
	if _platform_under(p.position.x + 15.0, p.position.y):
		return
	for t in l.things:                              # sledeca mrlja mora da bude u istoj boji
		if t is Blot and t.position.x - p.position.x > 50.0 and t.position.x - p.position.x < 200.0 and not t.solid():
			_go(0.0)
			if coat.colour < 0:
				_go(-1.0)
			return
	for t in l.things:
		if t is WaterDrip:
			var d := t.position.x - p.position.x
			var then: float = fmod(t._clock + d / 200.0, WaterDrip.EVERY)
			if d > 0.0 and d < 110.0 and then > 0.85 and then < 1.6:
				_go(0.0)
				return
	_jump(24)


func _crack(p: Jovana) -> void:
	if not l.get("puzzle") and l.solved.has("oil"):
		return
	var goal: Array = OIL[_step]
	var to := Vector2(goal[0], goal[1]) * T
	var d := to.x - p.position.x
	if p.is_on_floor() and absf(d) < 12.0 and absf(to.y - p.position.y) < 6.0:
		if _step < OIL.size() - 1:
			_step += 1
		else:
			_go(0.0)
			_press("move_up", Engine.get_physics_frames() % 20 < 4)
		return
	_go(signf(d) if absf(d) > 6.0 else 0.0)
	if p.is_on_floor():
		if to.y < p.position.y - 8.0 and absf(d) < 118.0 or not _platform_under(p.position.x + signf(d) * 15.0, p.position.y) and to.y <= p.position.y + 4.0:
			_jump(24)


## Da li je nijedna boja u vazduhu nece stici ako ide na tu stranu (0 = ako stoji).
func _safe(p: Jovana, dir: float) -> bool:
	if dir != 0.0 and p.test_move(p.global_transform.translated(Vector2(0, -2)), Vector2(dir * 60.0, 0)):
		return false                                # tamo je postolje ili zid
	for t in l.things:
		if t is PaintBlob and t._splat <= 0.0:
			for i in 40:
				var s := i * 0.033
				var at: Vector2 = t.position + t.vel * s + Vector2(0, PaintBlob.G * s * s / 2.0)
				if at.y > Level.BASE - 8.0:
					break
				var r := p.rect()
				r.position.x += dir * 185.0 * s
				if Rect2(at - Vector2(13, 13), Vector2(26, 26)).intersects(r):
					return false
	return true


## Trci do mesta at, a postolje preskoci. Vrati true ako je upravo skocila.
func _chase(p: Jovana, at: float) -> bool:
	var d := at - p.position.x
	_go(signf(d) if absf(d) > 8.0 else 0.0)
	if absf(d) > 50.0 and p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(signf(d) * 20.0, 0)):
		_want = p.position.x + signf(d) * 76.0
		_jump(12)
		return true
	return false


func _fight(p: Jovana) -> void:
	var b: FrameBoss = l.get("boss")
	if p.is_on_floor() and not _safe(p, 0.0):       # boja leti ka njoj: skloni se
		for dir: float in [-1.0, 1.0]:
			if _safe(p, dir):
				_go(dir)
				return
		_jump(20)
		return
	if b.state not in ["rattle", "out"]:
		_go(0.0)
		if b.hp == 1 and p.is_on_floor():           # poslednji ram klizi: prati ga i dok je prazan
			var last: int = b.whole()[0]
			_chase(p, b.spots[last].x - 30.0)
		return
	var s := b.spots[b.now]
	var soon := 9.0                                 # za koliko sledeci put baca
	if b.state == "rattle":
		soon = 0.85 - b._clock + b.shots()[0]
	else:
		for t in b.shots():
			if t > b._clock:
				soon = minf(soon, t - b._clock)
	var high := s.y < 5.0 * T
	var side := (119.8 if p.position.x < s.x else 126.2) * T
	if not p.is_on_floor():
		var to := _want if _want != INF else s.x
		_go(signf(to - p.position.x) if absf(to - p.position.x) > 8.0 else 0.0)
		return
	_want = INF
	if p.position.y < 236.0:                        # vec je na nekom ramu: skoci odatle
		_go(signf(s.x - p.position.x) if absf(s.x - p.position.x) > 8.0 else 0.0)
		if b.state == "out" and soon > 0.66:
			_jump(20)
		return
	var perch := p.position.y < 250.0
	var at := side if high else s.x - 40.0           # boju baca desnom rukom, pa prilazi sleva
	if high and perch:
		_go(signf(side - p.position.x) if absf(side - p.position.x) > 4.0 else 0.0)
		if b.state == "out" and soon > 0.76:
			_go(signf(s.x - p.position.x))
			_jump(24)
		return
	if _chase(p, at):
		return
	if high and absf(at - p.position.x) < 60.0 and soon > 0.9:
		_want = side
		_jump(14)
	elif not high and absf(at - p.position.x) < 90.0 and b.state == "out" and soon > 0.62:
		_jump(24)


const BASE_TOP := 288.0 - 20.0
