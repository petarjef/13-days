class_name BigDoll
extends Thing
## Bos 5. dana: ogromni maneken. Hoda samo kad ga ona ne gleda, a ako ga gleda predugo, baci vesalicu.
## Povredi ga samo reklama koja mu padne na glavu. Posle udarca se otetura do dugmeta koje je sledece, da ga cuva.

const PIC := preload("res://assets/day05/boss.png")

signal hurt
signal beaten

var state := "wait"             # wait, hunt, aim, hit, stagger, done
var hp := 3
var left := 0.0
var right := 0.0
var moved := 0.0
var guard := 0.0                # kuda odlazi posle udarca
var _speed := 78.0
var _lag := 0.0                 # kad ga prestane gledati, treba mu trenutak da krene
var _stare := 0.0
var _clock := 0.0
var _pose := 0
var _step := 0.0
var _flip := true


func _init(x: float, a: float, b: float) -> void:
	position = Vector2(x, Level.BASE)
	left = a
	right = b
	always = true
	z_index = 27


func box() -> Rect2:
	return Rect2(position.x - 20, position.y - 122, 40, 122)


func tick(delta: float) -> void:
	_clock += delta
	var p := level.player
	var d := p.position.x - position.x
	match state:
		"hunt":
			if Doll.seen(self):
				moved = 0.0
				_lag = 0.0
				_stare += delta
				if _stare > 2.3:
					state = "aim"
					_clock = 0.0
					_pose = 3
					Sound.play("doll")
			else:
				_stare = maxf(_stare - delta * 1.5, 0.0)
				_lag += delta
				if absf(d) > 6.0 and _lag > 0.35:
					moved += delta
					_flip = d < 0.0
					position.x = clampf(position.x + signf(d) * _speed * delta, left + 26, right - 26)
					_step += delta
					if _step > 0.2:
						_step = 0.0
						_pose = (_pose + 1) % 3
						Sound.play("doll")
						level.shake(1.0, 0.06)
		"aim":
			if _clock > 0.55:
				state = "hunt"
				_stare = 0.0
				_pose = 2
				level.add_thing(Hanger.new(position + Vector2(signf(d) * 26, -44), signf(d) * 250.0))
		"hit":
			if _clock > 1.7:
				state = "stagger"
				_pose = 0
		"stagger":
			_flip = guard < position.x
			position.x = move_toward(position.x, guard, 210.0 * delta)
			_step += delta
			if _step > 0.12:
				_step = 0.0
				_pose = (_pose + 1) % 3
				Sound.play("doll")
			if is_equal_approx(position.x, guard):
				state = "hunt"
				_stare = 0.0
				_lag = 0.0
				moved = 0.0
	queue_redraw()


## Reklama mu je pala na glavu.
func crush() -> void:
	hp -= 1
	_clock = 0.0
	moved = 0.0
	_speed += 10.0
	Sound.play("dollbreak")
	Sound.play("crash", 0.7)
	if hp <= 0:
		state = "done"
		beaten.emit()
	else:
		state = "hit"
		hurt.emit()


func touch(p: Jovana) -> void:
	if (state == "stagger" or state == "hunt" and moved > Doll.GRACE) and box().intersects(p.rect()):
		level.lose()


func _draw() -> void:
	var f := _pose
	var off := 0.0
	if state in ["hit", "done"]:
		f = 4
		off = roundf(sin(_clock * 50.0)) if state == "hit" and _clock > 1.2 else 0.0
	elif state == "aim":
		off = roundf(sin(_clock * 70.0))
	strip(PIC, 116, f, Vector2(-58 + off, -141), _flip)


class Hanger extends Thing:
	const ART := preload("res://assets/day05/hanger.png")
	var _v := 0.0
	var _t := 0.0

	func _init(at: Vector2, v: float) -> void:
		position = at
		_v = v
		z_index = 29
		always = true

	func tick(delta: float) -> void:
		_t += delta
		position.x += _v * delta
		if _t > 4.0:
			gone = true
		queue_redraw()

	func _ready() -> void:
		Sound.play("swish")

	func touch(p: Jovana) -> void:
		if p.rect().grow_individual(-2, -4, -2, -2).intersects(Rect2(position - Vector2(10, 8), Vector2(20, 16))):
			level.lose()

	func _draw() -> void:
		strip(ART, 30, int(_t * 16.0) % 4, Vector2(-15, -15))


## Reklama koja visi iznad sredine sale i pada kad se stane na dugme.
class Sale extends Thing:
	const ART := preload("res://assets/day05/sale.png")
	var up := 0.0
	var state := "up"
	var boss: BigDoll
	var _v := 0.0
	var _t := 0.0

	func _init(x: float, y: float, b: BigDoll) -> void:
		position = Vector2(x, y)
		up = y
		boss = b
		z_index = 28
		always = true

	func drop() -> void:
		if state == "up":
			state = "fall"
			_v = 60.0
			Sound.play("creak")

	func tick(delta: float) -> void:
		_t += delta
		match state:
			"fall":
				_v += 2600.0 * delta
				position.y += _v * delta
				var under := boss.state in ["hunt", "aim"] and absf(boss.position.x - position.x) < 62.0
				var floor_at := Level.BASE - (118.0 if under else 0.0)
				if position.y >= floor_at:
					position.y = floor_at
					state = "down"
					_t = 0.0
					level.shake(5.0, 0.3)
					Sound.play("slam")
					if under:
						boss.crush()
					level.fx.dust(Vector2(position.x - 50, Level.BASE), 8)
					level.fx.dust(Vector2(position.x + 50, Level.BASE), 8)
			"down":
				position.y = minf(position.y + 420.0 * delta, Level.BASE)
				if _t > 1.3 and boss.state != "done":
					state = "rise"
			"rise":
				position.y = move_toward(position.y, up, 190.0 * delta)
				if position.y <= up:
					state = "up"
		queue_redraw()

	func touch(p: Jovana) -> void:
		if state == "fall" and Rect2(position.x - 60, position.y - 40, 120, 40).intersects(p.rect()):
			level.lose()

	func _draw() -> void:
		for x: int in [-44, 42]:
			draw_rect(Rect2(x, -52 - (position.y - up) - 90, 2, 10 + position.y - up + 90), Color("6d7588"))
		draw_texture(ART, Vector2(-66, -51))
		draw_set_transform(Vector2(0, -26), 0.0, Vector2(2, 2))
		Art.text(self, 1, -4, "SALE -99%", Color("a3353c"), true, 1)
		draw_set_transform(Vector2.ZERO)


class Push extends Thing:
	const ART := preload("res://assets/day05/push.png")
	signal pressed
	var on := false
	var _down := false

	func _init(x: float, y: float) -> void:
		position = Vector2(x, y)
		always = true
		z_index = 8

	func tick(_delta: float) -> void:
		var p := level.player
		_down = p.is_on_floor() and absf(p.position.x - position.x) < 17.0 and absf(p.position.y - position.y) < 8.0
		if _down and on:
			on = false
			Sound.play("button")
			pressed.emit()
		queue_redraw()

	func _draw() -> void:
		strip(ART, 38, 2 if not on else 0, Vector2(-19, -12))
		if on:
			var y := -44.0 + roundf(sin(Time.get_ticks_msec() * 0.008) * 3.0)
			for i in 5:
				draw_rect(Rect2(-5 + i, y + i, 11 - i * 2, 1), Color("f0c65a"))
