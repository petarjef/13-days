class_name Little
extends Thing
## Mali beli golub koji ne krade. Ako dobije kiflu, odleti i donese kutiju. Ako ga neko zgazi, ode za ceo dan.

signal hurt_him
signal brought

const PIC := preload("res://assets/day04/little.png")
const ROLL := preload("res://assets/day04/roll.png")
const BOX := preload("res://assets/day04/shoebox.png")

var state := "sit"              # sit, eat, fly, back, happy, sad
var home := Vector2.ZERO
var box_at := Vector2.ZERO      # gde spusti kutiju
var _time := 0.0
var _clock := 0.0


func _init(at: Vector2) -> void:
	position = at
	home = at
	z_index = 28
	always = true


func feed() -> void:
	state = "eat"
	_clock = 1.5
	Sound.play("eat")


func tick(delta: float) -> void:
	_time += delta
	_clock -= delta
	match state:
		"eat":
			if _clock <= 0.0:
				state = "fly"
				_clock = 2.4
				Sound.play("flap", 0.7)
		"fly":
			position += Vector2(150, -170) * delta
			if _clock <= 0.0:
				state = "back"
				position = home + Vector2(300, -250)
		"back":
			position = position.move_toward(box_at + Vector2(0, -34), 190.0 * delta)
			if position.distance_to(box_at + Vector2(0, -34)) < 1.0:
				state = "home"
				brought.emit()
		"home":
			position = position.move_toward(home, 90.0 * delta)
			if position == home:
				state = "happy"
				Sound.play("coo", 0.8)
		"sad":
			position += Vector2(130, -190) * delta
			gone = _clock <= 0.0
	queue_redraw()


func touch(p: Jovana) -> void:
	if state != "sit" and state != "happy":
		return
	var b := Rect2(position.x - 11, position.y - 24, 22, 24)
	if b.intersects(p.rect()) and p.velocity.y > 0.0 and not p.is_on_floor() and p.prev_y <= b.position.y + 14.0:
		p.bounce()
		if state == "sit":
			state = "sad"
			_clock = 3.0
			Sound.play("flap")
			Sound.play("hurt", 0.4)
			hurt_him.emit()


func _draw() -> void:
	var blink := fmod(_time, 2.8) > 2.6
	var f := 1 if blink else 0
	var y := 0.0
	var left := state == "sit" or state == "back" or state == "home" or state == "eat"
	match state:
		"eat":
			f = 2
			y = roundf(absf(sin(_time * 14.0)) * 2.0)
		"happy":
			f = 2
			y = -roundf(absf(sin(_time * 4.0)) * 4.0)
		"fly", "back", "home", "sad":
			f = 3 + int(_time * 14.0) % 3
	strip(PIC, 36, f, Vector2(-18, -30 + y), left)
	if state == "eat":
		draw_texture(ROLL, Vector2(-32, -14))
	elif state == "back":
		draw_line(Vector2(0, -4), Vector2(0, 8), Art.INK, 1.0)
		draw_texture(BOX, Vector2(-22, 5))
	elif state == "sit":                            # misli na kiflu
		var b := roundf(sin(_time * 2.4) * 1.5)
		for c: Array in [[Vector2(10, -34), 2.0], [Vector2(15, -40), 3.0]]:
			draw_circle(c[0] + Vector2(0, b), c[1] + 1.0, Art.INK)
			draw_circle(c[0] + Vector2(0, b), c[1], Art.PAPER)
		for k in 2:
			var col := Art.INK if k == 0 else Art.PAPER
			var g := 1.0 - k
			draw_circle(Vector2(18, -56 + b), 13 + g, col)
			draw_circle(Vector2(36, -56 + b), 13 + g, col)
			draw_circle(Vector2(27, -61 + b), 14 + g, col)
			draw_circle(Vector2(27, -51 + b), 12 + g, col)
		draw_texture(ROLL, Vector2(12, -66 + b))
