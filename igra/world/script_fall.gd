class_name ScriptFall
extends Thing
## Skripte koje padaju sa plafona. Jedne ostaju i od njih nastaju stepenice, a druge gadjaju Jovanu i rasprse se.

const PIC := preload("res://assets/day13/script.png")
const W := 96.0
const H := 48.0
const WARN := 0.75              # koliko se vidi senka pre pada
const SPEED := 620.0

var spots: Array[Vector2] = []  # sredina gornje ivice, redom kojim padaju
var start_x := 0.0
var every := 1.05
var running := false
var falls: Array[Dictionary] = []                 # x, top (gde staje), y, clock, aim, kind
var _next := 0
var _clock := 0.0
var _turn := 0
var _top := 0.0


func _init(list: Array[Vector2], from: float, top: float) -> void:
	spots = list
	start_x = from
	_top = top
	position = Vector2(list[0].x, Level.BASE)
	reach = 420.0
	always = true
	z_index = 13


func done() -> bool:
	return _next >= spots.size()


func tick(delta: float) -> void:
	var p := level.player
	if not running:
		running = p.position.x > start_x and not p.dead
		return
	_clock -= delta
	if _clock <= 0.0 and (not done() or p.position.y > _top + 20.0) and p.position.x < spots[0].x + 60.0:
		_clock = every if not done() else 1.7         # kad su stepenice gotove, redje
		_turn += 1
		if _turn % 3 == 0 or done():                # svaka treca juri nju
			var x := clampf(p.position.x, start_x - 60.0, spots[0].x)
			_drop(x, _under(x), true)
		else:
			_drop(spots[_next].x, spots[_next].y, false)
			_next += 1
	for f in falls:
		f.clock += delta
		if f.clock > WARN and f.y < f.top:
			f.y = minf(f.y + SPEED * delta, f.top)
			if f.y >= f.top:
				_land(f)
	falls = falls.filter(func(f: Dictionary) -> bool: return not (f.aim and f.y >= f.top))
	queue_redraw()


func _drop(x: float, top: float, aim: bool) -> void:
	falls.append({"x": x, "top": top, "y": _top - 300.0, "clock": 0.0, "aim": aim, "kind": 3 if aim else _next % 3})


## Gde bi skripta pala da ide pravo na nju: na pod ili na ono sto je vec naslagano.
func _under(x: float) -> float:
	var top := Level.BASE - H
	for f in falls:
		if not f.aim and absf(f.x - x) < W and f.y >= f.top:
			top = minf(top, f.top - H)
	return top


func _land(f: Dictionary) -> void:
	Sound.play("thud", 0.7)
	level.shake(2.5, 0.15)
	if f.aim:
		level.fx.burst(Vector2(f.x, f.top + H - 8.0), 18, Color("f6f1e4"), 170.0, 320.0, 4, 0.7)
		return
	level.fx.burst(Vector2(f.x, f.top + H), 8, Color("e2d3b8"), 90.0, 200.0, 2, 0.4)
	level._body(Rect2(f.x - W / 2, f.top, W, H))


func touch(p: Jovana) -> void:
	for f in falls:
		if f.clock > WARN and f.y < f.top and Rect2(f.x - W / 2 + 5.0, f.y + 10.0, W - 10.0, H - 10.0).intersects(p.rect()):
			Sound.play("thud")
			level.lose()
			return


func _draw() -> void:
	for f in falls:
		var at := Vector2(f.x - W / 2, f.y) - position
		if f.y < f.top:                             # senka tamo gde ce pasti
			var k := minf(f.clock / WARN, 1.0)
			var c := Color("d9534f") if f.aim else Art.INK
			c.a = 0.25 + 0.35 * k
			draw_rect(Rect2(f.x - position.x - W / 2 * k, f.top + H - position.y - 3, W * k, 4), c)
		if f.clock > WARN:
			strip(PIC, 96, f.kind, at.round())
