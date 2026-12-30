extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	g.book.depth=11
	g.book.visit()
	var m=g.mobs[0]
	assert(m.boss and m.a.get_script()==preload("res://scripts/madam.gd"))
	for hp in [80,40,0]:
		g.harm(m,500,0,true)
		assert(m.hp==hp)
		if hp>0:
			g.update_boss(m,1)
			assert(g.bolts.size()==(5 if hp==80 else 7))
			g.bolts.clear()
	assert(g.ended and g.hp>0)
	print("PASS Madam Market, three phases and victory")
	quit()
