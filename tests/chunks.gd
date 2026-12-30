extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	for d in [1,3,6,7,11]:
		b.depth=d
		b.index=1 if d in [1,6] else 0
		b.visit()
		assert(g.WIDTH>800)
		assert(g.walkway.get_cell_source_id(Vector2i(g.layout.columns-1,9))==0)
		for l in g.layout.ledges:
			assert(l[0]+l[2]<=g.layout.columns)
		if d==6:
			assert(g.WIDTH==2720 and g.tokens.back().y<0)
			var chunks=g.layout.ids.duplicate()
			b.visit()
			assert(chunks==g.layout.ids)
			g.hero.position=g.tokens.back()
			g.framing.follow(g,0.5)
			assert(g.cam.position.y<0)
			if "capture" in OS.get_cmdline_user_args():
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://summit.png")
		g.hero.position=Vector2(g.WIDTH-65,288)
		g.framing.reset(g)
		assert(g.stroll>0)
		if "capture" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://chunk%d.png"%d)
	g.framing.toggle(g)
	assert(g.framing.reduced and g.cam.offset==Vector2.ZERO)
	g.framing.toggle(g)
	g.combat.parry=0.1
	g.combat.deflect(g,g.face)
	g.framing.follow(g,0.016)
	assert(g.framing.ratio>1)
	print("PASS seeded long rooms, summit and collision coverage")
	unload_current_scene()
	await create_timer(0.25).timeout
	quit()
