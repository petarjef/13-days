class_name WaitingLine
extends Thing
## Red na salteru studentske sluzbe. Ide samo dok Jovana stoji u redu, iza poslednjeg.
## Ko pokusa preko reda, spusti mu se roletna i u red udje jos neko.

signal called                   # doslo je na nju red
signal cut                      # pokusala je preko reda
signal joined                   # prvi put stala u red

const SHUTTER := preload("res://assets/day02/shutter.png")
const SLOT := 62.0
const EACH := 5.2               # koliko traje jedan student

var number := 10
var counter := 0.0              # x mesta ispred saltera
var door := 0.0                 # x vrata kroz koja studenti izlaze
var people: Array[Person] = []
var done := false
var _clock := 0.0
var _shut := 0.0
var _drop := 0.0
var _pics: Array[Texture2D] = []


## position je levi ugao otvora saltera (roletna se spusta odatle).
func _init(at: Vector2, counter_x: float, door_x: float, pics: Array[Texture2D]) -> void:
	position = at
	counter = counter_x
	door = door_x
	_pics = pics
	reach = 700.0
	z_index = 28                                    # broj i ljudi su u boji i kad je sve ostalo crno-belo


func start(count := 3) -> void:
	number = 13 - count
	for i in count:
		_add(counter - i * SLOT)


func _add(x: float) -> void:
	var p := Person.new(_pics[(number + people.size()) % _pics.size()], x)
	p.always = true
	level.add_thing(p)
	people.append(p)


## Mesto na kome Jovana treba da stoji: iza poslednjeg.
func place() -> float:
	return counter - people.size() * SLOT


func in_line() -> bool:
	return absf(level.player.position.x - place()) < 40.0


func tick(delta: float) -> void:
	_drop = move_toward(_drop, 1.0 if _shut > 0.0 else 0.0, delta * 5.0)
	queue_redraw()
	if done:
		return
	var p := level.player
	if _shut > 0.0:
		_shut -= delta
		return
	if not people.is_empty() and p.position.x > place() + 48.0 and p.position.x > position.x - 640.0 and p.position.x < position.x + 224.0:
		if p.position.x > people.back().position.x + 20.0:
			_clock = 0.0
			_shut = 2.4
			Sound.play("slam", 0.8)
			if people.size() < 3:                       # jos neko je stigao pre nje
				number -= 1
				_add(door)
				people.back().goal = counter - (people.size() - 1) * SLOT
			cut.emit()
		return
	if not in_line():
		return
	joined.emit()
	_clock += delta
	if _clock < (EACH if not people.is_empty() else 1.2):
		return
	_clock = 0.0
	Sound.play("ding")
	if people.is_empty():
		done = true
		called.emit()
		return
	number += 1
	var first: Person = people.pop_front()
	first.goal = door
	first.z_index = 26
	first.leave = true
	for i in people.size():
		people[i].goal = counter - i * SLOT


func _draw() -> void:
	# broj koji je na redu
	draw_rect(Rect2(39, -44, 66, 25), Art.INK)
	draw_rect(Rect2(40, -43, 64, 23), Color("2b2440"))
	draw_set_transform(Vector2(72, -39), 0.0, Vector2(2, 2))
	Art.text(self, 0, 0, str(mini(number, 13)), Color("f08a6a"), true, 1)
	draw_set_transform(Vector2.ZERO)
	if _drop > 0.0:
		var h := roundf(108 * _drop)
		draw_texture_rect_region(SHUTTER, Rect2(0, 0, 150, h), Rect2(0, 108 - h, 150, h))
