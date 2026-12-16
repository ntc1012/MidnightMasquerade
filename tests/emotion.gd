extends SceneTree
func _initialize():run.call_deferred()

func key(k,pressed=true):
	var event=InputEventKey.new()
	event.physical_keycode=k
	event.pressed=pressed
	current_scene._input(event)

func wait_frames(n):
	for i in n:await physics_frame

# Keep the target alive and unhurt by anything but the test.
func fresh(t):
	t.hp=1000
	t.maxhp=1000
	t.guard=1000
	t.cap=1000
	t.immune=0.0
	t.weak=5
	t["aura"]=-1
	t["aura_t"]=0.0
	t["ice"]=0.0
	t["vuln"]=0.0

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var e=g.emo
	for m in g.mobs:
		m.a.position.x=1500
		m.home=1500
		m.cd=100
	var t=g.mobs[0]
	fresh(t)
	# Spare foes far away keep the room from clearing while foes die in the tests.
	for i in 3:
		g.spawn_enemy(0,1700+i*40)
		g.mobs.back().cd=100
		g.mobs.back().home=1700+i*40
	await wait_frames(4)

	# Aura: same element refreshes, a different one reacts.
	g.harm(t,1,0,false,0)
	assert(t.aura==0)
	g.harm(t,1,0,false,0)
	assert(t.aura==0 and e.reacts==0)
	var hp0=t.hp
	g.harm(t,1,0,false,1)
	assert(e.reacts==1 and e.last_reaction=="Overload" and t.aura==-1)
	assert(hp0-t.hp>=4)
	print("PASS aura refresh and first reaction")

	# All ten element pairs react with their own name.
	for a in 5:
		for b in range(a+1,5):
			for order in 2:
				fresh(t)
				var first=a if order==0 else b
				var second=b if order==0 else a
				var before=e.reacts
				g.harm(t,1,0,false,first)
				g.harm(t,1,0,false,second)
				assert(e.reacts==before+1)
				assert(e.last_reaction==e.RX[a*10+b][0])
				assert(t in g.mobs and t.aura==-1)
	print("PASS ten reactions in both orders")

	for effect in [[1,0.8],[3,1.1]]:
		fresh(t)
		t.state=0
		t.wait=0.0
		g.harm(t,1,0,false,effect[0])
		g.harm(t,1,0,false,4)
		assert(t.state==3 and is_equal_approx(t.wait,effect[1]))
	print("PASS Siphon and Terror retain their full stagger")

	key(KEY_P)
	key(KEY_TAB)
	assert(g.book.panel=="arts" and g.arts.reactions_open and not g.map_open)
	key(KEY_ESCAPE)
	assert(g.book.panel=="" and not g.arts.reactions_open)
	e.restore({})
	assert(e.reacts==0 and e.mood.max()==0.0)
	print("PASS reaction guide controls and legacy save defaults")

	# Specific effects.
	e.reset()
	fresh(t)
	g.harm(t,1,0,false,1)
	g.harm(t,1,0,false,2)
	assert(t.vuln>3.0)
	var h1=t.hp
	g.harm(t,1,0,false,-1)
	assert(h1-t.hp==2)
	fresh(t)
	t.guard=10
	t.cap=10
	g.harm(t,1,0,false,0)
	t["ice"]=1.0
	var g0=t.guard
	g.harm(t,1,0,false,2)
	assert(g0-t.guard>=3)
	fresh(t)
	g.harm(t,1,0,false,2)
	g.harm(t,1,0,false,3)
	assert(t.ice>1.0)
	fresh(t)
	g.hp=3
	e.heal_cd=0.0
	g.harm(t,1,0,false,0)
	g.harm(t,1,0,false,4)
	assert(g.hp==4)
	print("PASS vulnerability, shatter, freeze and heal effects")

	# Area reactions, kills and the double-death guard.
	if g.mobs.size()>=2:
		var n=g.mobs[1]
		fresh(t)
		t.a.position=Vector2(1500,256)
		n.a.position=Vector2(1530,256)
		n.hp=1
		n.maxhp=5
		n["aura"]=-1
		var kills=g.kills
		var count=g.mobs.size()
		g.harm(t,1,0,false,0)
		g.harm(t,1,0,false,1)
		assert(not (n in g.mobs))
		assert(g.kills==kills+1 and g.mobs.size()==count-1 and t in g.mobs)
		print("PASS reaction splash kills a neighbour exactly once")
	fresh(t)
	t.hp=2
	g.harm(t,1,0,false,0)
	var k2=g.kills
	var left=g.mobs.size()
	g.harm(t,1,0,false,1)
	assert(not (t in g.mobs) and g.kills==k2+1 and g.mobs.size()==left-1)
	g.harm(t,5,0,false,2)
	assert(g.kills==k2+1)
	print("PASS lethal reaction and hits on a dead foe")

	# Mood, levels and decay.
	e.reset()
	g.mask=0
	g.broken=0.0
	e.charge(g,"hurt")
	assert(e.level(0)==0 and e.mood[0]==24.0)
	e.charge(g,"hurt")
	assert(e.level(0)==1)
	e.charge(g,"hurt")
	e.charge(g,"hurt")
	assert(e.level(0)==3)
	e.idle=3.0
	var before=e.mood[0]
	e.tick(g,1.0)
	assert(e.mood[0]<before)
	e.mood=[0.0,0.0,0.0,0.0,0.0,0.0]
	e.charge(g,"dash")
	assert(e.mood[0]==0.0)
	print("PASS mood levels, per-emotion feeding and decay")

	# Level effects.
	var dummy=g.mobs[0]
	fresh(dummy)
	e.mood=[95.0,95.0,95.0,95.0,95.0,0.0]
	g.mask=0
	assert(e.target_bonus(g,dummy,true,true)==3)
	assert(e.target_bonus(g,dummy,false,true)==1)
	g.mask=1
	assert(is_equal_approx(e.speed_mult(g),1.12) and is_equal_approx(e.dash_mult(g),0.76))
	g.mask=2
	assert(e.discount(g)==10)
	dummy["ice"]=1.0
	assert(e.target_bonus(g,dummy,false,true)==3)
	g.mask=3
	assert(is_equal_approx(e.jump_mult(g),1.09))
	g.mask=4
	dummy.hp=400
	dummy.maxhp=1000
	assert(e.target_bonus(g,dummy,false,true)==3)
	g.mask=5
	assert(e.target_bonus(g,dummy,true,true)==0)
	g.mask=0
	g.broken=3.0
	assert(e.cur(g)==5 and e.speed_mult(g)==1.0)
	g.broken=0.0
	print("PASS emotion level effects")

	# Swapping carries feeling across.
	e.reset()
	g.pair=[0,1]
	g.mask=0
	g.mask_cd=0.0
	g.mode=0.0
	g.hero.position=Vector2(300,288)
	await wait_frames(3)
	e.mood[0]=80.0
	key(KEY_Q)
	assert(g.mask==1)
	assert(e.mood[1]>=32.0)
	print("PASS mask swap carries mood")

	# Real melee: the hit leaves the mask's element, then a swapped hit reacts.
	e.reset()
	for m in g.mobs:
		m.a.position.x=1500
		m.home=1500
		m.cd=100
	var foe=g.mobs[0]
	fresh(foe)
	g.pair=[0,1]
	g.mask=0
	g.mask_cd=0.0
	g.face=1
	g.hero.position=Vector2(300,288)
	g.hero.velocity=Vector2.ZERO
	foe.a.position=Vector2(316,256)
	foe.home=316
	await wait_frames(6)
	key(KEY_J)
	await wait_frames(26)
	assert(foe.aura==0 and e.mood[0]>0.0)
	foe.cd=100.0
	key(KEY_Q)
	assert(g.mask==1)
	foe.a.position=Vector2(316,256)
	foe.state=0
	for i in 30:
		foe.cd=100.0
		await physics_frame
	g.hurt=0.0
	key(KEY_J)
	await wait_frames(26)
	assert(e.reacts==1 and e.last_reaction=="Overload")
	print("PASS melee aura, swap and melee reaction")

	# Boss: reactions must not stagger or crash it.
	g.spawn_maker()
	var boss=g.mobs.back()
	assert(boss.boss)
	# A weak hit or a shredded guard would Break it on purpose; test the status effects alone.
	boss.weak=5
	boss.guard=1000
	boss.cap=1000
	g.harm(boss,1,0,false,0)
	g.harm(boss,1,0,false,2)
	g.harm(boss,1,0,false,4)
	g.harm(boss,1,0,false,3)
	assert(boss in g.mobs and boss.hp<120 and boss.state==0)
	g.harm(boss,1,0,false,1)
	g.harm(boss,1,0,false,4)
	g.harm(boss,1,0,false,2)
	g.harm(boss,1,0,false,4)
	assert(boss in g.mobs and boss.state==0 and boss.get("ice",0.0)>=0.0)
	print("PASS boss takes reactions without being staggered")
	print("PASS emotion tests complete")
	quit()
