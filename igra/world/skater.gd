class_name Skater
extends Petar
## Petar na klizaljkama. Ima pravo telo sa istom fizikom kao Jovana (skok, led, zidovi, skakaonice), samo sto njime upravlja _think:
## follow: kliza za njom, malo sporije, i sam skace preko rupa, smetova, pingvina i Sneska. goal: ide do tog mesta, isto tako.
## Kad ostane van kadra, sustigne je tamo gde se ne vidi. Inace stoji, skace (hop), vrti je oko sebe (spin) ili je drzi za ruku (holding).

signal released(well: bool)

const SHEET := preload("res://assets/day10/petar.png")
const HANDS := preload("res://assets/day10/hands.png")
const TURN := 36.0              # poluprecnik kruga kad je vrti
const NEAR := 54.0              # koliko je iza nje
const GRAB := 34.0              # koliko je iza nje kad se drze za ruke
const CRUISE := 265.0           # malo sporiji od nje (290)
const LEAP := 300.0             # kojom brzinom leti preko rupe
const WIDEST := 160.0           # siru rupu ne preskace
const STEEP := 105.0            # na visi zid moze samo preko skakaonice

var follow := false
var pace := 300.0               # kojom brzinom ide do goal
var spin := false
var holding := false            # drze se za ruke
var carried := false            # nivo ga sam nosi (luk preko rolbe)
var fling := Vector2(470, -720)
var body := Jovana.new()        # nevidljivo telo: ista fizika
var _air := false
var _up := 0                    # koliko koraka nije na podu
var _last := Vector2.INF
var _ground := Level.BASE       # visina poslednjeg poda
var _want := 0.0
var _leap := 0.0                # smer skoka dok ne predje _leap_to
var _leap_to := 0.0
var _back_to := INF             # vraca se po zalet
var _rush := false
var _sent := 0.0                # jos drzi ruke gore posle bacanja
var _near: Array[Dictionary] = []
var _phi := 0.0
var _rate := 0.0


func _ready() -> void:
	body.visible = false
	body.top_level = true
	body.collision_layer = 0
	body.control = false
	body.skates = true
	body.add_collision_exception_with(level.player)
	add_child(body)


## Skoci u mestu.
func hop() -> void:
	if not _air:
		_air = true
		body.auto_jump = true
		Sound.play("jump", 0.4)


func start_follow() -> void:
	follow = true
	goal = INF


func stay() -> void:
	follow = false
	_back_to = INF
	_rush = false


## Dodje iz pravca side (-1 levo, 1 desno), sa prvog poda van kadra. false ako ga tamo nema.
func enter(side: float) -> bool:
	var at := _spot(side, 16)
	if at != Vector2.INF:
		position = at
		_settle()
	return at != Vector2.INF


## Prvo slobodno mesto na podu iza ivice kadra; INF ako ga nema ni posle far pokusaja.
func _spot(side: float, far: int) -> Vector2:
	var from := level.view.position.x - 28.0 if side < 0.0 else level.view.end.x + 28.0
	for i in far:
		var x := from + side * i * 12.0
		var a := _highest(x - 14.0)
		if a != INF and a == _highest(x + 14.0) and not _taken(x):
			return Vector2(x, a)
	return Vector2.INF


func _highest(x: float) -> float:
	var y := INF
	for f in level.floors:
		if x >= f.x0 and x < f.x1:
			y = minf(y, f.y)
	return y


func _taken(x: float) -> bool:
	return level.things.any(func(t: Thing) -> bool: return (t is Foe or t is SnowPile or t is SnowRamp) and x > t.position.x - 60.0 and x < t.position.x + 90.0)


## Nivo ga je premestio: telo krece odatle, iz mesta.
func _settle() -> void:
	body.position = position
	body.stop()
	body.auto_dir = 0.0
	_last = position
	_leap = 0.0
	_back_to = INF
	_rush = false
	_up = 0


func tick(delta: float) -> void:
	_time += delta
	_sent = maxf(_sent - delta, 0.0)
	queue_redraw()
	var p := level.player
	if spin:
		_spin_step(p, delta)
		return
	if holding:
		position = p.position - Vector2(GRAB, 0)
		flip = false
		_air = false
		_settle()
		return
	if position != _last:
		_settle()
	if carried:
		_air = true
		return
	_catch_up(p)
	_think(p)
	body.tick(delta)
	_bump()
	position = body.position
	_last = position
	_up = 0 if body.is_on_floor() else _up + 1
	if _up == 0:
		_ground = position.y
	for t in level.things:                          # skakaonica ga baci isto kao nju
		if t is SnowRamp and absf(t.position.x - position.x) < 90.0:
			var flying := body.velocity.y < 0.0
			t.touch(body)
			position = body.position
			_last = position
			var d := position.x - t.position.x
			if body.velocity.y < 0.0 and not flying:
				_leap = 1.0
				_leap_to = t.position.x + 280.0
				_rush = false
			elif d > 0.0 and d < 78.0 and position.y > t.position.y - 44.0:
				_up = 0
				if d > 30.0 and body.velocity.x < 0.0 and _want > 0.0:
					_back_to = t.position.x - 190.0
	_air = _up > 2
	if absf(body.velocity.x) > 20.0:
		flip = body.velocity.x < 0.0
	elif follow:
		flip = p.position.x < position.x
	if not _air and absf(body.velocity.x) > 60.0 and Engine.get_physics_frames() % 11 == 0:
		level.fx.burst(position + Vector2(8.0 if flip else -8.0, -1), 1, Color.WHITE, 50.0, 200.0, 2, 0.3)


## Ostao je van kadra ili je upao u rupu: ako se ni cilj ne vidi, vec je tamo, a inace dolazi sa ivice kadra.
func _catch_up(p: Jovana) -> void:
	var v := level.view
	var fell := position.y > Level.BASE + 90.0
	if not fell and position.x > v.position.x - 40.0 and position.x < v.end.x + 40.0:
		return
	var to := p.position.x
	var at := Vector2.INF
	if goal != INF:                                 # samo sa svoje strane: preko pukotine ne moze nazad
		to = goal
		at = _spot(-1.0 if position.x < goal else 1.0, 60)
		if at == Vector2.INF or goal < v.position.x - 40.0 or goal > v.end.x + 40.0:
			position = Vector2(goal, _highest(goal))
			goal = INF
			_settle()
			return
	elif follow and p.is_on_floor() and not p.dead:
		var side := -1.0 if p.velocity.x > 60.0 or position.x < to and p.velocity.x > -60.0 else 1.0
		at = _spot(side, 16)
		if at == Vector2.INF:
			at = _spot(-side, 16)
	if at != Vector2.INF and (fell or absf(at.x - to) < absf(position.x - to) - 12.0):
		position = at
		_settle()


# ---------------------------------------------------------------- kuda i kada skace

func _think(p: Jovana) -> void:
	_want = 0.0
	if _back_to != INF:
		_want = -280.0
		if position.x <= _back_to:
			_back_to = INF
			_rush = true
	elif goal != INF:
		var d := goal - position.x
		if absf(d) < 4.0 and body.is_on_floor():
			position.x = goal
			goal = INF
			_settle()
			return
		_want = signf(d) * minf(pace, sqrt(960.0 * absf(d)) + 10.0)
	elif follow and not p.dead:
		_want = LEAP if _rush else _behind(p)
	var dir := signf(_want)
	if body.is_on_floor():
		if dir != 0.0:
			_look_ahead(p, dir)
		_dodge(dir)
	elif _leap != 0.0:                               # iznad rupe se ne koci
		if (position.x - _leap_to) * _leap < 0.0:
			_want = _leap * maxf(absf(_want), LEAP)
		else:
			_want = maxf(_want * _leap, 0.0) * _leap
			_aim()
	if body.is_on_floor() and not body.auto_jump:
		_leap = 0.0
	if _want == 0.0 and _leap != 0.0:
		body.auto_dir = _leap
		body.top = 0.0
	else:
		body.auto_dir = signf(_want)
		body.top = absf(_want)


## Dok pada: ako bi doskocio u rupu, na smet ili protivnika, skrati ili produzi skok.
func _aim() -> void:
	var v := body.velocity
	var below := level.floor_y(position.x, position.y)
	var h := (below if below != INF else _ground) - position.y
	if v.y < 0.0 or h < 8.0:
		return
	var t := (sqrt(v.y * v.y + 2.0 * Jovana.FALL * h) - v.y) / Jovana.FALL
	_look_near()
	var land := position.x + v.x * t
	if _top(land - 10.0) == INF or _top(land + 10.0) == INF:
		for i in range(0, 200, 8):                  # koja je ivica bliza
			if _top(land - _leap * (i + 12.0)) != INF:
				_want = 20.0 * _leap
				break
			if _top(land + _leap * (i + 12.0)) != INF:
				_want = 470.0 * _leap
				break
	for o in level.things:
		if o is SnowPile or o is Foe and (o as Foe).beaten <= 0.0:
			var at := o.position.x + ((o as Penguin).going() * t if o is Penguin else 0.0)
			var wide := (o as Foe).wide / 2 + 16.0 if o is Foe else 38.0
			if absf(at - position.x - v.x * t) < wide and absf(o.position.y - position.y - h) < 20.0:
				_want = 30.0 * _leap if (at - position.x) * _leap > wide * 0.6 else 360.0 * _leap


## Kojom brzinom da bi ostao malo iza nje. Ako ona ide ka njemu, saceka da prodje.
func _behind(p: Jovana) -> float:
	var d := p.position.x - position.x
	var v := p.velocity.x
	if absf(v) > 60.0:
		if d * v < 0.0:
			return 0.0
		return signf(v) * clampf(absf(v) + (absf(d) - NEAR) * 3.0, 0.0, CRUISE)
	if absf(d) < NEAR + 14.0:
		return 0.0
	return signf(d) * minf(CRUISE, sqrt(960.0 * (absf(d) - NEAR)))


func _look_near() -> void:
	_near = level.floors.filter(func(f: Dictionary) -> bool: return f.x1 > position.x - 340.0 and f.x0 < position.x + 340.0)


## Rupa, zid i skakaonica ispred.
func _look_ahead(p: Jovana, dir: float) -> void:
	_look_near()
	for t in level.things:
		if t is SnowRamp:
			var d := t.position.x - position.x
			if dir > 0.0 and d > -76.0 and d < 190.0 and (goal != INF or _rush or p.position.x > t.position.x + 78.0):
				_want = maxf(_want, LEAP)             # zalet
				return
			if dir < 0.0 and d < -60.0 and d > -112.0:
				_jump(-1.0, t.position.x - 24.0)
				return
	var v := absf(body.velocity.x)
	var edge := INF
	var x := 12.0
	while x < 12.0 + v * v / 1500.0 + 16.0:
		var y := _top(position.x + dir * x)
		if y == -INF:                               # zid
			var high := position.y - _highest(position.x + dir * x)
			if high > STEEP:
				if dir > 0.0 and x < 40.0:
					_look_for_run_up()
			elif x < 24.0 + v * 0.09:
				_jump(dir, position.x + dir * (x + 24.0))
			return
		if y == INF:
			edge = x
			break
		x += 6.0
	if edge == INF:
		return
	var land := INF
	x = edge + 12.0
	while x < edge + WIDEST:
		if absf(_top(position.x + dir * x)) != INF:
			land = x
			break
		x += 8.0
	var there := position.x + dir * edge
	var beyond := ((goal if goal != INF else p.position.x) - there) * dir
	if land == INF or beyond < 4.0:
		_want = 0.0                                 # stane na ivici
	elif edge < 13.0 + v * 0.02:
		_jump(dir, position.x + dir * (land + 20.0))


## Pod na koji moze da stane u tacki x: INF je rupa, -INF zid.
func _top(x: float) -> float:
	var best := INF
	for f in _near:
		if x >= f.x0 and x < f.x1:
			if f.y < position.y - 14.0:
				return -INF
			best = minf(best, f.y)
	if best == INF:
		for t in level.things:
			if t is ThinIce and absf(t.position.x - x) < ThinIce.WIDE / 2 - 2.0 and t.position.y > position.y - 20.0:
				# na santu koju je ona vec nagazila ne skace: pukla bi pre nego sto je predje
				var far := body.is_on_floor() and absf(t.position.x - position.x) > ThinIce.WIDE / 2
				if (t as ThinIce).holds(1.1 if far else 0.0):
					return t.position.y
	return best


func _look_for_run_up() -> void:
	for t in level.things:
		if t is SnowRamp and t.position.x < position.x + 20.0 and t.position.x > position.x - 320.0:
			_back_to = t.position.x - 190.0


## Smet, pingvin i Snesko: preskoci ih na vreme, i kad stoji u mestu. Ispod ledenice koja pada se ne ide.
func _dodge(dir: float) -> void:
	for t in level.things:
		var d := t.position.x - position.x
		if absf(d) > 200.0 or absf(t.position.y - position.y) > 20.0 and not t is Icicle:
			continue
		if t is Icicle:
			if (t as Icicle).loose() and d * dir > 12.0 and absf(d) < 34.0 + absf(body.velocity.x) * 0.2:
				_want = 0.0
			continue
		var wide := 0.0
		var v := 0.0
		var soon := 0.1
		if t is SnowPile:
			wide = 23.0
		elif t is Foe and (t as Foe).beaten <= 0.0:
			wide = (t as Foe).wide / 2
			if t is Penguin:
				v = (t as Penguin).going()
			else:
				soon = 0.16
		else:
			continue
		var side := signf(d)
		var closing := (body.velocity.x - v) * side
		if closing > 20.0 and (absf(d) - wide - 10.0) / closing < soon:
			_jump(dir, t.position.x + dir * (wide + 30.0))


func _jump(dir: float, to: float) -> void:
	body.auto_jump = true
	_leap = dir
	_leap_to = to


## Ako bas padne na pingvina ili Sneska, zgazi ga kao i ona.
func _bump() -> void:
	if body.velocity.y <= 0.0 and not body.just_landed:
		return
	for t in level.things:
		if t is Foe and (t as Foe).beaten <= 0.0 and absf(t.position.x - body.position.x) < 60.0:
			var b := (t as Foe).box()
			if b.intersects(body.rect()) and body.prev_y <= b.position.y + (t as Foe).soft:
				body.position.y = minf(body.position.y, b.position.y)
				body.bounce()
				(t as Foe).stomped()


# ---------------------------------------------------------------- okret

## Uhvati je za ruke i zavrti. Skok je pusta: dok ide nadesno, odskoci daleko.
func begin_spin() -> void:
	follow = false
	spin = true
	_phi = PI
	_rate = 3.0
	level.player.control = false
	level.player.stop()
	Sound.play("gust", 0.5)


## Da li bi je sada pustio preko pukotine.
func good() -> bool:
	return cos(_phi) > 0.25


func _spin_step(p: Jovana, delta: float) -> void:
	_rate = minf(_rate + 5.0 * delta, 10.5)
	_phi = fposmod(_phi + _rate * delta, TAU)
	p.position = position + Vector2(cos(_phi) * TURN, sin(_phi) * 5.0 - 3.0)
	p.velocity = Vector2.ZERO
	p.facing = 1 if sin(_phi) < 0.0 else -1
	p.z_index = 30 if sin(_phi) > 0.0 else 27
	if Engine.get_physics_frames() % 4 == 0:
		level.fx.burst(p.position, 1, Color.WHITE, 50.0, 160.0, 2, 0.35)
	if Input.is_action_just_pressed("jump") and _rate > 4.5:
		spin = false
		var well := good()
		p.z_index = 30
		p.control = true
		p.position = position + Vector2(TURN * signf(cos(_phi)), -4)
		p.throw(fling if well else Vector2(-170, -250))
		flip = not well
		_sent = 0.55
		Sound.play("jump")
		released.emit(well)


# ---------------------------------------------------------------- crtanje

func _draw() -> void:
	var blink := fmod(_time, 3.4) > 3.25
	var moving := absf(level.player.velocity.x if holding else body.velocity.x) > 25.0
	var f := 1 if blink else 0
	if spin:
		f = [2, 0, 2, 0][int(_phi / TAU * 4.0) % 4]
		flip = _phi > PI
	elif _sent > 0.0:
		f = 12
	elif _air:
		f = 10 if carried or body.velocity.y < 60.0 else 11
	elif moving:
		f = 6 + int(_time * 4.5) % 4
	elif waving:
		f = 4 + int(_time * 5.0) % 2
	elif front:
		f = 3 if blink else 2
	if holding:                                     # spojene ruke vire izmedju njih, iza oboje
		draw_texture(HANDS, Vector2(3, -40))
	var hers := level.player.position - position
	if spin and hers.y < -3.0:
		_arms(hers)
	strip(SHEET, 48, f, Vector2(-24, -75), flip and not front and not waving)
	if spin:
		if hers.y >= -3.0:
			_arms(hers)
		if good() and _rate > 4.5:                  # strelica kuda bi odletela
			for i in 3:
				var x := 66.0 + i * 15.0
				for j in 6:
					draw_rect(Rect2(x + j, -62 - i * 12 - 6 + j, 2, 12 - j * 2), Color("f8dd8b"))


## Njegov i njen rukav, savijeni u laktu, a sake spojene na pola puta izmedju njih.
func _arms(hers: Vector2) -> void:
	var side := clampf(hers.x / TURN, -1.0, 1.0)
	var hand := hers * 0.5 + Vector2(0, -24)
	var mine := Vector2(side * 7.0, -36)
	var her := hers + Vector2(-side * 7.0, -33)
	for part: Array in [[mine, Color("28366a"), Color("4c6094")], [her, Color("32303c"), Color("5c586e")]]:
		var from: Vector2 = part[0]
		var elbow := (from + hand) / 2.0 + Vector2(0, 4)
		for pass_ in 2:
			for i in 9:
				var k := i / 8.0
				var at := (from.lerp(elbow, k).lerp(elbow.lerp(hand, k), k)).round()
				if pass_ == 0:
					draw_rect(Rect2(at - Vector2(3, 2), Vector2(7, 5)), Color("140e14"))
					draw_rect(Rect2(at - Vector2(2, 3), Vector2(5, 7)), Color("140e14"))
				else:
					draw_rect(Rect2(at - Vector2(2, 2), Vector2(5, 5)), part[1])
	var h := hand.round()
	draw_rect(Rect2(h - Vector2(4, 3), Vector2(8, 6)), Color("78463c"))
	draw_rect(Rect2(h - Vector2(3, 2), Vector2(6, 4)), Color("f7cdae"))
