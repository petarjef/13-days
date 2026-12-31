class_name Copier
extends Thing
## Kopir koji niko nije ugasio: iz otvora u zidu izbacuje papire, jedan za drugim, a oni lete ulevo.
## Skace se sa jednog na drugi.

const PIC := preload("res://assets/day02/copier.png")
const EVERY := 1.35
const SPEED := 82.0

var slot := Vector2.ZERO
var until := 0.0                # dokle lete
var _clock := 0.0


## at je mesto na podu gde stoji, slot otvor (donja ivica papira), a until polje na kome papir padne.
func _init(at: Vector2, out: Vector2, end: float) -> void:
	position = at
	slot = out
	until = end
	reach = 900.0
	z_index = 3


## Papiri su vec u vazduhu kad ona stigne.
func prefill() -> void:
	var x := slot.x - EVERY * SPEED
	while x > until + 20.0:
		_send(x)
		x -= EVERY * SPEED


func tick(delta: float) -> void:
	_clock += delta
	if _clock >= EVERY:
		_clock = 0.0
		_send(slot.x)
		var far := level.player.position.distance_to(slot)
		if far < 420.0:
			Sound.play("copy", clampf(0.7 - far / 700.0, 0.1, 0.6))
	queue_redraw()


func _send(x: float) -> void:
	var f: Flyer = level.add_thing(Flyer.new(x, slot.y, until, slot.x + 40.0, x * 0.02))
	f.always = true
	f.blown = true
	f.tame = true
	f.speed = SPEED
	f.wave = 5.0
	f.born = 0.0 if x == slot.x else 1.0


func _draw() -> void:
	var f := 0 if _clock < EVERY * 0.5 else 1 if _clock < EVERY * 0.75 else 2
	strip(PIC, 88, f, Vector2(-44, -64))
