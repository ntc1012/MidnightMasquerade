extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var t=g.technique
	g.combat.counter=true
	t.begin(g)
	g.combat.counter=false
	t.begin(g)
	assert(t.follow and t.stacks==0)
	g.gear=2
	for i in 6:t.contact(g)
	g.duration=1
	t.begin(g)
	assert(is_equal_approx(g.duration,0.82))
	g.gear=3
	g.combat.holding=true
	g.combat.charge=0.63
	g.combat.release(g)
	assert(t.perfect and g.combat.charged)
	g.strike()
	assert(g.combat.arrows[0].pierce)
	g.enter("market")
	g.gear=4
	var m=g.mobs.front()
	m.a.position=Vector2(750,256)
	m.hp=100
	m.guard=50
	g.hero.position=Vector2(730,288)
	g.combo=2
	g.strike()
	assert(m.hp==100-g.book.ATK[4][2]-3)
	g.gear=1
	var hp=m.hp
	for i in 3:t.contact(g)
	assert(m.hp==hp-2)
	print("PASS five weapon techniques")
	quit()
