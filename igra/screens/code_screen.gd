class_name CodeScreen
extends MenuScreen
## Lozinka iza meseca u meniju, za probu: otkljuca sve dane i artefakte, a kad se upise opet, vrati pravi napredak.
## Samo cifre, na dugmicima, da radi i na telefonu bez tastature.

signal unlocked

const LENGTH := 4
const RED := Color("d9707a")
## Otisak lozinke, da se ne procita iz koda. Novi se dobije sa: print(CodeScreen.mark("1234"))
static var code := "cf2539f19370db18036484ccbea21a34cf672fba1c1908296f4032dfcac770a8"

var _typed := ""
var _wrong := false
var _done := false


func _init() -> void:
	super("Password", Vector2(144, 132))


static func mark(digits: String) -> String:
	return ("13 days " + digits).sha256_text()


func _build() -> void:
	paper.draw.connect(_draw_slots)
	var keys: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Back", "0", "Del"]
	for i in keys.size():
		var k := keys[i]
		var b := PixelButton.new(k, 38, 18, true)
		if k == "Back":
			b.click_sound = "back"
			b.pressed.connect(close)
		elif k == "Del":
			b.pressed.connect(erase)
		else:
			b.pressed.connect(type.bind(k))
		add(b, 11 + (i % 3) * 42, 44 + (i / 3) * 21)
		if i == 0:
			_first = b


func type(digit: String) -> void:
	if _done or _wrong:
		return
	_typed += digit
	paper.queue_redraw()
	if _typed.length() < LENGTH:
		return
	if mark(_typed) == code:
		_done = true
		unlocked.emit()
		return
	_wrong = true
	Sound.play("wrong")
	await get_tree().create_timer(0.6).timeout
	_wrong = false
	_typed = ""
	paper.queue_redraw()


func erase() -> void:
	if not _done and not _wrong:
		_typed = _typed.left(-1)
		paper.queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	var e := event as InputEventKey
	if not e.pressed or e.echo:
		return
	var digit := e.unicode - 48 if e.unicode else e.keycode - KEY_0
	if e.keycode == KEY_BACKSPACE:
		erase()
	elif digit >= 0 and digit <= 9:
		Sound.play("move")
		type(str(digit))
	else:
		return
	get_viewport().set_input_as_handled()


func _draw_slots() -> void:
	for i in LENGTH:
		var at := Vector2(box.x / 2 - LENGTH * 9 + i * 18, 23)
		paper.draw_rect(Rect2(at, Vector2(14, 15)), Art.INK)
		if i < _typed.length():
			paper.draw_rect(Rect2(at + Vector2(5, 5), Vector2(4, 5)), RED if _wrong else Art.WARM)
