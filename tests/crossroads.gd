extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	var p=g.arena.paths
	var seen=[]
	for zone in g.Routes.ZONES:
		for i in 3:
			b.node().part=g.Routes.ZONES[zone].pool[i]
			g.enter(zone)
			assert(g.layout.ledges not in seen)
			seen.append(g.layout.ledges)
			assert(is_instance_valid(p.platform)==(i!=0))
			await physics_frame
	assert(seen.size()==15)
	g.hero.position=Vector2(624,250)
	g.hero.velocity=Vector2(0,100)
	g.inv=100
	for i in 18:await physics_frame
	assert(p.collapse>=0)
	for i in 35:await physics_frame
	assert(p.platform.get_child(0).disabled)
	b.depth=5
	b.index=0
	b.visit()
	assert(p.trial=="survive")
	g.arena.props.touch(g,-1,g.arena.props.items[1].p,5)
	p.step(g,10.1)
	assert(b.cleared and b.purse>=12 and g.mobs.is_empty())
	while b.panel in ["level","mastery"]:b.handle(KEY_1)
	b.handle(KEY_G)
	assert(b.panel=="smuggler")
	await process_frame
	var old=b.purse
	b.handle(KEY_1)
	b.handle(KEY_1)
	assert(b.purse==old-6)
	b.handle(KEY_ENTER)
	assert(b.panel=="route")
	print("PASS 15 layouts, collapse collision, survival, hidden trader and stock")
	quit()
