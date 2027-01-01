class_name Proctor
extends Thing
## Dezurna kamera. Okrene ledja, pa se uz pistanje okrene sali. Dok gleda, u njenom polju niko ne sme da mrdne.

signal seen

const PIC := preload("res://assets/day13/proctor.png")
const AWAY := 2.5
const TURN := 0.65
const LOOK := 1.5
const MERCY := 0.2              # toliko posle okretanja jos ne hvata
const EYE := Vector2(0, -75)

var from := 0.0                 # polje koje gleda
var to := 0.0
var state := "away"             # away, turn, look, caught
var _clock := 0.0
var _time := 0.0


func _init(x: float, left: float, right: float, phase := 0.0) -> void:
	position = Vector2(x, Level.BASE)
	from = left
	to = right
	_clock = phase
	reach = maxf(x - left, right - x) + 30.0
	z_index = 3


## Koliko jos ima do gledanja (0 dok gleda).
func calm() -> float:
	return AWAY - _clock + TURN if state == "away" else TURN - _clock if state == "turn" else 0.0


func tick(delta: float) -> void:
	_clock += delta
	_time += delta
	var near := absf(level.player.position.x - position.x) < 340.0
	match state:
		"away":
			if _clock > AWAY:
				_go("turn")
				if near:
					Sound.play("proctor", 0.8)
		"turn":
			if _clock > TURN:
				_go("look")
				if near:
					Sound.play("clack", 0.6)
		"look":
			if _clock > LOOK:
				_go("away")
	queue_redraw()


func _go(s: String) -> void:
	state = s
	_clock = 0.0


func touch(p: Jovana) -> void:
	if state != "look" or _clock < MERCY or p.position.x < from or p.position.x > to:
		return
	if absf(p.velocity.x) > 14.0 or not p.is_on_floor():
		_go("caught")
		Sound.play("caught")
		seen.emit()
		level.lose()


func _draw() -> void:
	var a := from - position.x
	var b := to - position.x
	var live := state in ["look", "caught"]
	if live or state == "turn" and int(_time * 12.0) % 2 == 0:
		var c := Color("ff5a5f") if live else Color("f6b04a")
		c.a = 0.2 if live else 0.1
		draw_colored_polygon(PackedVector2Array([EYE + Vector2(-5, 0), EYE + Vector2(5, 0), Vector2(b, 0), Vector2(a, 0)]), c)
	for s: float in [a, b]:                         # dokle gleda, da se zna i kad je okrenuta
		draw_rect(Rect2(s - 2, -7, 4, 7), Art.INK)
		draw_rect(Rect2(s - 1, -6, 2, 5), Color("ff5a5f") if live else Color("f6b04a"))
	draw_rect(Rect2(a, -1, b - a, 2), Color("ff5a5f") if live else Color("f6b04a", 0.6))
	strip(PIC, 64, {"away": 0, "turn": 1, "look": 2, "caught": 3}[state], Vector2(-32, -103))
