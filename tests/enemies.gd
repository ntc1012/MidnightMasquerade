extends SceneTree

func _initialize():run.call_deferred()

func clear_room(g):
	for m in g.mobs:m.a.queue_free()
	g.mobs.clear()
	g.bolts.clear()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var ai=g.enemies
	g.inv=100
	g.book.handle(KEY_T)
	var clock=g.time
	for i in 5:await physics_frame
	assert(g.time==clock)
	g.book.handle(KEY_ESCAPE)
	var seen={}
	for zone in ai.ROSTER:
		clear_room(g)
		g.enter(zone)
		assert(g.mobs.size()==g.layout.foes.size())
		clear_room(g)
		for i in 3:g.spawn_enemy(i,140+i*8)
		g.spawn_enemy(0,180,true)
		for m in g.mobs:
			seen[m.profile[0]]=true
			m.dir=-1
			ai.prepare(g,m,g.hero.position-Vector2(0,29)-m.a.position)
			assert(m.state==1 and m.wait>=0.4)
			ai.tick(g,m,m.wait+0.01)
			assert(m.state==2 and m.beat==1)
			if m.mini:
				m.hp=int(m.maxhp/2)
				ai.prepare(g,m,Vector2.LEFT*100)
				assert(m.pattern==ai.SECOND[zone] and m.wind<m.profile[4])
				g.harm(m,1,0,false)
				assert(m.state==1)
				m.guard=2
				g.harm(m,1,0,true)
				assert(m.guard==0 and m.state==(3 if m.pattern in ["rush","axe","hook"] else 1))
		if zone in ["roofs","court"]:
			var ally=g.mobs[0]
			var helper=g.mobs[2 if zone=="roofs" else 1]
			ally.guard=1
			ally.hp-=2
			ai.prepare(g,helper,Vector2.LEFT*70)
			assert(helper.ally==ally.a)
			ai.launch(g,helper)
			if zone=="roofs":assert(ally.hp==ally.maxhp)
			else:assert(ally.guard==ally.cap)
	assert(seen.size()==20)
	print("PASS 15 foes, 5 mini-boss patterns and interrupts, healing, guard repair, guide pause")
	g.zone="market"
	var traits={}
	for seed_id in range(101,104):
		clear_room(g)
		g.run_id=seed_id
		for i in 4:g.spawn_enemy(0,155)
		var m=g.mobs[3]
		traits[m.trait]=true
		assert(m.cap==(6 if m.trait==1 else 4))
		ai.prepare(g,m,Vector2.LEFT*77)
		ai.launch(g,m)
		assert(g.bolts.size()==int(m.trait==2))
		ai.tick(g,m,0.2)
		assert(is_equal_approx(m.cd,0.7 if m.trait==0 else 1.15))
	assert(traits.size()==3)
	print("PASS Haste, Iron and Echo across three seeds")
	g.queue_free()
	for i in 5:await process_frame
	quit()
