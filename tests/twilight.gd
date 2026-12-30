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
	g.cards.slots=g.reactions.PAIRS[id]+[-1,-1]
	g.enter("market")
	for m in g.mobs:m.a.queue_free()
	g.mobs.clear()
	for i in count:
		g.spawn_enemy(0,130+i*10)
		var m=g.mobs.back()
		m.hp=100
		m.maxhp=100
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
	for id in [r.BLACKFLAME,r.DEATHFROST,r.SHADOW_BOLT,r.ABYSS,r.ALCHEMY,r.BLESSED]:
		for order in 2:
			var target=room(g,id,2)
			if id==r.DEATHFROST:target.hp=16
			trigger(g,target,id,order)
			if id==r.DEATHFROST:assert(target not in g.mobs)
	print("PASS six mark pairs in both orders and execute")
	var m=room(g,r.BLACKFLAME)
	trigger(g,m,r.BLACKFLAME)
	var before=m.hp
	advance(g,185)
	assert(m.hp==before-9 and not r.live(g,m,0))
	m=room(g,r.PHOENIX,2)
	g.hp=1
	m.hp=1
	g.harm(m,1,0,false,false,true)
	assert(r.stats.fires[r.PHOENIX]==1)
	g.hero.position.x=130
	advance(g,30)
	assert(g.hp==11 and not r.fields.active.is_empty())
	advance(g,160)
	assert(g.hp==11 and r.fields.active.is_empty())
	assert(r.twilight.heal(g,r.PHOENIX) and not r.twilight.heal(g,r.PHOENIX))
	assert(r.twilight.heal(g,r.BLESSED) and not r.twilight.heal(g,r.ECLIPSE))
	m=room(g,r.DEATHFROST)
	m.mini=true
	m.hp=20
	r.mark(g,m,4)
	g.harm(m,1,0,false,false,true)
	assert(m.hp==19)
	g.harm(m,4,0,false,false,true)
	assert(m.hp==12)
	m=room(g,r.DEATHFROST)
	m.hp=10
	m.boss=true
	r.mark(g,m,4)
	g.harm(m,1,0,false,false,true)
	assert(r.stats.fires[r.DEATHFROST]==0 and m.hp>0)
	print("PASS blackflame ticks, bloom, room healing cap and elite execute rules")
	m=room(g,r.AEGIS,5)
	g.hero.position.x=130
	r.twilight.sync(g)
	assert(r.twilight.wards==[r.AEGIS])
	g.inv=0
	g.damage()
	assert(m.hp==98 and m.cc=="freeze" and g.mobs[4].hp==100)
	g.time+=7.99
	r.twilight.sync(g)
	assert(r.twilight.wards.is_empty())
	g.time+=0.02
	r.twilight.sync(g)
	assert(r.twilight.wards.size()==1)
	r.twilight.absorb(g)
	g.time+=9
	r.twilight.sync(g)
	assert(r.twilight.wards.is_empty())
	m=room(g,r.SHADOW_BOLT)
	trigger(g,m,r.SHADOW_BOLT)
	g.harm(m,6,0,false,false,true)
	before=m.hp
	advance(g,11)
	assert(m.hp==before)
	advance(g,1)
	assert(m.hp==before-3)
	m=room(g,r.JUDGMENT,2)
	var other=g.mobs.back()
	other.mini=true
	for i in 5:g.harm(m,1,0,false,false,false,{"slot":0})
	advance(g,1)
	assert(other.hp==95 and other.guard==97 and r.live(g,other,5))
	assert(r.twilight.hits==0)
	print("PASS frost ward regeneration and cap, echo delay, judgment targeting")
	m=room(g,r.GALE)
	g.hero.position.x=130
	r.twilight.dash_start(g)
	assert(r.twilight.shades.is_empty())
	r.twilight.dash_end(g)
	advance(g,38)
	assert(m.hp<100 and r.twilight.shades.is_empty())
	m=room(g,r.SKY)
	assert(r.twilight.can_jump(g))
	r.twilight.wing=true
	assert(not r.twilight.can_jump(g))
	g.hero.position.x=130
	r.twilight.land(g)
	r.twilight.land(g)
	assert(m.hp==97 and r.twilight.can_jump(g))
	m=room(g,r.ECLIPSE)
	g.hp=2
	r.twilight.sync(g)
	g.harm(m,1,0,false,false,true)
	assert(m.hp==98)
	g.time+=6
	r.twilight.sync(g)
	assert(g.hp==12 and r.twilight.light and r.twilight.wards.size()==1)
	g.harm(m,1,0,false,false,true)
	assert(m.hp==97)
	g.time+=6
	r.twilight.sync(g)
	assert(not r.twilight.light)
	print("PASS dash end, one landing wave and eclipse phases")
	m=room(g,r.PLAGUE,2)
	m.hp=1
	other=g.mobs.back()
	r.poison(g,m)
	advance(g,62)
	assert(r.twilight.shades.size()==1)
	advance(g,50)
	assert(other.hp==99)
	advance(g,320)
	assert(r.twilight.shades.is_empty())
	m=room(g,r.ABYSS,5)
	trigger(g,m,r.ABYSS)
	assert(m.cc=="pull")
	g.harm(m,18,0,false)
	before=m.hp
	advance(g,91)
	assert(m.hp==before-6 and g.mobs[1].hp==94 and g.mobs[4].hp==100)
	m=room(g,r.ALCHEMY)
	g.hp=1
	g.cards.energy=0
	r.poison(g,m,false,3)
	g.harm(m,1,0,false,false,false,{"slot":0})
	assert(g.cards.energy==15 and g.hp==11 and m.venom==0)
	m=room(g,r.BLESSED)
	g.hp=1
	g.hero.position.x=130
	trigger(g,m,r.BLESSED)
	before=m.hp
	advance(g,181)
	assert(g.hp==11 and m.hp==before-4)
	r.reset()
	assert(r.twilight.healed==0 and r.twilight.shades.is_empty())
	print("PASS poison summon, abyss budget, alchemy and four tide pulses")
	m=room(g,r.AEGIS,5)
	g.hero.position.x=130
	g.inv=0
	for foe in g.mobs:foe.hp=1
	m.state=2
	m.pattern="jab"
	m.speed=1
	m.wait=0.2
	g.update_mobs(1.0/60)
	assert(g.mobs.size()==1 and g.mobs.front().cd<100)
	m=room(g,r.GALE)
	g.cards.slots=[2,3,4,-1]
	r.twilight.dash_start(g)
	r.twilight.dash_end(g)
	g.time+=6
	r.twilight.dash_start(g)
	r.twilight.dash_end(g)
	assert(r.stats.fires[r.STEP]==1 and r.stats.fires[r.GALE]==1)
	m=room(g,r.SKY)
	g.frozen=0
	g.hero.position.y=140
	g.air=0
	g.buffer=0.1
	g._physics_process(1.0/60)
	assert(r.twilight.wing and g.hero.velocity.y==-228)
	g.book.panel="route"
	var now=g.time
	g._physics_process(1.0)
	assert(g.time==now and r.twilight.wing)
	g.book.panel=""
	print("PASS lethal ward during AI, alternating dash reactions, third jump and pause")
	quit()
