extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	g.book.depth=1
	g.enter("canal")
	g.spawn_enemy(0,156)
	var m=g.mobs.back()
	assert(m.skin=="crab")
	g.mobs[0].state=1
	g.mobs[1].state=2
	assert(not g.enemies.available(g,m))
	m.trait=3
	m.hp=1
	g.enemies.blood(g)
	assert(m.hp==3)
	m.trait=4
	g.defeat(m)
	assert(g.enemies.blasts.size()==1)
	g.enter("court")
	g.spawn_enemy(2,180)
	assert(g.enemies.blasts.is_empty() and g.mobs.back().skin=="hand")
	print("PASS attack cap, crab, hand, vampirism and explosive reset")
	quit()
