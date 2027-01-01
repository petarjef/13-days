extends "res://tests/bot.gd"
## Bot za 10. dan: kliza udesno, skace na vreme, a kod Petra skoci kad i on. --nophone: prodje pored zajednickog skoka.

var _plan_wait := 0.0
var _seen_hop := 0


func _init() -> void:
	_day = 10
	_to = 9999.0


func _place() -> void:
	if _from <= 0.0 or Progress.checkpoint:
		return
	l.player.position = Vector2(_from * T, 9 * T)
	for k: String in ["ice", "go", "professor"]:
		l._said[k] = true
	l.call("_with_petar")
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
	var petar: Skater = l.get("petar")
	_rest -= 1
	_hold -= 1
	if petar.spin:
		_go(0.0)
		if petar.good() and petar._rate > 6.0 and sin(petar._phi) < 0.3:
			_tap()
	elif _phone and not l.has_artifact and x > 218.5 and x < 231.0 and l.get("_duo") != "over":
		_duet(p, petar)
	elif p.is_on_floor():
		_ground(p, x)
	else:
		_go(1.0)
		_land(p)
	_press("jump", _hold > 0)


func _duet(p: Jovana, petar: Skater) -> void:
	var d := petar.position.x - 50.0 - p.position.x
	var brake := p.velocity.x * absf(p.velocity.x) / 1400.0
	_go(signf(d - brake) if absf(d - brake) > 14.0 or absf(p.velocity.x) > 40.0 and absf(d) > 14.0 else 0.0)
	if petar._air and _seen_hop == 0:
		_seen_hop = 1
		_hold = 6
	elif not petar._air:
		_seen_hop = 0


## U vazduhu: ne doskoci na Sneska ni na ivicu.
func _land(p: Jovana) -> void:
	for t in l.things:
		if t is Foe and t.beaten <= 0.0 and absf(t.position.x - p.position.x) < 30.0 and p.position.y < t.position.y - 20.0 and p.velocity.y > 0.0:
			_go(signf(t.position.x - p.position.x) if absf(t.position.x - p.position.x) > 6.0 else 0.0)


func _solid(p: Jovana, at: float) -> bool:
	if l.floor_y(at, p.position.y) != INF:
		return true
	for t in l.things:
		if t is ThinIce and t._away <= 0.0 and absf(t.position.x - at) < 50.0 and absf(t.position.y - p.position.y) < 30.0:
			return true
	return false


func _ground(p: Jovana, x: float) -> void:
	_go(1.0)
	var v := maxf(p.velocity.x, 60.0)
	var chased: bool = l.get("rolba").state == "drive" and l.get("rolba").gap != INF
	for t in l.things:
		var d := t.position.x - p.position.x
		if t is Snowball and absf(d) < 130.0 and t.vel.x < 0.0 and d > 0.0 and t.position.y > p.position.y - 90.0:
			_jump(16)
		elif t is SnowPile and d > 0.0 and d < 40.0 + v * 0.16:
			_jump(12)
		elif t is Penguin and t.beaten <= 0.0 and absf(t.position.y - p.position.y) < 20.0:
			if d > -6.0 and d < 46.0 + (v + (t.speed if t.dir < 0.0 else -t.speed * 0.4)) * 0.20:
				_jump(14)
		elif t is Snowman and t.beaten <= 0.0 and d > 0.0 and d < 60.0 + v * 0.30 and absf(t.position.y - p.position.y) < 20.0:
			_jump(18)
		elif t is Icicle and t._state in [1, 2] and not chased:
			if d > -12.0 and d < 70.0:
				_go(-1.0 if d > 14.0 else 1.0)
				return
		elif t is SnowRamp and d < 20.0 and d > -74.0:
			return
	if p.test_move(p.global_transform.translated(Vector2(0, -Jovana.STEP - 1)), Vector2(24 + v * 0.1, 0)):
		_jump(20)
		return
	if not _solid(p, p.position.x + 10.0 + v * 0.03):
		_jump(24)


## I dok je Petar vrti, bot pritiska skok.
func _physics_process(delta: float) -> void:
	super(delta)
	if l and is_instance_valid(l) and not l.player.control and (l.get("petar") as Skater).spin:
		_think(l.player.position.x / T)
