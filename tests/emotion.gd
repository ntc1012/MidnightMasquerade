extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var e=g.emo
	e.known.clear()
	for i in 3:
		e.event(g,i)
		assert(e.windows[i]>0 and e.active<0)
		e.tick(g,8.1)
		e.event(g,i)
		assert(e.active<0)
		e.event(g,i)
		assert(e.active==i and e.full and e.banner>1 and g.actor.self_modulate!=Color.WHITE)
		var clock=g.time
		for j in 4:await physics_frame
		assert(g.time==clock)
		e.banner=0
		if i==0:
			g.inv=0
			g.damage()
			assert(g.hp==80)
		if i==1:
			g.hurt=0
			g.queued=1
			g.try_attack()
			assert(g.duration<0.2)
		if i==2:
			g.skill_cd=4
			g.frozen=0
			g._physics_process(0.1)
			assert(is_equal_approx(g.skill_cd,3.8))
		e.tick(g,10)
		assert(e.active==-1 and g.actor.self_modulate==Color.WHITE)
		e.event(g,i)
		e.event(g,i)
		assert(not e.full and e.banner<1)
		e.banner=0
		e.tick(g,10)
	print("PASS three hints, costume changes, costs, full and repeat cut-ins")
	quit()
