class_name CollectionScreen
extends MenuScreen
## 13 dana i njihovi artefakti. Predjen dan moze ponovo da se igra.

signal play_day(day: int)

var _cells: Array[DayCell] = []
var _day := 0
var _play: PixelButton


func _init() -> void:
	super("Collection", Vector2(268, 150))


func _build() -> void:
	for i in Progress.DAYS:
		var c := DayCell.new(i + 1)
		add(c, 9 + (i % 7) * 36, 22 + (i / 7) * 44)
		c.focus_entered.connect(func() -> void:
			if _day != c.day:
				Sound.play("move")
			_select(c.day))
		c.pressed.connect(func() -> void:
			_select(c.day)
			_play.grab_focus())
		_cells.append(c)
	var h := 18 if Settings.is_phone() else 14
	_play = PixelButton.new("Play again", 70, h, true)
	_play.pressed.connect(func() -> void: play_day.emit(_day))
	add(_play, 127, 139 - h - 1)
	var back := PixelButton.new("Back", 42, h, true)
	back.click_sound = "back"
	back.pressed.connect(close)
	add(back, 215, 139 - h - 1)
	paper.draw.connect(_draw_info)
	_play.visible = Progress.days_done > 0
	if Progress.days_done > 0:
		_select(Progress.days_done)
	_first = _play if Progress.days_done > 0 else back


func _select(day: int) -> void:
	_day = day
	for c in _cells:
		c.selected = c.day == day
	# Iz dugmeta na gore se vraca na izabrani dan, a ne na najblize polje.
	_play.focus_neighbor_top = _play.get_path_to(_cells[day - 1])
	paper.queue_redraw()


func _draw_info() -> void:
	if _day == 0:
		Art.text(paper, 12, 128, "Finish a day to unlock it.", Art.DIM)
		return
	Art.text(paper, 12, 123, "Day %d" % _day, Art.TEXT, true)
	Art.text(paper, 12, 134, "Artifacts %d/%d" % [Progress.artifacts.size(), Progress.DAYS], Art.DIM)
