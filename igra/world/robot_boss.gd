class_name RobotBoss
extends Thing
## Robot od devetsto skripti, bos 13. dana. Saka prati Jovanu, pa tresne o pod i zaglavi se; onda se polako digne i ponese je ako stoji na njoj.
## Olovkom koju Petar dobacuje treba stiklirati tri polja: na saci, na ramenu i na vrhu kabine.

signal ticked(left: int)
signal beaten

const PIC := preload("res://assets/day13/robot.png")
const PILOT := preload("res://assets/day13/pilot.png")
const FIST := preload("res://assets/day13/hand.png")
const LINK := preload("res://assets/day13/link.png")
const HAND := Vector2(112, 62)
const UP := 70.0                # gornja ivica sake dok prati
const DOWN := Level.BASE - 62.0
const REST := Level.BASE - 176.0                  # gde saka stane pored glave
const SHOULDER := Vector2(-94, -214)              # polja, u odnosu na stopala robota
const CROWN := Vector2(0, -270)

var hp := 3
var state := "idle"             # idle, follow, aim, slam, stuck, lift, home, hurt, fall
var hand := Vector2.ZERO        # sredina gornje ivice sake
var pencil: Pencil
var left := 0.0                 # dokle saka moze levo i desno
var right := 0.0
var _clock := 0.0
var _time := 0.0
var _v := 0.0
var _pages := 0
var _shock := 0.0
var _body := AnimatableBody2D.new()


func _init(x: float, from: float) -> void:
	position = Vector2(x, Level.BASE)
	left = from
	right = x - 76.0 - HAND.x / 2
	hand = Vector2(right - 8.0, REST)
	always = true
	z_index = 22
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(HAND.x - 8.0, 8)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	add_child(_body)
	_body.position = hand + Vector2(0, 4)


func start() -> void:
	_go("follow")


func _go(to: String) -> void:
	state = to
	_clock = 0.0
	_pages = 0


## Koje polje je na redu, kao tacka u nivou.
func target() -> Vector2:
	match hp:
		3: return hand + Vector2(0, 34)
		2: return position + SHOULDER
		1: return position + CROWN
	return Vector2(INF, INF)


## Koliko saka lezi na podu i koliko stoji gore.
func hold() -> float:
	return 2.3 if hp == 3 else 2.0 if hp == 2 else 1.5


func tick(delta: float) -> void:
	_time += delta
	_clock += delta
	_shock = maxf(_shock - delta, 0.0)
	var p := level.player
	match state:
		"follow":
			hand.y = move_toward(hand.y, UP, 200.0 * delta)
			hand.x = move_toward(hand.x, clampf(p.position.x, left, right), (250.0 if hp > 1 else 290.0) * delta)
			if int(_clock / 0.45) != int((_clock - delta) / 0.45):
				Sound.play("servo", 0.35)
			if _clock > (1.7 if hp > 1 else 1.4) and is_equal_approx(hand.y, UP):
				_go("aim")
				Sound.play("rattle", 0.8)
		"aim":
			if _clock > 0.42:
				_go("slam")
				_v = 150.0
				Sound.play("swish")
		"slam":
			_v += 2600.0 * delta
			hand.y = minf(hand.y + _v * delta, DOWN)
			if hand.y >= DOWN:
				_go("stuck")
				Sound.play("slam13")
				level.shake(6.0, 0.35)
				for s: float in [-1.0, 1.0]:
					level.fx.burst(Vector2(hand.x + s * 52.0, Level.BASE - 4), 10, Color("e2d3b8"), 130.0, 240.0, 3, 0.5)
		"stuck":
			if _clock > hold():
				_go("lift")
				Sound.play("lift", 0.6)
		"lift":
			hand.y = move_toward(hand.y, REST, 105.0 * delta)
			hand.x = move_toward(hand.x, right - 8.0, 150.0 * delta)
			if is_equal_approx(hand.y, REST) and is_equal_approx(hand.x, right - 8.0):
				_go("home")
		"home":
			if hp == 2 and _pages < 3 and _clock > 0.35 + _pages * 0.75:
				_pages += 1
				_page(_pages)
			if _clock > (0.8 if hp == 3 else 2.3 if hp == 2 else 1.9):
				_go("follow")
		"hurt":
			hand.y = move_toward(hand.y, REST, 200.0 * delta)
			hand.x = move_toward(hand.x, right - 8.0, 260.0 * delta)
			if _clock > 2.6:
				_go("follow")
		"fall":
			hand.y = minf(hand.y + 420.0 * delta * _clock, DOWN)
			if int(_clock / 0.12) != int((_clock - delta) / 0.12):
				level.fx.burst(position + Vector2(randf_range(-90, 90), randf_range(-220, -20)), 7, Color("f6f1e4"), 190.0, 260.0, 4, 0.8)
	_body.global_position = hand + Vector2(0, 4)
	queue_redraw()


func _page(n: int) -> void:
	Sound.play("copy", 0.5)
	var high := n == 3
	level.add_thing(ExamPage.new(Vector2(position.x - 60.0, Level.BASE - (88.0 if high else 16.0)), 235.0))


func touch(p: Jovana) -> void:
	if state == "slam" and p.position.y > hand.y + 16.0 and Rect2(hand.x - 50.0, hand.y + 8.0, 100.0, 54.0).intersects(p.rect()):
		level.lose()
		return
	if not pencil or not pencil.held or state in ["hurt", "fall", "idle"]:
		return
	var hit := false
	if hp == 3:
		hit = state in ["stuck", "lift", "home"] and p.is_on_floor() and absf(p.position.x - hand.x) < 58.0 and absf(p.position.y - hand.y) < 6.0
	else:
		hit = Rect2(target() - Vector2(15, 15), Vector2(30, 30)).intersects(p.rect())
	if hit:
		_tick_box(p)


func _tick_box(p: Jovana) -> void:
	var at := target()
	hp -= 1
	_shock = 0.9
	pencil.gone = true
	pencil = null
	Sound.play("check")
	Sound.play("crash", 0.6)
	level.shake(5.0, 0.4)
	level.fx.burst(at, 22, Color("fbe58c"), 180.0, 200.0, 3, 0.7)
	level.fx.burst(position + Vector2(0, -130), 26, Color("f6f1e4"), 210.0, 280.0, 4, 0.9)
	p.fling(300.0)
	if hp > 0:
		_go("hurt")
		ticked.emit(hp)
	else:
		_go("fall")
		beaten.emit()


func _card(at: Vector2, pole: float, n: int) -> void:
	var done := hp < n
	var now := hp == n
	if pole > 0.0:
		draw_rect(Rect2(at.x - 2, at.y + 12, 4, pole), Art.INK)
		draw_rect(Rect2(at.x - 1, at.y + 12, 2, pole), Color("c0c6d8"))
	draw_rect(Rect2(at - Vector2(15, 15), Vector2(30, 30)), Art.INK)
	draw_rect(Rect2(at - Vector2(13, 13), Vector2(26, 26)), Color("f6f1e4") if now or done else Color("a9aec3"))
	draw_rect(Rect2(at - Vector2(8, 8), Vector2(16, 16)), Color("585d76"), false, 2.0)
	if done:
		draw_polyline(PackedVector2Array([at + Vector2(-7, 0), at + Vector2(-1, 7), at + Vector2(10, -11)]), Color("57a06a"), 4.0)
	elif now and pencil and pencil.held and int(_time * 5.0) % 2 == 0:
		draw_rect(Rect2(at - Vector2(17, 17), Vector2(34, 34)), Color("fbe58c"), false, 2.0)


func _draw() -> void:
	var jolt := Vector2(roundf(sin(_time * 60.0) * 3.0), 0) if _shock > 0.0 or state == "fall" else Vector2.ZERO
	var sink := 120.0 * _clock * _clock if state == "fall" else 0.0
	var o := jolt + Vector2(0, sink)
	var h := hand - position
	var root := o + Vector2(-94, -168)              # ruka od skripti, od ramena do sake
	for i in 7:
		var k := (i + 0.5) / 7.0
		var bend := Vector2(0, -34.0 * sin(k * PI))
		draw_texture(LINK, (root.lerp(h + Vector2(0, 2), k) + bend + Vector2(-13, -10)).round())
	_card(o + CROWN, 20.0, 1)
	strip(PIC, 224, clampi(3 - hp, 0, 2), o + Vector2(-112, -235))
	strip(PILOT, 64, 2 if state in ["hurt", "fall"] else 1 if state in ["aim", "slam"] else 0, o + Vector2(-32, -237))
	draw_colored_polygon(PackedVector2Array([o + Vector2(-32, -196), o + Vector2(-20, -223), o + Vector2(-11, -226), o + Vector2(-22, -196)]), Color(1, 1, 1, 0.35))
	_card(o + SHOULDER, 26.0, 2)
	var screen := o + Vector2(0, -124)              # ekran na grudima: ocena koju joj je vec dao
	draw_set_transform(screen + Vector2(0, -22), 0.0, Vector2(2, 2))
	Art.text(self, 0, 0, "GRADE", Color("8fd0b0"), false, 1)
	draw_set_transform(screen + Vector2(0, -4), 0.0, Vector2(3, 3))
	Art.text(self, 0, 0, "?!" if _shock > 0.0 else ["10", "8", "6", "5"][hp], Color("ff7a72") if hp == 3 else Color("fbe58c"), true, 1)
	draw_set_transform(Vector2.ZERO)
	if state in ["follow", "aim"]:                  # senka pod sakom
		var w := 50.0 if state == "aim" else 34.0
		draw_rect(Rect2(h.x - w, -3, w * 2, 4), Color(0.85, 0.3, 0.3, 0.55) if state == "aim" else Color(Art.INK, 0.4))
	var shake := Vector2(roundf(sin(_time * 55.0) * 2.0), 0) if state == "aim" or state == "stuck" and _clock > hold() - 0.5 else Vector2.ZERO
	draw_texture(FIST, (h + Vector2(-56, -1) + shake).round())
	if hp == 3:
		_card(h + Vector2(0, 34) + shake, 0.0, 3)
