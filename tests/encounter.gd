extends SceneTree

func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var v=g.vfx.foes
	assert(v.enabled)
	var image=v.atlas.get_image()
	for i in 400:assert(image.get_region(Rect2i(i%10*96,floori(i/10.0)*96,96,96)).get_used_rect().has_area())
	g.enter("market")
	assert(v.live.front().row==v.ENTRY)
	var m=g.mobs.front()
	g.defeat(m)
	assert(v.live.any(func(c):return c.row==v.XP))
	assert(v.live.any(func(c):return c.row==v.GOLD))
	g.spawn_madam()
	m=g.mobs.back()
	m.guard=0
	g.harm(m,120,0,true)
	assert(v.live.any(func(c):return c.row==v.ROAR))
	for i in 30:v.emit(v.HIT,Vector2.ZERO,40)
	assert(v.live.size()==v.LIMIT)
	v.tick(1)
	assert(v.live.is_empty())
	g.vfx.toggle(g)
	v.death(m)
	assert(v.live.is_empty())
	print("PASS encounter sheets, rewards, phase and fallback")
	quit()
