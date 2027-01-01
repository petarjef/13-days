extends Node
## Meri koliko staje jedan frejm dok bot igra: bot doda ovaj cvor kad dobije --meter.
## Za svakih STEP polja ispise: korak nivoa u skripti, crtanje (procesor i graficka), broj crtanja, broj stvari i najduzi frejm.

const STEP := 6.0

var bot: Node
var _rows: Dictionary[int, Dictionary] = {}
var _from := 0
var _last := 0


class Early extends Node:
	var m: Node

	func _physics_process(_delta: float) -> void:
		m._from = Time.get_ticks_usec()


func _ready() -> void:
	process_physics_priority = 100
	var e := Early.new()
	e.m = self
	e.process_physics_priority = -5                 # posle bota (-10), pre nivoa (0)
	add_child(e)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)


func _row() -> Dictionary:
	var l: Level = bot.l
	var k := int(l.player.position.x / 32.0 / STEP)
	return _rows.get_or_add(k, {"tick": [], "cpu": [], "gpu": [], "calls": [], "things": [], "frame": [], "fx": []})


func _ok() -> bool:
	return is_instance_valid(bot.l) and bot.l != null


func _physics_process(_delta: float) -> void:
	if _ok():
		_row().tick.append((Time.get_ticks_usec() - _from) / 1000.0)


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	if _ok() and _last:
		var r := _row()
		var v := get_viewport().get_viewport_rid()
		r.frame.append((now - _last) / 1000.0)
		r.cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(v) + RenderingServer.get_frame_setup_time_cpu())
		r.gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(v))
		r.calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		r.things.append(bot.l.things.size())
		r.fx.append(bot.l.fx._bits.size())
	_last = now


func report() -> void:
	var keys := _rows.keys()
	keys.sort()
	print("METER polje | korak p50 p95 max | crtanje cpu p50 p95 | gpu p50 p95 | poziva | stvari | cestice | frejm p50 p95 max")
	for k: int in keys:
		var r := _rows[k]
		print("METER %3d-%3d | %.2f %.2f %.2f | %.2f %.2f | %.2f %.2f | %d | %d | %d | %.1f %.1f %.1f" % [k * STEP, (k + 1) * STEP, at(r.tick, 0.5), at(r.tick, 0.95), at(r.tick, 1.0),
			at(r.cpu, 0.5), at(r.cpu, 0.95), at(r.gpu, 0.5), at(r.gpu, 0.95), at(r.calls, 1.0), at(r.things, 1.0), at(r.fx, 1.0), at(r.frame, 0.5), at(r.frame, 0.95), at(r.frame, 1.0)])


static func at(a: Array, q: float) -> float:
	if a.is_empty():
		return 0.0
	var b := a.duplicate()
	b.sort()
	return b[mini(int(q * b.size()), b.size() - 1)]
