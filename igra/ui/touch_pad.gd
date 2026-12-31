class_name TouchPad
extends Control
## Dugmad na ekranu za telefon: levo, desno, skok, ulaz u prolaz i pauza. Radi sa vise prstiju odjednom.

const R := 22.0
const SPECS := preload("res://assets/ui/glasses.png")

var level: Level
var _fingers: Dictionary[int, String] = {}


func _init(l: Level) -> void:
	level = l
	mouse_filter = MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	size = level.hud.size()
	queue_redraw()


func _exit_tree() -> void:
	release_all()


func release_all() -> void:
	for a: String in _fingers.values():
		if a:
			Input.action_release(a)
	_fingers.clear()


func _spots() -> Dictionary[String, Vector2]:
	var s := level.hud.size()
	var d: Dictionary[String, Vector2] = {"move_left": Vector2(30, s.y - 30), "move_right": Vector2(82, s.y - 30), "jump": Vector2(s.x - 32, s.y - 30), "pause": Vector2(s.x - 16, 14)}
	for t in level.things:
		if t is Alley and t.near:
			d["move_up"] = Vector2(s.x - 84, s.y - 34)
	if level.get("has_specs"):                      # 6. dan: naocare
		d["move_up"] = Vector2(s.x - 84, s.y - 34)
	return d


func _at(p: Vector2) -> String:
	var best := ""
	var near := R * 1.5
	var spots := _spots()
	for a in spots:
		var d := p.distance_to(spots[a])
		if d < (16.0 if a == "pause" else near):
			near = d
			best = a
	return best


func _input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event is InputEventScreenTouch:
		_set_finger(event.index, _at(event.position / Hud.SCALE) if event.pressed else "")
		if not event.pressed:
			_fingers.erase(event.index)
	elif event is InputEventScreenDrag and _fingers.has(event.index):
		var a := _at(event.position / Hud.SCALE)
		if a in ["move_left", "move_right"] or _fingers[event.index] in ["move_left", "move_right"]:
			_set_finger(event.index, a if a != "pause" else "")


func _set_finger(i: int, action: String) -> void:
	var was: String = _fingers.get(i, "")
	if was == action:
		return
	_fingers[i] = action
	if was and was != "pause" and was not in _fingers.values():
		Input.action_release(was)
	if action == "pause":
		_fingers.erase(i)
		level._pause.open()
	elif action:
		Input.action_press(action)


func _draw() -> void:
	var spots := _spots()
	for a in spots:
		var p := spots[a].round()
		var down := a in _fingers.values()
		var r := 9.0 if a == "pause" else R
		draw_circle(p, r, Color(Art.INK, 0.55 if down else 0.34))
		draw_arc(p, r, 0, TAU, 28, Color(Art.PAPER, 0.85 if down else 0.5), 1.0)
		var c := Color(Art.PAPER, 0.95)
		match a:
			"move_left":
				_arrow(p, Vector2.LEFT, c)
			"move_right":
				_arrow(p, Vector2.RIGHT, c)
			"move_up" when level.get("has_specs"):
				draw_texture(SPECS, p - Vector2(9, 4), Art.WARM if level.get("specs") else c)
			"jump", "move_up":
				_arrow(p, Vector2.UP, Art.WARM if a == "move_up" else c)
			"pause":
				draw_rect(Rect2(p.x - 3, p.y - 3, 2, 7), c)
				draw_rect(Rect2(p.x + 2, p.y - 3, 2, 7), c)


func _arrow(p: Vector2, d: Vector2, c: Color) -> void:
	var s := d.orthogonal() * 7.0
	draw_colored_polygon(PackedVector2Array([p + d * 8.0, p - d * 4.0 + s, p - d * 4.0 - s]), c)
