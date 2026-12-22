extends SceneTree
func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var path=g.mastery
	for id in 10:
		g.gear=int(id/2)
		g.enter("market")
		path.branch=-1
		g.book.panel="mastery"
		var before=g.time
		await physics_frame
		assert(g.time==before)
		g.book.handle(KEY_1+id%2)
		assert(path.branch==id and g.book.panel=="")
		g.combo=0
		g.inv=0
		g.hero.position=Vector2(210,288)
		var m=g.mobs.front()
		m.a.position=Vector2(245,256)
		m.hp=100
		m.guard=30
		for other in g.mobs:
			if other!=m:other.a.position.x=775
		match id:
			path.FLURRY:
				g.queued=0.18
				g.try_attack()
				assert(g.duration<0.25)
			path.RIPOSTE:
				g.combat.brace(g)
				assert(g.combat.parry>0.19)
				g.damage(false,1)
				g.queued=0.18
				g.try_attack()
				g.strike()
				assert(m.hp==93)
			path.SUNDER:
				g.strike()
				assert(m.guard==26)
			path.QUAKE:
				m.a.position.x=410
				g.combo=2
				g.strike()
				assert(m.hp==97)
			path.KEEN:
				for n in 3:g.strike()
				assert(m.hp==94)
			path.BLEED:
				g.strike()
				for n in 3:
					g.time+=0.51
					path.tick(g)
				assert(m.hp==96 and m.bleed==0)
			path.PIERCE:
				g.strike()
				assert(g.combat.arrows.front().pierce)
			path.FAN:
				g.strike()
				assert(g.combat.arrows.size()==3)
				g.combat.advance_arrows(g,0.12)
				assert(m.hp==98)
			path.FLOW:
				g.strike()
				g.strike()
				assert(m.hp==97)
			path.RISE:
				g.combo=2
				g.strike()
				assert(m.cc=="lift" and m.exposed>g.time)
	print("PASS all 10 weapon paths, time freeze and fan hit cap")
	quit()
