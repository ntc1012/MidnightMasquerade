extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	var r=g.relics
	assert(r.RANK.size()==60 and g.bonds.LIST.size()==24)
	r.owned=[r.FLASK,r.BLOOD,r.TAX,r.MIRROR]
	for i in 30:r.kill(g)
	assert(r.FLASK in r.evolved and r.max_hp()==100 and r.income(3)==3)
	r.advance(g,r.BLOOD,100)
	r.advance(g,r.MIRROR,10)
	assert(r.evolved.size()==3)
	r.roll()
	b.panel="relic"
	b.handle(KEY_P)
	assert(r.polished==[r.FLASK] and b.panel=="route")
	print("PASS covenant")
	quit()
