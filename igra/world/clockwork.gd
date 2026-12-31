class_name Clockwork
extends Thing
## Otkucaji biblioteke: tik, tik, tik, pa zvono. Na svako zvono faza se promeni (0 crvene knjige, 1 plave),
## a police, knjige i budilnici se ravnaju po ovome. Zato sve sto se pomera, pomera se istovremeno.

signal ticked
signal rang

const BEAT := 0.62
const RING := 4                 # na koliko otkucaja zvoni

var on := false
var loud := 1.0                 # koliko se cuje
var phase := 0
var beats := 0
var since_ring := 100.0
var since_beat := 100.0


func _init() -> void:
	always = true


func tick(delta: float) -> void:
	since_ring += delta
	since_beat += delta
	if not on or since_beat < BEAT:
		return
	since_beat = 0.0
	beats += 1
	if beats % RING == 0:
		ring()
	else:
		Sound.play("tick", 0.8 * loud)
		ticked.emit()


func ring() -> void:
	phase = 1 - phase
	since_ring = 0.0
	since_beat = 0.0
	beats = 0
	Sound.play("bell", 0.55 * loud)
	rang.emit()


## Da li je ovo poslednji otkucaj pred zvono.
func warning() -> bool:
	return on and beats % RING == RING - 1


func until_ring() -> float:
	return (RING - beats % RING) * BEAT - since_beat if on else INF


## Kazaljke: velika skoci na svaki otkucaj i na zvono je gore, mala ide polako.
static func hands(ci: CanvasItem, at: Vector2, r: float, c: Clockwork) -> void:
	var big := (c.beats % RING) * TAU / RING - PI / 2
	if c.on and c.since_beat < 0.1:
		big += 0.12
	ci.draw_line(at, at + Vector2.from_angle(big) * r, Art.INK, 2.0)
	ci.draw_line(at, at + Vector2.from_angle(1.1 + c.phase * 0.5) * r * 0.55, Color("a3353c"), 2.0)
	ci.draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), Art.INK)
