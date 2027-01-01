class_name RedPen
extends Thing
## Trake ispita iznad rupe i crvena olovka koja ih redom precrtava. Precrtana traka otpadne, pa se posle vrati.

const STRIP := preload("res://assets/day13/answer.png")
const PEN := preload("res://assets/day13/red_pen.png")
const SLOT := 0.95              # koliko je olovka kod svake trake
const HIT := 0.55               # kad u tom vremenu precrta
const HANG := 0.4               # koliko se precrtana jos drzi
const GONE := 0.75              # koliko je posle nema; manje od SLOT, pa se olovci moze proci u susret

var spots: Array[Vector2] = []  # sredina gornje ivice trake
var order: Array[int] = []      # kojim redom ih precrtava
var _age: Array[float] = []     # od kad je precrtana, -1 je cela
var _k := 0
var _clock := 0.0
var _time := 0.0
var _shapes: Array[CollisionShape2D] = []


func _init(list: Array[Vector2], turn: Array[int]) -> void:
	spots = list
	order = turn
	position = Vector2((list[0].x + list[-1].x) / 2, Level.BASE)
	reach = (list[-1].x - list[0].x) / 2 + 60.0
	z_index = 12
	for p in spots:
		_age.append(-1.0)
		var b := StaticBody2D.new()
		var c := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(88, 8)
		c.shape = s
		c.one_way_collision = true
		b.add_child(c)
		b.top_level = true
		b.position = p + Vector2(0, 4)
		add_child(b)
		_shapes.append(c)


## Da li ce traka i biti tu za toliko sekundi.
func there(i: int, after: float) -> bool:
	if _age[i] >= 0.0 and _age[i] + after >= HANG and _age[i] + after < HANG + GONE:
		return false
	var wait := posmod(order.find(i) - _k, order.size()) * SLOT + HIT - _clock
	var since := after - (wait if wait >= 0.0 else wait + order.size() * SLOT)
	return since < HANG or since >= HANG + GONE


func tick(delta: float) -> void:
	_time += delta
	var was := _clock
	_clock += delta
	var now := order[_k]
	if was < HIT and _clock >= HIT:
		_age[now] = 0.0
		if absf(level.player.position.x - spots[now].x) < 360.0:
			Sound.play("strike", 0.7)
	if _clock >= SLOT:
		_clock -= SLOT
		_k = (_k + 1) % order.size()
	for i in spots.size():
		if _age[i] >= 0.0:
			_age[i] += delta
			_shapes[i].disabled = _age[i] >= HANG
			if _age[i] >= HANG + GONE:
				_age[i] = -1.0
				_shapes[i].disabled = false
	queue_redraw()


func _draw() -> void:
	for i in spots.size():
		var at := spots[i] - position + Vector2(-46, -2)
		var a := _age[i]
		if a < 0.0:
			strip(STRIP, 92, 0, at)
		elif a < HANG:
			strip(STRIP, 92, 1, at + Vector2(roundf(sin(a * 70.0)), 0))
		elif a < HANG + 0.6:
			var t := a - HANG
			strip(STRIP, 92, 1, at + Vector2(0, 520.0 * t * t), false, Color(1, 1, 1, 1.0 - t / 0.6))
		elif a > HANG + GONE - 0.5:
			strip(STRIP, 92, 0, at, false, Color(1, 1, 1, 0.5 if int(a * 14.0) % 2 else 0.2))
	var to := spots[order[_k]]
	var from := spots[order[posmod(_k - 1, order.size())]]
	var tip := from.lerp(to, smoothstep(0.0, 0.34, _clock)) + Vector2(0, -26.0)
	if _clock > 0.34 and _clock < HIT:              # precrtava: levo-desno preko trake
		var k := (_clock - 0.34) / (HIT - 0.34)
		tip = to + Vector2(lerpf(-40.0, 40.0, k), 7.0 + sin(k * 22.0) * 6.0)
	elif _clock >= HIT:
		tip = to + Vector2(40, 7).lerp(Vector2(0, -26), smoothstep(HIT, SLOT, _clock))
	draw_texture(PEN, (tip - position + Vector2(-4, -127)).round())
