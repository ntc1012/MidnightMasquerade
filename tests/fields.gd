extends SceneTree

func _initialize():run.call_deferred()

func room(g,id,count=1):
	g.book.panel=""
	g.book.cleared=false
	g.book.pending=0
	g.book.xp=0
	g.report.fires.fill(0) # Reset run progression between independent reaction fixtures.
	g.book.level=10
	g.emo.active=-1
	g.emo.banner=0
	g.emo.windows.fill(0)
	g.enter("market")
	for m in g.mobs:m.a.queue_free()
	g.mobs.clear()
	for i in count:
		g.spawn_enemy(0,130+i*10)
		var m=g.mobs.back()
		m.hp=100
		m.guard=99
		m.cd=100
		m.trait=-1
		m.a.position=Vector2(130+i*10,256)
	g.cards.slots=g.reactions.PAIRS[id]+[-1,-1]
	g.cards.strikes=0
	return g.mobs.front()

func advance(g,frames):
	for i in frames:
		g.time+=1.0/60
		g.reactions.tick(g,1.0/60)
		g.update_mobs(1.0/60)

func trigger(g,m,id,order=0):
	var r=g.reactions
	var pair=r.PAIRS[id]
	g.cards.slots=[pair[order],-1,pair[1-order],-1]
	g.harm(m,1,0,false,false,true)
	g.harm(m,1,0,false,false,false,{"slot":2})
	if id==r.NERVE:advance(g,60)
	assert(r.stats.fires[id]==1,r.NAMES[id])

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var r=g.reactions
	assert(r.PAIRS.size()==28 and r.NAMES.size()==28)
	for id in r.PAIRS.size():
		assert(r.links(r.PAIRS[id])==[id])
		assert(g.fx_ids.has(r.FX[id]))
		if id>=r.BLACKFLAME or id in [r.STEP,r.MIASMA]:continue
		for order in 2:
			var target=room(g,id)
			trigger(g,target,id,order)
			advance(g,255)
			assert(r.fields.active.is_empty())
	print("PASS 13 enemy reactions in both orders and field expiry")
	var m=room(g,r.STEP,6)
	g.hero.position=Vector2(140,288)
	var key=InputEventKey.new()
	key.pressed=true
	key.physical_keycode=KEY_SHIFT
	g._input(key)
	assert(r.stats.fires[r.STEP]==1)
	advance(g,29)
	assert(m.hp==100)
	advance(g,1)
	assert(m.hp==97 and r.stats.targets==4 and g.mobs[4].hp==100)
	assert(r.live(g,m,2) and m.inert[2]>g.time)
	m=room(g,r.MIASMA,2)
	var other=g.mobs[1]
	r.poison(g,m)
	m.hp=1
	g.harm(m,1,0,false)
	assert(r.stats.fires[r.MIASMA]==1)
	advance(g,60)
	assert(other.venom==1 and other.hp==99)
	other.hp=1
	advance(g,65)
	assert(r.stats.fires[r.MIASMA]==1)
	print("PASS dash echo, four targets, cloud on death and no recursion")
	m=room(g,r.FLARE,5)
	r.poison(g,m,false,3)
	g.harm(m,1,0,false,false,true)
	assert(m.hp==92 and m.venom==0 and g.mobs[2].venom==1 and not g.mobs[3].has("venom"))
	m=room(g,r.NUMB)
	r.poison(g,m)
	g.harm(m,1,0,false,false,true)
	assert(m.numb and m.venom==2)
	r.control.apply(g,m,"freeze",0.6)
	advance(g,30)
	assert(m.poison_left==3.0)
	advance(g,31)
	assert(m.hp==97 and m.poison_left>2.5)
	m=room(g,r.NERVE)
	trigger(g,m,r.NERVE)
	assert(m.cc=="stun" and m.hp==96)
	advance(g,25)
	assert(m.cc=="" and m.cc_ready>g.time)
	print("PASS toxic detonation, frozen poison and nerve tick")
	m=room(g,r.WHIRLPOOL,3)
	var second=g.mobs[1]
	second.mini=true
	var third=g.mobs[2]
	g.cards.slots=[3,-1,7,-1]
	r.mark(g,m,3)
	g.harm(m,1,0,false,false,false,{"slot":2})
	advance(g,1)
	assert(m.cc=="pull" and second.cc=="lift" and second.guard==98)
	advance(g,10)
	assert(m.cc=="lift" and third.cc=="lift")
	advance(g,23)
	assert(m.cc=="" and m.exposed>g.time and m.cc_ready>g.time)
	m=room(g,r.BLIZZARD)
	trigger(g,m,r.BLIZZARD)
	advance(g,94)
	assert(m.cc=="freeze")
	m=room(g,r.GLACIER,2)
	m.a.position.x=561
	g.mobs[1].a.position.x=680
	r.mark(g,m,7)
	g.harm(m,1,0,false,false,true)
	assert(m.cc=="freeze")
	g.harm(m,1,0,false,false,true)
	assert(m.hp==96 and m.cc=="")
	advance(g,30)
	assert(not g.mobs[1].has("cc"))
	print("PASS single whirlpool chain, mini resistance, blizzard and glacier floor cutoff")
	m=room(g,r.CONDUCTION,5)
	for foe in g.mobs:r.mark(g,foe,7)
	g.harm(m,1,0,false,false,true)
	assert(m.hp==96 and g.mobs[3].hp==98 and g.mobs[4].hp==100)
	m=room(g,r.BOG,2)
	trigger(g,m,r.BOG)
	advance(g,130)
	assert(g.mobs[1].venom==2 and r.control.speed(g,m)==0.65)
	var age=r.fields.active[0].age
	g.book.panel="map"
	for i in 5:await physics_frame
	assert(r.fields.active[0].age==age)
	m=room(g,r.STEAM)
	assert(r.fields.active.is_empty())
	trigger(g,m,r.STEAM)
	advance(g,61)
	assert(m.steam_until>g.time)
	m=room(g,r.FIREWHIRL,6)
	trigger(g,m,r.FIREWHIRL)
	advance(g,10)
	assert(r.stats.targets==4 and r.live(g,m,0) and m.exposed>g.time)
	assert(r.links([0,1,3,7]).size()==6)
	var total=0
	for i in 10:total+=r.scaled(3,2)
	assert(total==24)
	print("PASS conduction, bog, pause, room reset, steam, moving vortex and 80 percent scale")
	for id in [r.GLACIER,r.WHIRLPOOL]:
		m=room(g,id,3)
		g.cards.slots=[r.PAIRS[id][0],-1,7,-1]
		r.mark(g,m,g.cards.slots[0])
		g.skill_cd=0
		g.cards.cast(g,false)
		advance(g,12)
		for foe in g.mobs:
			assert(foe.cc==("freeze" if id==r.GLACIER else "lift"))
	print("PASS Tide K respects group control")
	g.book.depth=11
	g.book.visit()
	m=g.mobs.front()
	g.cards.slots=[3,-1,7,-1]
	r.mark(g,m,3)
	g.harm(m,1,0,true,false,false,{"slot":2})
	assert(r.stats.fires[r.WHIRLPOOL]==1 and m.guard==3 and not m.has("cc"))
	assert(not m.has("exposed") and r.control.speed(g,m)==1.0)
	g.time+=1.3
	g.cards.slots=[6,-1,2,-1]
	r.poison(g,m)
	r.mark(g,m,2)
	advance(g,60)
	assert(r.stats.fires[r.NERVE]==1 and not m.has("cc") and m.guard==3)
	print("PASS boss immunity, damage and guard conversion throttle")
	quit()
