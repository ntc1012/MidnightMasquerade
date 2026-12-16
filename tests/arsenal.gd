extends SceneTree

func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var c=g.combat
	var b=g.book
	b.handle(KEY_6)
	assert(b.panel=="weapon")
	b.handle(KEY_4)
	b.handle(KEY_5)
	assert(g.gear==3 and b.panel=="")
	if "local-combat" in OS.get_cmdline_user_args():
		assert(g.visual.hands and g.visual.bow)
		for sheet in g.stage.steel:assert(sheet.get_size()==Vector2(192,160))
		for w in 5:
			g.gear=w
			for aerial in [true,false]:
				c.aerial=aerial
				for combo in 3:
					g.combo=combo
					for step in 15:
						g.visual.display(g,5,step)
						assert(g.actor.frame<g.actor.hframes*g.actor.vframes)
						if w<3:
							assert(not g.visual.action and g.actor.texture==g.visual.blades.sheet(g,g.visual.texture,w))
							if step==5:assert(g.actor.frame in g.visual.blades.ARC)
						else:
							assert(g.visual.action and g.actor.texture==(g.visual.bow if w==3 else g.visual.hands))
							if w==3 and step==5:assert(g.actor.frame==(13 if aerial else 7))
			g.visual.display(g,0,0)
			if w<3:assert(g.actor.frame in [38,39,40,41])
			if w==3:assert(g.actor.frame==0 and g.actor.texture==g.visual.bow)
			if w==4:assert(g.actor.texture==g.visual.texture)
		print("PASS three blade sheets and all Adventurer combat poses")
	g.gear=3
	g.combo=0
	var near=g.mobs[1]
	var far=g.mobs[0]
	for m in [near,far]:
		m.a.position=g.hero.position+Vector2(110 if is_same(m,near) else 180,-15)
		m.hp=100
		m.guard=20
	g.strike()
	assert(near.hp==100 and c.arrows.size()==1)
	var start=c.arrows[0].at
	b.gain(30)
	for i in 5:await physics_frame
	assert(c.arrows[0].at==start)
	b.handle(KEY_1)
	g.cards.slots=[-1,-1,-1,-1]
	g.face=-1
	c.advance_arrows(g,0.4)
	assert(near.hp==98 and far.hp==100 and c.arrows.is_empty())
	g.face=1
	g.combo=2
	g.strike()
	c.advance_arrows(g,0.34)
	c.advance_arrows(g,0.1)
	assert(near.hp==94 and far.hp==96)
	c.advance_arrows(g,0.5)
	assert(c.arrows.is_empty())
	c.charged=true
	g.strike()
	assert(c.arrows[0].pierce)
	c.reset()
	assert(c.arrows.is_empty())
	print("PASS arrow pause, travel direction, nearest target, piercing, range and reset")
	near.a.position=g.hero.position+Vector2(40,-15)
	g.gear=2
	g.cards.energy=0
	g.strike()
	assert(near.hp==91 and g.cards.energy==18)
	near.guard=0
	near.immune=1
	g.gear=4
	var x=near.a.position.x
	g.strike()
	assert(near.hp==86 and near.a.position.x==x+55)
	print("PASS twin blade double contact and unguarded kick")
	quit()
