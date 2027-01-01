extends "res://tests/bot.gd"
## Bot za 13. dan: crvena olovka, dezurne kamere, petice, grafikon, usmeni, skripte i robot. --nophone: preskoci usmeni.

var _want := INF


func _init() -> void:
	_day = 13
	_to = 9999.0


func _place() -> void:
	_want = INF
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.player.position = Vector2(_from * T, 9 * T)
	l.zone = l.zone_at(_from)
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to


func _physics_process(delta: float) -> void:
	super(delta)
	if l and is_instance_valid(l) and not l.player.dead and l.player.position.x > 199.0 * T:
		_since = _time                              # bos i kraj traju


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	if Engine.get_physics_frames() % 10 == 0:
		_press("move_up", false)
	if l.get("_scene") == "boss":
		_fight(p)
	elif x > l.ORAL.x:
		_answer(p)
	elif x < 46.0:
		_strips(p)
	elif x < 72.0:
		_still(p, x)
	elif x < 101.0:
		_bars(p, x)
	else:
		_climb(p, x)
	_press("jump", _hold > 0)


## U vazduhu ide ka mestu na koje je skocila.
func _fly(p: Jovana) -> bool:
	if p.is_on_floor():
		_want = INF
		return false
	if _want != INF:
		_to_x(p, _want, 8.0)
	return true


func _to_x(p: Jovana, at: float, near := 6.0) -> bool:
	var d := at - p.position.x
	_go(signf(d) if absf(d) > near else 0.0)
	return absf(d) <= near


func _leap(at: float, ticks := 24) -> void:
	_want = at
	_jump(ticks)


func _strips(p: Jovana) -> void:
	if _fly(p):
		return
	var pen: RedPen = l.pen
	var next := INF
	var k := -1
	for i in pen.spots.size():
		if pen.spots[i].x > p.position.x + 50.0 and pen.spots[i].x < next:
			next = pen.spots[i].x
			k = i
	var edge := not _platform_under(p.position.x + 18.0, p.position.y)
	if not edge:
		_go(1.0)
		return
	_go(0.0)
	if k < 0:
		_leap(45.4 * T)
	elif pen.there(k, 0.5) and pen.there(k, 0.65) and pen.there(k, 0.85):
		_leap(next)


func _still(p: Jovana, x: float) -> void:
	var eye: Proctor
	for t in l.things:
		if t is Proctor and p.position.x > t.from - 30.0 and p.position.x < t.to:
			eye = t
	if _fly(p):
		return
	var calm := eye.calm() if eye else 9.0
	if calm < 0.18:
		_go(0.0)
		return
	_go(1.0)
	var block := p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24, 0))
	if block or not _platform_under(p.position.x + 15.0, p.position.y) and x > 62.0:
		if calm > 1.0:
			_leap(p.position.x + (110.0 if x > 62.0 else 70.0), 24 if x > 62.0 else 14)
		else:
			_go(0.0)


func _stomp(p: Jovana) -> void:
	for t in l.things:
		if t is Five and t.beaten <= 0.0:
			var d := t.position.x - p.position.x
			if d > -6.0 and d < 74.0 and absf(t.position.y - p.position.y) < 50.0:
				_jump(18)


func _bars(p: Jovana, x: float) -> void:
	if _fly(p):
		if _want == INF:
			_go(1.0)
		return
	_go(1.0)
	_stomp(p)
	if x < 79.8:
		return
	var c: BarChart = l.chart
	var next := 101.0 * T
	for q in c.bars:
		if q[0] > p.position.x + 40.0:
			next = minf(next, q[0])
	if _platform_under(p.position.x + 16.0, p.position.y):
		return
	_go(0.0)
	if c.still() > 0.75:
		_leap(next)


func _answer(p: Jovana) -> void:
	var o: OralExam = l.oral
	if _fly(p):
		return
	if o.active and o.wait <= 0.0:
		_to_x(p, o.tiles[o.right].x, 16.0)
	else:
		_go(0.0)


func _climb(p: Jovana, x: float) -> void:
	if _phone and not l.has_artifact and x > 104.0 and x < 110.0 and p.position.y > 8.0 * T:
		_to_x(p, l.ORAL_DOOR * T)
		_press("move_up", absf(l.ORAL_DOOR * T - p.position.x) < 20.0 and Engine.get_physics_frames() % 20 < 4)
		return
	if x > 143.0:
		_to_x(p, l.HALL_DOOR * T)
		_press("move_up", absf(l.HALL_DOOR * T - p.position.x) < 20.0 and Engine.get_physics_frames() % 20 < 4)
		return
	_go(1.0)
	if not p.is_on_floor():
		return
	if x > 107.0 and p.position.y > 4.0 * T:
		var s: ScriptFall = l.scripts
		for f in s.falls:                           # senka iznad nje: skloni se
			if x < 115.0 and f.y < f.top and absf(f.x - p.position.x) < 100.0:
				_go(0.0 if absf(f.x - p.position.x) > 74.0 else -1.0 if f.x > 111.6 * T else 1.0)
				return
		if x > 113.0 and (not s.done() or s.falls.any(func(f: Dictionary) -> bool: return not f.aim and f.y < f.top)):
			_go(0.0)
			return
	_stomp(p)
	if p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24, 0)):
		_jump(20)


func _fight(p: Jovana) -> void:
	var b: RobotBoss = l.boss
	var armed := b.pencil and b.pencil.held
	var on_hand := p.is_on_floor() and absf(p.position.y - b.hand.y) < 8.0 and absf(p.position.x - b.hand.x) < 62.0
	var on_robot := p.position.y < 120.0 and p.position.x > b.position.x - 80.0
	if _fly(p):
		return
	if on_robot:                                    # na robotu: do vrha kabine
		if not armed:
			_to_x(p, b.position.x - 120.0)
		elif _to_x(p, b.target().x, 10.0):
			_jump(24)
		return
	if on_hand:
		if not armed:
			_to_x(p, b.hand.x - 90.0)
		elif b.hp == 2:
			_to_x(p, b.target().x if b.state == "home" else b.hand.x)
		elif b.state == "home":
			_leap(b.position.x - 50.0)
		else:
			_to_x(p, b.hand.x)
		return
	for t in l.things:                              # nizak list preskoci
		if t is ExamPage and t.position.y > 250.0 and t.position.x > p.position.x and t.position.x - p.position.x < 92.0:
			_go(0.0)
			_leap(p.position.x, 20)
			return
	if b.state in ["aim", "slam"]:
		var d := p.position.x - b.hand.x
		if absf(d) < 84.0:
			_go(1.0 if d >= 0.0 and p.position.x < 211.0 * T or p.position.x < 203.0 * T else -1.0)
		else:
			_go(0.0)
		return
	if armed and b.state == "stuck" and b.hold() - b._clock > 0.7:
		var d := b.hand.x - p.position.x
		if absf(d) < 104.0:
			_leap(b.hand.x)
		else:
			_go(signf(d))
		return
	if not armed and b.pencil:
		_to_x(p, b.pencil.position.x)
		if p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(signf(b.pencil.position.x - p.position.x) * 20.0, 0)):
			_jump(20)
		return
	_to_x(p, 209.0 * T, 12.0)
