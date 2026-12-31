class_name StarMap
extends Thing
## Sazvezdje iznad teleskopa: numerisane zvezde koje se skupljaju redom pre nego sto izblede. Vide se samo kroz naocare.

signal finished
signal faded

const TIME := 14.0

var points: Array[Vector2] = []
var next := 0
var left := 0.0
var done := false
var glow := 0.0
var _time := 0.0


func _init(at: Vector2, list: Array[Vector2]) -> void:
	position = at
	points = list
	reach = 260.0
	z_index = 25


func tick(delta: float) -> void:
	_time += delta
	if done:
		glow = minf(glow + delta * 0.8, 1.0)
	elif next > 0:
		var before := ceili(left)
		left -= delta
		if ceili(left) != before and left < 5.0:
			Sound.play("tick", 0.7)
		if left <= 0.0:
			next = 0
			Sound.play("specs_off")
			faded.emit()
	queue_redraw()


func touch(p: Jovana) -> void:
	if done or not level.get("specs"):
		return
	if p.rect().grow(9.0).has_point(position + points[next]):
		next += 1
		Sound.play("star%d" % mini(next, 7))
		level.fx.burst(position + points[next - 1], 10, Color("e6faff"), 80.0, 60.0, 2, 0.6)
		if next == 1:
			left = TIME
		if next == points.size():
			done = true
			finished.emit()


func _draw() -> void:
	var see: float = level.get("see")
	if see <= 0.0 and not done:
		return
	var a := 1.0 if done else see
	var dim := clampf(left / 3.0, 0.25, 1.0) if next > 0 and not done else 1.0
	var c := Color("9fd8f2").lerp(Color("d6e59a"), glow)
	var shell := points.size() - 1                  # poslednja tacka je pukotina u sredini
	if done:
		var poly := PackedVector2Array(points.slice(0, shell))
		draw_colored_polygon(poly, Color(0.84, 0.90, 0.6, 0.22 * glow))
	for i in range(1, next):
		if i < shell:
			draw_line(points[i - 1], points[i], Color(c, a * dim), 1.0)
	if done:
		draw_line(points[shell - 1], points[0], c, 1.0)
		draw_line(points[shell], points[shell / 2], c, 1.0)
		draw_line(points[shell] + Vector2(5, 0), points[shell / 2] + Vector2(9, 3), c, 1.0)
	for i in points.size():
		var p := points[i]
		var got := i < next
		var now := i == next and not done
		var r := (4.0 if got or done else 6.0 if now else 3.0) + roundf(sin(_time * 4.0 + i))
		var col := Color.WHITE if got or now or done else Color("9fd8f2")
		col.a = a * (dim if got else 1.0 if now else 0.7)
		draw_rect(Rect2(p.x - r, p.y, r * 2 + 1, 1), col)
		draw_rect(Rect2(p.x, p.y - r, 1, r * 2 + 1), col)
		draw_rect(Rect2(p.x - 1, p.y - 1, 3, 3), col)
		if not got and not done:
			draw_set_transform(p + Vector2(8, -14), 0.0, Vector2(2, 2) if now else Vector2.ONE)
			Art.text(self, 0, 0, str(i + 1), Color(Color("e8cd97") if now else Color("e6faff"), a), true)
			draw_set_transform(Vector2.ZERO)
	if next > 0 and not done:                       # koliko je jos ostalo
		var w := 90.0
		var at := Vector2(-w / 2, -30)
		draw_rect(Rect2(at - Vector2(1, 1), Vector2(w + 2, 5)), Color("1e2038"))
		draw_rect(Rect2(at, Vector2(roundf(w * left / TIME), 3)), Color("e8cd97") if left > 4.0 else Color("ee6a5f"))
