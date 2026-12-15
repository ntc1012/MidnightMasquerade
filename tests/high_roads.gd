extends SceneTree

func _initialize():run.call_deferred()

func frames(count):
	for i in count:await physics_frame

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.stage.begin()
	assert(g.cam.zoom==Vector2.ONE and g.cam.position==Vector2(320,180))
	g.stage.leave()
	for m in g.mobs:m.a.queue_free()
	g.mobs.clear()
	var h=g.hero
	await frames(6)
	assert(g.cam.zoom.is_equal_approx(Vector2(0.8,0.8)))
	var resting=g.cam.position
	g.buffer=0.12
	await frames(22)
	assert(h.position.y<238 and g.cam.position==resting)
	await frames(32)
	h.position=Vector2(495,288)
	g.demo_axis=1
	await frames(22)
	assert(h.position.x<576 and h.is_on_floor())
	g.buffer=0.12
	await frames(50)
	assert(h.position.x>672 and h.is_on_floor() and g.hp==6)
	g.demo_axis=0
	h.position=Vector2(624,288)
	h.velocity=Vector2.ZERO
	await frames(36)
	assert(g.hp==5 and h.is_on_floor() and h.position.x>672)
	h.position=Vector2(1250,280)
	await frames(25)
	assert(h.is_on_floor() and absf(h.position.y-288)<1)
	assert(g.cam.position.x>h.position.x)
	g.face=-1
	await frames(60)
	assert(g.cam.position.x<h.position.x)
	print("PASS zoom, dead zone, look-ahead, gap jump, fall recovery and bridge")
	for zone in g.Routes.ZONES:
		g.enter(zone)
		for m in g.mobs:m.a.queue_free()
		g.mobs.clear()
		if zone=="foundry":g.spawn_enemy(0,80)
		for x in range(18,21):assert(g.walkway.get_cell_source_id(Vector2i(x,9))==-1)
		var steps=g.layout.ascent
		var x0=steps[0][0]*32+64
		h.position=Vector2(x0,(steps[0][1]+2)*32-2)
		h.velocity=Vector2.ZERO
		await frames(10)
		assert(h.is_on_floor())
		for step in steps:
			var dest=step[0]*32+64
			g.buffer=0.12
			await frames(22)
			g.buffer=0.12
			for i in 50:
				g.demo_axis=signf(dest-h.position.x) if absf(dest-h.position.x)>11 else 0
				await physics_frame
			g.demo_axis=0
			assert(h.is_on_floor() and absf(h.position.y-step[1]*32)<1)
		assert(not g.tokens.has(g.layout.shards[1]) and g.cam.position.y<0)
		h.position=Vector2(1890,288)
		await frames(70)
		assert(g.cam.position.x==1520 and g.cam.position.y==156)
		g.book.refuge("court")
		assert(g.cam.zoom==Vector2.ONE and g.cam.position==Vector2(320,180))
		g.book.stop=false
	print("PASS upper paths, shard collection, scroll limits and room resets in five zones")
	g.queue_free()
	await frames(5)
	quit()
