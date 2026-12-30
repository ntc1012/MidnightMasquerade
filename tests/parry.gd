extends SceneTree

func _initialize():run.call_deferred()

func press(g,key):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	g._input(e)

func room(g,w):
	g.gear=w
	g.emo.active=-1
	g.emo.banner=0
	g.emo.windows.fill(0)
	g.enter("market")
	g.inv=0
	g.hero.position=Vector2(300,288)
	g.cards.slots=[-1,-1,-1,-1]
	for m in g.mobs:
		m.a.position.x=900
		m.cd=100
	var m=g.mobs.front()
	m.a.position=Vector2(410 if w==0 else 340,256)
	m.hp=100
	m.guard=20
	return m

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var c=g.combat
	for w in 5:
		var m=room(g,w)
		var hp=g.hp
		press(g,KEY_F)
		assert(c.parry>0)
		g.bolts.append([g.hero.position-Vector2(0,28),Vector2(-172,0),1.0])
		g.update_mobs(0.01)
		assert(g.bolts.is_empty() and g.hp==hp and c.reply==c.REPLY and c.parry==0)
		assert(g.frozen>0)
		g.lock=0.5
		press(g,KEY_J)
		assert(c.reply==0 and c.counter and g.combo==2 and g.duration==c.RIPOSTE_TIME[w])
		for i in 18:await physics_frame
		if w==3:
			assert(c.arrows.size()==1 and c.arrows[0].pierce and c.arrows[0].speed==880)
		if w==1:assert(m.guard==16)
		if w==2:assert(g.lock==0)
		if w==4:assert(m.hp==95)
		assert(m.hp<100)
	print("PASS five weapon counters, shot deflection and impact timing")
	for incoming in [-1,0]:
		room(g,0)
		var hp=g.hp
		press(g,KEY_F)
		g.damage(false,incoming)
		assert(g.hp==hp-10 and c.reply==0)
	var target=room(g,0)
	target.dir=-1
	target.pattern="jab"
	target.state=2
	target.wait=0.2
	target.speed=132
	target.travel=0.2
	target.a.position=Vector2(330,256)
	press(g,KEY_F)
	g.update_mobs(0.01)
	assert(c.reply>0)
	g.book.handle(KEY_B)
	for i in 8:await physics_frame
	assert(c.reply==c.REPLY)
	g.book.handle(KEY_B)
	c.tick(g,0.81)
	assert(c.reply==0)
	room(g,0)
	press(g,KEY_F)
	c.tick(g,0.18)
	assert(c.guarding() and c.parry==0)
	press(g,KEY_F)
	assert(c.parry==0)
	g.enter("market")
	assert(c.cooldown==0 and not c.counter and not c.guarding())
	print("PASS facing, area damage, rush, pause, expiry and recovery")
	quit()
