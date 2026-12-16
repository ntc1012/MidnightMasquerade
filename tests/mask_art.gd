extends SceneTree
func _initialize():run.call_deferred()
func key(k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=true
	current_scene._input(e)

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var a=g.arts
	var b=g.book
	var m=g.mobs[0]
	for target in g.mobs:target.a.position.x=1500
	a.energy=100
	key(KEY_U)
	assert(a.energy==100)
	m.a.position=Vector2(144,256)
	g.broken=1
	key(KEY_U)
	assert(a.energy==100)
	g.broken=0
	var names={}
	for first in 6:
		for second in 6:
			if first==second:continue
			g.pair=[first,second]
			g.mask=first
			var id=a.link(first,second)
			names[a.DUOS[id][0]]=true
			a.energy=100
			g.hero.position=Vector2(78,288)
			g.hp=2
			g.lock=1.0
			g.inv=0
			g.empowered=false
			g.identity=10
			g.skill_cd=1.0
			g.mask_cd=1.0
			g.air=0
			g.bolts=[[Vector2.ZERO,Vector2.ZERO,1]]
			m.a.position=Vector2(144,256)
			m.hp=100
			m.maxhp=300
			m.state=3
			m.immune=1
			m.weak=-1
			m.ice=0
			m["aura"]=-1
			m["aura_t"]=0.0
			key(KEY_U)
			assert(a.energy==(30 if id==45 else 0))
			assert(m.hp<100 and a.flare>0 and not a.casting)
			var base=[10,8,6,7,8,5][first]
			match id:
				1:
					a.energy=100
					m.a.position.x=448
					key(KEY_U)
					assert(m.hp==100-2*base)
				2,4:assert(m.hp==100-base-5)
				3:assert(m.a.position.x<100)
				5:assert(g.identity>=30)
				12:assert(is_equal_approx(m.ice,2.6))
				13:assert(g.air==2 and g.bolts.is_empty())
				14:assert(g.hp>=4)
				15:assert(g.mask_cd==0 and g.skill_cd==0)
				23:assert(m.hp==100-base-3 and m.a.position.x>250)
				24:assert(g.inv==3.0)
				25:assert(g.hp==3 and g.identity>=20)
				34:assert(m.hp==100-base-6)
				35:assert(g.bolts.is_empty() and g.empowered)
				45:assert(g.hp>=3)
	assert(names.size()==15)
	print("PASS 15 duos in both orders, range, lockout and energy")
	for i in 6:
		g.mask=i
		g.lock=1
		g.inv=0
		g.hp=2
		g.air=0
		g.empowered=false
		a.energy=0
		a.on_hit(g,true)
		assert(a.energy==(30 if i==5 else 20))
		assert([g.empowered,g.lock==0,g.inv==0.5,g.air==2,g.hp==3,a.energy==30][i])
	g.pair=[0,1]
	g.mask=0
	b.memory()
	key(KEY_1)
	assert(a.points==1)
	key(KEY_P)
	key(KEY_E)
	key(KEY_E)
	assert(a.ranks[0]==1 and a.points==0)
	key(KEY_P)
	g.skill_cd=0
	g.identity=100
	key(KEY_K)
	assert(is_equal_approx(g.skill_cd,1.65*0.8))
	a.points=1
	key(KEY_P)
	key(KEY_R)
	key(KEY_P)
	assert(a.ranks[0]==2 and a.echo[0] and a.points==0)
	a.energy=100
	key(KEY_U)
	assert(a.energy==20)
	a.energy=51
	b.checkpoint()
	assert(not b.failed)
	a.ranks[0]=0
	a.echo[0]=false
	a.energy=0
	b.restore()
	assert(a.ranks[0]==2 and a.echo[0] and a.energy==51)
	b.saved.erase("arts")
	b.restore()
	assert(a.points==1 and a.ranks[0]==0 and a.energy==0)
	print("PASS six Break passives, rank cost, cooldown, save and legacy checkpoint")
	g.queue_free()
	for i in 4:await process_frame
	quit()
