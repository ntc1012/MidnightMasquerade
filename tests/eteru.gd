extends SceneTree

func _initialize():run.call_deferred()

func press(g,key):
	var e=InputEventKey.new()
	e.pressed=true
	e.physical_keycode=key
	g._input(e)

func strike(g,w,dir):
	g.enter("market")
	g.face=dir
	g.gear=w
	g.combo=0
	g.hero.position.x=310
	var m=g.mobs[0]
	m.hp=100
	m.guard=30
	m.a.position=Vector2(310+dir*45,256)
	for i in range(1,g.mobs.size()):g.mobs[i].a.position.x=700
	g.strike()
	if w==3:
		assert(g.combat.arrows.size()==1)
		g.combat.advance_arrows(g,0.08)
	elif g.vfx.enabled:
		var clip=g.vfx.live[0]
		assert(clip.dir==dir and clip.at.x*dir>0)
		assert(clip.row==[0,1,2,4,3][w])
	assert(m.hp<100)
	return [m.hp,m.guard,m.a.position.x,g.frozen]

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var v=g.vfx
	assert(v.enabled)
	var image=v.atlas.get_image()
	for row in 12:
		for col in v.FRAMES:
			var cell=image.get_region(Rect2i(col*v.CELL,row*v.CELL,v.CELL,v.CELL))
			assert(cell.get_used_rect().has_area())
	print("PASS 120 non-empty Eteru frames")
	g.book.handle(KEY_1)
	for w in 5:
		for dir in [-1,1]:
			var result=strike(g,w,dir)
			press(g,KEY_F4)
			assert(not v.enabled and v.live.is_empty())
			assert(strike(g,w,dir)==result and v.live.is_empty())
			press(g,KEY_F4)
	print("PASS both directions, five weapons, identical damage, guard, displacement and hit-stop")
	g.enter("market")
	for m in g.mobs:m.cd=90
	for i in 6:await physics_frame
	press(g,KEY_L)
	assert(g.combat.holding)
	g.combat.tick(g,0.73)
	assert(v.live.back().row==v.READY)
	g.combat.cancel()
	press(g,KEY_SHIFT)
	g.damage()
	assert(v.live.back().row==v.PARRY)
	v.tick(g)
	assert(v.ghosts.size()==1)
	var now=g.time
	g.book.handle(KEY_I)
	for i in 16:await physics_frame
	assert(g.time==now and v.live.size()==3)
	g.book.handle(KEY_ESCAPE)
	g.dash=0
	g.hit_stop(4)
	for i in 3:await physics_frame
	assert(g.time==now)
	g.enter("market")
	assert(v.live.is_empty() and v.ghosts.is_empty())
	var target=g.mobs[0]
	target.hp=100
	target.guard=1
	g.harm(target,2,0,true,true,true)
	assert(v.live[0].row==v.BREAK and v.live[1].row==v.CRIT)
	g.combat.diving=true
	g.combat.land(g)
	assert(v.live.any(func(clip):return clip.row==v.SLAM))
	for i in 30:v.emit(g,v.CRIT,Vector2.ZERO,0.2,Vector2.ONE*64)
	assert(v.live.size()==v.LIMIT)
	g.time+=0.5
	v.tick(g)
	assert(v.live.is_empty())
	press(g,KEY_F4)
	reload_current_scene()
	await scene_changed
	assert(not current_scene.vfx.enabled)
	print("PASS charge, dash ghosts, perfect dodge, pause, reset, guard break, crit, slam, cap and fallback")
	quit()
