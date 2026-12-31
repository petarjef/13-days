class_name OpenWindow
extends Alley
## Otvoren prozor iz koga duva. Stane se ispred i pritisne gore da se zatvori.

signal closed

const PIC := preload("res://assets/day02/window.png")
const UP := 26.0                # prozor je ovoliko iznad poda

var shut := false


func _init(x: float, y: float) -> void:
	super(x)
	position.y = y
	z_index = 1
	entered.connect(func() -> void:
		shut = true
		open = false
		near = false
		Sound.play("slam")
		closed.emit())


func _draw() -> void:
	strip(PIC, 120, 3 if shut else int(_time * 8.0) % 3, Vector2(-60, -128 - UP))
