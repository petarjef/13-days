class_name ConfirmScreen
extends MenuScreen
## New Game kad vec ima progresa: pita da li da ga obrise. Cancel je unapred izabran.

signal confirmed


func _init() -> void:
	super("New Game", Vector2(204, 94))


func _build() -> void:
	paper.draw.connect(func() -> void:
		Art.text(paper, box.x / 2, 27, "Erase your progress?", Art.TEXT, true, 1)
		Art.text(paper, box.x / 2, 42, "All days and artifacts will be lost.", Art.DIM, false, 1))
	var h := 18 if Settings.is_phone() else 14
	var cancel := PixelButton.new("Cancel", 62, h, true)
	cancel.click_sound = "back"
	cancel.pressed.connect(close)
	add(cancel, 27, 63)
	var erase := PixelButton.new("Erase", 62, h, true)
	erase.pressed.connect(confirmed.emit)
	add(erase, 113, 63)
	_first = cancel
