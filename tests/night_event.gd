extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	var seen={}
	for seed_id in 150:
		var graph=g.Routes.graph(seed_id)
		var picks=[]
		for d in [2,4,6]:
			var node=graph[d][0]
			assert(node.kind=="event" and node.event not in picks)
			picks.append(node.event)
			seen[node.event]=true
	assert(seen.size()==6)
	b.depth=2
	b.index=0
	var ev=b.event
	for id in 6:
		b.node().event=id
		g.hp=80
		b.purse=30
		b.xp=0
		b.level=1
		b.pending=0
		g.cards.slots=[2,-1,-1,-1]
		b.visit()
		assert(b.panel=="event" and g.mobs.is_empty())
		await process_frame
		if id==ev.ALTAR:
			g.hp=1
			b.handle(KEY_1)
			assert(ev.result=="" and g.hp==1)
			g.hp=80
		b.handle(KEY_1)
		assert(ev.result!="")
		match id:
			ev.ALTAR:assert(g.hp==70 and g.relics.RANK[g.relics.owned.back()]>=1)
			ev.SMITH:assert(b.purse==22 and b.bonus==1)
			ev.DICE:assert(b.purse in [25,35])
			ev.SHRINE:assert(g.cards.slots[0]!=2)
			ev.DEALER:assert(g.relics.owned.back() in g.relics.CURSED and b.purse==22)
			ev.REST:assert(g.hp==g.relics.max_hp())
		var before=[b.purse,g.hp,b.bonus,b.magic,g.relics.owned.size()]
		b.handle(KEY_2)
		assert(before==[b.purse,g.hp,b.bonus,b.magic,g.relics.owned.size()])
		b.handle(KEY_ENTER)
		assert(b.panel in ["route","level"] and b.xp+(b.level-1)*30==ev.reward)
	print("PASS seeded events, six effects, lethal payment refused, single choice and XP")
	quit()
