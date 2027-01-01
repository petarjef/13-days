extends "res://tests/bot_10.gd"
## Bot predje 10. dan, a usput se gleda Petar dok je u kadru: da ne prolazi kroz pod, zid, smet, pingvina i Sneska,
## da ne stoji u vazduhu, da ne upadne u rupu i da ne preskoci sa mesta na mesto. --lazy: cesto stane i skace u mestu, da se vidi i to.

const SIZE := Vector2(16, 54)

var bad := {}                   # sta: [koliko koraka, prvo polje]
var seen := 0
var _was := Vector2.INF
var _petar: Skater
var _still := 0
var _lazy := false
var _nap := 0


func _ready() -> void:
	_lazy = "--lazy" in OS.get_cmdline_user_args()
	super()


func _mark(what: String, x: float) -> void:
	if not bad.has(what):
		bad[what] = [0, snappedf(x / T, 0.1), snappedf(_time, 0.1)]
	bad[what][0] += 1


func _look() -> void:
	var q: Skater = l.get("petar")
	if q != _petar:                                 # nov pokusaj, nov Petar
		_petar = q
		_was = Vector2.INF
	var at := q.position
	var was := _was
	_was = at
	if not l.view.grow_individual(20, 0, 20, 60).has_point(at) or l.player.dead or Wipe.busy or l.player.position.y > 330.0:
		_was = Vector2.INF
		return
	seen += 1
	var r := Rect2(at - Vector2(SIZE.x / 2, SIZE.y), SIZE)
	for f: Dictionary in l.floors:
		if r.intersects(Rect2(f.x0, f.y + 4.0, f.x1 - f.x0, 400.0)):
			_mark("u podu ili zidu", at.x)
	for t in l.things:
		if t is SnowPile and absf(t.position.x - at.x) < 18.0 and at.y > t.position.y - 14.0 and not t.gone:
			_mark("kroz smet", at.x)
		elif t is Foe and (t as Foe).beaten <= 0.0 and (t as Foe).box().grow(-6.0).intersects(r):
			_mark("kroz " + ("pingvina" if t is Penguin else "Sneska" if t is Snowman else "nesto"), at.x)
	if at.y > Level.BASE + 20.0 and l.get("_scene") != "end":
		_mark("upao u rupu", at.x)
	_still = _still + 1 if was != Vector2.INF and is_equal_approx(at.y, was.y) else 0
	if _still > 4 and l.get("_scene") != "end" and not _under(at):
		_mark("stoji u vazduhu", at.x)
	if was != Vector2.INF and was.distance_to(at) > 16.0:
		_mark("preskocio sa mesta na mesto", at.x)


func _under(at: Vector2) -> bool:
	for dx: float in [-10.0, 0.0, 10.0]:
		for f: Dictionary in l.floors:
			if at.x + dx >= f.x0 and at.x + dx < f.x1 and absf(f.y - at.y) < 6.0:
				return true
	for t in l.things:
		if t is ThinIce and absf(t.position.x - at.x) < 64.0 and absf(t.position.y - at.y) < 8.0:
			return true
		if t is SnowRamp and at.x > t.position.x and at.x < t.position.x + 80.0 and at.y > t.position.y - 48.0:
			return true
	return false


func _physics_process(delta: float) -> void:
	super(delta)
	if l and is_instance_valid(l) and l.is_inside_tree() and is_physics_processing():
		_look()


func _think(x: float) -> void:
	super(x)
	var p := l.player
	if not _lazy or not p.control or p.position.y > 290.0 or l.get("_duo") not in ["off", "over"] or (l.get("petar") as Skater).spin:
		return
	_nap -= 1                                       # svake cetiri sekunde stane na sekundu i skoci u mestu
	if _nap < -240:
		_nap = 80
	if _nap > 0 and l.get("rolba").state != "drive" and l.floor_y(x * T + 130.0, p.position.y) != INF and l.floor_y(x * T, p.position.y) != INF:
		_go(0.0 if absf(p.velocity.x) < 20.0 else -signf(p.velocity.x))
		_press("jump", _nap in range(20, 34))


func _done(what: String) -> void:
	super(what)
	print("Petar u kadru %d koraka, %d vrsta gresaka" % [seen, bad.size()])
	for k: String in bad:
		print("GRESKA %s: %d koraka, prvi put na polju %s u %s s" % [k, bad[k][0], bad[k][1], bad[k][2]])
