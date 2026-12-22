extends SceneTree

func _initialize():run.call_deferred()

func room(g):
	g.enter("market")
	g.skill_cd=0
	var m=g.mobs[0]
	m.hp=999
	m.guard=90
	m.trait=-1
	m.a.position=g.hero.position+Vector2(50,-25)
	for i in range(1,g.mobs.size()):g.mobs[i].a.position.x=740
	return m

func cast(g,el,ult):
	g.cards.slots=[-1,-1,el,el]
	var m=room(g)
	g.cards.energy=100
	g.cards.cast(g,ult)
	var fx=g.vfx.magic
	if fx.enabled:
		for base in [fx.CAST,fx.PULSE,fx.ULTIMATE if ult else fx.SKILL]:
			assert(fx.live.any(func(c):return c.row==base+el))
	else:assert(fx.live.is_empty())
	return [m.hp,m.guard,g.skill_cd,g.cards.energy]

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var fx=g.vfx.magic
	assert(fx.enabled)
	for i in fx.ROWS.size():
		var image=fx.sheets[i].get_image()
		for row in fx.ROWS[i]:
			for col in fx.FRAMES:
				var cell=image.get_region(Rect2i(col*fx.CELL,row*fx.CELL,fx.CELL,fx.CELL))
				assert(cell.get_used_rect().has_area())
	print("PASS 760 non-empty magic frames")
	for el in 8:
		g.cards.slots=[el,-1,-1,-1]
		var m=room(g)
		g.cards.strikes=2
		g.harm(m,1,0,false,false,true)
		assert(fx.live.front().row==el)
		fx.passive(g,el,g.hero.position)
		assert(fx.live.back().row==fx.PASSIVE+el)
		for ult in [false,true]:
			var result=cast(g,el,ult)
			g.vfx.toggle(g)
			assert(fx.live.is_empty() and not fx.enabled)
			assert(result==cast(g,el,ult))
			g.vfx.toggle(g)
		await process_frame
	print("PASS all eight card sets and Classic cast parity")
	var r=g.reactions
	room(g)
	for id in r.PAIRS.size():
		r.begin(g,id,g.hero.position,r.PAIRS[id])
		assert(fx.live.back().row==fx.PAIR+id)
	assert(fx.live.size()==fx.LIMIT)
	g.time+=1
	g.vfx.tick(g)
	assert(fx.live.is_empty())
	fx.passive(g,1,g.hero.position)
	room(g)
	assert(fx.live.is_empty())
	fx.sheets.pop_back()
	fx.switch(true)
	assert(not fx.enabled)
	print("PASS 28 reaction rows, limit, expiry, room reset and missing sheet fallback")
	quit()
