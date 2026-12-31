class_name ShadowProf
extends Thing
## Bos 7. dana: profesorova senka preko celog platna. Njegova saka je prati i lupi. Dok lezi na podu, moze na nju,
## pa je saka sama podigne do kape. Skok na kapu ga boli; tri puta i sedne.

const PIC := preload("res://assets/day07/s_prof.png")
const HAND := preload("res://assets/day07/s_hand.png")
const HAT := 184.0              # visina kape iznad poda
const TOP := 56.0               # visina sake iznad poda kad lezi
const HIGH := 112.0             # dokle je podigne

signal hurt
signal beaten

var state := "wait"             # wait, aim, hold, slam, quick, down, lift, top, ouch, done
var hp := 3
var left := 0.0
var right := 0.0
var hand := Vector2.ZERO        # mesto na kome se stoji
var sink := 0.0                 # koliko je potonuo
var _clock := 0.0
var _time := 0.0
var _hits := 0                  # koliko jos puta lupi pre nego sto saka ostane na podu
var _side := 1.0
var _body := AnimatableBody2D.new()
var _shape := CollisionShape2D.new()
var _hand_art := Node2D.new()


func _init(x: float, a: float, b: float) -> void:
	position = Vector2(x, Level.BASE)
	left = a
	right = b
	hand = Vector2(x, -90)
	always = true
	z_index = 21
	var s := RectangleShape2D.new()
	s.size = Vector2(78, 8)
	_shape.shape = s
	_shape.one_way_collision = true
	_shape.disabled = true
	_body.add_child(_shape)
	_body.top_level = true
	add_child(_body)
	_hand_art.z_index = 5                           # saka je ispred glave: 21 + 5
	_hand_art.draw.connect(_draw_hand)
	add_child(_hand_art)


func start() -> void:
	_go("aim")
	_hits = 0


func _go(to: String) -> void:
	state = to
	_clock = 0.0


func low() -> float:
	return position.y - TOP


func aboard(p: Jovana) -> bool:
	return p.is_on_floor() and absf(p.position.x - hand.x) < 50.0 and absf(p.position.y - hand.y) < 6.0


func hat() -> Rect2:
	return Rect2(position.x - 72, position.y - HAT + sink, 144, 26)


func tick(delta: float) -> void:
	_clock += delta
	_time += delta
	var p := level.player
	var solid := false
	match state:
		"aim":
			var to := clampf(p.position.x, left + 60.0, right - 60.0)
			hand.x = move_toward(hand.x, to, (230.0 + (3 - hp) * 30.0) * delta)
			hand.y = move_toward(hand.y, 74.0, 620.0 * delta)
			if _clock > (1.15 if _hits == 3 - hp else 0.8) and absf(hand.x - to) < 70.0 and hand.y > 60.0 or _clock > 3.0:
				_go("hold")
				Sound.play("creak", 0.5)
		"hold":
			if _clock > 0.46:
				_go("slam")
		"slam":
			hand.y = minf(hand.y + 1250.0 * delta, low())
			if hand.y >= low():
				Sound.play("slap")
				level.shake(5.0, 0.22)
				for s: float in [-1.0, 1.0]:
					level.fx.burst(Vector2(hand.x + s * 60.0, position.y - 4), 8, Color("8a78a4"), 130.0, 200.0, 3, 0.5)
				if _hits < 3 - hp:
					_hits += 1
					_go("quick")
				else:
					_hits = 0
					_go("down")
		"quick":
			if _clock > 0.28:
				_go("aim")
		"down":
			solid = true
			if _clock > 1.7 and not aboard(p):
				_go("aim")
			elif aboard(p) and _clock > 0.35:
				_side = -1.0 if hand.x < position.x else 1.0
				_go("lift")
		"lift":
			solid = true
			hand.y = move_toward(hand.y, position.y - HIGH, 105.0 * delta)
			hand.x = move_toward(hand.x, position.x + _side * 122.0, 190.0 * delta)
			if hand.y <= position.y - HIGH + 0.5 and absf(hand.x - position.x - _side * 122.0) < 1.0:
				_go("top")
		"top":
			solid = true
			if _clock > 1.5:
				_go("aim")
		"ouch":
			hand.y = move_toward(hand.y, -90.0, 420.0 * delta)
			sink = 34.0 * sin(minf(_clock / 1.5, 1.0) * PI)
			if _clock > 1.6:
				sink = 0.0
				_go("aim")
		"done":
			hand.y = move_toward(hand.y, -160.0, 420.0 * delta)
			if _clock > 0.9:
				sink = minf(sink + 90.0 * delta, 170.0)
	_shape.set_deferred("disabled", not solid)
	_body.global_position = hand + Vector2(0, 4)
	queue_redraw()
	_hand_art.queue_redraw()


func touch(p: Jovana) -> void:
	if state == "slam" and Rect2(hand.x - 50, hand.y + 6, 100, TOP - 8).intersects(p.rect().grow_individual(-2, -2, -2, -2)):
		level.lose()
		return
	if state in ["wait", "ouch", "done"]:
		return
	var h := hat()
	if p.velocity.y > 0.0 and not p.is_on_floor() and h.intersects(p.rect()) and p.prev_y <= h.position.y + 16.0:
		p.position.y = h.position.y
		p.bounce(true)
		hp -= 1
		_hits = 0
		Sound.play("stomp")
		Sound.play("doll", 0.6)
		level.shake(5.0, 0.3)
		level.fx.burst(Vector2(p.position.x, h.position.y), 22, Color("8a78a4"), 150.0, 160.0, 3, 0.8)
		_go("ouch" if hp > 0 else "done")
		if hp > 0:
			hurt.emit()
		else:
			beaten.emit()


func _draw() -> void:
	var f := 1 if state in ["ouch", "done"] else 2 if state in ["wait", "quick"] else 0
	var off := roundf(sin(_time * 40.0) * 2.0) if state == "ouch" and _clock < 0.5 else 0.0
	var h := 200.0 - roundf(sink) - (roundf(sin(_time * 2.2) * 1.5) + 2.0 if sink == 0.0 else 0.0)
	if h > 0.0:
		draw_texture_rect_region(PIC, Rect2(-120 + off, -h, 240, h), Rect2(f * 240, 0, 240, h))


func _draw_hand() -> void:
	if state == "wait":
		return
	var at := hand - position
	var off := roundf(sin(_time * 70.0) * 2.0) if state == "hold" else 0.0
	var f := 1 if state in ["down", "quick"] else 0
	var y := at.y - (28.0 if f == 1 else 24.0)
	var up := level.view.position.y - position.y - 10.0
	if y > up:                                      # rukav ide do vrha slike
		_hand_art.draw_rect(Rect2(at.x - 26 + off, up, 52, y - up + 1), Color("241c36"))
		_hand_art.draw_rect(Rect2(at.x - 26 + off, up, 2, y - up + 1), Color("57486f"))
	Thing.paint(_hand_art, HAND, 156, f, Vector2(at.x - 78 + off, y))
	if state in ["aim", "hold"]:                    # senka na podu pokazuje gde ce da lupi
		var w := 96.0 if state == "hold" else 70.0
		_hand_art.draw_rect(Rect2(at.x - w / 2, 1, w, 4), Color("ee6a5f", 0.85 if state == "hold" else 0.45))
