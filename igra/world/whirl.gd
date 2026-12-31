class_name Whirl
extends Thing
## Vihor od kolokvijuma u amfiteatru. Ide od zida do zida i preko redova. Dodir kosta zivot, a preskace se.
## Svaki zatvoren prozor ga smanji, ali i ubrza. Kad su svi zatvoreni, raspadne se.

const SHEET := preload("res://assets/day02/sheet.png")
const SIZES: Array[Vector3] = [Vector3(15, 46, 150), Vector3(18, 58, 128), Vector3(21, 70, 104)]   # poluprecnik, visina, brzina

var power := 3
var left := 0.0
var right := 0.0
var dir := -1.0
var _form := 0.0                # 0 jos ga nema, 1 ceo
var _wait := 0.0
var _time := 0.0
var _size := SIZES[2]
var _end := 0.0


func _init(x: float, a: float, b: float) -> void:
	position = Vector2(x, Level.BASE)
	left = a
	right = b
	always = true
	z_index = 28


func box() -> Rect2:
	return Rect2(position.x - _size.x, position.y - _size.y, _size.x * 2, _size.y)


## open je koliko je prozora jos otvoreno.
func weaken(open: int) -> void:
	power = open
	level.fx.burst(position + Vector2(0, -40), 24, Color("fbf6ea"), 150.0, 120.0, 3, 0.9)
	if power > 0:
		_wait = 1.0
	else:
		_end = 0.01


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _end > 0.0:
		_end += delta
		if _end > 1.0:
			gone = true
		return
	_form = minf(_form + delta * 0.9, 1.0)
	var goal := SIZES[power - 1]
	_size = _size.lerp(goal, 1.0 - exp(-4.0 * delta))
	if _form < 1.0:
		return
	_wait -= delta
	if _wait <= 0.0:
		position.x += dir * _size.z * delta
		if position.x < left or position.x > right:
			position.x = clampf(position.x, left, right)
			dir = -dir
			_wait = 0.7
	var floor_here := INF
	for f in level.floors:
		if position.x >= f.x0 and position.x < f.x1:
			floor_here = f.y
	if floor_here != INF:
		position.y = move_toward(position.y, floor_here, 260.0 * delta)


func touch(p: Jovana) -> void:
	if _form >= 1.0 and _end == 0.0 and box().grow_individual(-4, -8, -4, 0).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	var tall := _size.y + 16.0
	var spread := 1.0 + _end * 5.0
	var fade := clampf(1.0 - _end, 0.0, 1.0) * _form
	for i in 3:                                     # senka vihora
		var r := (_size.x + 4.0) * (1.0 - i * 0.3) * _form
		draw_colored_polygon(PackedVector2Array([Vector2(-r, -tall), Vector2(r, -tall), Vector2(r * 0.35, 0), Vector2(-r * 0.35, 0)]), Color(1.0, 0.98, 0.94, 0.16 * fade))
	var n := 12 + power * 5
	for pass_no in 2:                               # prvo listovi iza, pa ispred
		for i in n:
			var k := (i + 0.5) / n
			var a := _time * (7.0 + 2.0 * k) + i * 2.4
			if (sin(a) < 0.0) != (pass_no == 0):
				continue
			var r := (_size.x + 6.0) * (0.45 + 0.75 * k) * spread
			var at := Vector2(cos(a) * r, -k * tall * _form + sin(a) * 4.0 + _end * _end * 60.0)
			strip(SHEET, 18, (i + int(_time * 10.0)) % 4, (at - Vector2(9, 8)).round(), false, Color(1, 1, 1, fade) if pass_no else Color(0.8, 0.79, 0.86, fade))
		if pass_no == 1 and _end == 0.0 and _form >= 1.0:    # ljute oci
			var e := Vector2(roundf(dir * 3.0), -roundf(tall * 0.62))
			for s: float in [-1.0, 1.0]:
				draw_rect(Rect2(e + Vector2(s * 7.0 - 4.0, -1), Vector2(8, 8)), Art.INK)
				draw_rect(Rect2(e + Vector2(s * 7.0 - 2.0, 1), Vector2(4, 4)), Color("e2504a"))
				draw_line(e + Vector2(s * 13.0, -6), e + Vector2(s * 2.0, -1), Art.INK, 3.0)
