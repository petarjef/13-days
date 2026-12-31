class_name Owl
extends Thing
## Bos 6. dana: profesorova sova. Leti nisko preko krova sa papirnim dvojnicama; samo je jedna prava i to se vidi kroz naocare.
## Skok na pravu je sredi, papirne samo puknu.

const PIC := preload("res://assets/day06/owl.png")
const FAKE := preload("res://assets/day06/fake.png")
const GAP := 116.0

signal hurt
signal beaten
signal called                                       # hukne pred let

var state := "wait"             # wait, sit, rise, warn, fly, dizzy, back, done
var hp := 3
var floor_at := 0.0
var left := 0.0
var right := 0.0
var perch := Vector2.ZERO
var dir := -1.0
var real := 0
var birds: Array[float] = []    # x svake; NAN = papirna je pukla
var _pass := 0
var _clock := 0.0
var _time := 0.0
var _at := Vector2.ZERO         # gde je kad nije u letu


func _init(at: Vector2, ground: float, a: float, b: float) -> void:
	perch = at
	_at = at
	floor_at = ground
	left = a
	right = b
	position = Vector2((a + b) / 2, ground)
	always = true
	z_index = 28


func start() -> void:
	state = "sit"
	_clock = 0.0


func _speed() -> float:
	return 178.0 + (3 - hp) * 26.0


func box() -> Rect2:
	return Rect2(birds[real] - 23, floor_at - 62, 46, 54) if state == "fly" else Rect2()


func tick(delta: float) -> void:
	_time += delta
	_clock += delta
	match state:
		"sit":
			_at = perch
			if _clock > 1.5:
				state = "rise"
				_clock = 0.0
				Sound.play("flap")
		"rise":
			_at = perch + Vector2(dir * -260.0 * _clock, -300.0 * _clock)
			if _clock > 0.9:
				_warn()
		"warn":
			if _clock > 1.15:
				state = "fly"
				_clock = 0.0
				Sound.play("flap")
		"fly":
			if int(_time * 60.0) % 26 == 0:
				Sound.play("flap", 0.4)
			var out := true
			for i in birds.size():
				birds[i] += dir * _speed() * delta
				if not is_nan(birds[i]) and (birds[i] > left - 80.0 if dir < 0.0 else birds[i] < right + 80.0):
					out = false
			if out:
				_pass += 1
				dir = -dir
				if _pass % 2 == 0:
					state = "back"
					_clock = 0.0
				else:
					_warn()
		"back":
			_at = perch + Vector2(dir * -200.0, -260.0) * maxf(1.0 - _clock / 0.8, 0.0)
			if _clock > 0.8:
				state = "sit"
				_clock = 0.0
		"dizzy":
			_at.y = move_toward(_at.y, floor_at, 420.0 * delta)
			if _clock > 1.5 and hp > 0:
				state = "back"
				_clock = 0.0
				_pass = 0
	queue_redraw()


func _warn() -> void:
	state = "warn"
	_clock = 0.0
	Sound.play("hoot")
	called.emit()
	var n := 5 - hp                                 # 2, 3, 4 ptice
	real = randi() % n
	birds.clear()
	for i in n:
		birds.append((right + 70.0 + i * GAP) if dir < 0.0 else (left - 70.0 - i * GAP))


func touch(p: Jovana) -> void:
	if state != "fly" or p.dead:
		return
	for i in birds.size():                          # papirna: samo pukne
		if i != real and not is_nan(birds[i]) and Rect2(birds[i] - 22, floor_at - 58, 44, 50).intersects(p.rect()):
			level.fx.burst(Vector2(birds[i], floor_at - 36), 14, Color("ece6f4"), 120.0, 160.0, 3, 0.7)
			birds[i] = NAN
			Sound.play("steal", 0.7)
	var b := box()
	if not b.intersects(p.rect()):
		return
	if p.velocity.y >= 0.0 and p.prev_y <= b.position.y + 22.0 and (not p.is_on_floor() or p.just_landed):
		p.position.y = minf(p.position.y, b.position.y)
		p.bounce(true)
		hp -= 1
		_at = Vector2(birds[real], floor_at - 20)
		for i in birds.size():
			if i != real and not is_nan(birds[i]):
				level.fx.burst(Vector2(birds[i], floor_at - 36), 12, Color("ece6f4"), 120.0, 160.0, 3, 0.7)
		_clock = 0.0
		Sound.play("stomp")
		Sound.play("hoot", 0.8)
		level.shake(4.0, 0.25)
		level.fx.burst(_at, 20, Color("9c8aa6"), 130.0, 120.0, 3, 0.9)
		state = "dizzy" if hp > 0 else "done"
		if hp > 0:
			hurt.emit()
		else:
			beaten.emit()
	elif b.grow_individual(-4, -8, -4, -2).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	var see: float = level.get("see")
	match state:
		"wait", "sit":
			_one(PIC, 4 if state == "sit" and _clock > 0.5 and _clock < 1.2 else 3, _at)
		"rise", "back":
			_one(PIC, int(_time * 8.0) % 3, _at)
		"dizzy", "done":
			_one(PIC, 5, _at + Vector2(roundf(sin(_time * 7.0) * 2.0), 0))
		"warn":                                     # sa koje strane dolaze: oci na ivici slike
			var x := right - 34.0 if dir < 0.0 else left + 34.0
			if int(_clock * 7.0) % 2 == 0:
				for i: int in [-9, 5]:
					var p := Vector2(x + i, floor_at - 46) - position
					draw_rect(Rect2(p.x - 1, p.y - 1, 8, 10), Color("1e2038"))
					draw_rect(Rect2(p.x, p.y, 6, 8), Color("f6c64e"))
					draw_rect(Rect2(p.x + 2, p.y + 2, 2, 4), Color("1e2038"))
		"fly":
			for i in birds.size():
				if is_nan(birds[i]):
					continue
				var at := Vector2(birds[i], floor_at - 4 + roundf(sin(_time * 5.0 + i) * 2.0))
				var f := int(_time * 8.0 + i) % 3
				if i == real:
					_one(PIC, f, at)
				else:
					if see < 1.0:
						_one(PIC, f, at, 1.0 - see)
					if see > 0.0:
						_one(FAKE, f, at, see)


func _one(t: Texture2D, f: int, at: Vector2, a := 1.0) -> void:
	strip(t, 108, f, at - position + Vector2(-54, -82), false, Color(1, 1, 1, a))
