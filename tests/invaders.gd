extends SceneTree
func _initialize():run.call_deferred()
func run():
	if "fallback" in OS.get_cmdline_user_args():
		for id in ["nightborne","hunter","stone","stone_attack","stone_run","puppet","puppet_cast","puppet_hit","bringer"]:
			preload("res://scripts/night_art.gd").cache[id]=null
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	for row in [[1,2,"nightborne"],[6,2,"hunter"],[3,1,"puppet"],[7,1,"bringer"],[9,0,"stone"]]:
		b.depth=row[0]
		b.index=row[1]
		b.visit()
		g.inv=100
		if b.depth==9:
			b.handle(KEY_1)
			for i in 4:
				g.defeat(g.mobs.front())
				while b.panel in ["level","mastery"]:b.handle(KEY_1)
		var m=g.mobs.back() if b.depth in [3,7] else g.mobs.front()
		assert(m.invader==row[2])
		m.a.position.x=350
		m.cd=10
		for i in 4:await process_frame
		if "capture" in OS.get_cmdline_user_args():root.get_texture().get_image().save_png("user://check"+m.invader+".png")
		for action in g.enemies.Invaders.SEQUENCES[m.invader]:
			g.enemies.prepare(g,m,Vector2.LEFT*100)
			assert(m.pattern==action)
			m.wait=0.01
			g.enemies.Cast.animate(m,g.time)
			assert(m.a.texture and m.a.frame<m.a.hframes*m.a.vframes)
			g.enemies.launch(g,m)
			if action=="summon":assert(g.mobs.back().thrall)
			if action=="slam":assert(g.arena.paths.collapse>=0)
	unload_current_scene()
	await create_timer(0.25).timeout
	print("PASS five rivals, boss routes and bridge break")
	quit()
