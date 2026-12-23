extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	b.depth=4
	b.index=2
	b.visit()
	assert(b.node().kind=="treasure")
	g.hero.position=g.relics.CHEST
	b.handle(KEY_X)
	b.handle(KEY_E)
	assert(g.mobs.size()==1 and g.relics.opening<0)
	var m=g.mobs.front()
	assert(m.champion==2)
	g.enemies.prepare(g,m,Vector2.LEFT)
	await process_frame
	g.enemies.launch(g,m)
	assert(g.champions.echo_time>g.time)
	g.defeat(m)
	assert(b.panel=="relic" and b.purse>=15)
	for id in g.relics.offers:assert(g.relics.RANK[id]>=2)
	b.depth=3
	b.index=0
	b.visit()
	m=g.mobs.back()
	m.a.position.x=26
	m.dir=-1
	g.enemies.prepare(g,m,Vector2.LEFT)
	g.enemies.launch(g,m)
	g.enemies.tick(g,m,0.05)
	assert(m.state==3 and m.wait>1)
	b.depth=7
	b.visit()
	m=g.mobs.back()
	m.sigil=180
	g.champions.summon(g,m)
	m.hp=30
	m.beat=0
	g.enemies.prepare(g,m,Vector2.LEFT)
	g.enemies.launch(g,m)
	assert(m.hp==35 and g.champions.curse_end>g.time)
	print("PASS optional duel, reward, wall stun and sacrifice")
	quit()
