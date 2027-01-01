class_name RainProf
extends Thing
## Profesor pod velikim kisobranom, bos 9. dana. position je vrh kupole kisobrana.
## Jovana mora da mu doskoci na kisobran, a dotle stize samo sa kuka. Dok se kisobran vrti, samo je odbaci.

signal hit(left: int)
signal beaten

const PIC := preload("res://assets/day09/prof.png")
const HALF := 78.0

var state := "hide"             # hide, talk, hover, wind, spin, call, hurt, flip
var hp := 3
var x0 := 0.0
var x1 := 0.0
var _clock := 0.0
var _time := 0.0
var _turn := 0
var _shots := 0
var _y := 0.0
var _flip := false


func _init(y: float) -> void:
	always = true
	z_index = 28
	_y = y


func go(s: String) -> void:
	state = s
	_clock = 0.0


func soft() -> bool:
	return state in ["hover", "call", "wind"]


func tick(delta: float) -> void:
	_time += delta
	_clock += delta
	queue_redraw()
	if state in ["hide", "flip"]:
		if state == "flip" and _clock > 1.5:
			position += Vector2(210, -230) * delta
		return
	var p := level.player
	position.y = lerpf(position.y, _y + sin(_time * 2.0) * 6.0, 1.0 - exp(-4.0 * delta))
	match state:
		"hover":
			_flip = p.position.x < position.x
			position.x = clampf(move_toward(position.x, p.position.x, (46.0 + 14.0 * (3 - hp)) * delta), x0 + 60.0, x1 - 60.0)
			if _clock > 2.2 - 0.3 * (3 - hp):
				_turn += 1
				if _turn % 3 == 1:
					go("wind")
				else:
					go("call")
					_attack(_turn % 3 == 2)
		"wind":
			position.x += sin(_time * 50.0) * 0.8
			if _clock > 0.6:
				go("spin")
				_shots = 0
				Sound.play("swish")
		"spin":
			if _clock > 0.15 * _shots:
				_shots += 1
				var s := 1.0 if _shots % 2 else -1.0
				level.add_thing(Drop.new(position + Vector2(s * 74.0, 40), Vector2(s * (50.0 + fmod(_shots * 67.0, 190.0)), -150.0)))
			if _clock > 1.5:
				go("hover")
		"call":
			if _clock > 1.5:
				go("hover")
		"hurt":
			position.x = move_toward(position.x, x0 + 130.0 if p.position.x > (x0 + x1) / 2 else x1 - 130.0, 170.0 * delta)
			if _clock > 1.5:
				go("hover")


## Dva napada koja zove rukom: stubovi vode ili talas preko trga.
func _attack(columns: bool) -> void:
	var p := level.player
	if columns:
		for d: float in ([-120.0, 0.0, 120.0] if hp > 1 else [-190.0, -95.0, 0.0, 95.0, 190.0]):
			level.add_thing(Gush.new(clampf(p.position.x + d, x0 + 20.0, x1 - 20.0)))
	else:
		Sound.play("splash", 0.8)
		var from_right := p.position.x < (x0 + x1) / 2
		level.add_thing(Surge.new(x0, x1, 225.0 if from_right else -225.0, false))


func touch(p: Jovana) -> void:
	if state in ["hide", "talk", "hurt", "flip"] or p.rope or p.velocity.y <= 0.0:
		return
	var dx := p.position.x - position.x
	if absf(dx) > HALF + 8.0:
		return
	var top := position.y + 44.0 * (1.0 - sqrt(maxf(0.0, 1.0 - pow(dx / 90.0, 2.0))))
	if p.prev_y > top + 12.0 or p.position.y < top:
		return
	p.position.y = top
	p.fling(560.0)
	if not soft():
		Sound.play("boing")
		return
	hp -= 1
	Sound.play("stomp")
	Sound.play("crunch", 0.6)
	level.shake(3.0, 0.25)
	level.fx.burst(Vector2(p.position.x, top), 16, Color("d9d4ea"), 130.0, 220.0, 3, 0.7)
	if hp > 0:
		go("hurt")
		hit.emit(hp)
	else:
		go("flip")
		beaten.emit()


func _draw() -> void:
	if state == "hide":
		return
	var f := 0
	match state:
		"talk", "call":
			f = 5
		"wind":
			f = 1
		"spin":
			f = 1 + int(_time * 16.0) % 2
		"hurt":
			f = 3
		"flip":
			f = 4
	strip(PIC, 178, f, Vector2(-89, -9), _flip, Color(1.5, 1.3, 1.3) if state == "hurt" and _clock < 0.15 else Color.WHITE)
