class_name DayCard
extends Control
## Kartica pred nivo: DAY n i komande. U pozadini ucitava nivo.

const CAL := preload("res://assets/ui/cal_day.png")
const PLACEHOLDER := "res://days/day_placeholder.tscn"
const MIN_TIME := 2.2
## Sta ume samo tog dana (dupli skok...).
const TODAY: Dictionary[int, String] = {4: "double jump!", 6: "glasses!", 8: "a cape! Hold jump to float.", 9: "a scarf that catches hooks!", 10: "ice skates! Mind the corners.", 11: "the amusement park. Hold on!", 12: "the gallery. Please do touch.", 13: "the last exam."}

static var day := 1

var _scene := PLACEHOLDER
var _time := 0.0
var _front := Control.new()


## Provere: za ovaj dan se otvara probni ekran umesto nivoa.
static var stub := 0


static func scene_for(d: int) -> String:
	if d == stub:
		return PLACEHOLDER
	var own := "res://days/day_%02d.tscn" % d
	return own if ResourceLoader.exists(own) else PLACEHOLDER


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var night := Night.new()
	add_child(night)
	night.show_progress(Progress.days_done, Progress.artifacts)
	night.current = day
	night.opened = 1.0 if Progress.letter_unlocked() else 0.0
	_front.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_front.draw.connect(_draw_front)
	add_child(_front)
	Settings.device_changed.connect(_front.queue_redraw)
	_scene = scene_for(day)
	ResourceLoader.load_threaded_request(_scene)


func _process(delta: float) -> void:
	_time += delta
	var status := ResourceLoader.load_threaded_get_status(_scene)
	if _time >= MIN_TIME and status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		set_process(false)
		Wipe.to_scene(_scene)


func _draw_front() -> void:
	var o := ((size - Vector2(320, 180)) / 2).floor()
	_front.draw_texture_rect_region(CAL, Rect2(o.x + 123, o.y + 12, 74, 85), Rect2(74 * (day - 1), 0, 74, 85))
	var today: String = TODAY.get(day, "")
	if Settings.is_phone():
		if today:
			Art.text(_front, floorf(size.x / 2), o.y + 106, "Today: " + today, Art.WARM, false, 1)
		return
	if today:
		Art.text(_front, floorf(size.x / 2), o.y + 117, "Today: " + today, Art.WARM, false, 1)
	var x := o.x + 94
	var y := o.y + (101 if today else 104)
	if Settings.movement == Settings.WASD:
		Art.key(_front, x, y, "A")
		Art.key(_front, x + 12, y, "D")
	else:
		Art.arrow_key(_front, x, y, "left")
		Art.arrow_key(_front, x + 12, y, "right")
	Art.text(_front, x + 28, y + 2, "move", Art.TEXT)
	Art.key(_front, x + 66, y, "SPACE", 38)
	Art.text(_front, x + 109, y + 2, "jump", Art.TEXT)
