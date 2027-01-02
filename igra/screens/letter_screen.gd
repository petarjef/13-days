class_name LetterScreen
extends MenuScreen
## Tajna pisma iz kovcega. Tekst je u letter.txt i letter_2.txt i tamo se menja; prazan red pocinje novi pasus.

const SHEET := preload("res://assets/ui/paper.png")
## Svako pismo ima svoju pesmu. Ni pisma ni pesme nisu u repou; bez pesme se pismo otvara u tisini, a drugo bez teksta ne postoji.
## times je kad se koja rec peva: "sekunde<TAB>rec" po redu. Reci iz pisma posle pesme ostaju obicne.
const LETTERS: Array[Dictionary] = [
	{"text": "res://letter.txt", "song": "res://assets/music/the_last_slice.ogg", "times": "res://assets/music/the_last_slice.times.txt"},
	{"text": "res://letter_2.txt", "song": "res://assets/music/yes_yes_i_love_you.ogg", "times": "res://assets/music/yes_yes_i_love_you.times.txt"},
]
const HOLD := 1.6                   # koliko najduze rec ostaje oznacena kad posle nje ide pauza
const FOLLOW_PAUSE := 4.0           # posle rucnog skrolovanja tekst neko vreme ne bezi sam
const LINE := 12
const MARGIN := 14
## Znakovi koje pametne tastature same ubace, a u nasem fontu imaju prost oblik.
const SIMPLE := {"“": "\"", "”": "\"", "„": "\"", "’": "'", "‘": "'", "–": "-", "—": "-", "…": "...", "❤": "♥", "\uFE0F": "", "\t": " ", "\r": ""}

var _which := 0                             # koje je pismo otvoreno
var _other: PixelButton                     # vodi na drugo pismo
var _lines: PackedStringArray = []
var _view := Control.new()
var _scroll := 0.0
var _player: AudioStreamPlayer
var _volume: VolumeBar
var _times: PackedFloat32Array = []
var _at: Array[PackedInt32Array] = []       # za svaki red: koja je po redu svaka rec u pesmi (-1 = nije)
var _word_line: PackedInt32Array = []       # u kom je redu svaka rec pesme
var _word := -1                             # poslednja zapoceta rec
var _lit := false                           # da li je ona jos oznacena
var _clock := 0.0
var _hands_off := 0.0


func _init() -> void:
	super("", Vector2(236, 158))


func _build() -> void:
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
	if count() > 1:
		_other = PixelButton.new("", 68, h, true)
		_other.pressed.connect(func() -> void: _show_letter(1 - _which))
		add(_other, MARGIN, back.position.y)
	_show_letter(0)


## Koliko pisama ima u kovcegu.
static func count() -> int:
	return 2 if FileAccess.file_exists(LETTERS[1].text) else 1


func _show_letter(which: int) -> void:
	_which = which
	_lines = break_lines(read(which), int(box.x) - 2 * MARGIN)
	_scroll = 0.0
	_word = -1
	_lit = false
	_clock = 0.0
	_hands_off = 0.0
	if _other:
		_other.label = "Letter %d" % (2 - which)
		_other.queue_redraw()
	_play_song()
	_view.queue_redraw()
	paper.queue_redraw()


## Svira dok je pismo otvoreno: kad se ekran zatvori, brise se i plejer.
func _play_song() -> void:
	var song: String = LETTERS[_which].song
	var there := ResourceLoader.exists(song)
	_map_words(FileAccess.get_file_as_string(LETTERS[_which].times) if there else "")
	if not _player:
		if not there:
			return
		_player = AudioStreamPlayer.new()
		_player.bus = "Music"
		_player.finished.connect(_song_over)
		add_child(_player)
		_volume = VolumeBar.new(int(_first.size.y))
		add(_volume, box.x - MARGIN - _volume.size.x, _first.position.y)
	_player.stream = load(song) if there else null
	if there:
		_player.play()


## Posle prve pesme se samo izabere dugme za drugo pismo, pa na tastaturi vodi na njega obican Enter.
func _song_over() -> void:
	if _other and _which == 0:
		_other.focus_quietly()


## Spoji reci pisma sa vremenima, redom kako se pojavljuju.
func _map_words(times: String) -> void:
	_times.clear()
	var words: PackedStringArray = []
	for row in times.split("\n", false):
		var part := row.strip_edges().split("\t")
		if part.size() == 2:
			_times.append(part[0].to_float())
			words.append(simplify(part[1]))
	var next := 0
	_at.clear()
	_word_line.clear()
	for i in _lines.size():
		var line := PackedInt32Array()
		for word in _lines[i].split(" ", false):
			if next < words.size() and word == words[next]:
				line.append(next)
				_word_line.append(i)
				next += 1
			else:
				line.append(-1)
		_at.append(line)


## Poslednja rec koja je do tog trenutka pocela; -1 pre prve.
static func word_at(times: PackedFloat32Array, t: float) -> int:
	return times.bsearch(t, false) - 1


func _follow(delta: float) -> void:
	_hands_off = maxf(_hands_off - delta, 0.0)
	if not _player or _times.is_empty() or not _player.playing:
		if _lit:
			_lit = false
			_word = _times.size() - 1
			_view.queue_redraw()
		return
	_clock += delta
	var t := _player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	if _player.get_playback_position() <= 0.0:      # neki pregledaci ne javljaju poziciju
		t = _clock
	var word := mini(word_at(_times, t), _word_line.size() - 1)
	var lit := word >= 0 and t - _times[word] < HOLD
	if word != _word or lit != _lit:
		_word = word
		_lit = lit
		_view.queue_redraw()
	if _hands_off > 0.0 or word < 0:
		return
	# red koji se peva drzi se blizu sredine; posle poslednje reci ide do kraja pisma
	var to := _word_line[word] * LINE - floorf(_view.size.y / LINE / 2.0) * LINE
	if word == _times.size() - 1 and not lit:
		to = _max_scroll()
	to = clampf(to, 0.0, _max_scroll())
	if to != _scroll:
		_scroll = move_toward(_scroll, to, maxf(absf(to - _scroll) * 5.0, 12.0) * delta)
		_view.queue_redraw()
		paper.queue_redraw()


static func read(which := 0) -> String:
	var file: String = LETTERS[which].text
	var t := FileAccess.get_file_as_string(file)
	if t.is_empty():
		push_error("Nema teksta pisma: " + file)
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
	_follow(delta)
	var dir := Input.get_axis("ui_up", "ui_down")
	if dir:
		_hands_off = FOLLOW_PAUSE
		_move(dir * 90.0 * delta)
	elif (_hands_off > 0.0 or not _player or not _player.playing) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):      # kad stane, red ne ostaje presecen
		_move(move_toward(_scroll, roundf(_scroll / LINE) * LINE, 60.0 * delta) - _scroll)


func _input(event: InputEvent) -> void:
	if _volume:
		for dir: Array in [["ui_left", -1], ["ui_right", 1]]:
			if event.is_action_pressed(dir[0], true):
				_volume.step(dir[1])
				get_viewport().set_input_as_handled()
				return
		# dok se menja jacina, pismo ne skroluje i tekst i dalje prati pesmu
		if _volume.held or event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and _volume.get_global_rect().has_point(event.position):
			return
	if event is InputEventMouseButton and event.pressed:
		_hands_off = FOLLOW_PAUSE
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_move(LINE)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_move(-LINE)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_hands_off = FOLLOW_PAUSE
		_move(-event.relative.y)


func _draw_text() -> void:
	for i in _lines.size():
		var y := i * LINE - roundf(_scroll)
		if y > -LINE and y < _view.size.y:
			if i < _at.size():
				_draw_words(i, y + 1)
			else:
				Art.text(_view, 0, y + 1, _lines[i], Art.ON_WARM)


## Red rec po rec: otpevano tamno, ono sto tek dolazi svetlije, trenutna rec na jorgovan podlozi.
func _draw_words(i: int, y: float) -> void:
	var x := 0.0
	var space := Art.text_width("a a") - Art.text_width("aa")
	var words := _lines[i].split(" ", false)
	for n in words.size():
		var k := _at[i][n]
		var w := Art.text_width(words[n])
		var color := Art.ON_WARM
		if k >= 0 and _lit and k == _word:
			_view.draw_rect(Rect2(x - 2, y - 2, w + 4, 11), Art.LILAC_D)
			color = Art.PAPER
		elif k >= 0 and k > _word:
			color = Art.BROWN
		Art.text(_view, x, y, words[n], color)
		x += w + space


func _draw_paper() -> void:
	Art.frame(paper, SHEET, Rect2(0, 0, box.x + 1, box.y + 2), 4, 4, 5, 7)
	# strelice pokazuju da ima jos teksta
	for up: bool in [true, false]:
		if _scroll > 0.5 if up else _scroll < _max_scroll() - 0.5:
			var y := 6.0 if up else _first.position.y - 5
			for n in 3:
				var w := 1 + 2 * (n if up else 2 - n)
				paper.draw_rect(Rect2(floorf(box.x / 2) - w / 2, y + n, w, 1), Art.LILAC_D)
