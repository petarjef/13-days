class_name LiftDoor
extends Thing
## Vrata lifta: lift krene tek kad ona stane blizu, brojac pokazuje sprat, a kad stigne, udje se samo.

const PIC := preload("res://assets/day05/lift.png")

signal entered

var wait := 5.0
var floors := 5
var charge := 0.0
var open := 0.0
var used := false


func _init(x: float, y: float, seconds: float) -> void:
	position = Vector2(x, y)
	wait = seconds
	z_index = 1


func tick(delta: float) -> void:
	var p := level.player
	var near := absf(p.position.x - position.x) < 170.0 and absf(p.position.y - position.y) < 60.0
	if near and charge < wait:
		var before := _left()
		charge += delta
		if _left() != before:
			Sound.play("tick")
		if charge >= wait:
			Sound.play("ding")
	if charge >= wait:
		open = minf(open + delta * 3.0, 1.0)
	if open >= 1.0 and not used and p.control and absf(p.position.x - position.x) < 15.0 and p.is_on_floor() and absf(p.position.y - position.y) < 6.0:
		used = true
		entered.emit()
	queue_redraw()


func _left() -> int:
	return maxi(ceili((wait - charge) / wait * floors), 0)


func _draw() -> void:
	strip(PIC, 84, mini(int(open * 2.99), 2), Vector2(-42, -111))
	Art.text(self, 1, -102, str(_left()) if charge < wait else "OPEN", Color("f0855f") if charge < wait else Color("a9e08a"), true, 1)
