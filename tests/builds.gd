extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	var r=g.relics
	b.handle(KEY_1)
	b.gain(30)
	var banned=b.choices[1]
	b.handle(KEY_X)
	assert(b.bans==0 and banned not in b.choices)
	var last=b.choices
	b.handle(KEY_Q)
	assert(b.rerolls==1)
	for c in b.choices:assert(c not in last and c!=banned)
	for i in 100:assert(banned not in g.cards.deal(b.rng))
	b.handle(KEY_1)
	g.cards.slots=[-1,5,0,1]
	g.cards.reserve=2
	g.cards.energy=0
	g.enter("market")
	assert(g.cards.shields==2 and g.cards.energy==20 and g.cards.reserve==0)
	g.cards.slots=[-1,-1,0,1]
	r.owned=[r.HORIZON,r.WICK,r.REWIND,r.CHIME]
	assert(r.max_hp()==97 and r.ult_cost()==70)
	var m=g.mobs.front()
	m.hp=100
	m.a.position.x=700
	g.cards.cast(g,false)
	assert(g.skill_cd==6 and m.hp==93 and not r.echoes.is_empty())
	g.time+=0.4
	r.tick(g,0.4)
	assert(m.hp==89 and g.report.sources[5]>=4)
	g.cards.energy=70
	g.cards.cast(g,true)
	assert(g.skill_cd==0 and g.cards.energy<70)
	assert(g.report.sources[3]>0 and g.report.sources[2]>0)
	assert(g.report.sources.reduce(func(a,v):return a+v,0)==g.report.damage)
	for id in 28:
		var pair=g.reactions.PAIRS[id]
		g.report.fires[id]=2
		g.cards.energy=0
		g.lock=1
		g.skill_cd=3
		var tag=g.reactions.rank_note(id)
		if tag=="+1 damage":
			g.cards.slots=[pair[0],-1,pair[1],-1]
			g.reactions.reset()
			m.erase("marks")
			m.erase("black_end")
			m.pair_cd={}
			m.maxhp=100
			m.hp=12 if id==g.reactions.DEATHFROST else 100
			if pair[0]==6:g.reactions.poison(g,m)
			else:g.reactions.mark(g,m,pair[0])
			var extra=g.reactions.direct(g,m,2)
			assert(extra.x>=1)
		else:
			g.reactions.begin(g,id,m.a.position,pair)
			if tag=="Dash -0.35s":assert(g.lock<1)
			if tag=="K -0.45s":assert(g.skill_cd<3)
			if tag=="+6 energy":assert(g.cards.energy>=6)
		assert(g.report.fires[id]==3,str(id))
	print("PASS draft controls, four relics, damage totals and all 28 rank bonuses")
	quit()
