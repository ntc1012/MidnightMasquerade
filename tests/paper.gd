extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	for k in [KEY_I,KEY_TAB,KEY_T]:
		b.handle(k)
		assert(b.panel!="")
		b.handle(KEY_ESCAPE)
	b.depth=2
	b.index=2
	b.visit()
	assert(b.panel=="shop" and g.mobs.is_empty())
	g.hp=1
	b.handle(KEY_1)
	assert(g.hp==1)
	b.purse=42
	b.handle(KEY_1)
	b.handle(KEY_1)
	b.handle(KEY_2)
	b.handle(KEY_3)
	assert(b.purse==0 and g.hp==31 and b.bonus==1 and b.magic==3)
	b.handle(KEY_ENTER)
	assert(b.panel=="route" and b.exits().size()==2)
	b.handle(KEY_1)
	assert(b.panel=="" and not b.stop and g.mobs.back().mini)
	print("PASS Auntie Ba, prices, sold stock and passages")
	quit()
