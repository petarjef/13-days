class_name NameBelt
extends Thing
## Traka sa gotovim kafama: na svakoj je neko ime, a samo na jednoj pise Jovana kako treba.
## Case prolaze iznad glave. Kad skoci i lupi u traku, padne joj casa koja je iznad. Bira samo jednom.

const PIC := preload("res://assets/day07/paper.png")
const NAMES: Array[String] = ["Ivana", "Joanna", "Yovana", "Jovanna", "Jovana", "Johana", "Giovanna"]
const RIGHT := 4
const STEP := 84.0
const SPEED := 58.0

signal picked(name: String, at: Vector2)

var width := 0.0
var on := true
var hit := -1                   # koju je srusila
var _s := 0.0
var _fall := 0.0
var _v := -120.0


## at je levi donji ugao trake.
func _init(at: Vector2, w: float) -> void:
	position = at
	width = w
	always = true
	z_index = 22
	var b := StaticBody2D.new()
	var c := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(w, 14)
	c.shape = r
	c.position = Vector2(w / 2, -7)
	b.add_child(c)
	add_child(b)


## x case i na traci (sredina), od leve ivice.
func at(i: int) -> float:
	return fposmod(i * STEP - _s, STEP * NAMES.size()) - 30.0


func tick(delta: float) -> void:
	if on:
		_s += SPEED * delta
	elif hit >= 0:
		_v += 900.0 * delta
		_fall += _v * delta
	var p := level.player
	if on and p.is_on_ceiling() and absf(p.position.y - Jovana.TALL - position.y) < 9.0:
		var best := -1
		for i in NAMES.size():
			var x := at(i)
			if x > 6.0 and x < width - 6.0 and absf(position.x + x - p.position.x) < 30.0:
				if best < 0 or absf(position.x + x - p.position.x) < absf(position.x + at(best) - p.position.x):
					best = i
		if best >= 0:
			on = false
			hit = best
			picked.emit(NAMES[best], Vector2(position.x + at(best), position.y - 34))
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, -14, width, 14), Art.INK)
	draw_rect(Rect2(1, -13, width - 2, 4), Color("8b95ab"))
	draw_rect(Rect2(1, -9, width - 2, 8), Color("3a415a"))
	var x := -fposmod(_s, 16.0)
	while x < width - 3:
		draw_rect(Rect2(maxf(x, 1), -13, 3, 4), Color("cfd8e4"))
		x += 16.0
	for i in int(width / 48.0) + 1:
		draw_circle(Vector2(minf(24 + i * 48, width - 8), -5), 3.0, Color("8b95ab"))
	for i in NAMES.size():
		if i == hit:
			continue
		var c := at(i)
		if c > 6.0 and c < width - 6.0:
			_cup(i, Vector2(roundf(c), -14))
	if hit >= 0 and _fall < 60.0:
		_cup(hit, Vector2(roundf(at(hit)), -14 + _fall))
	for side: float in [-14.0, width - 14.0]:       # otvori iz kojih case izlaze
		draw_rect(Rect2(side, -72, 28, 74), Art.INK)
		draw_rect(Rect2(side + 2, -70, 24, 70), Color("8a5838"))
		draw_rect(Rect2(side + 2, -70, 24, 3), Color("e0ac72"))
		draw_rect(Rect2(side + 6, -62, 16, 54), Color("43261f"))


func _cup(i: int, p: Vector2) -> void:
	strip(PIC, 34, 0, p + Vector2(-17, -42))
	var w := Art.text_width(NAMES[i], true) + 9
	var r := Rect2(p.x - roundf(w / 2.0), p.y - 28, w, 15)
	draw_rect(r, Art.INK)
	draw_rect(r.grow(-1), Color.WHITE)
	Art.text(self, p.x, p.y - 25, NAMES[i], Color("33304a"), true, 1)
