extends "res://tests/bot.gd"
## Bot za 2. dan. Isti argumenti kao bot.gd, a --nophone znaci da ne ide po indeks.

## Stepeniste redom: polje od, polje do, red.
const STEPS := [[262.0, 282.0, 9.0], [268.8, 271.8, 3.0], [273.4, 276.4, 0.6], [278.2, 281.2, -1.4],
	[273.6, 276.6, -7.4], [269.0, 272.0, -9.6], [264.4, 267.4, -11.8], [268.6, 274.6, -14.0]]


var _wait := 0.0                # krece malo kasnije ili odmah, da avioni i promaja budu u drugom trenutku
var _land := 0.0                # na stepenistu: gde hoce da doskoci
var _reach := 70.0              # koliko unapred skace


func _init() -> void:
	_day = 2
	_to = 9999.0


func _place() -> void:
	_wait = randf() * 2.5
	_reach = randf_range(62.0, 80.0)
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.zone = l.call("zone_at", _from)
	var y := 288.0
	for f in l.floors:
		if _from * T >= f.x0 and _from * T < f.x1:
			y = f.y
	l.player.position = Vector2(_from * T, y)
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to and x < 290.0


func _planes(i: int) -> Planes:
	for t in l.things:
		if t is Planes:
			if i == 0:
				return t
			i -= 1
	return null


func _up_at(door: Alley, p: Jovana) -> void:
	var d := door.position.x - p.position.x
	_go(signf(d) if absf(d) > 9.0 else 0.0)
	if absf(d) <= 9.0 and door.near:
		_press("move_up", Engine.get_physics_frames() % 10 == 5)


func _doors(sign_text: String) -> Alley:
	for t in l.things:
		if t is Alley and t.sign_text == sign_text:
			return t
	return null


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
	if x < 48.0:
		if x > 28.0:
			_up_at(l.get("front_door"), p)
		else:
			_run_right(p, x)
	elif x < 178.0:
		_hall(p, x)
	elif x < 260.0:
		_corridor(p, x)
	elif x < 290.0:
		_climb(p, x)
	elif x < 325.0:
		_storm(p, x)
	elif x > 355.0:
		_copies(p, x)
	else:
		_queue(p)


func _hall(p: Jovana, x: float) -> void:
	if x > 104.6 and x < 122.0:
		_fly(p, _planes(0), 106.0 * T)
	elif x > 126.2 and x < 132.4:
		_go(signf(129.3 * T - p.position.x) if p.position.y > 3.3 * T else 1.0)
		if p.position.y < 3.2 * T and x > 128.6:
			_jump(18)
	elif x >= 132.4 and x < 150.0:
		_fly(p, _planes(1), 136.9 * T)
	elif x > 164.0:
		_up_at(_doors("COPY ROOM"), p)
	else:
		_run_right(p, x)


## Saceka avion na ivici, vozi se na sredini krila i preskace protivnike.
func _fly(p: Jovana, planes: Planes, edge: float) -> void:
	var on_edge := p.is_on_floor() and p.position.y < planes.y - 12.0
	if on_edge:
		_go(1.0 if p.position.x < edge - 14.0 else 0.0)
		for v in planes._planes:
			if v.x > edge - 6.0 and v.x < edge + 44.0 and p.position.x > edge - 30.0:
				_go(1.0)
		return
	if p.position.x > planes.x1 - 110.0:              # kraj puta: skoci na cvrsto
		_go(1.0)
		if p.is_on_floor():
			_jump()
		return
	var best := INF
	for v in planes._planes:
		var d: float = v.x + 12.0 - p.position.x
		if v.down == 0.0 and absf(d) < absf(best):
			best = d
	_go(signf(best) if absf(best) > 8.0 and best != INF else 0.0)
	for t in l.things:
		if t is Foe and t.beaten <= 0.0 and p.is_on_floor():
			var d := t.position.x - p.position.x
			if d > 0.0 and d < _reach and t.position.y > p.position.y - 70.0:
				_jump(18)


## Skace sa papira na papir: u vazduhu gadja prvi koji je ispred i ispod nje, i drzi Space.
func _copies(p: Jovana, x: float) -> void:
	if x > 383.0 and p.position.y < 5.2 * T:
		_up_at(_doors("2nd FLOOR"), p)
	elif x < 371.0:
		_run_right(p, x)
	elif p.is_on_floor() and p.position.y > 6.0 * T or p.lift != INF:
		_go(-1.0 if x > 375.6 or p.position.y < 5.2 * T else 0.0)
		if p.lift != INF and p.position.y < 5.2 * T:
			_jump(8)
		_foes_ahead(p)
	elif p.is_on_floor():
		_go(1.0 if x < 373.5 else 0.0)
		for t in l.things:
			if t is Flyer and t.beaten <= 0.0 and x > 373.3 and t.position.x > p.position.x + 150.0 and t.position.x < p.position.x + 215.0:
				_go(1.0)
				_jump()
	elif p.position.y > 6.4 * T:                      # promasila je papir: pada u jamu
		_go(-1.0)
	else:
		_press("jump", true)
		var best := INF
		for t in l.things:
			if t is Flyer and t.beaten <= 0.0 and t.position.y > p.position.y:
				var d := t.position.x - p.position.x
				if d > -14.0 and d < best:
					best = d
		_go(1.0 if best > 6.0 else 0.0)


func _corridor(p: Jovana, x: float) -> void:
	var head: Draft = l.get("head_wind")
	var tail: Draft = l.get("tail_wind")
	if _phone and not l.has_artifact and x > 199.0 and x < 203.0:
		_up_at(_doors("STUDENT OFFICE"), p)
		return
	if x < 214.0 and x > 188.0:
		var left_calm := head.calm_for - head._clock
		if head.blow > 0.05 or left_calm < 0.9:
			if head._sheltered(p):
				_go(0.0)
				return
			var over_gap := false
			for g: Vector2 in [Vector2(195, 198), Vector2(206, 208.6)]:
				over_gap = over_gap or x > g.x - 1.6 and x < g.x + 0.2
			if over_gap and p.is_on_floor():           # ne skace preko rupe uz vetar
				_go(1.0 if x < 194.0 else 0.0)
				_foes_ahead(p)
				return
	elif x > 219.8 and x < 221.6 and tail.blow < 0.6 or x > 230.4 and x < 231.7 and tail.blow < 0.6:
		_go(0.0 if x > 220.6 else 1.0)
		return
	if x > 243.0 and x < 255.0 and _stamp_far(p) and x > 247.6:
		_up_at(_doors("STAIRS"), p)
		return
	_run_right(p, x)


func _foes_ahead(p: Jovana) -> void:
	for t in l.things:
		if t is Foe and t.beaten <= 0.0 and p.is_on_floor():
			var d := t.position.x - p.position.x
			if d > -6 and d < 90.0 and absf(t.position.y - p.position.y) < 50.0:
				_jump(16)


func _climb(p: Jovana, x: float) -> void:
	if p.is_on_floor():
		for i in STEPS.size():
			if absf(p.position.y - STEPS[i][2] * T) < 6.0 and x > STEPS[i][0] - 0.5 and x < STEPS[i][1] + 0.5:
				_plan = i
	elif p.lift != INF:                               # pala u stub vetra: ide ispocetka
		_plan = 0 if x < 270.0 else 3
	if _plan == 7:
		_up_at(_doors("LECTURE HALL"), p)
		if x < 271.4 and p.is_on_floor():
			_go(1.0)
		return
	var next: Array = STEPS[_plan + 1]
	var goal: float = (next[0] + next[1]) / 2.0
	if _plan in [0, 3]:                               # do sledeceg nosi stub vetra
		var mid := 266.5 if _plan == 0 else 279.7
		if p.position.y > (next[2] - 0.4) * T:
			_go(signf(mid - x) if absf(mid - x) > 0.3 else 0.0)
			if p.is_on_floor() and _plan == 0:
				_foes_ahead(p)
		else:
			_go(signf(goal - x))
			_land = goal
			if p.lift != INF or absf(x - mid) < 1.7:
				_jump(14)
		return
	var dir := signf(goal - (STEPS[_plan][0] + STEPS[_plan][1]) / 2.0)
	if p.is_on_floor():
		_go(dir)
		if not _platform_under(p.position.x + dir * 14.0, p.position.y):
			if _clear(p, goal * T):
				_jump()
				_land = goal
			else:
				_go(0.0)
		for t in l.things:
			if t is Foe and t.beaten <= 0.0 and absf(t.position.x - p.position.x) < 50.0 and absf(t.position.y - p.position.y) < 60.0 and _hold <= 0:
				_jump(14)
				_land = (STEPS[_plan][0] + STEPS[_plan][1]) / 2.0
	else:
		_go(signf(_land - x) if absf(_land - x) > 0.3 else 0.0)


## Da li je put do sledece daske slobodan od papira.
func _clear(p: Jovana, goal: float) -> bool:
	for t in l.things:
		if t is Flyer and t.beaten <= 0.0 and absf(t.position.x - (p.position.x + goal) / 2.0) < 72.0 and t.position.y > p.position.y - 185.0 and t.position.y < p.position.y + 20.0:
			return false
	return true


func _storm(p: Jovana, x: float) -> void:
	var windows: Array = l.get("windows")
	var w: Variant = l.get("whirl")
	if not is_instance_valid(w):
		w = null
	if not w and x > 295.0 and l.get("_clock") < 2.0:
		_go(0.0)
		return
	if w and w._end == 0.0 and w.position.x > p.position.x and w.dir < 0.0 and x < 303.6 and p.position.y > 8.5 * T and not windows[0].shut:
		_go(signf(299.5 - x) if absf(299.5 - x) > 0.3 else 0.0)      # na ravnom ga saceka, pa preskoci
		if absf(w.position.x - p.position.x) < 78.0:
			_go(1.0)
	elif not windows[0].shut:
		_up_at(windows[0], p)
		_step_jump(p)
	elif not windows[1].shut:
		if p.position.y < 5.5 * T and x < 305.4:
			_up_at(windows[1], p)
		elif x > 307.5:
			_go(-1.0)
		elif x < 306.8 and p.is_on_floor():
			_go(1.0)
			_step_jump(p)
		else:
			_go(-1.0)
			if p.is_on_floor():
				_jump()
	elif not windows[2].shut:
		if p.position.y < 2.0 * T and p.is_on_floor():
			_up_at(windows[2], p)
		elif x < 297.0 and p.position.y < 1.7 * T:
			_go(1.0)
		else:
			_go(signf(295.2 - x) if absf(295.2 - x) > 0.3 else 0.0)
	else:
		_up_at(l.get("exit_door"), p)
		_step_jump(p)
	if w and w._end == 0.0 and p.is_on_floor():
		var d: float = w.position.x - p.position.x
		if absf(d) < 78.0 and absf(w.position.y - p.position.y) < 50.0:
			_hold = 22
			_rest = 26


func _step_jump(p: Jovana) -> void:
	if p.is_on_floor() and _dir != 0.0 and p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(_dir * 20.0, 0)):
		_jump()


func _queue(p: Jovana) -> void:
	var line: WaitingLine = l.get("line")
	if l.has_artifact or not _phone:
		_up_at(_doors("EXIT"), p)
		return
	if "--cut" in OS.get_cmdline_user_args() and not l._said.get("cut_try", false):   # proba preko reda
		_go(1.0)
		if p.position.x > line.counter + 20.0:
			_go(0.0)
			if line._shut > 0.0 and line._shut < 0.4:
				l._said["cut_try"] = true
				print("preko reda: roletna, artefakt %s, u redu %d" % [l.has_artifact, line.people.size()])
		return
	var d := line.place() - p.position.x
	_go(signf(d) if absf(d) > 10.0 else 0.0)
