extends SceneTree

func _initialize():run.call_deferred()

func key(g,k):
	var event=InputEventKey.new()
	event.physical_keycode=k
	event.pressed=true
	g._input(event)

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var s=g.stall
	g.book.handle(KEY_1)
	g.hp=1
	g.inv=0
	g.damage(true)
	assert(s.stamps==1 and s.runs==1 and s.line.contains("bridge"))
	s.finish(g,"fall")
	assert(s.stamps==1)
	for i in 35:await physics_frame
	key(g,KEY_2)
	assert(s.bits==0)
	key(g,KEY_1)
	key(g,KEY_1)
	assert(s.bits==1 and s.stamps==0)
	key(g,KEY_ENTER)
	await scene_changed
	g=current_scene
	s=g.stall
	assert(s.runs==1 and s.has(0) and g.relics.ITEMS.size()==60 and g.relics.eligible(g.relics.TEA))
	assert(g.relics.owned.is_empty() and g.hp==100)
	g.book.handle(KEY_1)
	g.inv=0
	g.relics.owned=[g.relics.TEA]
	g.combat.brace(g)
	g.damage(false,1)
	assert(g.cards.energy==15)
	g.book.depth=11
	g.book.visit()
	for i in 3:g.harm(g.mobs.front(),500,0,true)
	assert(s.wins==1 and s.stamps==5 and s.runs==2)
	assert(g.finale.active())
	key(g,KEY_ESCAPE)
	key(g,KEY_3)
	assert(s.has(2))
	reload_current_scene()
	await scene_changed
	g=current_scene
	var b=g.book
	assert(b.graph[4][1].kind=="vault")
	b.handle(KEY_1)
	b.depth=4
	b.index=1
	b.visit()
	assert(g.mobs.is_empty() and g.tokens.size()==3)
	for p in g.tokens.duplicate():
		g.hero.position=p+Vector2(0,29)
		await physics_frame
		await physics_frame
	assert(g.tokens.is_empty() and b.panel=="relic" and b.xp==28)
	b.handle(KEY_1)
	b.handle(KEY_1)
	g.hp=1
	g.inv=0
	g.damage(true)
	assert(g.stall.stamps==3)
	g.stall.buy(g,1)
	reload_current_scene()
	await scene_changed
	g=current_scene
	assert(g.stall.bits==7 and g.stall.stamps==0 and g.stall.best==12)
	key(g,KEY_H)
	assert(g.book.panel=="stall")
	key(g,KEY_A)
	assert(g.stall.chapter==1)
	key(g,KEY_ESCAPE)
	key(g,KEY_Q)
	key(g,KEY_1)
	key(g,KEY_J)
	assert(g.stall.swift and g.duration<0.25)
	assert(g.book.level==1 and g.book.purse==0 and g.book.pending==0)
	print("PASS defeat, victory, payout once, three unlocks, replay, vault and stance")
	quit()
