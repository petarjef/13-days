class_name Draft
extends Thing
## Promaja: oblast u kojoj duva. Uvis je nosi kao lift, a u stranu je gura. Moze stalno ili na mahove.
## Pre svakog naleta se cuje i vidi da krece.

const WARN := 0.7
const SHEET := preload("res://assets/day02/sheet.png")
const LINE := Color("fffaf0")

var area := Rect2()
## x: brzina guranja, y (manje od nule): brzina dizanja.
var push := Vector2.ZERO
var blow_for := 0.0             # 0 = duva stalno
var calm_for := 0.0
var on := true
var shelters: Array[Rect2] = []  # ovde se vetar ne oseca
## Oseca se samo pod plastom (8. dan), i nema papira koji lete.
var cape_only := false
## 0 mirno, 1 puni vetar.
var blow := 0.0
var _clock := 0.0
var _time := 0.0
var _inside := false


## r je u pikselima. Bez poslednja dva broja duva stalno.
func _init(r: Rect2, force: Vector2, blow_seconds := 0.0, calm_seconds := 0.0, phase := 0.0) -> void:
	area = r
	push = force
	blow_for = blow_seconds
	calm_for = calm_seconds
	_clock = phase
	position = Vector2(r.get_center().x, r.end.y)
	reach = r.size.x / 2 + 260.0
	z_index = 26


func blowing() -> bool:
	return on and (blow_for == 0.0 or _clock >= calm_for)


## Vidi se da ce uskoro da dune.
func warning() -> bool:
	return on and blow_for > 0.0 and _clock < calm_for and _clock > calm_for - WARN


func tick(delta: float) -> void:
	_time += delta
	if on and blow_for > 0.0:
		var was := _clock
		_clock += delta
		if was < calm_for - WARN and _clock >= calm_for - WARN:
			Sound.play("gust", _loud())
		if _clock >= calm_for + blow_for:
			_clock = 0.0
	blow = move_toward(blow, 1.0 if blowing() else 0.0, delta * 5.0)
	var p := level.player
	var inside := area.has_point(p.position + Vector2(0, -4)) and not _sheltered(p) and (p.gliding or not cape_only)
	if inside and blow > 0.0 and not p.dead:
		p.wind += push.x * blow
		if cape_only and push.y < 0.0 and is_zero_approx(Input.get_axis("move_left", "move_right")):
			p.wind += clampf((position.x - p.position.x) * 3.0, -70.0, 70.0)      # ko pusti strelice, ostaje u sredini stuba
		if push.y < 0.0 and blow > 0.5:
			# pri vrhu stuba dizanje popusta, pa lebdi umesto da izleti
			var up := (p.position.y - area.position.y) * 5.0
			if up > 0.0:
				p.lift = -minf(up, -push.y)
				if not _inside:
					Sound.play("lift", 0.7)
	_inside = inside and blow > 0.5
	queue_redraw()


func _sheltered(p: Jovana) -> bool:
	for s in shelters:
		if s.has_point(p.position + Vector2(0, -20)):
			return true
	return false


func _loud() -> float:
	var far := maxf(absf(level.player.position.x - position.x) - area.size.x / 2, 0.0)
	return clampf(0.75 - far / 300.0, 0.0, 0.75)


## Crte i poneki list koji lete kroz oblast. Mesto svake zavisi samo od vremena, pa nema sta da se pamti.
func _draw() -> void:
	var a := blow if not warning() else maxf(blow, 0.3)
	if a <= 0.02:
		return
	if cape_only:
		_wisps(a)
		return
	var up := push.y < 0.0
	var speed := 330.0 if up else push.x * 3.4
	var span := area.size.y if up else area.size.x
	var side := area.size.x if up else minf(area.size.y, 300.0)
	var top := area.position - position
	if not up:
		top.y = area.size.y - side - area.size.y
	for i in int(side * span / 5200.0) + 3:
		var k := fposmod(i * 0.618, 1.0)
		var along := fposmod(_time * absf(speed) * (0.8 + 0.4 * k) + i * 97.0, span)
		var across := fposmod(i * 0.381 + 0.1, 1.0) * side
		var fade := minf(minf(along, span - along) / 40.0, 1.0) * a
		var long := 18.0 + 22.0 * k
		if up:
			draw_rect(Rect2(roundf(top.x + across), roundf(top.y + span - along), 1 if i % 3 else 2, long), Color(LINE, 0.5 * fade))
		else:
			var x := along if speed > 0.0 else span - along
			draw_rect(Rect2(roundf(top.x + x), roundf(top.y + across), long, 1 if i % 3 else 2), Color(LINE, 0.5 * fade))
	for i in maxi(int(side * span / 26000.0), 1):
		var along := fposmod(_time * absf(speed) * 0.7 + i * 211.0, span)
		var across := side * fposmod(i * 0.53 + 0.3, 1.0) + sin(_time * 4.0 + i) * 7.0
		var at := Vector2(across, span - along) if up else Vector2(along if speed > 0.0 else span - along, across)
		strip(SHEET, 18, int(_time * 9.0 + i) % 4, (top + at).round(), false, Color(1, 1, 1, minf(minf(along, span - along) / 40.0, 1.0) * a))


## Vetar iz sna: deblji prameni koji se na vrhu uviju, i strelice koje pokazuju kuda nosi.
func _wisps(a: float) -> void:
	var up := push.y < 0.0
	var top := area.position - position
	var span := area.size.y if up else area.size.x
	var side := area.size.x if up else area.size.y
	var speed := 260.0 if up else absf(push.x) * 2.2
	for i in int(side * span / 7000.0) + 4:
		var k := fposmod(i * 0.618, 1.0)
		var along := fposmod(_time * speed * (0.8 + 0.4 * k) + i * 97.0, span)
		var across := fposmod(i * 0.381 + 0.1, 1.0) * (side - 8.0) + 4.0
		var fade := minf(minf(along, span - along) / 40.0, 1.0) * a
		var long := 26.0 + 30.0 * k
		var c := Color(1, 1, 1, 0.85 * fade)
		if up:
			var at := (top + Vector2(across, span - along)).round()
			draw_rect(Rect2(at, Vector2(2, long)), c)
			draw_rect(Rect2(at + Vector2(2, -2), Vector2(4, 2)), c)
			draw_rect(Rect2(at + Vector2(6, 0), Vector2(2, 4)), c)
		else:
			var s := signf(push.x)
			var at := (top + Vector2(along if s > 0.0 else span - along, across)).round()
			draw_rect(Rect2(at.x - (long if s > 0.0 else 0.0), at.y, long, 2), c)
			draw_rect(Rect2(at.x + (0.0 if s > 0.0 else -2.0), at.y - 4, 2, 4), c)
			draw_rect(Rect2(at.x + (-4.0 if s > 0.0 else 0.0), at.y - 6, 4, 2), c)
	if up:
		for i in int(span / 64.0):
			var y := roundf(top.y + span - fposmod(_time * 70.0 + i * 64.0, span))
			for j in 6:
				draw_rect(Rect2(roundf(top.x + side / 2) - 2 - j * 2, y + j * 2, 4, 2), Color(1, 1, 1, 0.5 * a))
				draw_rect(Rect2(roundf(top.x + side / 2) - 2 + j * 2, y + j * 2, 4, 2), Color(1, 1, 1, 0.5 * a))
