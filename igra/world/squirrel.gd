class_name Squirrel
extends Foe
## Veverica: sedi na grani i gadja kestenom. Vidi se kad zamahne.

const PIC := preload("res://assets/day04/squirrel.png")
const EVERY := 2.3

var _clock := 0.9
var _dir := -1.0
var _time := 0.0


func _init(x: float, y: float) -> void:
	super(x, y)
	wide = 26.0
	tall = 34.0
	soft = 16.0


func move(delta: float) -> void:
	_time += delta
	var p := level.player
	var d := p.position - position
	_dir = signf(d.x) if absf(d.x) > 6.0 else _dir
	if absf(d.x) > 340.0 or absf(d.y) > 150.0 or not p.control:
		_clock = maxf(_clock, 0.7)
		return
	_clock -= delta
	if _clock <= 0.0:
		_clock = EVERY
		Sound.play("hop", 0.9)
		level.add_thing(Nut.new(position + Vector2(_dir * 14, -26), p.position + Vector2(0, -26)))


func _draw() -> void:
	var f := 3 if beaten > 0.0 else 2 if _clock > EVERY - 0.25 else 1 if _clock < 0.5 else 0
	strip(PIC, 48, f, Vector2(-24, -43), _dir > 0.0)
