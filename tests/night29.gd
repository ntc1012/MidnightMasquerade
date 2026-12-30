extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	g.hp=0
	g.stall.finish(g,"battle")
	g.hp=100
	g.stall.settled=false
	for panel in ["weapon","route","legend","forge","history","secret","bag","bonds"]:
		g.secrets.kind=0
		b.panel=panel
		g.hud.queue_redraw()
		await process_frame
		if "capture" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://night29_"+panel+".png")
	print("PASS night29")
	quit()
