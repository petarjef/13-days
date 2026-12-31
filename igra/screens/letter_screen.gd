class_name LetterScreen
extends MenuScreen
## Tajno pismo iz kovcega. Tekst je u letter.txt i tamo se menja; prazan red pocinje novi pasus.

const SHEET := preload("res://assets/ui/paper.png")
const FILE := "res://letter.txt"
const LINE := 12
const MARGIN := 14
## Znakovi koje pametne tastature same ubace, a u nasem fontu imaju prost oblik.
const SIMPLE := {"“": "\"", "”": "\"", "„": "\"", "’": "'", "‘": "'", "–": "-", "—": "-", "…": "...", "❤": "♥", "\uFE0F": "", "\t": " ", "\r": ""}

var _lines: PackedStringArray = []
var _view := Control.new()
var _scroll := 0.0


func _init() -> void:
	super("", Vector2(236, 158))


func _build() -> void:
	_lines = break_lines(read(), int(box.x) - 2 * MARGIN)
	var h := 18 if Settings.is_phone() else 14
	_view.size = Vector2(box.x - 2 * MARGIN, floorf((box.y - h - 24) / LINE) * LINE - 1)
	_view.clip_contents = true
	_view.mouse_filter = MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_text)
	add(_view, MARGIN, 11)
	var back := PixelButton.new("Back", 46, h, true)
	back.click_sound = "back"
	back.pressed.connect(close)
	add(back, box.x / 2 - 23, box.y - h - 8)
	_first = back


static func read() -> String:
	var t := FileAccess.get_file_as_string(FILE)
	if t.is_empty():
		push_error("Nema teksta pisma: " + FILE)
	return simplify(t)


static func simplify(t: String) -> String:
	for c: String in SIMPLE:
		t = t.replace(c, SIMPLE[c])
	return t.strip_edges()


## Prelomi tekst na redove koji staju u datu sirinu. Rec duza od reda se sece.
static func break_lines(t: String, width: int) -> PackedStringArray:
	var out: PackedStringArray = []
	for paragraph in t.split("\n"):
		var line := ""
		for word in paragraph.split(" ", false):
			while Art.text_width(word) > width:
				var n := word.length() - 1
				while Art.text_width(word.left(n)) > width:
					n -= 1
				if line:
					out.append(line)
					line = ""
				out.append(word.left(n))
				word = word.substr(n)
			var longer := word if line.is_empty() else line + " " + word
			if Art.text_width(longer) > width:
				out.append(line)
				line = word
			else:
				line = longer
		out.append(line)
	return out


func _max_scroll() -> float:
	return maxf(_lines.size() * LINE - _view.size.y - 1, 0.0)


func _move(by: float) -> void:
	var to := clampf(_scroll + by, 0.0, _max_scroll())
	if to != _scroll:
		_scroll = to
		_view.queue_redraw()
		paper.queue_redraw()


func _process(delta: float) -> void:
	var dir := Input.get_axis("ui_up", "ui_down")
	if dir:
		_move(dir * 90.0 * delta)
	elif not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):      # kad stane, red ne ostaje presecen
		_move(move_toward(_scroll, roundf(_scroll / LINE) * LINE, 60.0 * delta) - _scroll)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_move(LINE)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_move(-LINE)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_move(-event.relative.y)


func _draw_text() -> void:
	for i in _lines.size():
		var y := i * LINE - roundf(_scroll)
		if y > -LINE and y < _view.size.y:
			Art.text(_view, 0, y + 1, _lines[i], Art.ON_WARM)


func _draw_paper() -> void:
	Art.frame(paper, SHEET, Rect2(0, 0, box.x + 1, box.y + 2), 4, 4, 5, 7)
	# strelice pokazuju da ima jos teksta
	for up: bool in [true, false]:
		if _scroll > 0.5 if up else _scroll < _max_scroll() - 0.5:
			var y := 6.0 if up else _first.position.y - 5
			for n in 3:
				var w := 1 + 2 * (n if up else 2 - n)
				paper.draw_rect(Rect2(floorf(box.x / 2) - w / 2, y + n, w, 1), Art.LILAC_D)
