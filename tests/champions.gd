extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	for d in [3,7]:
		b.depth=d
		b.index=0
		b.visit()
		var m=g.mobs.back()
		assert(m.has("champion"))
		g.inv=100
		g.reactions.control.apply(g,m,"freeze")
		assert(m.get("cc","")=="")
		for action in g.champions.MOVES[m.champion]:
			g.enemies.prepare(g,m,Vector2.LEFT*100)
			assert(m.pattern==action and m.wait>=0.5)
			await process_frame
			g.enemies.launch(g,m)
			if action=="summon":
				assert(g.mobs.back().thrall)
				g.champions.summon(g,m)
				assert(g.mobs.filter(func(x):return x.get("thrall",false)).size()==1)
		m.hp=10
		m.beat=0
		g.enemies.prepare(g,m,Vector2.LEFT*100)
		assert(m.pattern in ["axe","hex"] and m.zones.size()==(1 if d==3 else 2))
		g.defeat(m)
		assert(not g.ended and not g.mobs.any(func(x):return x.get("thrall",false)))
	b.depth=11
	b.visit()
	var boss=g.mobs.front()
	boss.hp=35
	boss.beat=3
	boss.cd=0
	g.hero.position.x=280
	g.update_boss(boss,0.01)
	assert(boss.reprise)
	g.update_boss(boss,1.1)
	assert(g.bolts.size()==2 and g.bolts[0][1].x*g.bolts[1][1].x<0)
	print("PASS boss rotations, summoning cap, control resistance and crossfire")
	quit()
