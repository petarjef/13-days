extends "res://tests/bot.gd"
## Bot za 9. dan. Isti argumenti kao bot.gd, a --nophone znaci da ne vodi vunu (sleti na svako ostrvo).

const STEEL := [[229.0, 232.0, 6.0], [234.6, 237.6, 3.4], [244.6, 247.6, 1.2]]


var _low := false               # presla je dno otkad se uhvatila za kuku
var _stood := 0.0               # sredina mesta na kom je poslednji put stajala


func _init() -> void:
	_day = 9
	_to = 9999.0


func _place() -> void:
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.player.position = Vector2(_from * T, 9 * T)
	for k: String in ["hook", "first", "professor", "after"]:
		l._said[k] = true
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to


func _tap() -> void:
	if Input.is_action_pressed("jump"):
		_hold = 0
		_rest = 1
	elif _rest <= 0:
		_hold = 5
		_rest = 8


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	if l.get("_scene") == "boss":
		_fight(p)
	elif p.rope:
		_go(1.0)
		_low = _low or p.rope._angle < 0.0
		if _low and p.rope._held > 0.3 and (p.rope._angle > 0.66 and p.rope._spin > 0.0 or p.rope._angle > 0.3 and absf(p.rope._spin) < 0.5):
			_tap()
	elif p.is_on_floor():
		_stood = p.position.x
		_ground(p, x)
	else:
		_air(p, x)
	_press("jump", _hold > 0)


func _wants_yarn(x: float) -> bool:
	return _phone and not l.has_artifact and x > 150.0 and x < 188.5


## Mesta na koja moze da sleti ispred nje: [x0, x1, y].
func _spots() -> Array:
	var out := []
	for f in l.floors:
		out.append([f.x0, f.x1, f.y])
	for s: Array in STEEL:
		out.append([s[0] * T, s[1] * T, s[2] * T])
	for t in l.things:
		if t is Geyser:
			out.append([t.position.x - 28, t.position.x + 28, t.position.y])
		elif t is PaperBoat:
			out.append([t.position.x - 54, t.position.x + 54, t.position.y])
	return out


func _hook(p: Jovana) -> Hook:
	for t in l.things:
		if t is Hook and t.can(p) and t.best(p) and t.position.x > p.position.x - (90.0 if p.velocity.y > 260.0 else 12.0):
			return t
	return null


func _air(p: Jovana, x: float) -> void:
	_go(1.0)
	_low = false
	var h := _hook(p)
	if h and p.velocity.y > -420.0 and (_wants_yarn(x) or l.floor_y(p.position.x + 30.0, p.position.y) == INF and not _soon(p)):
		_tap()
		return
	var goal := []
	for s: Array in _spots():
		if s[1] > p.position.x - 20.0 and s[2] > p.position.y - 6.0 and s[0] < p.position.x + 190.0 and (s[0] > _stood or s[1] - s[0] > 120.0) and (goal.is_empty() or s[0] > goal[0]) and (goal.is_empty() or p.position.x > goal[1]):
			goal = s
	if goal and goal[1] - goal[0] < 120.0:
		var d: float = (goal[0] + goal[1]) / 2 - p.position.x
		_go(signf(d) if absf(d) > 10.0 else 0.0)


## Da li uskoro dolazi mesto za sletanje, pa kuka ne treba.
func _soon(p: Jovana) -> bool:
	for s: Array in _spots():
		if s[0] > p.position.x - 60.0 and s[0] < p.position.x + 70.0 and s[2] > p.position.y + 4.0 and s[1] > p.position.x + 10.0:
			return true
	return false


func _ground(p: Jovana, x: float) -> void:
	_go(1.0)
	for t in l.things:
		var d := t.position.x - p.position.x
		if t is Frog and t.beaten <= 0.0 and d > -10.0 and d < 78.0:
			_jump(14)
		elif t is Surge and t.running() and t._x - p.position.x < 150.0 and t._x > p.position.x:
			_jump(22)
		elif t is Brolly and t.state in ["aim", "dive"] and absf(d) < 46.0:
			_go(-1.0 if d > 8.0 else 1.0)             # skloni se od njega
			return
	var boat: PaperBoat = l.get("boat")
	if absf(p.position.y - boat.position.y) < 6.0 and absf(p.position.x - boat.position.x) < 70.0:
		_sail(p, boat)
		return
	if p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24, 0)):
		_jump()
		return
	if p.position.y > 8.6 * T and l.floor_y(p.position.x + 12.0, p.position.y) != INF:
		return
	for s: Array in STEEL:                          # skela: skace se tek sa ivice
		if p.position.x > s[0] * T - 12.0 and p.position.x < s[1] * T - 12.0 and absf(p.position.y - s[2] * T) < 4.0:
			return
	if x > 268.0 and x < 270.0 and absf(boat.position.x - boat.x0) > 4.0:
		_go(0.0)
		return
	for t in l.things:                              # poklopac: ceka da sledeci bude nisko
		if t is Geyser:
			var d := t.position.x - p.position.x
			if d > 30.0 and d < 170.0:
				var c: float = t._clock
				if not (c < 0.3 or c > Geyser.LOW + Geyser.UP + Geyser.HIGH + 0.35) and t.position.y < p.position.y + 20.0:
					_go(0.0)
					return
				_jump(24)
				return
	_jump(24)


func _sail(p: Jovana, boat: PaperBoat) -> void:
	if boat.position.x > boat.x1 - 4.0:
		_go(1.0)
		if p.position.x > boat.position.x + 40.0:
			_jump(24)
		return
	var want := boat.position.x + 30.0
	for t in l.things:
		if t is Leaper and t.beaten <= 0.0:
			var d := t.position.x - p.position.x
			if d > -20.0 and d < 84.0:
				var c: float = t._clock
				var safe: bool = c > Leaper.AIR - 0.02 and c < Leaper.AIR + t.rest - 0.45
				want = boat.position.x + 46.0 if safe or d < 10.0 else boat.position.x - 48.0
				if not safe and d < 30.0 and c > 0.25 and p.position.x < boat.position.x - 40.0:
					want = boat.position.x + 46.0
		if t is Brolly and t.state in ["aim", "dive"] and absf(t.position.x - p.position.x) < 24.0:
			want = p.position.x + (40.0 if p.position.x < boat.position.x else -40.0)
	var e := want - p.position.x
	_go(signf(e) if absf(e) > 7.0 else 0.0)


func _fight(p: Jovana) -> void:
	var prof: RainProf = l.get("prof")
	var side := signf(prof.position.x - p.position.x)
	if p.rope:
		_go(side)
		if prof.soft() and p.rope._spin * side > 0.5 and p.rope._angle * side > 0.55 and absf(prof.position.x - p.position.x) < 250.0:
			_tap()
		return
	if not p.is_on_floor():
		if p.position.y < prof.position.y + 20.0:    # iznad kisobrana: na njega
			_go(side if absf(prof.position.x - p.position.x) > 14.0 else 0.0)
			return
		for t in l.things:
			if t is Hook and t.can(p) and t.best(p) and absf(t.position.x - prof.position.x) > 70.0:
				_tap()
		return
	for t in l.things:
		if t is Surge and absf(t._x - p.position.x) < 150.0 and (t._x - p.position.x) * t.speed > 0.0:
			_jump(22)
			return
		if t is Gush and absf(t.position.x - p.position.x) < 44.0:
			_go(-1.0 if t.position.x > p.position.x and p.position.x > 308.0 * T else 1.0)
			return
		if t is Drop and absf(t.position.x - p.position.x) < 40.0 and t.position.y > 90.0:
			_go(signf(p.position.x - t.position.x))
			return
	var hook: Hook
	for h: Hook in (l.get("hooks") as Array).slice(-3):
		var d := absf(h.position.x - prof.position.x)
		if d > 90.0 and (not hook or absf(h.position.x - p.position.x) < absf(hook.position.x - p.position.x)):
			hook = h
	if not hook:
		_go(0.0)
		return
	var at := hook.position.x - signf(prof.position.x - hook.position.x) * 60.0
	at = clampf(at, 307.0 * T, 326.0 * T)
	_go(signf(at - p.position.x) if absf(at - p.position.x) > 10.0 else 0.0)
	if absf(at - p.position.x) < 24.0:
		p.facing = int(signf(hook.position.x - p.position.x))
		_jump(16)
