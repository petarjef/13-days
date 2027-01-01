extends Node
## Bot koji igra 1. dan pravim tasterima, da se vidi da nivo moze da se predje (za 2. dan: bot_02.tscn):
## godot --headless --fixed-fps 60 --path igra res://tests/bot.tscn -- --test-botA --from=0 --to=190 [--seed=1] [--shots=FOLDER]
## from i to su polja. Ispise vreme, i gde i zasto je poginuo.

const T := 32.0

var l: Level
var _to := 402.0
var _from := 0.0
var _tries := 0
var _max_tries := 6
var _time := 0.0
var _deaths: Array[String] = []
var _hold := 0                  # koliko jos koraka drzi Space
var _rest := 0
var _dir := 0.0
var _plan := 0                  # 0 pogresna ulica, 1 telefon, 2 prava ulica
var _shots := ""
var _next_shot := 0.0
var _every := 1.0
var _phone := true
var _cap := 240.0
var _day := 1
var _last_at := Vector2.ZERO       # gde je bio kad se poslednji put stvarno pomerio
var _since := 0.0
var _log := 0.0                 # od kog polja ispisuje svaki korak
var _meter: Node                # --meter: koliko staje frejm, po delovima nivoa (meter.gd)


func _ready() -> void:
	for s in OS.get_cmdline_user_args():
		var v := s.get_slice("=", 1)
		match s.get_slice("=", 0):
			"--from": _from = float(v)
			"--to": _to = float(v)
			"--seed": seed(int(v))
			"--shots": _shots = v
			"--nophone": _phone = false
			"--cap": _cap = float(v)
			"--tries": _max_tries = int(v)
			"--log": _log = float(v)
			"--every": _every = float(v)
			"--meter":
				_meter = (load("res://tests/meter.gd") as GDScript).new()
				_meter.set("bot", self)
				add_child(_meter)
	process_physics_priority = -10
	Progress.reset()
	Progress.finish_day(1, false) if "--replay" in OS.get_cmdline_user_args() else null
	Progress.reach_checkpoint(_day, "--secret" in OS.get_cmdline_user_args(), "--boss" in OS.get_cmdline_user_args()) if "--check" in OS.get_cmdline_user_args() else null
	(func() -> void:
		get_tree().current_scene = null
		reparent(get_tree().root)
		_start()).call_deferred()


func _start() -> void:
	DayCard.day = _day
	for a: String in ["move_left", "move_right", "move_up", "jump"]:
		Input.action_release(a)
	_dir = 0.0
	_hold = 0
	if l:
		l.queue_free()
		await get_tree().process_frame
	l = (load(DayCard.scene_for(_day)) as PackedScene).instantiate()
	(l.get_script() as GDScript).set("intro_seen", _from > 0.0)
	get_tree().root.add_child(l)
	_place()
	print("krece od polja %.0f" % (l.player.position.x / T))


## Stavi je na polje --from ako se ne krece od pocetka ili od checkpointa.
func _place() -> void:
	if _from > 0.0 and Progress.checkpoint == 0:
		l.player.position = Vector2(_from * T, 100 if _from < 288 or _from > 300 else 150)
		if _from > 250:
			l.zone = Vector2(250, 402) * T
			l._said["dog"] = true
		_plan = 0 if _from < 250 else 2
		l._snap_camera()
	elif Progress.checkpoint:
		_plan = 2 if Progress.secret else 0


func _arrived(x: float) -> bool:
	return x >= _to and x < 410.0


func _physics_process(delta: float) -> void:
	if not l or not is_instance_valid(l):
		return
	_time += delta
	var x := l.player.position.x / T
	if _shots and _time > _next_shot:
		_next_shot = _time + _every
		get_viewport().get_texture().get_image().save_png("%s/b%04d.png" % [_shots, int(_time * 10)])
	if _log and Engine.get_physics_frames() % 6 == 0 and x > _log:
		var near := ""
		for i in 2:
			for v: Dictionary in _cars(i):
				if absf(v.x - l.player.position.x) < 300:
					near += " %.0f" % (v.x - l.player.position.x)
		print("t %.1f x %.1f y %.1f v %s pod %s zid %s skok %s van%s" % [_time, l.player.position.x, l.player.position.y, l.player.velocity.round(), l.player.is_on_floor(), l.player.is_on_wall(), _hold, near])
	if l.player.dead:
		_deaths.append("polje %.1f red %.1f u %.0f s (%s)" % [x, l.player.position.y / T, _time, _why()])
		_tries += 1
		if _tries >= _max_tries:
			_done("BOT NIJE USPEO")
		else:
			l.over = true
			var old := l
			l = null
			old.queue_free()
			_start.call_deferred()
		return
	if l.over or _arrived(x):
		if l.get("_scene") == "home" and l.hud.meter:
			print("GRESKA: natpis bosa je ostao posle pobede")
		_done("bot je stigao")
		return
	if l.player.position.distance_to(_last_at) > 130.0 or l.get("_scene") == "boss":
		_last_at = l.player.position
		_since = _time
	if _time > _cap or _time - _since > 30.0:
		_done("BOT JE ZAPEO na polju %.1f red %.1f, plan %d, upravlja %s, prelaz %s" % [x, l.player.position.y / T, _plan, l.player.control, Wipe.busy])
		return
	if l.player.control and not Wipe.busy:
		_think(x)
	else:
		_press("jump", false)


func _why() -> String:
	var p := l.player
	if p.position.y > 350:
		return "rupa"
	for t in l.things:
		if t is Foe and t.box().grow(20).intersects(p.rect()):
			return (t.get_script() as GDScript).get_global_name()
	return "vozilo ili mastilo"


func _done(what: String) -> void:
	print("%s: %.0f s, novcica %d, artefakt %s, pogibija %d" % [what, _time, l.coin_count if l else 0, l.has_artifact if l else false, _deaths.size()])
	for d in _deaths:
		print("   ", d)
	set_physics_process(false)
	if _meter:
		_meter.call("report")
	Progress.reset()
	get_tree().quit()


func _press(a: String, on: bool) -> void:
	if on and not Input.is_action_pressed(a):
		Input.action_press(a)
	elif not on and Input.is_action_pressed(a):
		Input.action_release(a)


func _go(dir: float) -> void:
	_press("move_right", dir > 0.0)
	_press("move_left", dir < 0.0)
	_dir = dir


func _jump(ticks := 22) -> void:
	if _hold <= 0 and _rest <= 0:
		_hold = ticks
		_rest = ticks + 4


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	_press("jump", _hold > 0)
	if Engine.get_physics_frames() % 10 == 0:
		_press("move_up", false)
	if l.zone.x > 13000.0:
		_court(p)
	elif l.get("_scene") == "boss":
		_boss(p)
	elif x > 97.4 and x < 128.0:
		_traffic(p)
	elif x > 135.0 and x < 178.4:
		_ride(p, x)
	elif x > 203.0 and x < 249.0:
		_streets(p, x)
	elif x > 288.2 and x < 306.6 and p.position.y < 8.6 * T:
		_lift(p, x)
	elif x > 273.2 and x < 288.0 and p.position.y > 8.0 * T and p.is_on_floor() and _stamp_far(p):
		var d := 275.4 * T - p.position.x            # sa ulice prvo na skelu
		_go(signf(d) if absf(d) > 8 else 0.0)
		if absf(d) < 24:
			_jump()
	else:
		_run_right(p, x)


func _stamp_far(p: Jovana) -> bool:
	for t in l.things:
		if t is Stamp and t.beaten <= 0.0 and absf(t.position.x - p.position.x) < 70:
			return false
	return true


## Obicno trcanje: skoci pred rupom, preprekom i protivnikom.
func _run_right(p: Jovana, x: float) -> void:
	_go(1.0)
	if not p.is_on_floor():
		# u vazduhu: spusti se na protivnika koji je ispod
		return
	var ahead := p.position.x + 26.0
	if l.floor_y(ahead, p.position.y) == INF and l.floor_y(ahead + 30, p.position.y) == INF and not _platform_under(ahead, p.position.y):
		_jump()
	elif p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24, 0)):
		_jump()
	elif x > 271.0 and x < 288.0 and p.position.y < 7.5 * T:
		if _edge(p):
			_jump()
	for t in l.things:
		if t is Foe and t.beaten <= 0.0 and not t is Runner:
			var d := t.position.x - p.position.x
			var reach := 84.0 if t is Tyre else 62.0
			if d > -6 and d < reach and absf(t.position.y - p.position.y) < 50.0:
				_jump(16)
			if t is Stamp and d > -6 and d < 130 and t.get("_state") != 0 and _hold <= 0:
				_go(-1.0 if d < 95 else 0.0)            # sacekaj da pecat padne, pa onda na njega


func _platform_under(x: float, y: float) -> bool:
	var s := l.get_world_2d().direct_space_state
	return not s.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x, y - 6), Vector2(x, y + 60))).is_empty()


func _edge(p: Jovana) -> bool:
	return not _platform_under(p.position.x + 14, p.position.y)


func _cars(i: int) -> Array:
	var n := 0
	for t in l.things:
		if t is Traffic:
			if n == i:
				return t._vans
			n += 1
	return []


func _traffic(p: Jovana) -> void:
	_go(1.0)
	if p.is_on_floor() and p.position.y < 200.0:    # sa platforme silazi tek kad je put prazan
		for v: Dictionary in _cars(0):
			if v.x > p.position.x - 60 and v.x < p.position.x + 330.0:
				_go(0.0)
		return
	for v: Dictionary in _cars(0):
		var d: float = v.x - 54.0 - p.position.x
		if p.is_on_floor() and p.position.y > 280 and d > -10 and d < 118.0:
			_jump()
		if p.is_on_floor() and absf(v.x - p.position.x) < 60.0 and p.position.x > v.x + 36:
			_jump()                                 # sa krova skoci pre zadnjeg kraja
	if p.is_on_floor() and p.position.x > 124.0 * T:
		_jump()


func _ride(p: Jovana, x: float) -> void:
	var under: Dictionary = {}
	var soon: Dictionary = {}
	for v: Dictionary in _cars(1):
		if absf(v.x - p.position.x) < 58.0:
			under = v
		if v.x < p.position.x and v.x > p.position.x - 200.0:
			soon = v
	if x < 137.0 and p.position.y < 240.0:       # ceka vozilo na ivici
		if not under.is_empty() and under.x > p.position.x - 6:
			_go(1.0)
		else:
			_go(1.0 if x < 136.5 else 0.0)
		return
	if under.is_empty():
		_go(0.0)
		return
	var off: float = under.x + 8 - p.position.x
	_go(signf(off) if absf(off) > 8.0 else 0.0)
	if p.is_on_floor():
		for bx: float in [147.0, 156.0, 169.0]:
			var d := bx * T - p.position.x
			if d > 0.0 and d < 46.0:
				_jump()
	if x > 176.6:
		_go(1.0)


func _streets(p: Jovana, x: float) -> void:
	var alleys: Array = l.get("alleys")
	if _plan == 1 and (l.has_artifact or not _phone):
		_plan = 2
	if _plan == 0 and l._said.get("again", false):
		_plan = 1
	var goal: Alley = alleys[[0, 2, 1][_plan]]
	var d := goal.position.x - p.position.x
	if absf(d) < 12.0 and p.is_on_floor():
		_go(0.0)
		if goal.near and (_plan != 2 or goal.lamp):
			_press("move_up", Engine.get_physics_frames() % 10 == 5)
		return
	if d > 0.0:
		_run_right(p, x)
	else:
		_go(-1.0)
		for t in l.things:
			if t is Foe and t.beaten <= 0.0 and p.is_on_floor():
				var k := p.position.x - t.position.x
				if k > -6 and k < 62.0:
					_jump(16)


func _court(p: Jovana) -> void:
	if l.has_artifact:
		var e: Alley = l.get("court_exit")
		var d := e.position.x - p.position.x
		_go(signf(d) if absf(d) > 10 else 0.0)
		if absf(d) <= 10 and e.near:
			_press("move_up", Engine.get_physics_frames() % 10 == 5)
		if p.is_on_floor() and p.test_move(p.global_transform.translated(Vector2(0, -13)), Vector2(signf(d) * 20, 0)):
			_jump()
		return
	for t in l.things:
		if t is Runner:
			var d := t.position.x - p.position.x
			_go(signf(d) if absf(d) > 5 else 0.0)
			if p.is_on_floor() and (absf(d) < 60 or p.test_move(p.global_transform.translated(Vector2(0, -13)), Vector2(signf(d) * 20, 0))):
				_jump(18)


func _lift(p: Jovana, x: float) -> void:
	var li: Lift = l.get("lift")
	var mid := li.position.x + 48
	var b: LiftButton = l.get("button")
	if not b.pressed:                                 # prvo dugme
		var d := b.position.x - p.position.x
		_go(signf(d) if absf(d) > 9.0 else 0.0)
		if absf(d) <= 9.0 and b.near:
			_press("move_up", Engine.get_physics_frames() % 10 == 5)
	elif x < 293.0:
		if li.on and li.position.x < 294.2 * T or x < 291.6:
			_go(1.0)
		else:
			_go(0.0)
		if x > 292.6 and li.on and li.position.x < 295.0 * T and p.is_on_floor():
			_jump(8)
	elif li.position.x > 302.6 * T:
		_go(1.0)
		if p.position.x > li.position.x + 78 and p.is_on_floor():
			_jump(14)
	else:
		_go(signf(mid - p.position.x) if absf(mid - p.position.x) > 12 else 0.0)


func _boss(p: Jovana) -> void:
	var b: Bus = l.get("bus")
	var mid := (b.left + b.right) / 2
	var d := b.position.x - p.position.x
	if b.state == "stun":
		var h := b.hatch_x() - p.position.x
		_go(signf(h) if absf(h) > 7 else 0.0)
		if p.is_on_floor() and (absf(h) < 66 or p.position.y > 280 and absf(d) < 170):
			_jump()
		return
	# izmedju zaleta: ode na platformu dalju od autobusa
	var plat := 362.5 * T if b.position.x > mid else 374.5 * T
	if p.position.y > 200:
		var k := plat - p.position.x
		_go(signf(k) if absf(k) > 10 else 0.0)
		if absf(k) < 30 and p.is_on_floor():
			_jump()
	else:
		_go(0.0)
	for t in l.things:
		if t is Tyre and t.beaten <= 0.0 and p.is_on_floor() and p.position.y > 280 and absf(t.position.x - p.position.x) < 70:
			_jump()
