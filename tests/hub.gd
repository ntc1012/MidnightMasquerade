extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var h=g.stall.hub
	g.book.panel="hub"
	h.x=194
	h.key(g,KEY_E)
	h.shards=20
	h.key(g,KEY_1)
	assert(h.shards==18 and h.slots[0]==0)
	h.key(g,KEY_2)
	assert(h.shards==16 and h.slots[0]==1)
	h.key(g,KEY_ESCAPE)
	h.x=320
	h.key(g,KEY_E)
	h.key(g,KEY_3)
	assert(h.page=="Training" and h.weapon==2)
	for i in 4:
		h.tab=i
		assert(h.archive(g).size()>=3)
	var tmp=preload("res://scripts/stall.gd").new()
	tmp.start(g)
	assert(tmp.hub.shards==16 and tmp.hub.slots==h.slots)
	g.book.panel="weapon"
	g.book.handle(KEY_1)
	assert(g.book.xp==10)
	h.shards=100
	for i in 20:h.buy(g,i)
	assert(h.unlocked==1048575 and h.slots==[4,9,14,19])
	h.slots=[-1,-1,11,17]
	g.hp=30
	h.kill(g,{"elite":false,"mini":true,"boss":false})
	assert(g.hp==40)
	g.book.depth=11
	g.book.visit()
	assert(g.hp==50)
	print("PASS hub, loadout, library, dummy and persistence")
	quit()
