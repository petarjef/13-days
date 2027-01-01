class_name BarChart
extends Thing
## Stubicasti grafikon njenog semestra preko rupe. Stubici menjaju visinu, a isprekidana crta pokazuje sledecu.

const STAY := 1.7
const MOVE := 0.8
const WIDE := 64.0
const TALL := 420.0
const INKS: Array[Color] = [Color("4f7fc4"), Color("e0a840"), Color("c8574f"), Color("57a06a"), Color("8a68b4")]

## Za svaki stubic: [x, natpis, visine u pikselima iznad poda].
var bars: Array[Array] = []
var _k := 0
var _clock := 0.0
var _time := 0.0
var _bodies: Array[AnimatableBody2D] = []


func _init(list: Array[Array]) -> void:
	bars = list
	position = Vector2((list[0][0] + list[-1][0]) / 2.0, Level.BASE)
	reach = (list[-1][0] - list[0][0]) / 2.0 + 120.0
	z_index = 9
	for q in bars:
		var b := AnimatableBody2D.new()
		var c := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(WIDE, TALL)
		c.shape = s
		b.add_child(c)
		b.top_level = true
		add_child(b)
		_bodies.append(b)
	_place()


## Visina stubica i, sada ili u sledecem krugu.
func height(i: int, next := false) -> float:
	var list: Array = bars[i][2]
	var a: float = list[_k % list.size()]
	var b: float = list[(_k + 1) % list.size()]
	return b if next else lerpf(a, b, smoothstep(STAY, STAY + MOVE, _clock))


## Koliko jos miruje.
func still() -> float:
	return STAY - _clock


func _place() -> void:
	for i in bars.size():
		_bodies[i].global_position = Vector2(bars[i][0], Level.BASE - height(i) + TALL / 2)


func tick(delta: float) -> void:
	_time += delta
	var was := _clock
	_clock += delta
	if was < STAY and _clock >= STAY and absf(level.player.position.x - position.x) < reach:
		Sound.play("servo", 0.5)
	if _clock >= STAY + MOVE:
		_clock -= STAY + MOVE
		_k += 1
	_place()
	queue_redraw()


func _draw() -> void:
	var l: float = bars[0][0] - position.x - 78.0
	var r: float = bars[-1][0] - position.x + 78.0
	draw_rect(Rect2(l, -236, r - l, 250), Art.INK)                     # platno za projektor
	draw_rect(Rect2(l + 2, -234, r - l - 4, 246), Color("e9eff8"))
	for i in 7:
		draw_rect(Rect2(l + 2, -32.0 * i, r - l - 4, 1), Color("c3cfe2"))
	draw_rect(Rect2(l - 6, -242, r - l + 12, 8), Color("585d76"))
	draw_rect(Rect2(l - 6, -242, r - l + 12, 2), Color("c0c6d8"))
	draw_set_transform(Vector2(0, -228), 0.0, Vector2(2, 2))
	Art.text(self, 0, 0, "MY SEMESTER", Color("585d76"), true, 1)
	draw_set_transform(Vector2.ZERO)
	for i in bars.size():
		var x: float = bars[i][0] - position.x - WIDE / 2
		var h := roundf(height(i))
		var c := INKS[i % INKS.size()]
		draw_rect(Rect2(x, -h, WIDE, h + 110.0), Art.INK)
		draw_rect(Rect2(x + 2, -h + 2, WIDE - 4, h + 110.0), c)
		draw_rect(Rect2(x + 2, -h + 2, WIDE - 4, 4), c.lightened(0.45))
		draw_rect(Rect2(x + 2, -h + 6, 5, h + 104.0), c.lightened(0.22))
		draw_rect(Rect2(x + WIDE - 8, -h + 6, 6, h + 104.0), c.darkened(0.2))
		Art.text(self, x + WIDE / 2, -h + 12, bars[i][1], Color.WHITE, true, 1)
		if _clock > STAY - 1.0 and _clock < STAY + MOVE * 0.8:        # dokle ce sledece
			var n := -height(i, true)
			for d in 8:
				if (d + int(_time * 8.0)) % 2 == 0:
					draw_rect(Rect2(x + d * 8, n - 1, 7, 3), Color("d9534f"))
