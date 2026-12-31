extends CanvasLayer
## Kruzni prelaz izmedju scena. Dok traje, nista ne moze da se pritisne.

const SHADER := "shader_type canvas_item;
uniform float radius = 0.0;
uniform vec2 area = vec2(320.0, 180.0);
void fragment() {
	vec2 p = floor(UV * area) - floor(area * 0.5);
	COLOR = vec4(0.1176, 0.1255, 0.2196, step(radius, length(p)));
}"

var busy := false
var _rect := ColorRect.new()
var _mat := ShaderMaterial.new()
var _turn := Control.new()


func _ready() -> void:
	layer = 100
	var s := Shader.new()
	s.code = SHADER
	_mat.shader = s
	_rect.material = _mat
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_rect.visible = false
	add_child(_rect)
	_turn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_turn.draw.connect(_draw_turn)
	add_child(_turn)
	get_viewport().size_changed.connect(_check_turn)
	Settings.device_changed.connect(_check_turn)
	_check_turn()


## Igra je polozena: kad telefon stoji uspravno, zamoli da se okrene.
func _check_turn() -> void:
	var s := get_viewport().get_visible_rect().size
	_turn.visible = Settings.is_phone() and s.y > s.x
	_turn.queue_redraw()


func _draw_turn() -> void:
	_turn.draw_rect(Rect2(Vector2.ZERO, _turn.size), Art.INK)
	_turn.draw_set_transform((_turn.size / 2).floor(), 0.0, Vector2(2, 2))      # uspravan ekran je uzak, pa bi slova bila sitna
	Art.sprig(_turn, 0, -30)
	Art.text(_turn, 0, -14, "Please turn your phone", Art.PAPER, true, 1)
	Art.text(_turn, 0, 0, "The game is played sideways.", Art.DIM, false, 1)
	Art.text(_turn, 0, 20, "Nothing happens?", Art.DIM, false, 1)
	Art.text(_turn, 0, 32, "Switch off the rotation lock.", Art.DIM, false, 1)
	_turn.draw_set_transform(Vector2.ZERO)


func _input(_event: InputEvent) -> void:
	if busy:
		get_viewport().set_input_as_handled()


func to_scene(path: String) -> void:
	if busy:
		return
	busy = true
	await _play(true)
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await _play(false)
	busy = false


## Isti prelaz, ali bez promene scene: middle se izvrsi dok je sve zatamnjeno.
func through(middle: Callable) -> void:
	if busy:
		return
	busy = true
	await _play(true)
	middle.call()
	await get_tree().process_frame
	await _play(false)
	busy = false


func _play(closing: bool) -> void:
	var area := get_viewport().get_visible_rect().size
	_mat.set_shader_parameter("area", area)
	_rect.visible = true
	var full := area.length() * 0.5 + 2.0
	var t := create_tween()
	t.tween_method(func(r: float) -> void: _mat.set_shader_parameter("radius", r),
		full if closing else 0.0, 0.0 if closing else full, 0.4)
	await t.finished
	_rect.visible = closing
