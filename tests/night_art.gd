extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var snaps="capture" in OS.get_cmdline_user_args()
	if snaps:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://selection.png")
	g.book.handle(KEY_1)
	var count=0
	for w in 5:
		g.gear=w
		var f=g.visual.fighter
		if not f.sheet(w,0):continue
		count+=1
		for row in [-1,0,1,2,3,4,5,6,8,9]:
			for step in 15:
				g.combo=step%3
				g.combat.aerial=step==7
				assert(g.visual.render(g,row,step))
				assert(g.actor.frame<g.actor.hframes*g.actor.vframes)
		g.combat.aerial=false
		g.enter(["market","foundry","roofs","canal","court"][w])
		g.inv=0
		for i in 6:await physics_frame
		if "normals" in OS.get_cmdline_user_args():
			g.lighting.refresh()
			var mat=g.lighting.hero_material
			assert(mat.get_shader_parameter("baked"))
			assert(mat.get_shader_parameter("normals").get_size()==g.actor.texture.get_size())
		if snaps:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://night%d.png"%w)
	if "local" in OS.get_cmdline_user_args():
		assert(count==5)
		for size in [11,22]:
			var font=g.Places.Night.font(size)
			assert(font!=ThemeDB.fallback_font)
			for letter in "\u0111\u01b0\u1ee3\u1ebf\u1ec7\u1ef9\u1ea5\u1ede":assert(font.has_char(letter.unicode_at(0)))
	if snaps:
		g.book.depth=2
		g.book.index=2
		g.book.visit()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://shop-night.png")
	print("PASS night actors ",count," / ",ProjectSettings.globalize_path("user://"))
	g.queue_free()
	for i in 4:await process_frame
	quit()
