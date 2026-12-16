extends SceneTree

func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var textures={}
	for zone in g.enemies.ROSTER:
		g.enter(zone)
		for m in g.mobs:m.a.queue_free()
		g.mobs.clear()
		for i in 4:
			g.spawn_enemy(i%3,140+i*110,i==3)
			var m=g.mobs.back()
			textures[m.a.texture.resource_path]=true
			for state in 4:
				m.state=state
				m.wait=0.1
				g.enemies.Cast.animate(m,1.0)
				var a=m.a
				assert(a.texture.get_width()%a.hframes==0)
				assert(a.frame>=0 and a.frame<a.hframes*a.vframes)
				var img=a.texture.get_image()
				var w=int(img.get_width()/a.hframes)
				var h=int(img.get_height()/a.vframes)
				var span=[0,a.hframes]
				if m.profile[0]=="Apprentice":span=g.enemies.Cast.APPRENTICE_ROWS[state]
				if m.profile[0]=="Glass Regent" and a.vframes==7:span=g.enemies.Cast.NECRO_ROWS[state]
				for f in range(span[0],span[0]+span[1]):
					var region=Rect2i((f%a.hframes)*w,int(f/a.hframes)*h,w,h)
					assert(img.get_region(region).get_used_rect().has_area())
				if zone=="foundry" and not m.mini:
					assert(is_equal_approx(a.position.y+(a.offset.y+h*0.5)*a.scale.y,288.0))
	assert(textures.size()==20)
	for i in range(g.DATA.ULTIMATE_START,g.DATA.CLIPS.size()):
		var clip=g.clips[i]
		for f in clip.get_frame_count("default"):
			var tex=clip.get_frame_texture("default",f)
			assert(Rect2(Vector2.ZERO,tex.atlas.get_size()).encloses(tex.region))
	print("PASS 20 unique enemies, animation strips and 14 FX grids")
	g.queue_free()
	for i in 4:await process_frame
	quit()
