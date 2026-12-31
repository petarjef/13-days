extends "res://tests/bot.gd"
## Bot za 5. dan. Isti argumenti kao bot.gd, a --nophone znaci da ne kupuje kaput.

var _look_wait := 0
var _lure := false


func _init() -> void:
	_day = 5
	_to = 9999.0


func _place() -> void:
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.set("alive", _from > 35.0)
	l.player.position = Vector2(_from * T, 250.0 if _from < 66.0 or _from > 151.0 else -10.0 if _from < 104.0 else -260.0)
	l._snap_camera()


func _arrived(x: float) -> bool:
	return x >= _to


func _think(x: float) -> void:
	var p := l.player
	_rest -= 1
	_hold -= 1
	_press("jump", _hold > 0)
	var boss: BigDoll = l.get("boss")
	if l.get("_scene") == "boss":
		_fight(p, boss)
		return
	for t in l.things:                              # ceka roletnu ili lift i pazi na manekene
		if t is Shutter and t.open < 0.5 and not t.locked and t.position.x > p.position.x and t.position.x - p.position.x < 74.0:
			_guard(p)
			return
		if t is LiftDoor and not t.used and absf(t.position.y - p.position.y) < 120.0 and x > 120.0 and t.position.x - p.position.x < 330.0:
			var d: float = t.position.x - p.position.x
			if absf(d) > (6.0 if t.open >= 1.0 else 80.0):
				_go(signf(d))
				_hop(p)
				return
			elif t.open < 1.0:
				_guard(p)
				return
			else:
				_go(0.0)
				return
	if x > 66.0 and x < 100.0 and _tents(p, x):
		return
	if _phone and not l.has_artifact and x > 246.0 and x < 252.0 and l.coin_count >= int(l.get("PRICE")) and p.is_on_floor():
		var d := (l.get("_tag") as Node2D).position.x - p.position.x
		_go(signf(d) if absf(d) > 6.0 else 0.0)
		return
	if _phone and x > 206.5 and x < 214.0 and p.position.y < 60.0:
		_go(1.0)
		return
	if _phone and x > 206.5 and x < 214.0:
		var d := 212.4 * T - p.position.x               # na tendu, gore su novcici
		_go(signf(d) if absf(d) > 8.0 else 0.0)
		_hop(p)
		if absf(d) < 84.0:
			_jump(22)
		return
	_run_right(p, x)


## Stoji i okrece se ka blizem manekenu; kad je sa obe strane, gleda onog koji je blizi.
func _guard(p: Jovana) -> void:
	_go(0.0)
	_look_wait -= 1
	var near: Doll
	for t in l.things:
		if t is Doll and t.heap <= 0.0 and absf(t.position.y - p.position.y) < 80.0 and absf(t.position.x - p.position.x) < 330.0:
			if not near or absf(t.position.x - p.position.x) < absf(near.position.x - p.position.x):
				near = t
	if near and absf(near.position.x - p.position.x) < 118.0:
		var d := near.position.x - p.position.x         # preblizu je: na glavu
		if p.is_on_floor():
			_jump(18)
		_go(signf(d) if absf(d) > 5.0 else 0.0)
		return
	if near and _look_wait <= 0 and signf(near.position.x - p.position.x) != p.facing:
		_go(signf(near.position.x - p.position.x))
		_look_wait = 14


## Rupe na spratu: spusti se na tendu ispod, a ako je vec dole, vrati se do najblize.
func _tents(p: Jovana, x: float) -> bool:
	for at: float in [80.0, 94.4]:
		var d := at * T - p.position.x
		if p.position.y > 200.0:
			if x > 86.0 and at < 90.0:
				continue
			_go(signf(d) if absf(d) > 8.0 else 0.0)
			if absf(d) < 84.0:
				_jump(22)
			else:
				_hop(p)
			return true
		if absf(d) < 76.0 and p.position.y > 20.0 and p.velocity.y > 0.0 and not p.is_on_floor():
			_go(signf(d) if absf(d) > 8.0 else 0.0)     # pada kroz rupu: na sredinu tende
			return true
		if d > 0.0 and d < 120.0 and p.position.y > 20.0 and p.is_on_floor():
			_go(1.0)                                    # bez skoka, samo sidje sa ivice
			return true
	return false


func _run_right(p: Jovana, _x: float) -> void:
	_go(1.0)
	_hop(p)
	if not p.is_on_floor():
		return
	var ahead := p.position.x + 22.0
	if not _platform_under(ahead, p.position.y):
		_jump(24)


## Preskoci ili zgazi sve sto joj je ispred.
func _hop(p: Jovana) -> void:
	for t in l.things:
		if t is Foe and t.beaten <= 0.0 and absf(t.position.y - p.position.y) < 74.0:
			if t is Doll and t.heap > 0.0:
				continue
			var d := (t.position.x - p.position.x) * _dir
			if d > -6.0 and d < (118.0 if t is Suitcase else 60.0) and p.is_on_floor():
				_jump(16)
	if p.is_on_floor() and p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24 * _dir, 0)):
		_jump(20)


func _fight(p: Jovana, boss: BigDoll) -> void:
	for t in l.things:
		if t is BigDoll.Hanger and absf(t.position.x - p.position.x) < 90.0 and p.is_on_floor() and absf(t.position.y - p.position.y) < 60.0:
			_jump(18)
		if t is Doll and t.heap <= 0.0 and absf(t.position.y - p.position.y) < 20.0 and absf(t.position.x - p.position.x) < 70.0 and p.is_on_floor():
			_go(signf(t.position.x - p.position.x))
			_jump(12)
			return
	if not p.is_on_floor() and p.position.y > 206.0:
		return
	var sale: BigDoll.Sale = l.get("sale")
	var mid := sale.position.x
	var out := 1.0 if (3 - boss.hp) % 2 else -1.0   # smer ka zidu kod dugmeta koje je na redu
	var push: BigDoll.Push = l.get("pushes")[0 if out < 0.0 else 1]
	var rel := (mid - boss.position.x) * out        # > 0: bos je jos na suprotnoj strani
	if boss.state in ["hit", "stagger"]:
		_lure = true
		_go(0.0)
		return
	if rel < -46.0:
		_lure = true
	if _lure:                                       # odvuce ga na drugu stranu, pa projuri pored njega
		var far := mid - out * 9.0 * T
		_go(signf(far - p.position.x) if absf(far - p.position.x) > 10.0 else 0.0)
		if absf(boss.position.x - p.position.x) < 80.0 and absf(far - p.position.x) < 40.0:
			_lure = false
		return
	if p.position.y > 206.0:                        # sa poda na balkon
		var spot := push.position.x + out * 30.0
		var d := spot - p.position.x
		_go(signf(d) if absf(d) > 10.0 else 0.0)
		if absf(d) < 14.0:
			_go(0.0)
			_jump(24)
		return
	var stand := push.position.x + out * 40.0
	if absf(rel) < 44.0 and push.on and sale.state == "up":
		_go(-out)
	elif absf(stand - p.position.x) > 8.0:
		_go(signf(stand - p.position.x))
	else:
		_go(out if p.facing != int(out) else 0.0)
