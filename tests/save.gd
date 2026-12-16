extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_2)
	g.emo.event(g,1)
	g.emo.event(g,1)
	g.book.purse=45
	g.cards.equip([2,1])
	reload_current_scene()
	await scene_changed
	g=current_scene
	assert(g.book.panel=="weapon" and g.book.purse==0)
	assert(g.emo.active==-1 and 1 in g.emo.known and g.cards.slots[2]==-1)
	print("PASS journal persists and upgrades reset across runs")
	quit()
