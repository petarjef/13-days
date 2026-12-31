class_name PixelButton
extends BaseButton
## Dugme iz dizajna. U meniju je samo natpis, a izabrano dobije zutu traku i grancicu jorgovana.
## Na tablama (framed) ima i okvir dok nije izabrano.

const BAR := preload("res://assets/ui/bar.png")
const FRAME := preload("res://assets/ui/btn.png")
const FRAME_OFF := preload("res://assets/ui/btn_off.png")

var label := ""
var framed := false
var click_sound := "select"
var _grow := 0.0                # 0 = nije izabrano, 1 = traka je cela
var _quiet := false


func _init(text := "", width := 92, height := 14, with_frame := false) -> void:
	label = text
	framed = with_frame
	size = Vector2(width, height)
	custom_minimum_size = size


func _ready() -> void:
	mouse_entered.connect(func() -> void:
		if not disabled and not has_focus():
			grab_focus())
	focus_entered.connect(_on_focus.bind(true))
	focus_exited.connect(_on_focus.bind(false))
	pressed.connect(func() -> void: Sound.play(click_sound))
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)


## Izaberi dugme bez zvuka (kad se ekran tek otvara).
func focus_quietly() -> void:
	_quiet = true
	grab_focus()
	_quiet = false


func set_enabled(on: bool) -> void:
	disabled = not on
	focus_mode = FOCUS_ALL if on else FOCUS_NONE
	queue_redraw()


func _on_focus(on: bool) -> void:
	if on and not _quiet:
		Sound.play("move")
	if not on:
		_grow = 0.0
		queue_redraw()
		return
	create_tween().tween_method(func(v: float) -> void:
		_grow = v if has_focus() else 0.0
		queue_redraw(), 0.6, 1.0, 0.09)


func _draw() -> void:
	var on := has_focus()
	var y := 1.0 if is_pressed() else 0.0
	if framed and not on:
		Art.frame(self, FRAME_OFF if disabled else FRAME, Rect2(Vector2(0, y), size), 2, 2, 2, 2)
	if on:
		var w := roundf(size.x * maxf(_grow, 0.6) / 2) * 2
		Art.frame(self, BAR, Rect2((size.x - w) / 2, y, w, size.y), 2, 2, 2, 2)
		Art.sprig(self, floorf((size.x - w) / 2) - 1, size.y / 2 + y)
	Art.text(self, floorf(size.x / 2) - Art.text_width(label, true) / 2, floorf((size.y - 8) / 2) + y, label,
		Art.GREY if disabled else Art.ON_WARM if on else Art.TEXT, true)
