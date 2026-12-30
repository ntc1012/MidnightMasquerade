extends SceneTree
func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	var r=g.relics
	var s=g.bonds
	b.handle(KEY_1)
	for i in s.LIST.size():
		var row=s.LIST[i]
		r.owned=[row[0]]
		g.cards.slots.fill(-1)
		assert(not s.on(g,i))
		if row[1]>=0:
			assert(s.preview(g,0,row[1]).contains("+"+row[3]))
			g.cards.slots[0]=row[1]
			assert(s.preview(g,0,-1).contains("-"+row[3]))
		else:
			assert(s.preview(g,-1,-1,row[2]).contains("+"+row[3]))
			r.owned.append(row[2])
		assert(s.on(g,i))
	g.cards.slots=[0,1,6,7]
	r.owned=[r.SPARK,r.FLASK,r.LANTERN,r.HAMMER]
	g.cards.energy=0
	g.hp=3
	g.enter("market")
	assert(g.cards.energy==40)
	for i in 4:r.kill(g)
	assert(g.hp==13 and g.cards.energy==100)
	var m=g.mobs[0]
	m.guard=1
	m.hp=100
	g.harm(m,1,0,false)
	assert(m.slow_until>g.time)
	r.owned=[r.GLASS,r.SHARD,r.FANG,r.TEA]
	g.cards.slots=[4,2,-1,-1]
	g.hp=r.max_hp()
	m.maxhp=300
	assert(r.direct(g,m,4,1,true,-1)==7)
	g.inv=0
	g.skill_cd=3
	g.combat.brace(g)
	g.damage(false,1)
	assert(g.skill_cd==2)
	b.handle(KEY_B)
	b.handle(KEY_TAB)
	assert(b.panel=="bonds")
	b.handle(KEY_D)
	await process_frame
	assert(s.page==1)
	b.handle(KEY_ESCAPE)
	assert(b.panel=="")
	print("PASS twenty-four bond recipes, previews, cooldown, damage, healing and pages")
	quit()
