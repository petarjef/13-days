class_name Foe
extends Thing
## Protivnik: skok na glavu ga sredi, a dodir sa strane kosta zivot.

var wide := 24.0
var tall := 28.0
var beaten := 0.0               # > 0 dok lezi zgazen
var strong_bounce := false
var soft := 12.0                # koliko ispod vrha glave se jos racuna kao gazenje


func _init(x := 0.0, y := Level.BASE) -> void:
	z_index = 28
	position = Vector2(x, y)


func box() -> Rect2:
	return Rect2(position.x - wide / 2, position.y - tall, wide, tall)


func touch(p: Jovana) -> void:
	if beaten > 0.0:
		return
	var b := box()
	if not b.intersects(p.rect()):
		return
	if p.velocity.y >= 0.0 and p.prev_y <= b.position.y + soft and not p.is_on_floor() or p.just_landed and p.prev_y <= b.position.y + soft:
		p.position.y = minf(p.position.y, b.position.y)
		p.bounce(strong_bounce)
		stomped()
	elif b.grow_individual(-3, -5, -3, 0).intersects(p.rect()):
		level.lose()


func stomped() -> void:
	beaten = 0.45
	Sound.play("stomp")
	level.fx.burst(position + Vector2(0, -8), 9, Color("f7f1e2"), 90.0, 200.0)


func tick(delta: float) -> void:
	if beaten > 0.0:
		beaten -= delta
		if beaten <= 0.0:
			gone = true
	else:
		move(delta)
	queue_redraw()


func move(_delta: float) -> void:
	pass
