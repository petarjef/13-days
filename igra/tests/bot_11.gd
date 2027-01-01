extends "res://tests/bot.gd"
## Bot za 11. dan: autici, veliki tocak, rolerkoster, arkadni aparat, patke, snagator i ringispil. --nophone: ne igra na aparatu.

const DECKS := [[129.6, 145.6, 0.0], [277.0, 281.0, -1.4], [282.6, 286.6, -0.4], [285.4, 289.4, 1.0], [291.6, 295.6, 3.6]]
const AIRTIME := 0.69

var _want := INF                # gde hoce da doskoci


func _init() -> void:
	_day = 11
	_to = 9999.0


func _place() -> void:
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.player.position = Vector2(_from * T, 9 * T)
	for k: String in ["professor", "jack", "cars"]:
		l._said[k] = true
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to


func _physics_process(delta: float) -> void:
	super(delta)
	if not l or not is_instance_valid(l) or l.player.dead:
		return
	var c: Coaster = l.get("coaster")
	var g: ArcadeGame = l.get("game")
	if l.get("_scene") == "wait":                   # dok traje mala igra, ne broji se da je zapeo
		_since = _time
	if c.riding:
		_cart(c)
	elif g and is_instance_valid(g):
		_play_arcade(g)


func _cart(c: Coaster) -> void:
	_rest -= 1
	if _rest > 0 or c._air or c.position.x < 150.0 * T:
		return
	var now := false
	for h in c.holes:
		now = now or c.position.x < h.x and h.x - c.position.x < 26.0
	for b in c.bars:
		now = now or c.position.x < b and b - c.position.x < 92.0
	if now:                                         # jedan pritisak, a otpusti ga sledeci korak
		_press("jump", true)
		_rest = 12


func _play_arcade(g: ArcadeGame) -> void:
	var best := INF
	var go := 0.0
	for d in g._drops:
		var t := (114.0 - d.y) / 62.0
		if d.z == 4:
			if t > -0.15 and t < 0.45 and absf(d.x - g.px) < 20.0:
				go = -1.0 if d.x > g.px else 1.0
				best = -1.0
				break
			continue
		if t > 0.0 and absf(d.x - g.px) < 128.0 * t + 12.0 and t < best:
			best = t
			go = signf(d.x - g.px) if absf(d.x - g.px) > 4.0 else 0.0
	_go(go)


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	if l.get("_scene") == "boss":
		_fight(p)
	elif not p.is_on_floor():
		_fly(p, x)
	else:
		_want = INF
		_walk(p, x)
	_press("jump", _hold > 0)


## Platforme koje se krecu: [sredina, visina, brzina, pola sirine].
func _moving() -> Array:
	var out := []
	for t in l.things:
		if t is Dodgem:
			out.append([t.position.x, t.position.y - Dodgem.TALL, t.dir * t.speed if t._wait <= 0.0 else 0.0, 40.0, t])
		elif t is DuckRow:
			for i in t._bodies.size():
				if t.up(i):
					out.append([t.duck_x(i), t.position.y, -DuckRow.SPEED, 23.0, t])
	return out


func _fly(p: Jovana, _x: float) -> void:
	if _want == INF:
		_go(1.0)
		return
	var near := INF
	for m: Array in _moving():
		if absf(m[0] - _want) < absf(near - _want):
			near = m[0]
	if absf(near - _want) < 70.0:
		_want = near
	var d := _want - p.position.x
	_go(signf(d) if absf(d) > 9.0 else 0.0)


func _hop_to(p: Jovana, min_ahead: float) -> void:
	for m: Array in _moving():
		var then: float = m[0] + m[2] * AIRTIME
		var d := then - p.position.x
		if d > min_ahead and d < 128.0:
			_want = m[0]
			_go(1.0)
			_jump(24)
			return


func _walk(p: Jovana, x: float) -> void:
	_go(1.0)
	for t in l.things:
		if t is Jack:
			var d := t.position.x - p.position.x
			if d > 20.0 and d < 96.0 and absf(t.position.y - p.position.y) < 50.0:
				if t._clock < Jack.SHUT + Jack.RATTLE - 0.75 and t._up < 0.1:
					if d < 74.0:
						_jump(24)
				elif d < 80.0:
					_go(-1.0 if d < 62.0 else 0.0)
				return
			if absf(d) <= 20.0 and p.position.y < t.position.y - 20.0:
				return
	if x > 58.6 and x < 86.0:
		if x < 60.2 and x > 59.4 or x > 60.2:
			var last := p.position.x > 79.0 * T
			for m: Array in _moving():               # na krovu ostani u sredini
				if absf(m[0] - p.position.x) < 52.0 and x > 60.2:
					var off: float = m[0] + 14.0 - p.position.x
					_go(signf(off) if absf(off) > 8.0 else 0.0)
			if x < 60.2:
				_go(0.0)
			if last and p.position.x > 83.0 * T:
				_go(1.0)
				_jump(24)
			elif not last:
				_hop_to(p, 60.0)
		return
	if x > 114.0 and (x < 127.0 or x < 129.6 and p.position.y < 8.5 * T):
		_ferris(p, x)
		return
	if x > 126.6 and x < 134.0 and p.position.y > 8.0 * T:
		_go(-1.0)
		return
	if _phone and not l.has_artifact and x > 226.0 and x < 236.0:
		var d := 229.0 * T - p.position.x
		_go(signf(d) if absf(d) > 8.0 else 0.0)
		_press("move_up", absf(d) < 20.0 and Engine.get_physics_frames() % 20 == 0)
		return
	if x > 246.0 and x < 266.0:
		if x < 247.0:
			_go(0.0)
		if p.position.x > 262.6 * T:
			_go(1.0)
			_jump(24)
			return
		_go(0.0)
		_hop_to(p, 40.0)
		return
	if x > 270.0 and x < 275.4 and p.position.y > 8.0 * T:       # samo naleti na jastuk
		return
	for s: Array in DECKS:
		if p.position.x > s[0] * T - 12.0 and p.position.x < s[1] * T - 14.0 and absf(p.position.y - s[2] * T) < 4.0:
			return
	if p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24, 0)):
		_jump(24)
		return
	if l.floor_y(p.position.x + 14.0, p.position.y) == INF:
		_jump(24)


func _ferris(p: Jovana, _x: float) -> void:
	var f: Ferris = l.get("ferris")
	var on := -1
	for i in f.count:
		var at := f.position + f.hub(i) + Vector2(0, Ferris.SEAT)
		if absf(at.x - p.position.x) < 50.0 and absf(at.y - p.position.y) < 8.0:
			on = i
	if on >= 0:
		var at := f.position + f.hub(on) + Vector2(0, Ferris.SEAT)
		var off := at.x + (26.0 if at.x > f.position.x + 150.0 else 0.0) - p.position.x
		_go(signf(off) if absf(off) > 6.0 else 0.0)
		if at.y < -6.0 and at.x > f.position.x + 100.0:
			_go(1.0)
			_jump(24)
		return
	_go(1.0 if p.position.x < 116.2 * T else 0.0)
	for i in f.count:
		var at := f.position + f.hub(i) + Vector2(0, Ferris.SEAT)
		if at.y > Level.BASE - 70.0 and at.x - p.position.x > 30.0 and at.x - p.position.x < 110.0:
			_go(1.0)
			_jump(20)


func _fight(p: Jovana) -> void:
	var c: Carousel = l.get("carousel")
	var h := c.head()
	var vx := -sin(c.angle(0)) * Carousel.R * c.speed
	var danger := false
	for t in l.things:
		if t is FairBall and absf(t.position.x + t.vel.x * 0.25 - p.position.x) < 44.0 and t.position.y > p.position.y - 110.0:
			danger = true
	if not p.is_on_floor():
		if p.position.y < h.y + 40.0 and c.front(0) and absf(h.x - p.position.x) < 150.0 and p.velocity.y > -350.0 and c.state == "ride":
			var d := h.x + vx * 0.1 - p.position.x
			_go(signf(d) if absf(d) > 8.0 else 0.0)
		elif _want != INF:
			_go(signf(_want - p.position.x) if absf(_want - p.position.x) > 10.0 else 0.0)
		return
	var on := -1                                    # na kom je konju
	for i in range(1, Carousel.SLOTS):
		if c.front(i) and absf(c._bodies[i].global_position.x - p.position.x) < 40.0 and absf(c._bodies[i].global_position.y - 4.0 - p.position.y) < 10.0:
			on = i
	if on >= 0:
		var b := c._bodies[on].global_position.x
		_go(signf(b - p.position.x) if absf(b - p.position.x) > 8.0 else 0.0)
		var d := h.x + vx * 0.55 - p.position.x
		if c.state == "ride" and c.front(0) and c.depth(0) > 0.2 and absf(d) < 118.0 and absf(h.x - p.position.x) > 34.0:
			_want = h.x
			_go(signf(d))
			_jump(24)
		elif c.depth(on) < 0.3 or danger:
			_want = clampf(p.position.x + (90.0 if p.position.x < c.position.x else -90.0), 302.0 * T, 321.0 * T)
			_jump(16)
		return
	# na postolju: skloni se od Profesora, pa na prvog konja uz njega
	var away := absf(h.x - p.position.x)
	if c.front(0) and away < 80.0 or danger:
		_want = p.position.x + (-110.0 if h.x > p.position.x else 110.0)
		_want = clampf(_want, 301.4 * T, 321.6 * T)
		_go(signf(_want - p.position.x))
		if away < 60.0 or danger:
			_jump(18)
		return
	var best := INF
	for i in [1, Carousel.SLOTS - 1, 2, 4]:
		if not c.front(i) or c.depth(i) < 0.35 or c.state != "ride":
			continue
		var bx := c._bodies[i].global_position.x - sin(c.angle(i)) * Carousel.R * c.speed * 0.5
		if absf(bx - p.position.x) < absf(best):
			best = bx - p.position.x
	if best != INF:
		_go(signf(best) if absf(best) > 12.0 else 0.0)
		if absf(best) < 90.0:
			_want = p.position.x + best
			_jump(20)
	else:
		_go(0.0)
