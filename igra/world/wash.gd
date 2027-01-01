class_name Wash
extends Node2D
## Crno-beli grad. Sve sto je nacrtano ispod ovog cvora gubi boju, a boja se vraca u krugu koji se siri.
## Jovana, protivnici i ljudi su iznad, pa ostaju u boji.

const SHADER := "shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 area;
uniform vec2 center;
uniform float radius;
uniform float inside;
uniform float outside;
void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	float d = distance(floor(SCREEN_UV * area), center);
	float s = d < radius ? inside : outside;
	float g = dot(c, vec3(0.30, 0.59, 0.11));
	vec3 grey = clamp((g - 0.5) * 1.06 + 0.5, 0.0, 1.0) * vec3(0.95, 0.97, 1.04);
	c = mix(grey, c, s);
	c = mix(c, vec3(1.0, 0.95, 0.82), (abs(d - radius) < 2.0 && radius > 1.0) ? 0.75 : 0.0);
	COLOR = vec4(c, 1.0);
}"

## Jedan sejder za sve nivoe. Prevede se samo jednom, na pocetnom ekranu (warm.gd), da igra kasnije ne zastane.
static var shader := _make_shader()
## 0 = crno-belo, 1 = sve boje.
var amount := 1.0
var _mat := ShaderMaterial.new()
var _size := Vector2(640, 360)
var _at := Vector2.ZERO
var _wave: Tween


func _init() -> void:
	z_index = 20
	_mat.shader = shader
	material = _mat


static func _make_shader() -> Shader:
	var s := Shader.new()
	s.code = SHADER
	return s


func tick(v: Rect2) -> void:
	position = v.position
	if _size != v.size:
		_size = v.size
		queue_redraw()
	_mat.set_shader_parameter("area", v.size)
	_mat.set_shader_parameter("center", _at - v.position)
	if not (_wave and _wave.is_running()):
		_mat.set_shader_parameter("radius", 0.0)
		_mat.set_shader_parameter("outside", amount)
	visible = amount < 1.0 or (_wave != null and _wave.is_running())


## Boja se od tacke at (u svetu) siri do nove kolicine.
func spread(to: float, at: Vector2, time := 1.1) -> void:
	if is_equal_approx(to, amount):
		return
	if _wave:
		_wave.kill()
	_at = at
	_mat.set_shader_parameter("outside", amount)
	_mat.set_shader_parameter("inside", to)
	amount = to
	visible = true
	_wave = create_tween()
	_wave.tween_method(func(r: float) -> void: _mat.set_shader_parameter("radius", r), 1.5, _size.length() + 60.0, time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _size), Color.WHITE)
