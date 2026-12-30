extends SceneTree
func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	var r=g.relics
	assert(r.ITEMS.size()==44 and not r.eligible(r.TEA) and r.owned.is_empty())
	for item in r.ITEMS:
		assert(ThemeDB.fallback_font.get_string_size(item[2],0,-1,11).x<=168,item[1])
	b.handle(KEY_1)
	for d in [1,3,4,6]:
		b.depth=d
		b.index=0 if d==3 else 2
		b.visit()
		var before=b.xp
		if d==4:
			assert(g.mobs.is_empty() and g.stage.track=="thin-ocarina")
			b.handle(KEY_E)
			assert(r.opening<0)
			g.hero.position=r.CHEST-Vector2(38,0)
			b.handle(KEY_E)
			r.tick(g,0.3)
			b.handle(KEY_E)
			assert(r.opening==0.3 and not b.cleared)
			r.tick(g,0.4)
			assert(b.cleared and b.xp==(before+20)%35)
		else:
			assert(g.stage.track=="deep-drums")
			if d!=3:
				for m in g.mobs:assert(m.elite and m.trait>=0)
			for m in g.mobs.duplicate():
				if m.get("barrier",false):
					var hp=m.hp
					g.harm(m,1,0,false)
					assert(m.hp==hp and not m.barrier)
				g.harm(m,200,0,false)
		while b.panel in ["level","mastery"]:b.handle(KEY_1)
		assert(b.panel=="relic" and r.offers.size()==3)
		for id in r.offers:
			assert(id not in r.owned and r.offers.count(id)==1)
		b.handle(KEY_4)
		assert(b.panel=="relic")
		b.handle(KEY_2)
		assert(b.panel=="route" and r.offers.is_empty())
	assert(r.owned.size()==4)
	print("PASS elite and mini rewards, level queue, treasure interaction, no duplicates")
	b.depth=0
	b.index=0
	b.visit()
	b.handle(KEY_B)
	assert(b.panel=="bag")
	b.handle(KEY_ESCAPE)
	assert(b.panel=="")
	r.owned=[]
	r.growth=0
	r.offers=[r.BLOOD]
	g.hp=100
	assert(r.take(g,0) and g.hp==85 and r.max_hp()==85)
	r.owned.append_array([r.GREED,r.GLASS,r.RING])
	assert(r.weapon(g,true)==5)
	b.purse=30
	g.hp=70
	b.buy(0)
	assert(g.hp==85 and b.purse==17 and r.income(3)==5)
	r.owned=[r.HOURGLASS,r.MIRROR,r.PEARL,r.FLASK]
	g.skill_cd=4
	g.dash=0.15
	g.perfect=false
	g.damage()
	assert(g.skill_cd==2)
	g.cards.slots.fill(-1)
	g.cards.shields=0
	g.dash=0
	g.inv=0
	g.hp=1
	g.damage()
	assert(g.hp==1 and r.mirror_used and g.inv>1.5)
	for i in 5:r.kill(g)
	assert(g.hp==11)
	r.owned=[r.LANTERN,r.LYRE,r.SPARK,r.CANDLE]
	g.cards.energy=0
	r.enter(g,"shop")
	assert(g.cards.energy==0)
	r.enter(g,"elite")
	r.kill(g)
	g.reactions.begin(g,0,g.hero.position,[0])
	assert(g.cards.energy==47)
	g.cards.slots[3]=2
	r.owned=[r.CANDLE]
	g.cards.energy=100
	g.hurt=0
	g.cards.cast(g,true)
	assert(g.cards.energy==20)
	print("PASS damage tradeoffs, shop prices, perfect dodge, survival, kill and energy relics")
	reload_current_scene()
	await scene_changed
	g=current_scene
	r=g.relics
	assert(r.owned.is_empty() and not r.mirror_used)
	g.book.handle(KEY_1)
	r.owned=[r.TWIN]
	var target=g.mobs[0]
	target.hp=100
	for i in 100:
		if not r.echoes.is_empty():break
		r.echo(g,target,10)
	assert(r.echoes.size()==1)
	g.time+=0.23
	r.tick(g,0.23)
	assert(target.hp==96 and r.echoes.is_empty())
	print("PASS reset on new run and non-recursive delayed echo")
	quit()
