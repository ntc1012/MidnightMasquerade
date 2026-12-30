extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	g.book.depth=11
	g.book.visit()
	g.hero.position.x=313
	for i in 5:await physics_frame
	var m=g.mobs[0]
	m.hp=75
	m.beat=3
	m.cd=0
	g.update_boss(m,0.01)
	assert(m.a.summoning)
	g.update_boss(m,1)
	assert(g.bolts.size()==2)
	g.bolts.clear()
	m.hp=120
	for i in 3:g.harm(m,500,0,true)
	assert(g.ended and g.finale.active() and g.stall.wins==1)
	var before=g.time
	for i in 7:await physics_frame
	assert(g.time==before)
	for i in 15:await physics_frame
	assert(g.time>before and g.time-before<0.1)
	if "capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://finish28.png")
	for i in 48:await physics_frame
	assert(not g.finale.active() and g.stall.wins==1 and g.frozen==0)
	print("PASS boss impact, slow motion, settlement once")
	unload_current_scene()
	await create_timer(0.25).timeout
	quit()
