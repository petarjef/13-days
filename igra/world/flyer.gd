class_name Flyer
extends Foe
## Leteci kolokvijum. Kruzi izmedju dve tacke i talasa se, ili ga nosi promaja pa samo projuri.
## Na njega moze da se skoci, i u vazduhu.

const PIC := preload("res://assets/day02/flyer.png")
const COPY := preload("res://assets/day02/copy.png")

var from := 0.0
var to := 0.0
var speed := 60.0
var dir := -1.0
var wave := 14.0                # visina talasanja
var pace := 2.4
## Nosi ga vetar: ide samo u smeru dir i nestane kad stigne do kraja.
var blown := false
## 0 tek izlazi iz otvora, 1 ceo.
var born := 1.0
## Zuta kopija: ne moze da povredi, sluzi samo za odskok.
var tame := false
var _y := 0.0
var _time := 0.0
var _fall := 0.0


## y je donja ivica. Ako su a i b isti, lebdi u mestu.
func _init(x: float, y: float, a: float, b: float, phase := 0.0) -> void:
	super(x, y)
	_y = y
	from = a
	to = b
	_time = phase
	wide = 28.0
	tall = 26.0
	soft = 19.0                                     # u vazduhu je teze pogoditi, pa oprasta vise


func tick(delta: float) -> void:
	if beaten > 0.0:                                # zgazen pada, pa nestane
		_fall += 900.0 * delta
		position.y += _fall * delta
	super(delta)


func move(delta: float) -> void:
	_time += delta
	born = minf(born + delta * 3.0, 1.0)
	position.x += dir * speed * delta if to > from else 0.0
	position.y = _y + roundf(sin(_time * pace) * wave)
	if blown:
		if position.x < from or position.x > to:
			beaten = 0.3
	elif to > from:
		if position.x <= from:
			dir = 1.0
		elif position.x >= to:
			dir = -1.0


func touch(p: Jovana) -> void:
	if tame and beaten <= 0.0:
		var b := box().grow_individual(4, 0, 4, 0)
		if p.velocity.y > 0.0 and not p.is_on_floor() and b.intersects(p.rect()) and p.prev_y <= b.position.y + 20.0:
			p.position.y = minf(p.position.y, b.position.y)
			p.bounce()
			stomped()
	elif born >= 1.0:
		super(p)


func _draw() -> void:
	if born < 1.0:
		draw_set_transform(Vector2(0, -18 * (1.0 - born)), 0.0, Vector2(born, born))
	strip(COPY if tame else PIC, 48, 4 if beaten > 0.0 else int(_time * 9.0) % 4, Vector2(-24, -36))
