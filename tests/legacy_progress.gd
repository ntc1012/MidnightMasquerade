extends SceneTree
func _initialize():run.call_deferred()

func run():
	var dir=OS.get_environment("MM_TEST_DIR")
	if dir.is_empty():
		dir=OS.get_temp_dir().path_join("market-v23-"+str(Time.get_ticks_usec()))
		DirAccess.make_dir_recursive_absolute(dir)
		OS.set_environment("MM_TEST_DIR",dir)
	var path=dir.path_join("auntie23.json")
	assert(not FileAccess.file_exists(path))
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify({"version":1,"stamps":5,"runs":6,"wins":1,"best":9,"bits":7,"line":"Tea","seen":["Tea"]}))
	file.close()
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	assert(g.stall.stamps==5 and g.stall.bits==7 and g.stall.wins==1 and g.relics.tea_open)
	assert(g.book.graph[4][1].kind=="vault")
	g.book.handle(KEY_1)
	g.report.damage=321
	g.hp=1
	g.inv=0
	g.damage(true)
	reload_current_scene()
	await scene_changed
	assert(current_scene.report.best.damage==321)
	assert(current_scene.stall.stamps==6 and current_scene.stall.bits==7)
	print("PASS v0.23 progress preserved after writing records")
	quit()
