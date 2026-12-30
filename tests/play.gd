extends SceneTree
func _initialize():run.call_deferred()
func run():
	for weapon in 5:
		change_scene_to_file("res://main.tscn")
		await scene_changed
		var g=current_scene
		var b=g.book
		b.handle(KEY_1+weapon)
		var shops=0
		for step in 1000:
			assert(g.family()==weapon)
			if g.ended:break
			if b.panel in ["level","mastery"]:b.handle(KEY_1)
			elif b.panel=="passage":b.handle(KEY_1)
			elif b.panel=="relic":b.handle(KEY_1)
			elif b.panel=="event":b.handle(KEY_ENTER)
			elif b.panel=="shop":
				shops+=1
				b.handle(KEY_2)
				b.handle(KEY_ENTER)
			elif b.panel=="replace":b.handle(KEY_1)
			elif b.panel=="route":
				assert(not g.archive.read_save(g).is_empty())
				var target=0
				for i in b.exits().size():
					var room=b.exits()[i]
					if room.kind=="shop" and weapon==0:target=i
					if room.reward=="xp" and weapon!=0:target=i
				b.handle(KEY_1+target)
			elif g.arena.paths.trial=="survive":
				# This simulator resolves the clock separately from strike-based rooms.
				g.arena.paths.step(g,0.25)
			else:
				var m=g.mobs.front()
				g.hero.position=m.a.position+Vector2(-32,26)
				g.face=1
				g.combo=step%3
				g.strike()
				if weapon==3:g.combat.advance_arrows(g,0.07)
			g.emo.banner=0
			await physics_frame
		assert(g.ended and g.hp>0 and b.history.size()==12 and b.level in [5,6,7,8,9])
		assert(shops==(2 if weapon==0 else 0))
		print("PASS encounter simulation weapon ",weapon," level ",b.level," kills ",g.kills," shops ",shops)
	quit()
