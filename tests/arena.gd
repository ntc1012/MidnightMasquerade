extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	var a=g.arena
	b.handle(KEY_1)
	var forms=[]
	for z in g.Routes.ZONES:
		g.enter(z)
		assert(not g.layout.ledges in forms)
		forms.append(g.layout.ledges)
		var p=a.area.get_center()
		g.hero.position=Vector2(p.x,288)
		g.inv=0
		g.hp=100
		var m=g.mobs.front()
		m.a.position=Vector2(p.x,256)
		m.hp=40
		match z:
			"market","canal":
				a.touch(g,0 if z=="market" else 2,p,1)
				a.tick(g,0.1)
				assert(g.hp==90 and m.hp==38)
				a.touch(g,7 if z=="market" else 1,p,1)
				a.tick(g,1)
				assert(not a.active and m.hp==38)
			"roofs":
				a.touch(g,3,p,1)
				a.tick(g,0.1)
				assert(g.hero.velocity.y<0)
			"court":
				a.touch(g,5,p,1)
				var bolt=[p+Vector2(2,0),Vector2.RIGHT*123,2]
				a.reflect(g,bolt,p.x-2)
				assert(bolt[3] and bolt[1].x<0)
			"foundry":
				a.touch(g,2,p,1)
				a.tick(g,0.1)
				assert(g.hero.position.x<p.x)
				a.touch(g,1,p,1)
				a.tick(g,0.1)
				assert(not a.active)
		await process_frame
	b.depth=2
	b.index=0
	b.panel="route"
	g.cards.slots=[2,-1,-1,-1]
	b.handle(KEY_C)
	assert(b.wager and g.relics.debt==0)
	b.handle(KEY_1)
	assert(g.cards.evolved(0) and g.relics.max_hp()==85 and not b.wager)
	print("PASS arena geometry, hazards, elemental overrides and optional pact")
	quit()
