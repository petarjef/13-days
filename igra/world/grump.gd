class_name Grump
extends Foe
## Ljutko: mali olujni oblak. Dok varnici, ne sme da se dira ni odozgo. Inace se skokom rasprsi.

const PIC := preload("res://assets/day08/grump.png")
const CALM := 1.9
const SPARK := 1.0

var from := 0.0
var to := 0.0
var dir := -1.0
var _y := 0.0
var _clock := 0.0


func _init(x: float, y: float, a: float, b: float, phase := 0.0) -> void:
	super(x, y)
	_y = y
	from = a
	to = b
	wide = 30.0
	tall = 32.0
	_clock = phase


func sparking() -> bool:
	return fmod(_clock, CALM + SPARK) > CALM


func move(delta: float) -> void:
	var was := sparking()
	_clock += delta
	if sparking() and not was and absf(level.player.position.x - position.x) < 320.0:
		Sound.play("buzz", 0.3)
	if not sparking():
		position.x += dir * 40.0 * delta
		if position.x <= from:
			dir = 1.0
		elif position.x >= to:
			dir = -1.0
	position.y = _y + roundf(sin(_clock * 2.6) * 3.0)


func touch(p: Jovana) -> void:
	if beaten <= 0.0 and sparking():
		if box().grow_individual(2, 2, 2, 0).intersects(p.rect()):
			level.lose()
		return
	super(p)


func stomped() -> void:
	super()
	Sound.play("poof", 0.6)
	level.fx.burst(position + Vector2(0, -16), 14, Color("8d8cba"), 80.0, 30.0, 4, 0.7)


func _draw() -> void:
	if beaten > 0.0:
		var k := beaten / 0.45
		draw_set_transform(Vector2(0, -6), 0.0, Vector2(1.0 + (1.0 - k) * 0.4, 0.45))
		strip(PIC, 64, 0, Vector2(-32, -40), false, Color(1, 1, 1, k))
		draw_set_transform(Vector2.ZERO)
		return
	var t := fmod(_clock, CALM + SPARK)
	var f := 2 + int(_clock * 14.0) % 2 if sparking() else int(_clock * 3.0) % 2
	strip(PIC, 64, f, Vector2(-32 + (roundf(sin(_clock * 60.0)) if t > CALM - 0.45 and not sparking() else 0.0), -44), dir > 0.0)
