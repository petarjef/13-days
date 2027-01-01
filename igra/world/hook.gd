class_name Hook
extends Thing
## Gvozdena kuka na zici iznad ulice (9. dan). Ko u vazduhu pritisne skok blizu nje, zakaci sal i ljulja se.
## Strelica u smeru ljuljanja ga pojacava, a skok je pusta i baca dalje.

signal grabbed

const PIC := preload("res://assets/day09/hook.png")
const REACH := 152.0
const LONG := 84.0              # duzina sala kad se zategne
const PULL := 1500.0
const WIDEST := 1.3             # najveci ugao
const SHAWL: Array[Color] = [Color("1c1826"), Color("2c7a4b"), Color("55b56e")]

## Ide li preko nje i izgubljena vuna (crta vunu na kuki).
var yarn := false
var near := false
var _angle := 0.0
var _spin := 0.0
var _long := LONG
var _cool := 0.0
var _time := 0.0
var _last := 0.0
var _held := 0.0                # koliko vec visi


## Tacka kuke, u pikselima.
func _init(x: float, y: float) -> void:
	position = Vector2(x, y)
	reach = 60.0
	z_index = 29


func can(p: Jovana) -> bool:
	if not p.scarf or p.rope or p.dead or not p.control or _cool > 0.0 or p.is_on_floor():
		return false
	var hand := p.position + Vector2(0, -60)
	return hand.y > position.y - 44.0 and hand.distance_to(position) < REACH


## Manje je bolje: blize, i radije ispred nje nego iza.
func score(p: Jovana) -> float:
	var ahead := (position.x - p.position.x) * p.facing
	return p.position.distance_to(position) + (0.0 if ahead > -24.0 else 190.0)


func best(p: Jovana) -> bool:
	for t in level.things:
		if t is Hook and t != self and t.can(p) and t.score(p) < score(p):
			return false
	return true


func tick(delta: float) -> void:
	_time += delta
	_cool -= delta
	var p := level.player
	near = can(p) and best(p)
	queue_redraw()


func touch(p: Jovana) -> void:
	if not p.asked() or not can(p) or not best(p):
		return
	var hand := p.position + Vector2(0, -60) - position
	_long = hand.length()
	_angle = atan2(hand.x, hand.y)
	_spin = clampf((p.velocity.x * cos(_angle) - p.velocity.y * sin(_angle)) / _long, -5.0, 5.0)
	if absf(_spin) < 1.2:
		_spin = 1.2 * p.facing
	_held = 0.0
	p.rope = self
	p.carry = 0.0
	Sound.play("scarf")
	level.fx.burst(position, 5, SHAWL[2], 60.0, 120.0, 2, 0.35)
	grabbed.emit()


## Jedan korak ljuljanja. Poziva ga Jovana dok visi.
func swing(p: Jovana, delta: float) -> void:
	_held += delta
	if p.control and Input.is_action_just_pressed("jump") and _held > 0.12:      # dvaput brzo pritisnut skok ne sme odmah da je pusti
		var v := Vector2(cos(_angle), -sin(_angle)) * _spin * _long
		_cool = 0.4
		p.leave_rope(Vector2(v.x * 1.08, maxf(minf(v.y, 0.0) - 310.0, -690.0)))
		Sound.play("jump", 0.8)
		return
	var dir := signf(roundf(Input.get_axis("move_left", "move_right"))) if p.control else 0.0
	_long = move_toward(_long, LONG, 260.0 * delta)
	var acc := -PULL / _long * sin(_angle) - _spin * 0.3
	if dir != 0.0 and (dir == signf(_spin) or absf(_spin) < 0.4):
		acc += dir * 7.0
	_spin = clampf(_spin + acc * delta, -7.5, 7.5)
	_angle += _spin * delta
	if absf(_angle) > WIDEST and signf(_spin) == signf(_angle):
		_spin = 0.0
	if signf(_spin) != _last:
		_last = signf(_spin)
		Sound.play("creak", 0.18)
	if absf(_spin) > 0.6:
		p.facing = int(signf(_spin)) if dir == 0.0 else int(dir)
	var feet := position + Vector2(sin(_angle), cos(_angle)) * _long + Vector2(0, 60)
	p.velocity = (feet - p.position) / delta
	p.move_and_slide()
	if p.is_on_floor() or p.is_on_wall() or p.is_on_ceiling():     # dotakla je nesto: sal se otkaci
		_cool = 0.3
		p.leave_rope(Vector2(0, 0))


func _draw() -> void:
	draw_line(Vector2(0, -44), Vector2(0, -22), Color("1c1826"), 3.0)
	strip(PIC, 32, 1 if near else 2 if yarn else 0, Vector2(-16, -26))
	var p := level.player
	if near:
		var y := -46.0 + roundf(sin(_time * 9.0) * 3.0)
		for i in 7:
			draw_rect(Rect2(-7 + i, y + i, 14 - i * 2, 1), Color("f8dd8b"))
	if p.rope != self:
		return
	var hand := p.position + Vector2(-3 * p.facing, -46) - position
	var side := hand.orthogonal().normalized()
	var line := PackedVector2Array()
	for i in 9:
		var k := i / 8.0
		line.append(hand * k + side * sin(k * PI * 2.0 + _time * 10.0) * 2.0 * (1.0 - k))
	draw_polyline(line, SHAWL[0], 9.0)
	draw_polyline(line, SHAWL[1], 6.0)
	draw_polyline(line, SHAWL[2], 2.0)
	draw_circle(Vector2(0, 2), 5.0, SHAWL[0])
	draw_circle(Vector2(0, 2), 4.0, SHAWL[1])
	for s: float in [-1.0, 1.0]:                    # kraj sala koji visi sa kuke
		draw_line(Vector2(0, 3), Vector2(s * 4.0 - _spin * 2.0, 16), SHAWL[0], 6.0)
		draw_line(Vector2(0, 3), Vector2(s * 4.0 - _spin * 2.0, 15), SHAWL[1], 4.0)
