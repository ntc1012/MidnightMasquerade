extends SceneTree

func _initialize():run.call_deferred()

func frames(n):
	for i in n:await physics_frame

func jump(g):
	var e=InputEventKey.new()
	e.physical_keycode=KEY_SPACE
	e.pressed=true
	g._input(e)

func leave_edge(g):
	g.hero.position=Vector2(553,288)
	g.hero.velocity=Vector2.ZERO
	g.demo_axis=1
	await frames(4)
	assert(g.hero.is_on_floor())
	for i in 20:
		await physics_frame
		if not g.hero.is_on_floor():break
	g.demo_axis=0
	assert(not g.hero.is_on_floor() and g.grace==g.COYOTE_TIME)

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	for m in g.mobs:
		m.home=1650
		m.a.position.x=1650
		m.cd=100
	var target=g.mobs[0]
	target.hp=100
	target.guard=10
	await leave_edge(g)
	await frames(6)
	var before=g.time
	var pos=g.hero.position
	var grace=g.grace
	g.harm(target,1,0,false)
	assert(is_equal_approx(g.frozen,2.0/60))
	g.harm(target,2,0,true)
	g.harm(target,1,0,false)
	assert(is_equal_approx(g.frozen,4.0/60))
	jump(g)
	await frames(4)
	assert(g.time==before and g.hero.position==pos and g.grace==grace)
	assert(g.buffer==g.JUMP_BUFFER and g.frozen==0)
	await frames(1)
	assert(g.hero.velocity.y==-313 and g.air==1 and g.grace==0)
	jump(g)
	await frames(1)
	assert(g.air==0 and g.hero.velocity.y==-285)
	await leave_edge(g)
	await frames(9)
	jump(g)
	await frames(1)
	assert(g.air==0 and g.hero.velocity.y==-285)
	target.guard=1
	g.harm(target,1,0,false)
	assert(is_equal_approx(g.frozen,5.0/60))
	g.harm(target,200,0,true)
	assert(is_equal_approx(g.frozen,6.0/60))
	g.enter("court")
	assert(g.frozen==0 and g.grace==0 and g.buffer==0)
	print("PASS hit-stop tiers, non-stacking hits, buffered jump, coyote expiry and double jump")
	g.queue_free()
	await frames(4)
	quit()
