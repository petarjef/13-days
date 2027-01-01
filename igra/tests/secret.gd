extends Node
## Tajni checkpoint u svakom danu: upise se cim bos progovori ili krene bezanje, a posle poraza se krece na korak od toga.
## godot --headless --fixed-fps 60 --path igra res://tests/secret.tscn -- --test-secret

const T := 32.0
## dan: [polje odakle se prvi put dodje do bosa, red, sta je receno ili koja je scena kad krene]
const SPOTS := {
	1: [358.0, 9.0, "=boss"], 2: [293.8, 9.0, "amph"], 3: [339.0, 9.0, "run"], 4: [263.6, 9.0, "ride"], 5: [279.4, 9.0, "=boss"],
	6: [275.4, 8.0, "=boss"], 7: [208.6, 9.0, "=boss"], 8: [275.6, -5.0, "=wait"], 9: [306.4, 9.0, "boss"], 10: [306.6, 9.0, "chase"],
	11: [299.6, 9.0, "boss"], 12: [111.0, 9.0, "boss"], 13: [202.4, 9.0, "=ready"],
}

var _bad := 0
var _count := 0


func _ready() -> void:
	(func() -> void:
		get_tree().current_scene = null
		reparent(get_tree().root)
		_run()).call_deferred()


func ok(what: String, got: Variant, want: Variant) -> void:
	_count += 1
	if got != want:
		_bad += 1
		print("GRESKA %s: %s, a treba %s" % [what, got, want])


func _run() -> void:
	for n: int in SPOTS:
		Progress.reset()
		for d in n - 1:
			Progress.finish_day(d + 1, true)
		# prvi put: od obicnog checkpointa (7. dan od senki) dodje do bosa
		Progress.reach_checkpoint(n, n == 7)
		var l := await _open(n)
		var spot: Array = SPOTS[n]
		if n != 7:
			l.zone = l.call("zone_at", spot[0]) if l.has_method("zone_at") else l.zone
		l.player.position = Vector2(spot[0] * T, spot[1] * T - 2.0)
		l.player.velocity = Vector2.ZERO
		ok("%d. dan: pre bosa nista nije upisano" % n, [Progress.checkpoint, Progress.at_boss], [n, false])
		await _walk(l, spot[2], 4.0)
		ok("%d. dan: bos je krenuo i tajni checkpoint je upisan" % n, [_started(l, spot[2]), Progress.checkpoint, Progress.secret, Progress.at_boss], [true, n, true, n == 7])
		ok("%d. dan: igracu se nista ne kaze" % n, l.hud._toast == "Checkpoint", false)
		await _close(l)
		# izgubila je: progres se cita iz fajla, kao posle gasenja igre
		Progress.secret = false
		Progress.load_file()
		l = await _open(n)
		var p := l.player
		var x := p.position.x
		await _wait(0.2)
		ok("%d. dan: stoji na zemlji i vidi se" % n, [p.dead, p.is_on_floor(), l.zone.x <= p.position.x and p.position.x <= l.zone.y, l.view.has_point(p.position + Vector2(0, -30))], [false, true, true, true])
		var took := await _walk(l, spot[2], 3.0)
		ok("%d. dan: bos krece odmah" % n, [_started(l, spot[2]), took < 1.0, p.position.x - x < 2.0 * T], [true, true, true])
		await _wait(1.0 if n in [3, 10] else 3.0)        # u bezanju se ne stoji
		ok("%d. dan: ima vremena da se snadje" % n, p.dead, false)
		await _close(l)
	Progress.reset()
	print("tajni checkpoint: %d provera, %d gresaka" % [_count, _bad])
	get_tree().quit(1 if _bad else 0)


func _open(n: int) -> Level:
	DayCard.day = n
	var l: Level = (load(DayCard.scene_for(n)) as PackedScene).instantiate()
	(l.get_script() as GDScript).set("intro_seen", true)
	get_tree().root.add_child(l)
	await get_tree().physics_frame
	return l


func _close(l: Level) -> void:
	Input.action_release("move_right")
	l.over = true
	l.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame


func _started(l: Level, what: String) -> bool:
	return l.get("_scene") == what.trim_prefix("=") if what.begins_with("=") else l._said.get(what, false)


## Ide udesno dok ne krene, najvise s sekundi. Vraca koliko je trajalo.
func _walk(l: Level, what: String, s: float) -> float:
	var t := 0.0
	Input.action_press("move_right")
	while t < s and not _started(l, what):
		await get_tree().physics_frame
		t += 1.0 / 60
	Input.action_release("move_right")
	return t


func _wait(s: float) -> void:
	for i in int(s * 60):
		await get_tree().physics_frame
