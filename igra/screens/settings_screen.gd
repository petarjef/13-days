class_name SettingsScreen
extends MenuScreen
## Podesavanja. Na webu nema redova koji tamo nemaju smisla.

var _display: OptionRow
var _resolution: OptionRow
var _sizes: Array[Vector2i] = []


func _init() -> void:
	super("Settings", Vector2(236, _height()))


static func _pitch() -> int:
	return 24 if Settings.is_phone() else 18


static func _row_count() -> int:
	return 2 if Settings.is_phone() else 4 if Settings.is_web() else 6


static func _height() -> float:
	return 25 + _row_count() * _pitch() + (30 if Settings.is_phone() else 24)


func _build() -> void:
	var y := 24.0
	if not Settings.is_web():
		_display = _row("Display", y, OptionRow.Kind.TEXT, ["Fullscreen", "Windowed"], 0 if Settings.fullscreen else 1)
		_display.picked.connect(func(i: int) -> void:
			Settings.set_fullscreen(i == 0)
			_show_resolution())
		y += _pitch()
		_resolution = _row("Resolution", y, OptionRow.Kind.TEXT, ["-"], 0)
		_resolution.picked.connect(func(i: int) -> void: Settings.set_resolution(_sizes[i]))
		_show_resolution()
		y += _pitch()
	var music := _row("Music", y, OptionRow.Kind.VOLUME, [], Settings.music)
	music.picked.connect(Settings.set_music)
	y += _pitch()
	var sfx := _row("SFX", y, OptionRow.Kind.VOLUME, [], Settings.sfx)
	sfx.picked.connect(Settings.set_sfx)
	y += _pitch()
	if not Settings.is_phone():
		var move := _row("Movement", y, OptionRow.Kind.KEYS, ["WASD", "Arrows"], Settings.movement)
		move.picked.connect(Settings.set_movement)
		y += _pitch()
		paper.draw.connect(func() -> void:
			Art.text(paper, 20, y + 4, "Jump", Art.TEXT, true)
			Art.key(paper, box.x - 114 + 27, y + 2, "SPACE", 44))
	_first = _display if _display else music
	var h := 18 if Settings.is_phone() else 14
	var back := PixelButton.new("Back", 46, h, true)
	back.click_sound = "back"
	back.pressed.connect(close)
	add(back, box.x / 2 - 23, box.y - h - 8)


func _row(label: String, y: float, kind: OptionRow.Kind, options: Array[String], index: int) -> OptionRow:
	var r := OptionRow.new(label, 216, kind, options, index)
	add(r, 9, y)
	return r


## U fullscreenu se koristi rezolucija monitora, pa je red siv i samo je prikazuje.
func _show_resolution() -> void:
	if Settings.fullscreen:
		var s := Settings.screen_size()
		_resolution.options = ["%d x %d" % [s.x, s.y]]
		_resolution.index = 0
	else:
		_sizes = Settings.window_sizes()
		var names: Array[String] = []
		for s in _sizes:
			names.append("%d x %d" % [s.x, s.y])
		_resolution.options = names
		_resolution.index = maxi(_sizes.find(Settings.fitting(Settings.resolution)), 0)
	_resolution.locked = Settings.fullscreen
