class_name Yarn
extends Thing
## Nit vune koja ide od kuke do kuke. Jovana je vuce od prve kuke, redom. Ako stane na zemlju pre poslednje, nit pukne.

signal snapped
signal whole

const TONES: Array[Color] = [Color("4d3569"), Color("b48ad8"), Color("dcc0f2")]

var hooks: Array[Hook] = []
var got := 0
var done := false
var _time := 0.0


func _init(list: Array[Hook]) -> void:
	hooks = list
	always = true
	z_index = 27
	for i in hooks.size():
		hooks[i].yarn = true
		hooks[i].grabbed.connect(_on_hook.bind(i))


func _on_hook(i: int) -> void:
	if done or i != got:
		return
	got += 1
	Sound.play("star%d" % mini(got, 7), 0.8)
	level.fx.burst(hooks[i].position, 10, TONES[1], 80.0, 80.0, 2, 0.6)
	if got == hooks.size():
		done = true
		whole.emit()


func tick(delta: float) -> void:
	_time += delta
	var p := level.player
	if got > 0 and not done and (p.is_on_floor() or p.dead):
		for i in range(got):
			level.fx.burst(hooks[i].position + Vector2(0, 10), 6, TONES[1], 60.0, 160.0, 2, 0.7)
		got = 0
		if not p.dead:
			Sound.play("snap")
			snapped.emit()
	queue_redraw()


func _draw() -> void:
	for i in range(1, got):
		_thread(hooks[i - 1].position, hooks[i].position, 26.0)
	if got > 0 and not done:
		var p := level.player
		_thread(hooks[got - 1].position, p.position + Vector2(0, -44), 4.0 if p.rope else 14.0)
	elif got == 0 and not done:                     # kraj niti visi sa prve kuke i mase
		var a := hooks[0].position + Vector2(-6, 6)
		for i in 5:
			var x := sin(_time * 3.0 + i * 0.7) * i * 1.4
			draw_line(a + Vector2(x, i * 7), a + Vector2(sin(_time * 3.0 + (i + 1) * 0.7) * (i + 1) * 1.4, i * 7 + 7), TONES[1], 2.0)


func _thread(a: Vector2, b: Vector2, sag: float) -> void:
	var line := PackedVector2Array()
	for i in 13:
		var k := i / 12.0
		line.append(a.lerp(b, k) + Vector2(0, sag * 4.0 * k * (1.0 - k) + sin(_time * 4.0 + k * 9.0)))
	draw_polyline(line, TONES[0], 4.0)
	draw_polyline(line, TONES[1], 2.0)
