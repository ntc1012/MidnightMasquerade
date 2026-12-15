extends SceneTree

func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	for zone in ["market","roofs","canal","court","foundry"]:
		for mob in g.mobs:mob.a.queue_free()
		g.mobs.clear()
		g.enter(zone)
		var map=g.walkway
		var scenery=map.get_node_or_null("Scenery")
		if zone=="foundry":
			assert(scenery.zone=="foundry" and map.self_modulate.a==1)
			continue
		assert(scenery.zone==zone and scenery.ledges==g.layout.ledges)
		assert(map.self_modulate.a==(1 if zone=="market" else 0))
		var clip=g.Places.AIR[zone]
		assert(clip[0].get_width()==8*clip[1])
		assert(clip[0].get_height()*8>=clip[2]*clip[3])
		for group in scenery.ledges:
			for i in group[2]:
				var cell=Vector2i(group[0]+i,group[1])
				assert(map.get_cell_tile_data(cell).is_collision_polygon_one_way(0,0))
		g.book.refuge("foundry")
		assert(scenery.zone=="arcade" and scenery.ledges.is_empty())
		assert(map.self_modulate.a==1 and map.get_used_cells().size()==60)
		g.book.stop=false
	print("PASS 4 scenery sets, platform collisions, ambient grids, rest stops and Foundry")
	g.queue_free()
	for i in 4:await process_frame
	quit()
