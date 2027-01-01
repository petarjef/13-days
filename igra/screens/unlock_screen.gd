class_name UnlockScreen
extends MenuScreen
## Posle lozinke: do kog dana da se otkljuca. Dodirom ili strelicama, a na tastaturi moze i da se ukuca broj pa Enter.

signal picked(days: int)

const COLS := 5

var _keys: Array[PixelButton] = []
var _typed := 0


func _init() -> void:
	super("Unlock", Vector2(228, 112))


func _build() -> void:
	paper.draw.connect(func() -> void: Art.text(paper, box.x / 2, 25, "Up to which day?", Art.TEXT, false, 1))
	for i in Progress.DAYS:
		var b := PixelButton.new(str(i + 1), 38, 18, true)
		b.pressed.connect(func() -> void: picked.emit(i + 1))
		add(b, 11 + (i % COLS) * 42, 41 + (i / COLS) * 21)
		_keys.append(b)
	var back := PixelButton.new("Back", 80, 18, true)
	back.click_sound = "back"
	back.pressed.connect(close)
	add(back, 137, 83)
	_first = _keys[maxi(Progress.days_done, 1) - 1]


## Druga cifra se dodaje na prvu (1 pa 3 je 13), a ako takvog dana nema, krece se ispocetka.
func type(digit: int) -> void:
	_typed = _typed * 10 + digit
	if _typed > Progress.DAYS:
		_typed = digit
	if _typed:
		_keys[_typed - 1].grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	var e := event as InputEventKey
	if not e.pressed or e.echo:
		return
	var digit := e.unicode - 48 if e.unicode else e.keycode - KEY_0
	if digit < 0 or digit > 9:
		return
	type(digit)
	get_viewport().set_input_as_handled()
