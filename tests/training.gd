extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	b.cleared=true
	b.panel="route"
	var previous=FileAccess.get_file_as_bytes(g.archive.path)
	g.training.launch(g,0)
	await scene_changed
	g=current_scene
	var t=g.training
	assert(t.active and g.mobs.size()==1)
	for i in 5:
		t.key(g,KEY_1+i)
		t.key(g,KEY_J)
		g.queued=0.18
		g.try_attack()
		for j in 45:await physics_frame
		assert(g.report.damage>0 and g.report.dps()>0 and g.kills==0)
		if i==0 and "capture" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://practice29.png")
	t.key(g,KEY_T)
	for i in 12:
		t.cursor=i
		t.cycle(g,1)
	if "capture" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://loadout29.png")
	t.key(g,KEY_ENTER)
	assert(g.relics.owned.size()==4 and g.forge.slots==[0,1])
	t.key(g,KEY_ESCAPE)
	await scene_changed
	assert(current_scene.book.panel=="hub" and not current_scene.training.active)
	assert(previous==FileAccess.get_file_as_bytes(current_scene.archive.path))
	print("PASS training")
	quit()
