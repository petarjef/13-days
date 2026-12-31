class_name LiftButton
extends Alley
## Dugme za lift na skeli. Stane se ispred i pritisne gore, kao na vratima.

const PIC := preload("res://assets/day01/lift_button.png")
const SIDE := 24.0              # stoji malo udesno, da ga Jovana ne zakloni

var pressed := false


func _init(x: float, y: float) -> void:
	super(x)
	position.y = y
	sound = "button"
	hint = Vector2(SIDE, -76)
	z_index = 27                                    # u boji je i kad je grad crno-beo, da se primeti
	entered.connect(func() -> void:
		pressed = true
		open = false
		near = false)


func _draw() -> void:
	strip(PIC, 40, 2 if pressed else int(_time * 2.4) % 2, Vector2(SIDE - 20, -59))
