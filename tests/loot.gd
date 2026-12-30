extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	var r=g.relics
	g.kills=5
	var n=g.stall.hub.shards
	g.loot.reward(g,g.mobs[0])
	assert(g.stall.hub.shards==n+1 and g.loot.drops.size()==3)
	g.loot.step(g,1)
	assert(g.loot.drops.is_empty())
	r.owned=[1,2,3,4]
	r.roll()
	b.panel="relic"
	var id=r.offers[0]
	b.handle(KEY_1)
	b.handle(KEY_2)
	assert(id in r.owned and 2 not in r.owned and b.panel=="route")
	b.panel="relic"
	r.roll()
	n=b.purse
	b.handle(KEY_S)
	assert(b.purse==n+25 and b.panel=="route")
	print("PASS loot")
	quit()
