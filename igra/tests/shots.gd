extends Node
## Slika dan (--day=2, inace prvi) na zadatim mestima, bez igranja:
## godot --path igra res://tests/shots.tscn --resolution 1280x720 -- --test-shots --out=FOLDER --at=12,40,60 [--color=1] [--wait=0.6]

func _ready() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		if "=" in s:
			a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	Progress.reset()
	(func() -> void: _run(a)).call_deferred()


func _run(a: Dictionary) -> void:
	get_tree().current_scene = null
	reparent(get_tree().root)
	DayCard.day = int(a.get("--day", "1"))
	var l: Level = (load(DayCard.scene_for(DayCard.day)) as PackedScene).instantiate()
	(l.get_script() as GDScript).set("intro_seen", true)
	get_tree().root.add_child(l)
	if a.has("--specs"):                            # 6. dan: 1 sa naocarima, 0 bez
		l.set("has_specs", true)
		l.set("_used", 9)
		l.call("_put_on", a["--specs"] == "1", false)
	await get_tree().create_timer(0.3).timeout
	for s: String in (a["--at"] as String).split(","):
		var x := float(s.get_slice(":", 0)) * 32
		var y := float(s.get_slice(":", 1)) * 32 if ":" in s else 288.0
		l.player.position = Vector2(x, y)
		l.player.velocity = Vector2.ZERO
		if l.has_method("zone_at"):
			l.zone = l.call("zone_at", x / 32)
		elif x > 13000:
			l.zone = Vector2(430, 456) * 32
		elif x > 250 * 32:
			l.zone = Vector2(250, 402) * 32
		else:
			l.zone = Vector2(0, 249 * 32)
		l._snap_camera()
		if a.has("--color"):
			l.wash.amount = float(a["--color"])
		await get_tree().create_timer(float(a.get("--wait", "0.5"))).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/x%s.png" % [a["--out"], s.replace(":", "_")])
	Progress.reset()
	get_tree().quit()
