extends CanvasLayer
## Na pocetku nacrta po jedan piksel svega sto igra ume da crta, pa se skloni. Graficka tada prevede sve sejdere.
## Bez ovoga ih prevodi tek kad zatrebaju, usred nivoa, i igra tada zastane (najgore na telefonu).
## Ostaje ucitan, pa Wash i Dark cuvaju svoj sejder do kraja igre.

const FRAMES := 3


func _ready() -> void:
	layer = 99
	_dot(func(n: Node2D) -> void:
		var none := Color(0, 0, 0, 0)
		n.draw_rect(Rect2(0, 0, 1, 1), none)
		n.draw_line(Vector2.ZERO, Vector2.ONE, none, 1.0)
		n.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2(0, 1)]), none)
		RenderingServer.canvas_item_add_nine_patch(n.get_canvas_item(), Rect2(0, 0, 1, 1), Rect2(0, 0, 11, 12), Art.KEY.get_rid(),
			Vector2(2, 2), Vector2(2, 4), RenderingServer.NINE_PATCH_STRETCH, RenderingServer.NINE_PATCH_STRETCH, true, none))
	var one := func(n: Node2D) -> void: n.draw_rect(Rect2(0, 0, 1, 1), Color.WHITE)
	_dot(one, Wash.shader).set_shader_parameter("outside", 1.0)        # sve boje: piksel ostaje isti
	_dot(one, Dark.shader).set_shader_parameter("amount", 0.0)         # providno
	for i in FRAMES:
		await get_tree().process_frame
	for c in get_children():
		c.queue_free()


func _dot(how: Callable, shader: Shader = null) -> ShaderMaterial:
	var n := Node2D.new()
	var m: ShaderMaterial
	if shader:
		m = ShaderMaterial.new()
		m.shader = shader
		n.material = m
	n.draw.connect(how.bind(n))
	add_child(n)
	return m
