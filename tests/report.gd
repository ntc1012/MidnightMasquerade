extends SceneTree
func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var r=g.relics
	g.book.handle(KEY_1)
	assert(r.RANK.size()==r.ITEMS.size())
	for i in 100:
		r.roll(1)
		for id in r.offers:assert(r.RANK[id]>=1 and id!=r.TEA)
	r.owned=[r.PACT]
	assert(r.max_hp()==70)
	var m=g.mobs[0]
	m.hp=100
	g.cards.slots=[0,-1,-1,-1]
	g.harm(m,9,0,false,false,true)
	assert(g.report.damage==14 and g.report.elements[0]==14)
	r.owned=[r.PHOENIX,r.THUNDER]
	m.a.position=g.hero.position-Vector2(0,32)
	g.hp=1
	g.inv=0
	g.damage()
	assert(g.hp==25 and r.phoenix_used and m.hp==78)
	g.inv=0
	g.hurt=0
	g.combat.brace(g)
	g.damage(false,1)
	assert(g.report.parries==1 and g.report.elements[2]>=4)
	g.inv=0
	g.hp=1
	g.damage(true)
	for i in 36:await physics_frame
	g.report.visible=true
	for i in 3:await process_frame
	assert(g.report.result=="Fell into the gap")
	var total=g.report.damage
	reload_current_scene()
	await scene_changed
	assert(current_scene.report.best.damage==total and current_scene.report.damage==0)
	print("PASS report totals, persistent records, rarity, recovery and parry relics")
	quit()
