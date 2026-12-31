class_name Bus
extends Thing
## Autobus 13. U uvodu se pokvari, a na kraju dana je bos: zaleti se, udari u zid i pregreje se.
## Dok mu je poklopac na krovu usijan, treba skociti na njega. Tri puta i smiri se.

signal beaten
signal hit

const PIC := preload("res://assets/day01/bus.png")
const WHEEL := preload("res://assets/day01/wheel_big.png")
const HATCH := preload("res://assets/day01/hatch.png")
const LONG := 236.0
const ROOF := 94.0
const HATCH_AT := 76.0          # od sredine ka zadnjem kraju
enum { IDLE, ANGRY, DIZZY, HAPPY }

var mood := IDLE
var dir := -1.0                 # kuda gleda
var hp := 3
var left := 0.0                 # granice arene
var right := 0.0
var state := "park"
var speed := 0.0
var smoking := false
var _clock := 0.0
var _roll := 0.0
var _flash := 0.0
var _smoke := 0.0
var _double := false
var _thrown := 0
var _body: AnimatableBody2D
var _time := 0.0


func _init(x: float) -> void:
	position = Vector2(x, Level.BASE)
	always = true
	z_index = 4


## Krov postaje platforma i bitka pocinje: ulazi sa desne strane.
func start(from: float, to: float) -> void:
	left = from
	right = to
	z_index = 26
	_body = AnimatableBody2D.new()
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(LONG - 14, 10)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	_body.position = position + Vector2(0, -ROOF + 5)
	add_child(_body)
	mood = ANGRY
	_go("enter", 0.0)


func hot() -> bool:
	return state == "stun"


func hatch_x() -> float:
	return position.x - dir * HATCH_AT


func _go(s: String, t: float) -> void:
	state = s
	_clock = t


func _charge_speed() -> float:
	return [470.0, 430.0, 380.0][clampi(hp - 1, 0, 2)]


func tick(delta: float) -> void:
	_time += delta
	_clock -= delta
	_flash = maxf(_flash - delta, 0.0)
	var half := LONG / 2
	match state:
		"enter":
			_move(-210.0, delta)
			if position.x <= right - half - 4:
				position.x = right - half - 4
				_go("rev", 1.5)
				Sound.play("honk")
		"rev":                                      # najava: trese se i svetla trepere
			if _thrown > 0 and _clock < 0.55 + 0.45 * (_thrown - 1):
				_thrown -= 1
				Sound.play("hop")
				level.add_thing(Tyre.new(position.x + dir * (half - 10), Level.BASE - 30, dir * 175.0, -160.0))
			if _clock <= 0.0:
				_go("charge", 0.0)
				speed = 120.0
				Sound.play("skid")
		"charge":
			speed = move_toward(speed, _charge_speed(), 1100.0 * delta)
			_move(dir * speed, delta)
			if randf() < 0.5:
				level.fx.dust(position + Vector2(-dir * half, 0), 2)
			var end := left + half if dir < 0.0 else right - half
			if (position.x - end) * dir >= 0.0:
				position.x = end
				_crash()
		"stun":
			if _clock <= 0.0:
				_turn()
		"hurt":
			if _clock <= 0.0:
				if hp <= 0:
					_go("done", 0.0)
					mood = HAPPY
					smoking = false
					beaten.emit()
				else:
					_turn()
	if smoking or state in ["stun", "hurt"]:
		_smoke -= delta
		if _smoke <= 0.0:
			_smoke = 0.07
			level.fx.smoke(Vector2(hatch_x(), position.y - ROOF))
	if _body:
		_body.global_position = position + Vector2(0, -ROOF + 5)
	queue_redraw()


func _move(v: float, delta: float) -> void:
	position.x += v * delta
	_roll += v * delta


func drive(v: float, delta: float) -> void:
	_move(v, delta)


func _crash() -> void:
	Sound.play("crash")
	level.shake(5.0, 0.35)
	level.fx.burst(position + Vector2(dir * LONG / 2, -30), 24, Art.WARM, 170.0, 300.0, 3, 0.6)
	if _double:                                     # u poslednjoj fazi se prvi put samo odbije
		_double = false
		dir = -dir
		_go("rev", 0.6)
		Sound.play("honk", 0.8)
		return
	mood = DIZZY
	_go("stun", 3.4)


func _turn() -> void:
	mood = ANGRY
	dir = -dir
	_double = hp == 1
	_thrown = 3 - hp
	_go("rev", 1.25 + 0.35 * _thrown)
	Sound.play("engine", 0.7)


func touch(p: Jovana) -> void:
	if not _body:
		return
	var on_roof := absf(p.position.y - (position.y - ROOF)) < 5.0
	if state == "stun" and p.just_landed and on_roof and absf(p.position.x - hatch_x()) < 36.0:
		hp -= 1
		mood = DIZZY
		_flash = 0.5
		p.bounce(true)
		Sound.play("stomp")
		Sound.play("crash", 0.5)
		level.shake(3.0, 0.2)
		level.fx.burst(Vector2(hatch_x(), position.y - ROOF), 26, Color("ffb35c"), 150.0, 260.0, 3, 0.7)
		_go("hurt", 1.0 if hp > 0 else 1.6)
		hit.emit()
	elif state in ["charge", "enter"]:
		var danger := Rect2(position.x - LONG / 2 + 4, position.y - ROOF + 16, LONG - 8, ROOF - 20)
		if danger.intersects(p.rect()):
			level.lose()


func _draw() -> void:
	var jolt := Vector2.ZERO
	if state == "rev" or smoking and fmod(_time, 0.9) < 0.3:
		jolt = Vector2(randi_range(-1, 1), randi_range(-1, 0))
	elif speed > 0.0 and state == "charge" or state == "enter":
		jolt.y = -int(_time * 14.0) % 2
	var back := dir > 0.0
	var c := Color(2.2, 2.0, 1.8) if _flash > 0.0 and int(_flash * 20.0) % 2 else Color.WHITE
	for wx: float in [74.0, 210.0]:
		var x := wx - 120.0 if not back else 120.0 - wx
		strip(WHEEL, 28, posmod(int(_roll / 6.0), 4), Vector2(x - 14, -28))
	strip(PIC, 240, mood, Vector2(-120, -97) + jolt, back, c)
	if _body or state == "done":
		strip(HATCH, 56, 1 if hot() and int(_time * 8.0) % 4 != 0 else 0, Vector2(-dir * HATCH_AT - 28, -ROOF - 13) + jolt)
	Art.text(self, (18.0 if not back else -18.0) + jolt.x, -23 + jolt.y, "13", Color("f3e6cb"), true, 1)
	if state == "rev" and int(_time * 10.0) % 2:    # farovi bljesnu pred zalet
		for i in 3:
			draw_circle(Vector2(dir * 108, -40), 22 - i * 6, Color(1.0, 0.9, 0.6, 0.22))
	if hot():                                       # strelica pokazuje gde treba skociti
		var y := -ROOF - 46 + roundf(sin(_time * 7.0) * 3.0)
		for i in 7:
			draw_rect(Rect2(-dir * HATCH_AT - 7 + i, y + i, 15 - i * 2, 1), Art.WARM)
		draw_rect(Rect2(-dir * HATCH_AT - 3, y - 8, 7, 8), Art.WARM)
