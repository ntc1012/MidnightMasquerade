extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var a=g.ascent
	var b=g.book
	b.handle(KEY_P)
	b.handle(KEY_D)
	assert(a.selected==0)
	assert(a.day_seed("2026-10-09")==a.day_seed("2026-10-09") and a.day_seed("2026-10-10")!=a.day_seed("2026-10-09"))
	b.handle(KEY_ESCAPE)
	b.handle(KEY_1)
	a.rank=10
	b.depth=1
	b.visit()
	assert(g.mobs.size()>=3 and g.mobs[0].elite and g.mobs[1].elite and g.arena.second.has_area())
	b.depth=11
	b.visit()
	var m=g.mobs[0]
	g.defeat(m)
	assert(m.hp==40 and not g.ended and m.true_form)
	g.hero.position.x=300
	g.update_boss(m,1.5)
	g.update_boss(m,1.0)
	assert(g.bolts.size()==4)
	g.defeat(m)
	assert(g.ended and a.flags&32 and a.limit==10)
	a.launch(g,true)
	await scene_changed
	g=current_scene
	assert(g.ascent.rank==0 and g.run_id==g.ascent.day_seed(g.ascent.date) and g.ascent.limit==10)
	print("PASS ascension unlock, hazards, final form, daily reload")
	quit()

