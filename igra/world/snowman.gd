class_name Snowman
extends Foe
## Ljut Sneska: stoji i baca grudve u luku ka Jovani. Skokom na glavu se raspadne.

const PIC := preload("res://assets/day10/snowman.png")
const EVERY := 2.3

var _clock := 0.0


func _init(x: float, y: float, phase := 0.0) -> void:
	super(x, y)
	wide = 34.0
	tall = 58.0
	soft = 16.0
	_clock = phase


func move(delta: float) -> void:
	var p := level.player
	var d := p.position.x - position.x
	if absf(d) > 360.0 or absf(d) < 110.0 or p.dead:          # kad je sasvim blizu, ne gadja
		_clock = minf(_clock, EVERY - 0.6)
		return
	_clock += delta
	if _clock > EVERY:
		_clock = 0.0
		Sound.play("swish", 0.5)
		var from := position + Vector2(signf(d) * 18.0, -62)
		var t := clampf(absf(d) / 230.0, 0.55, 1.1)    # koliko ce leteti
		level.add_thing(Snowball.new(from, Vector2(d / t, (-30.0 + 62.0) / t - 0.5 * Snowball.G * t)))


func stomped() -> void:
	super()
	beaten = 0.8
	Sound.play("poof", 0.8)
	level.fx.burst(position + Vector2(0, -30), 20, Color.WHITE, 120.0, 260.0, 4, 0.7)


func _draw() -> void:
	var left := level.player.position.x < position.x
	var f := 3 if beaten > 0.0 else 2 if _clock > EVERY - 0.45 else int(_clock * 2.5) % 2
	strip(PIC, 56, f, Vector2(-28, -71), not left, Color(1, 1, 1, clampf(beaten / 0.4, 0.0, 1.0) if beaten > 0.0 else 1.0))
