extends SceneTree
func _initialize():run.call_deferred()

func setup(g,count=1):
	g.book.panel=""
	g.book.cleared=false
	g.book.pending=0
	g.book.level=1
	g.book.xp=0
	g.book.purse=0
	g.kills=0
	g.report.fires.fill(0) # Each fixture exercises rank I independently.
	g.emo.active=-1
	g.emo.windows.fill(0.0)
	g.emo.banner=0
	g.enter("market")
	for m in g.mobs:m.a.queue_free()
	g.mobs.clear()
	for i in count:
		g.spawn_enemy(0,115+7*i)
		var m=g.mobs.back()
		m.hp=100
		m.guard=30
		m.cd=99
	g.cards.slots=[-1,-1,-1,-1]
	g.cards.strikes=0
	return g.mobs[0]

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var r=g.reactions
	var c=r.control
	for id in 3:
		for order in 2:
			var target=setup(g,6)
			var pair=r.PAIRS[id]
			g.cards.slots=[pair[order],-1,pair[1-order],-1]
			g.harm(target,1,0,false,false,true)
			g.harm(target,1,0,true,false,false,{"slot":2})
			assert(r.stats.fires[id]==1 and r.stats.targets==4)
			assert(g.mobs[4].hp==100 and g.mobs[5].hp==100)
			assert(not r.live(g,target,pair[0]) and not r.live(g,target,pair[1]))
			assert(is_equal_approx(g.frozen,(5 if id==2 else 7)/60.0))
			if id==2:assert(target.hp<=96)
			if id==2:assert(r.live(g,g.mobs[1],1) and g.mobs[1].inert[1]>g.time)
			if id==1:assert(target.guard==25 and g.mobs[1].guard==28)
	print("PASS both orders, four victims, one hit-stop, no recursion or repeated guard damage")
	var m=setup(g,3)
	g.cards.slots=[0,2,1,-1]
	g.strike()
	assert(r.passive_hits==1 and r.stats.fires.slice(0,3)==[0,0,0])
	g.cards.cast(g,false)
	assert(r.stats.fires.slice(0,3)==[1,0,0])
	r.mark(g,m,0)
	r.mark(g,m,2)
	assert(r.choose(g,m,[0])==-1)
	g.time+=1.3
	assert(r.choose(g,m,[0])==1)
	g.time+=2.0
	for el in 3:r.mark(g,m,el)
	assert(r.choose(g,m,[0])==1)
	r.ready.fill(0)
	m.pair_cd[1]=g.time+3
	m.marks.erase(1)
	assert(r.choose(g,m,[2])==-1)
	r.mark(g,m,1,true)
	assert(r.choose(g,m,[0])==-1)
	g.time+=1.05
	assert(r.choose(g,m,[0])==0)
	print("PASS swing counting, real K, global and per-target cooldowns, oldest ready and inert status")
	m=setup(g)
	g.cards.slots=[0,-1,-1,-1]
	g.harm(m,1,0,false,false,true)
	for i in 150:
		g.time+=1.0/60
		r.tick(g,1.0/60)
	assert(m.hp==96 and r.stats.burn_damage==2)
	m=setup(g)
	assert(c.apply(g,m,"freeze")==0)
	assert(c.apply(g,m,"stun")==0 and m.cc=="freeze")
	g.time+=0.46
	g.update_mobs(0.01)
	assert(m.cc=="" and m.exposed>g.time)
	c.apply(g,m,"lift")
	assert(m.cc=="")
	g.harm(m,1,0,false,false,true)
	assert(m.hp==98)
	g.harm(m,1,0,false,false,false,{"dot":true})
	assert(m.hp==97)
	g.time+=2.6
	c.apply(g,m,"pull",0,40)
	var start=m.a.position.x
	g.time+=0.075
	g.update_mobs(0.075)
	assert(m.a.position.x<start and m.cc=="pull")
	g.time+=0.08
	g.update_mobs(0.08)
	assert(m.cc=="")
	print("PASS burn, CC immunity, vulnerability excludes periodic damage, timed pull")
	m=setup(g)
	g.cards.slots=[2,-1,-1,1]
	g.harm(m,1,0,false,false,true)
	g.cards.energy=100
	g.cards.cast(g,true)
	assert(r.stats.fires.slice(0,3)==[0,0,1] and m.hp==85 and g.cards.energy==0)
	var sum=0
	for i in 10:sum+=r.scaled(3,1)
	assert(sum==27)
	print("PASS solo shard return on U and fractional damage carry")
	m=setup(g)
	g.cards.slots=[1,-1,1,-1]
	g.skill_cd=0
	g.cards.cast(g,false)
	assert(is_equal_approx(m.cc_span,0.75))
	g.book.panel="map"
	var paused=g.time
	for i in 6:await physics_frame
	assert(g.time==paused and m.cc=="freeze")
	g.book.panel=""
	g.time+=0.76
	g.update_mobs(0.01)
	g.harm(m,1,0,false,false,true)
	assert(m.hp==94 and m.cc=="")
	print("PASS evolved Frost, pause and immunity during follow-up")
	m=setup(g)
	m.mini=true
	assert(c.apply(g,m,"pull")==1)
	assert(c.apply(g,m,"pull")==0)
	c.apply(g,m,"freeze")
	assert(is_equal_approx(m.cc_span,0.225))
	r.mark(g,m,1)
	assert(is_equal_approx(c.speed(g,m),0.825))
	g.book.depth=11
	g.book.visit()
	m=g.mobs[0]
	g.cards.slots=[-1,-1,1,-1]
	g.harm(m,1,0,true,false,false,{"slot":2})
	assert(m.guard==3 and c.speed(g,m)==1 and m.get("cc","")=="")
	g.harm(m,1,0,true,false,false,{"slot":2})
	assert(m.guard==1)
	print("PASS mini resistance, boss guard conversion and shared throttle")
	g.book.depth=0
	m=setup(g,3)
	g.cards.slots=[0,-1,2,-1]
	for other in g.mobs:other.hp=2
	r.mark(g,m,0)
	g.harm(m,2,0,true,false,false,{"slot":2})
	assert(g.kills==3 and g.book.purse==9 and g.book.panel=="level" and g.book.cleared)
	var now=g.time
	for i in 5:await physics_frame
	assert(g.time==now)
	g.book.handle(KEY_1)
	assert(g.book.panel=="route")
	g.book.handle(KEY_1)
	assert(r.global_ready==0 and r.flashes.is_empty() and r.stats.targets==0)
	print("PASS exactly one reward per foe, level pause, room reset")
	quit()
