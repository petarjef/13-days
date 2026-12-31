class_name Flood
extends Thing
## Kafa. Do uzbune miruje u rupama, a onda raste kroz ceo kafic. Ako je Jovana mnogo ispred, sustize je.

const BANDS := [[0.0, "f2dcb4"], [3.0, "d9a66e"], [6.0, "a9693f"], [12.0, "7d4a2f"], [40.0, "643a28"], [90.0, "4f2d22"]]

var on := false
var speed := 36.0
var gap := 250.0                # najdalje koliko sme da zaostane za njom
var limit := -INF               # dok Petar drzi ventil, ne ide preko ovoga
var _time := 0.0
var _hum := 0.0


func _init(y: float) -> void:
	position = Vector2(0, y)
	always = true
	z_index = -5


func start() -> void:
	on = true
	z_index = 25                                    # iznad polica i solja, i u boji


func tick(delta: float) -> void:
	_time += delta
	if on:
		var y := minf(position.y - speed * delta, level.player.position.y + gap)
		position.y = maxf(move_toward(position.y, y, 620.0 * delta), limit)
		_hum -= delta
		if _hum <= 0.0:
			_hum = 1.3
			Sound.play("flood", clampf(1.0 - (position.y - level.player.position.y) / 320.0, 0.12, 0.7))
	queue_redraw()


func touch(p: Jovana) -> void:
	if p.position.y > position.y + 10.0:
		Sound.play("splash")
		level.fx.burst(Vector2(p.position.x, position.y), 24, Color("c08850"), 160.0, 420.0, 3, 0.9)
		level.lose()


func _draw() -> void:
	var v := level.view
	if v.end.y < position.y - 12.0:
		return
	var x := v.position.x - 8.0
	var w := v.size.x + 16.0
	for b in BANDS:
		draw_rect(Rect2(x, b[0], w, maxf(v.end.y - position.y - b[0] + 20.0, 0.0)), Color(b[1] as String))
	for k in int(w / 12.0) + 2:                     # pena se talasa
		var wx := floorf(x / 12.0) * 12.0 + k * 12.0
		var h := roundf(sin(_time * 2.6 + wx * 0.045) * 2.0 + sin(_time * 1.7 + wx * 0.11) * 1.4)
		draw_rect(Rect2(wx, -3 + h, 12, 7 - h), Color("f2dcb4"))
		draw_rect(Rect2(wx, -3 + h, 12, 1), Color("fff6e0"))
	for i in 12:                                    # mehurici se penju
		var k := fposmod(_time * (0.35 + i % 3 * 0.14) + i * 0.29, 1.0)
		var bx := x + fposmod(i * 97.0 - x, w)
		draw_rect(Rect2(roundf(bx), roundf(90.0 - k * 84.0), 3 + i % 2, 3 + i % 2), Color("d9a66e", 0.7))
