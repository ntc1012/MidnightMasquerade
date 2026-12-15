extends SceneTree

func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	if g.stage.hub:g.stage.leave()
	var measured=0
	var frames=0
	for zone in g.Routes.ZONES:
		for mob in g.mobs:mob.a.queue_free()
		g.mobs.clear()
		g.enter(zone)
		g.inv=100
		g.arts.colors=[Color(g.stage.TONES[0]),Color(g.stage.TONES[1])]
		g.hero.position.x=760
		g.framing.reset(g)
		g.lighting.refresh()
		assert(g.lighting.visible and g.lighting.lamps.size()==7)
		assert(g.lighting.surface==g.walkway.material)
		assert(g.lighting.grade.material.get_shader_parameter("area")==g.Routes.ZONES.keys().find(zone))
		for i in 30:await process_frame
		var start=Time.get_ticks_usec()
		for i in 180:
			if i%45==0:
				g.fx(g.DATA.ULTIMATE_START+(frames/180+int(i/45))%6,g.hero.position-Vector2(0,30))
				g.arts.source=g.hero.position
				g.arts.span=0.6
				g.arts.flare=0.6
			await process_frame
		measured+=Time.get_ticks_usec()-start
		frames+=180
	g.book.refuge("court")
	g.lighting.refresh()
	assert(not g.lighting.visible)
	print("PASS five environments, lights, effects and rest mode")
	if DisplayServer.get_name()!="headless":
		print("Render sample ",root.get_visible_rect().size," / ",frames," frames / ",snappedf(frames*1000000.0/measured,0.1)," FPS")
	g.queue_free()
	# Leave time for the audio mixer to release its music streams with uncapped FPS.
	await create_timer(0.35).timeout
	quit()
