extends SceneTree
func _initialize():run.call_deferred()

func key(k,pressed=true):
	var event=InputEventKey.new()
	event.physical_keycode=k
	event.pressed=pressed
	current_scene._input(event)

func wait_frames(n):
	for i in n:await physics_frame

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	key(KEY_1)
	var c=g.combat
	for m in g.mobs:
		m.a.position.x=1500
		m.home=1500
		m.cd=100
	var target=g.mobs[0]
	target.hp=100
	target.guard=100
	await wait_frames(6)
	key(KEY_L)
	await wait_frames(46)
	assert(c.holding and c.charge==c.CHARGE_TIME)
	target.home=125
	target.a.position=Vector2(125,256)
	key(KEY_L,false)
	assert(c.charged)
	await wait_frames(11)
	assert(target.hp==95 and c.bursts.back()[3])
	key(KEY_SHIFT)
	assert(not c.charged and g.swing==0)
	target.home=1500
	target.a.position.x=1500
	await wait_frames(38)
	key(KEY_L)
	key(KEY_L,false)
	assert(g.swing>0 and not c.charged)
	key(KEY_SHIFT)
	assert(g.swing==0)
	await wait_frames(38)
	key(KEY_L)
	key(KEY_TAB)
	key(KEY_L,false)
	key(KEY_TAB)
	assert(not c.holding and g.swing==0)
	print("PASS full charge, early release, critical damage, dodge and menu cancellation")
	g.hero.position.x=78
	key(KEY_SPACE)
	await wait_frames(8)
	for i in 3:
		key(KEY_J)

		assert(c.aerial and g.combo==i and c.air_hits==i+1)
		if i<2:await wait_frames(19)
	target.a.position=Vector2(g.hero.position.x-35,256)
	target.home=target.a.position.x
	var hp=target.hp
	key(KEY_DOWN)
	assert(c.diving and g.swing==0)
	await wait_frames(16)

	assert(not c.diving and c.air_hits==0 and target.hp==hp-3 and c.shock>0)
	print("PASS airborne chain and rear slam, single impact")
	target.a.position.x=1500
	target.home=1500
	await wait_frames(8)
	key(KEY_X)
	assert(g.family()==0)
	key(KEY_N)
	await scene_changed
	g=current_scene
	c=g.combat
	key(KEY_2)
	await wait_frames(8)
	assert(g.family()==1)
	key(KEY_SPACE)
	await wait_frames(9)
	for i in 3:
		key(KEY_J)
		assert(c.aerial and c.air_hits==i+1)
		if i<2:await wait_frames(27)
	print("PASS greatsword aerial chain")
	for w in 8:
		assert(g.sounds["ring%d"%w].data.size()>0)
		assert(absf(c.angle(w,c.TIMING[w],0))<0.3)
	g.hp=1
	g.inv=0
	g.damage()
	await wait_frames(35)
	assert(g.ended and c.death==1.0)
	print("PASS eight contact poses, generated audio and defeat sequence")
	g.queue_free()
	await wait_frames(4)
	quit()
