extends Control
## Loading i pocetni ekran. To je jedna scena, da bi list kalendara iz loadinga presao u logo.

const CAL_MAY := preload("res://assets/ui/cal_may.png")
const CAL_FLY := preload("res://assets/ui/cal_fly.png")
const LETTERS := preload("res://assets/ui/logo_letters.png")
const CARD := "res://screens/day_card.tscn"
## Sta se stvarno ucitava dok traje loading.
const LOAD: Array[String] = [
	"res://screens/day_card.tscn", "res://screens/game_over.tscn", "res://days/day_placeholder.tscn",
	"res://assets/ui/cal_day.png", "res://assets/ui/panel.png", "res://assets/ui/paper.png",
]
const STEP_TIME := 0.15
const CAL_SIZE := Vector2(74, 85)

static var booted := false

var night := Night.new()
var menu := Control.new()
var logo := Control.new()
var buttons: Array[PixelButton] = []
var screen: MenuScreen

var _state := "boot"
var _shown := 0
var _clock := 0.0
var _fly := 0.0
var _letters: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _last_focus: PixelButton


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(night)
	logo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	logo.mouse_filter = MOUSE_FILTER_IGNORE
	logo.draw.connect(_draw_logo)
	add_child(logo)
	menu.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(menu)
	_make_buttons()
	resized.connect(_place)
	_place()
	if booted:
		_state = "menu"
		_fly = 1.0
		_letters = [1.0, 1.0, 1.0, 1.0]
		night.show_progress(Progress.seen_days, Progress.seen_artifacts)
		night.opened = 1.0 if Progress.seen_artifacts.size() >= Progress.DAYS else 0.0
		_focus_default()
		_show_news()
	else:
		night.posts = 0.0
		menu.visible = false
		for p in LOAD:
			ResourceLoader.load_threaded_request(p)


func _process(delta: float) -> void:
	if _state != "boot":
		return
	_clock += delta
	if _clock < STEP_TIME:
		return
	_clock = 0.0
	if _shown < Progress.DAYS and _shown < floori(_loaded() * Progress.DAYS + 0.001):
		_shown += 1
		night.build_next()
		Sound.play("flip")
		logo.queue_redraw()
	elif _shown == Progress.DAYS:
		_state = "intro"
		_intro()


func _loaded() -> float:
	var sum := 0.0
	for p in LOAD:
		var progress := []
		match ResourceLoader.load_threaded_get_status(p, progress):
			ResourceLoader.THREAD_LOAD_LOADED:
				sum += 1.0
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				sum += progress[0]
			_:
				push_error("Ne moze da se ucita: " + p)
				sum += 1.0
	return sum / LOAD.size()


## Kalendar odleti u logo, most se vrati na dane koje je ona presla, lampioni izrastu, pa udju dugmad.
func _intro() -> void:
	booted = true
	for p in LOAD:
		ResourceLoader.load_threaded_get(p)
	var t := create_tween()
	t.tween_interval(0.4)
	t.tween_method(func(v: float) -> void:
		_fly = v
		logo.queue_redraw(), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	t.parallel().tween_property(night, "done", Progress.days_done, 0.55)
	for i in 4:
		t.parallel().tween_method(func(v: float) -> void:
			_letters[i] = v
			logo.queue_redraw(), 0.0, 1.0, 0.35).set_delay(0.45 + i * 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: night.show_progress(Progress.days_done, Progress.artifacts))
	t.tween_property(night, "posts", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t.finished
	_state = "menu"
	menu.visible = true
	for i in buttons.size():
		var b := buttons[i]
		b.modulate.a = 0.0
		var y := b.position.y
		b.position.y = y + 6
		var bt := create_tween()
		bt.tween_interval(i * 0.05)
		bt.tween_property(b, "modulate:a", 1.0, 0.01)
		bt.tween_property(b, "position:y", y, 0.12)
	_focus_default()
	if Progress.letter_unlocked():
		_open_chest()


func _make_buttons() -> void:
	var phone := Settings.is_phone()
	var second: Array = ["Read letters" if LetterScreen.count() > 1 else "Read letter", _open_letter] if Progress.letter_unlocked() else ["Continue", _on_continue]
	var defs := [["New Game", _on_new_game], second, ["Collection", _open_collection], ["Settings", _open_settings]]
	if not Settings.is_web():
		defs.append(["Exit Game", get_tree().quit])
	for i in defs.size():
		var b := PixelButton.new(defs[i][0], 92, 18 if phone else 14)
		b.position = Vector2(114, 54 + i * (18 if phone else 15))
		b.pressed.connect(defs[i][1])
		menu.add_child(b)
		buttons.append(b)
	var moon := Control.new()                    # klik na mesec (night.gd) trazi lozinku; nista ga ne odaje
	moon.position = Vector2(264, 52)
	moon.size = Night.MOON.get_size()
	moon.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_open_code())
	menu.add_child(moon)
	buttons[1].set_enabled(Progress.letter_unlocked() or Progress.has_progress() and not Progress.all_done())


## Kad su svi dani predjeni, a fale artefakti, nema sta da se nastavi: vodi u kolekciju da vidi koji fale.
func _focus_default() -> void:
	buttons[0 if not Progress.has_progress() else 2 if buttons[1].disabled else 1].focus_quietly()


## Pokaze sta je novo od poslednjeg puta: blok padne na mesto, lampion se upali, kovceg se otvori.
func _show_news() -> void:
	var days := Progress.days_done
	var news: Array[int] = []
	for d in Progress.artifacts:
		if d not in Progress.seen_artifacts:
			news.append(d)
	if days == Progress.seen_days and news.is_empty():
		return
	Progress.mark_seen()
	await get_tree().create_timer(0.9).timeout
	while night.done < days:
		night.build_next()
		Sound.play("block")
		await get_tree().create_timer(0.3).timeout
	night.current = days + 1 if days < Progress.DAYS else 0
	for d in news:
		night.light(d)
		Sound.play("bloom")
		await get_tree().create_timer(0.35).timeout
	if not news.is_empty() and Progress.letter_unlocked():
		await get_tree().create_timer(0.4).timeout
		_open_chest()


func _open_chest() -> void:
	Sound.play("chest")
	create_tween().tween_property(night, "opened", 1.0, 0.9).from(0.02).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _on_new_game() -> void:
	if not Progress.has_progress():
		_start(1)
		return
	var c := ConfirmScreen.new()
	c.confirmed.connect(func() -> void:
		Progress.reset()
		_start(1))
	_open(c)


func _on_continue() -> void:
	_start(Progress.current_day())


func _open_collection() -> void:
	var c := CollectionScreen.new()
	c.play_day.connect(func(day: int) -> void:
		Progress.clear_checkpoint()          # ponovno igranje uvek krece od pocetka dana
		_start(day))
	_open(c)


func _open_settings() -> void:
	_open(SettingsScreen.new())


func _open_code() -> void:
	var c := CodeScreen.new()
	c.unlocked.connect(func() -> void:
		Sound.play("select")
		_close()
		_open_unlock())
	_open(c)


func _open_unlock() -> void:
	var u := UnlockScreen.new()
	u.picked.connect(func(days: int) -> void:
		Progress.unlock(days)
		Sound.play("chest")
		Wipe.to_scene("res://screens/main.tscn"))
	_open(u)


func _open_letter() -> void:
	_open(LetterScreen.new())


func _start(day: int) -> void:
	DayCard.day = day
	Wipe.to_scene(CARD)


func _open(s: MenuScreen) -> void:
	_last_focus = get_viewport().gui_get_focus_owner() as PixelButton
	screen = s
	menu.visible = false
	logo.visible = false
	s.closed.connect(_close)
	add_child(s)


func _close() -> void:
	screen.queue_free()
	screen = null
	menu.visible = true
	logo.visible = true
	if _last_focus:
		_last_focus.focus_quietly()
	else:
		_focus_default()


func _corner() -> Vector2:
	return ((size - Vector2(320, 180)) / 2).floor()


func _place() -> void:
	menu.position = _corner()
	logo.queue_redraw()


func _draw_logo() -> void:
	var o := _corner()
	var from := o + Vector2(123, 12)
	if _state == "boot" or _fly == 0.0:
		logo.draw_texture_rect_region(CAL_MAY, Rect2(from, CAL_SIZE), Rect2(74 * (maxi(_shown, 1) - 1), 0, 74, 85))
		Art.text(logo, o.x + 160, o.y + 106, "Loading", Art.TEXT, true, 1)
		return
	for i in 4:
		if _letters[i] > 0.0:
			logo.draw_texture_rect_region(LETTERS, Rect2(o.x + 125 + i * 30, roundf(o.y + lerpf(-40, 9, _letters[i])), 29, 35), Rect2(29 * i, 0, 29, 35))
	# poslednja slicica je list velicine logoa; njegov ugao papira je na (19, 22)
	logo.draw_texture_rect_region(CAL_FLY, Rect2(from.lerp(o + Vector2(62, -15), _fly).round(), CAL_SIZE), Rect2(74 * roundi(_fly * 7), 0, 74, 85))
