extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	for d in [8,9,10]:
		for i in 2:
			b.depth=d
			b.index=i
			b.visit()
			assert(b.panel=="passage")
			var kind=b.node().kind
			b.handle(KEY_1)
			var count=0
			while not g.mobs.is_empty():
				g.defeat(g.mobs.front())
				count+=1
				while b.panel in ["level","mastery"]:b.handle(KEY_1)
			assert(count=={"curse":5,"arena":6,"mimic":1}.get(kind,0))
			if kind in ["curse","mimic"]:
				assert(b.panel=="relic")
				if kind=="curse":
					for id in g.relics.offers:assert(g.relics.RANK[id]>=2)
				b.handle(KEY_1)
			assert(b.panel=="route")
			b.handle(KEY_TAB)
			assert(b.panel=="forecast")
			b.handle(KEY_TAB)
	assert(b.bonus>=4)
	b.depth=8
	b.index=1
	b.visit()
	b.handle(KEY_1)
	g.inv=0
	g.damage(true)
	assert(b.passage.cursed and not b.passage.trial)
	while not g.mobs.is_empty():
		g.defeat(g.mobs.front())
		while b.panel in ["level","mastery"]:b.handle(KEY_1)
	assert(b.panel=="route")
	b.depth=10
	b.index=0
	b.visit()
	b.handle(KEY_2)
	assert(not b.passage.cursed)
	print("PASS six passages and forecast")
	quit()
