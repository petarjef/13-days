extends Control
## PRIVREMENO: stoji umesto nivoa dok se ne naprave, da meni, Collection i game over mogu da se probaju.


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var n := Night.new()
	add_child(n)
	n.show_progress(Progress.days_done, Progress.artifacts)
	n.current = DayCard.day
	var s := TestScreen.new()
	s.closed.connect(func() -> void: Wipe.to_scene("res://screens/main.tscn"))
	add_child(s)


class TestScreen extends MenuScreen:
	func _init() -> void:
		super("Day %d" % DayCard.day, Vector2(204, 142))

	func _build() -> void:
		paper.draw.connect(func() -> void:
			Art.text(paper, box.x / 2, 24, "This day is not built yet.", Art.TEXT, true, 1)
			Art.text(paper, box.x / 2, 36, "You are at the checkpoint." if Progress.checkpoint == DayCard.day else "You are at the start.", Art.DIM, false, 1))
		var defs := [["Finish day", _finish.bind(false)], ["Finish with artifact", _finish.bind(true)], ["Lose", GameOver.lose],
			["Reach checkpoint", _checkpoint], ["Back to menu", close]]
		for i in defs.size():
			var b := PixelButton.new(defs[i][0], 150, 14, true)
			b.pressed.connect(defs[i][1])
			add(b, 27, 49 + i * 17)
			if i == 0:
				_first = b
			if i == 3:
				b.set_enabled(Progress.checkpoint != DayCard.day)

	func _finish(artifact: bool) -> void:
		Progress.finish_day(DayCard.day, artifact)
		close()

	func _checkpoint() -> void:
		Progress.reach_checkpoint(DayCard.day)
		for b: PixelButton in paper.find_children("*", "PixelButton", false, false):
			if b.label == "Reach checkpoint":
				b.set_enabled(false)
		_first.focus_quietly()
		paper.queue_redraw()
