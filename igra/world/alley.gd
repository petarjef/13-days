class_name Alley
extends Thing
## Prolaz u sporednu ulicu. Stane se ispred i pritisne gore (na telefonu dugme sa strelicom).

signal entered

var open := true
var ringing := false            # iz ovog prolaza se cuje telefon
var lamp := false               # upaljena lampa: prava ulica
var sign_text := ""
var near := false
var sound := "alley"
var hint := Vector2(0, -88)     # gde stoji znak tastera
var sign_up := 100.0           # visina table iznad poda
var _time := 0.0
var _ring := 0.0


func _init(x: float) -> void:
	position = Vector2(x, Level.BASE)
	z_index = 3
	reach = 60


func tick(delta: float) -> void:
	_time += delta
	if ringing:
		_ring -= delta
		if _ring <= 0.0:
			_ring = 2.2
			var far := absf(level.player.position.x - position.x)
			if far < 420.0:
				Sound.play("ring", clampf(1.1 - far / 420.0, 0.05, 0.8))
	queue_redraw()


func touch(p: Jovana) -> void:
	near = open and absf(p.position.x - position.x) < 26.0 and p.is_on_floor() and p.control and absf(p.position.y - position.y) < 6.0
	if near and Input.is_action_just_pressed("move_up") and not Wipe.busy:
		Sound.play(sound)
		entered.emit()


func _draw() -> void:
	if sign_text:                                   # tabla sa imenom ulice
		var w := Art.text_width(sign_text, true) + 12
		draw_rect(Rect2(-w / 2 - 1, -sign_up, w + 2, 17), Art.INK)
		draw_rect(Rect2(-w / 2, 1 - sign_up, w, 15), Color("3f6a9a"))
		draw_rect(Rect2(-w / 2, 1 - sign_up, w, 1), Color("7fa6cc"))
		Art.text(self, 0, 5 - sign_up, sign_text, Art.PAPER, true, 1)
	if lamp:
		for i in 3:
			draw_circle(Vector2(0, -112), 26 - i * 8 + roundf(sin(_time * 3.0)), Color(1.0, 0.86, 0.5, 0.16))
		draw_rect(Rect2(-4, -118, 8, 12), Art.INK)
		draw_rect(Rect2(-3, -117, 6, 10), Color("ffe9a8"))


## Znak tastera i talasi zvonjave crtaju se iznad mraka.
func draw_over(ci: CanvasItem) -> void:
	var at := position.round()
	if ringing and _ring > 1.0:
		var k := fposmod(2.2 - _ring, 0.4) / 0.4
		for i in 2:
			var r := 8.0 + i * 7.0 + k * 5.0
			for s: float in [-1.0, 1.0]:
				ci.draw_arc(at + Vector2(0, -52), r, (0.0 if s > 0 else PI) - 0.6, (0.0 if s > 0 else PI) + 0.6, 7, Color(1.0, 0.92, 0.7, 1.0 - k * 0.5), 2.0)
	if near and not Settings.is_phone():
		var bob := Vector2(0, roundf(sin(_time * 5.0) * 1.5))
		ci.draw_set_transform(at + hint + bob, 0.0, Vector2(2, 2))
		if Settings.movement == Settings.WASD:
			Art.key(ci, -5, -6, "W")
		else:
			Art.arrow_key(ci, -5, -6, "up")
		ci.draw_set_transform(Vector2.ZERO)
