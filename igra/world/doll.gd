class_name Doll
extends Foe
## Maneken: pomera se samo kad ga Jovana ne gleda, ili kad se ugasi svetlo. Dok ga gleda, samo je lutka i ne moze joj nista.
## Skok na glavu ga rasturi, a kad ga niko ne gleda, opet se sklopi.

const PIC := preload("res://assets/day05/doll.png")
const SPEED := 104.0
const GRACE := 0.26             # koliko dugo mora da hoda da bi dodir bio opasan
const HEAP := 4.0

var kind := 0
var from := -INF
var to := INF
var heap := 0.0
var moved := 0.0
var walking := false
var _pose := 0
var _flip := false
var _step := 0.0
var _time := 0.0


func _init(x: float, y: float, k: int, a: float, b: float) -> void:
	super(x, y)
	kind = k
	from = a
	to = b
	_pose = k % 3
	wide = 22.0
	tall = 60.0
	soft = 32.0                     # i kad joj padne na rame, racuna se kao skok na glavu


## Vidi li ga Jovana: okrenuta je ka njemu i svetlo gori.
static func seen(who: Thing) -> bool:
	var p := who.level.player
	var d := who.position.x - p.position.x
	return who.level.get("lit") and (signf(d) == p.facing or absf(d) < 5.0)


func move(delta: float) -> void:
	_time += delta
	var p := level.player
	var d := p.position.x - position.x
	var far: bool = absf(d) > 400.0 or absf(p.position.y - position.y) > 150.0 or not level.get("alive")
	var looking := seen(self)
	if heap > 0.0:
		heap -= delta
		if heap <= 0.0:
			if looking or far:
				heap = 0.05                             # sklapa se samo kad ga ne gleda
			else:
				Sound.play("doll")
				_pose = 0
		return
	var ahead := position.x + signf(d) * 14.0
	walking = not far and not looking and not p.dead and absf(d) > 4.0 and ahead > from and ahead < to and absf(level.floor_y(ahead, position.y) - position.y) < 4.0
	if not walking:
		moved = 0.0 if looking or far else moved
		return
	moved += delta
	position.x += signf(d) * SPEED * delta
	_flip = d < 0.0
	_step += delta
	if _step > 0.17:
		_step = 0.0
		_pose = (_pose + 1) % 4
		Sound.play("doll", clampf(1.0 - absf(d) / 420.0, 0.15, 0.8))


func touch(p: Jovana) -> void:
	if heap > 0.0 or p.dead:
		return
	var b := box()
	if not b.intersects(p.rect()):
		return
	if (p.velocity.y >= 0.0 and not p.is_on_floor() or p.just_landed) and p.prev_y <= b.position.y + soft:
		p.position.y = minf(p.position.y, b.position.y)
		p.bounce()
		heap = HEAP
		moved = 0.0
		Sound.play("dollbreak")
		level.fx.burst(position + Vector2(0, -34), 14, Color("ead9c6"), 120.0, 260.0, 3, 0.7)
	elif moved > GRACE and b.grow_individual(-4, -6, -4, 0).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	var f := kind * 5 + (4 if heap > 0.0 else _pose)
	var shake := roundf(sin(_time * 60.0)) if heap > 0.0 and heap < 0.6 else 0.0
	strip(PIC, 52, f, Vector2(-26 + shake, -71), _flip)
