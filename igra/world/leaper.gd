class_name Leaper
extends Foe
## Zaba koja na mahove iskace pravo iz vode i vraca se. Moze da se zgazi dok je u vazduhu.

const PIC := preload("res://assets/day09/frog.png")
const AIR := 1.1

var high := 120.0
var rest := 1.3
var _y := 0.0
var _clock := 0.0


func _init(x: float, y: float, h := 120.0, phase := 0.0, pause := 1.3) -> void:
	super(x, y)
	_y = y
	high = h
	rest = pause
	_clock = phase
	wide = 28.0
	tall = 24.0
	z_index = 11


func move(delta: float) -> void:
	var was := _clock
	_clock = fmod(_clock + delta, AIR + rest)
	var k := _clock / AIR
	position.y = _y - 4.0 * high * k * (1.0 - k) if k < 1.0 else _y + 30.0
	if (was > _clock or was < AIR and _clock >= AIR) and absf(level.player.position.x - position.x) < 300.0:
		Sound.play("splash", 0.25)
		level.fx.burst(Vector2(position.x, Level.BASE + 12), 6, Color("e8f6fb"), 80.0, 260.0, 2, 0.4)


func _draw() -> void:
	if beaten <= 0.0 and _clock < AIR:
		strip(PIC, 44, 2, Vector2(-22, -37), level.player.position.x < position.x)
	elif beaten > 0.0:
		strip(PIC, 44, 3, Vector2(-22, -37), false, Color(1, 1, 1, clampf(beaten / 0.3, 0.0, 1.0)))
	if beaten <= 0.0 and _clock > AIR + rest - 0.5:       # mehurici pre skoka
		for i in 4:
			draw_rect(Rect2(-12 + i * 7, Level.BASE + 10 - position.y - int(_clock * 30.0 + i * 5) % 9, 3, 3), Color("e8f6fb"))
