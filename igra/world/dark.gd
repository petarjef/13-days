class_name Dark
extends Node2D
## Mrak oko Jovane kad se izgubi. Svetlo je u tri stepenika, da ostane pixel art.

const SHADER := "shader_type canvas_item;
uniform vec2 area;
uniform vec2 light;
uniform float r;
uniform vec2 lamp;
uniform float lamp_r;
uniform float amount;
void fragment() {
	vec2 p = floor(SCREEN_UV * area);
	float d = distance(p, light);
	float a = d < r ? 0.0 : d < r * 1.3 ? 0.34 : d < r * 1.65 ? 0.60 : 0.80;
	float e = distance(p, lamp);
	a = min(a, e < lamp_r ? 0.0 : e < lamp_r * 1.3 ? 0.34 : e < lamp_r * 1.65 ? 0.60 : 0.80);
	COLOR = vec4(0.09, 0.08, 0.16, a * amount);
}"

## Jedan sejder za sve nivoe, isto kao u wash.gd.
static var shader := _make_shader()
var amount := 0.0
var radius := 96.0
## Drugo svetlo, na primer lampa kod prave ulice. Dok je lamp_radius 0, nema ga.
var lamp := Vector2.ZERO
var lamp_radius := 0.0
var _mat := ShaderMaterial.new()
var _size := Vector2.ZERO


func _init() -> void:
	z_index = 40
	_mat.shader = shader
	material = _mat


static func _make_shader() -> Shader:
	var s := Shader.new()
	s.code = SHADER
	return s


func tick(v: Rect2, at: Vector2) -> void:
	visible = amount > 0.01
	position = v.position
	if _size != v.size:
		_size = v.size
		queue_redraw()
	_mat.set_shader_parameter("area", v.size)
	_mat.set_shader_parameter("light", (at - v.position).round())
	_mat.set_shader_parameter("r", radius)
	_mat.set_shader_parameter("lamp", (lamp - v.position).round())
	_mat.set_shader_parameter("lamp_r", lamp_radius)
	_mat.set_shader_parameter("amount", amount)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _size), Color.WHITE)
