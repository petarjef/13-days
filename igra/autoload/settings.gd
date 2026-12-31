extends Node
## Podesavanja: ekran, zvuk i kretanje. Cuvaju se i primenjuju cim se promene.

signal changed
## Presla je sa prstiju na tastaturu ili obrnuto.
signal device_changed
## Web: igra vise nije na ekranu (drugi tab, druga aplikacija, zakljucan telefon).
signal page_hidden

const SIZES: Array[Vector2i] = [
	Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1600, 900),
	Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160),
]
const VIEW := Vector2i(320, 180)             # meni
const WORLD := Vector2i(640, 360)            # nivoi
const SMALLEST := Vector2i(640, 360)
const TITLE_BAR := 40
const WASD := 0
const ARROWS := 1
const KEYS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
}

var path := "user://settings.cfg"
var test_mode := false
var fullscreen := true
var resolution := Vector2i(1280, 720)
var movement := WASD
var music := 7
var sfx := 7
## Igra li se prstima. Zato su na ekranu dugmad, a u meniju nema podesavanja za tastaturu.
var touch := false
var _base := VIEW
var _on_hidden: JavaScriptObject        # mora da se cuva, inace ga browser vise ne zove


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS          # taster i dodir se prate i dok je pauza
	touch = _starts_with_touch()
	_watch_page()
	test_mode = Progress.test_id() != ""
	if test_mode:
		path = "user://%s_settings.cfg" % Progress.test_id()
	load_file()
	_menu_keys()
	apply_movement()
	apply_audio()
	# Odlozeno: ako se mera promeni usred Godotove promene velicine, slika ostane umanjena sa crnom ivicom.
	get_window().size_changed.connect(_fit_view, CONNECT_DEFERRED)
	_fit_view()
	apply_display()


## Koliko igre se vidi u prozoru date velicine. Uvecanje je ceo broj (ostri pikseli), a visak
## prostora pokazuje vise scene umesto crnih ivica. Samo u vrlo malom prozoru uvecanje nije ceo broj.
static func view_for(win: Vector2i, base := VIEW) -> Vector2i:
	var scale := mini(win.x / base.x, win.y / base.y)
	return base if scale < (3 if base == VIEW else 2) else Vector2i(win.x / scale, win.y / scale)


## Nivoi se vide u 640x360, a sve ostalo u 320x180. Nivo ovo ukljuci kad pocne i iskljuci kad se zavrsi.
func use_world_view(on: bool) -> void:
	_base = WORLD if on else VIEW
	_fit_view()


func _fit_view() -> void:
	var w := get_window()
	var view := view_for(w.size, _base)
	if w.content_scale_size == view:
		return
	w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL if view == _base else Window.CONTENT_SCALE_STRETCH_INTEGER
	w.content_scale_size = view


## Telefon, tablet ili bilo sta drugo na cemu se trenutno igra prstima: komande su na ekranu.
func is_phone() -> bool:
	return touch


## Prva procena, dok jos nista nije pritisnuto. Ako pogresi, prvi dodir ili taster je ispravi.
func _starts_with_touch() -> bool:
	if "--phone" in OS.get_cmdline_user_args():
		return true
	if not OS.has_feature("web"):
		return false
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return true
	if OS.has_feature("web_macos") and DisplayServer.is_touchscreen_available():
		return true                             # iPad se predstavlja kao Mac, a Mac nema ekran na dodir
	return _page_says("matchMedia('(pointer: coarse)').matches")     # tablet koji trazi desktop stranice


## Da li je uslov u stranici tacan. Odgovor ide kao tekst: true iz JavaScripta stigne kao broj 1,
## a poredjenje broja sa true u izvezenoj igri tiho propadne.
func _page_says(condition: String) -> bool:
	return str(JavaScriptBridge.eval("(%s) ? 'yes' : 'no'" % condition)) == "yes"


## Tablet sa tastaturom i laptop sa ekranom na dodir menjaju se usred igre: vazi ono sto je poslednje upotrebljeno.
func _input(event: InputEvent) -> void:
	if OS.has_feature("web"):
		set_touch(touch_after(event, touch))


static func touch_after(event: InputEvent, now: bool) -> bool:
	if event is InputEventScreenTouch and event.pressed:
		return true
	if event is InputEventKey and event.pressed and event.physical_keycode != KEY_NONE:
		return false
	return now


func set_touch(on: bool) -> void:
	if touch == on:
		return
	touch = on
	device_changed.emit()


## Kad telefon zazvoni ili ona ode u drugu aplikaciju, nivo treba da je saceka.
func _watch_page() -> void:
	if not OS.has_feature("web"):
		return
	_on_hidden = JavaScriptBridge.create_callback(func(_args: Array) -> void:
		if _page_says("document.hidden"):
			page_hidden.emit())
	JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _on_hidden)


func is_web() -> bool:
	return OS.has_feature("web") or "--phone" in OS.get_cmdline_user_args() or "--web" in OS.get_cmdline_user_args()


func screen_size() -> Vector2i:
	return DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())


## Velicine prozora koje cele staju na ovaj monitor.
func window_sizes(usable := Vector2i.ZERO) -> Array[Vector2i]:
	if usable == Vector2i.ZERO:
		usable = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()).size
	var out: Array[Vector2i] = []
	for s in SIZES:
		if s.x <= usable.x and s.y + TITLE_BAR <= usable.y:
			out.append(s)
	if out.is_empty():
		out.append(SMALLEST)
	return out


## Zapamcena velicina ako staje na monitor, inace najveca koja staje.
func fitting(size: Vector2i, usable := Vector2i.ZERO) -> Vector2i:
	var all := window_sizes(usable)
	return size if size in all else all[-1] if size.x > all[-1].x else all[0]


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	apply_display()
	_store()


func set_resolution(size: Vector2i) -> void:
	resolution = size
	apply_display()
	_store()


func set_movement(m: int) -> void:
	movement = m
	apply_movement()
	_store()


func set_music(v: int) -> void:
	music = clampi(v, 0, 10)
	apply_audio()
	_store()


func set_sfx(v: int) -> void:
	sfx = clampi(v, 0, 10)
	apply_audio()
	_store()


func apply_display() -> void:
	if is_web() or test_mode or DisplayServer.get_name() == "headless":
		return
	var w := get_window()
	w.min_size = SMALLEST
	if fullscreen:
		w.mode = Window.MODE_FULLSCREEN
		return
	w.mode = Window.MODE_WINDOWED
	resolution = fitting(resolution)
	w.size = resolution
	var area := DisplayServer.screen_get_usable_rect(w.current_screen)
	var frame := w.get_size_with_decorations()
	w.position = area.position + (area.size - frame) / 2 + Vector2i(0, frame.y - resolution.y)


func apply_movement() -> void:
	for action: String in KEYS:
		_set_keys(action, [KEYS[action][movement]])
	_set_keys("jump", [KEY_SPACE])


func apply_audio() -> void:
	for pair: Array in [["Music", music], ["SFX", sfx]]:
		var bus := AudioServer.get_bus_index(pair[0])
		if bus < 0:
			bus = AudioServer.bus_count
			AudioServer.add_bus(bus)
			AudioServer.set_bus_name(bus, pair[0])
		AudioServer.set_bus_mute(bus, pair[1] == 0)
		AudioServer.set_bus_volume_db(bus, linear_to_db(pow(maxf(pair[1], 1) / 10.0, 1.6)))


func load_file() -> void:
	var c := ConfigFile.new()
	if c.load(path) != OK:
		return
	fullscreen = _get_value(c, "display", "fullscreen", fullscreen)
	resolution = _get_value(c, "display", "resolution", resolution)
	movement = clampi(_get_value(c, "controls", "movement", movement), WASD, ARROWS)
	music = clampi(_get_value(c, "audio", "music", music), 0, 10)
	sfx = clampi(_get_value(c, "audio", "sfx", sfx), 0, 10)


func _store() -> void:
	var c := ConfigFile.new()
	c.set_value("display", "fullscreen", fullscreen)
	c.set_value("display", "resolution", resolution)
	c.set_value("controls", "movement", movement)
	c.set_value("audio", "music", music)
	c.set_value("audio", "sfx", sfx)
	var err := c.save(path)
	if err != OK:
		push_warning("Podesavanja nisu sacuvana: %s" % error_string(err))
	changed.emit()


func _get_value(c: ConfigFile, section: String, key: String, fallback: Variant) -> Variant:
	var v: Variant = c.get_value(section, key, fallback)
	return v if typeof(v) == typeof(fallback) else fallback


## Meni uvek radi i na strelice i na WASD, bez obzira na izbor za kretanje.
func _menu_keys() -> void:
	for pair: Array in [["ui_up", KEY_W], ["ui_down", KEY_S], ["ui_left", KEY_A], ["ui_right", KEY_D]]:
		var e := InputEventKey.new()
		e.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], e)


func _set_keys(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	InputMap.action_erase_events(action)
	for k: Key in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(action, e)
