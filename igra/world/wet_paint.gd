class_name WetPaint
extends Thing
## Boja na Jovani u akvarelu. Drzi se nekoliko sekundi, pa iscuri. Dve osnovne se mesaju: crvena i plava u ljubicastu.

const INKS: Array[Color] = [Color("d9534f"), Color("f2c744"), Color("4f86d0"), Color("ee9440"), Color("57a663"), Color("8f6bb8")]
const PARTS: Array[Array] = [[0], [1], [2], [0, 1], [1, 2], [0, 2]]
const HOLD := 6.5

var colour := -1                # 0 crvena, 1 zuta, 2 plava, 3 narandzasta, 4 zelena, 5 ljubicasta
var left := 0.0
var _time := 0.0


func _init() -> void:
	always = true
	z_index = 32


func dip(c: int) -> void:
	var was := colour
	if colour < 0 or left <= 0.0:
		colour = c
	elif colour < 3 and colour != c:                # dve osnovne daju trecu
		for i in range(3, 6):
			if PARTS[i].has(c) and PARTS[i].has(colour):
				colour = i
				break
	elif colour >= 3 and not PARTS[colour].has(c):
		colour = c
	left = HOLD
	if colour != was:
		Sound.play("splash", 0.6)
		level.fx.burst(level.player.position + Vector2(0, -20), 16, INKS[colour], 120.0, 260.0, 3, 0.6)


func wash() -> void:
	if colour >= 0:
		colour = -1
		left = 0.0
		Sound.play("drip")


func tick(delta: float) -> void:
	_time += delta
	position = level.player.position
	if colour >= 0:
		left -= delta
		if left <= 0.0:
			wash()
		elif int(_time * 12.0) != int((_time - delta) * 12.0):
			level.fx.burst(position + Vector2(randf_range(-9, 9), randf_range(-50, -8)), 1, INKS[colour], 12.0, 320.0, 3, 0.5)
	level.player.modulate = Color.WHITE if colour < 0 else Color.WHITE.lerp(INKS[colour].lightened(0.25), 0.62)
	queue_redraw()


func _draw() -> void:
	if colour < 0:
		return
	var at := Vector2(0, -84)                       # koliko je jos ostalo
	if left < 1.8 and int(_time * 10.0) % 2 == 0:
		return
	draw_circle(at, 9.0, Art.INK)
	draw_circle(at, 7.0, Color("f7ecd6"))
	var k := clampf(left / HOLD, 0.0, 1.0)
	var pts := PackedVector2Array([at])
	for i in 17:
		pts.append(at + Vector2.from_angle(-PI / 2 + TAU * k * i / 16.0) * 7.0)
	if k > 0.02:
		draw_colored_polygon(pts, INKS[colour])
