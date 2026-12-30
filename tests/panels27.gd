extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	if "fallback" in OS.get_cmdline_user_args():
		for id in ["knight_Idle","smith","dummy","portal","scarf","trader","elf_archer"]:
			preload("res://scripts/night_art.gd").cache[id]=null
	b.panel="hub"
	for page in ["","Library","Moon forge","Training","Stories"]:
		g.stall.hub.page=page
		await process_frame
		await process_frame
		if "capture" in OS.get_cmdline_user_args():root.get_texture().get_image().save_png("user://check"+page+".png")
	b.depth=8
	b.visit()
	await process_frame
	await process_frame
	for panel in ["route","forecast","ascent"]:
		b.panel=panel
		await process_frame
		await process_frame
	unload_current_scene()
	await create_timer(0.25).timeout
	print("PASS market panels")
	quit()
