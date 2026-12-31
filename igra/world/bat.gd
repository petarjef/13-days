class_name Bat
extends Foe
## Slepi mis. Bez naocara mu se vide samo oci.

const PIC := preload("res://assets/day06/bat.png")

var home := Vector2.ZERO
var span := Vector2.ZERO        # koliko se krece levo-desno i gore-dole
var pace := 1.0
var _time := 0.0
var _face := false


func _init(x: float, y: float, dx: float, dy: float, speed := 1.0) -> void:
	super(x, y)
	home = Vector2(x, y)
	span = Vector2(dx, dy)
	pace = speed
	_time = x * 0.01
	wide = 30.0
	tall = 22.0
	soft = 14.0
	reach = dx


func move(delta: float) -> void:
	_time += delta
	var x := home.x + sin(_time * pace) * span.x
	_face = x < position.x if span.x > 0.0 else level.player.position.x < position.x
	position = Vector2(x, home.y + sin(_time * pace * 2.0 + 0.6) * span.y)


func stomped() -> void:
	super()
	Sound.play("flap")


func _draw() -> void:
	if beaten > 0.0:
		strip(PIC, 52, 2, Vector2(-26, -26 + (0.45 - beaten) * 120.0), _face, Color(1, 1, 1, beaten / 0.45))
		return
	var see: float = level.get("see")
	if see > 0.0:
		strip(PIC, 52, int(_time * 9.0) % 4, Vector2(-26, -28), _face, Color(1, 1, 1, see))
	if see < 1.0 and fmod(_time, 3.1) < 2.95:       # samo oci u mraku
		for x: int in [-5, 2]:
			draw_rect(Rect2(x - 1, -16, 6, 6), Color(0.99, 0.92, 0.69, 0.25))
			draw_rect(Rect2(x, -15, 4, 4), Color("fdeab0"))
			draw_rect(Rect2(x + 1, -14, 2, 2), Color("1e2038"))
