extends SceneTree
func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var v=g.vfx
	var e=InputEventKey.new()
	e.physical_keycode=KEY_F6
	e.pressed=true
	for quality in [1,0,2,1,0]:
		g._input(e)
		assert(v.quality==quality)
		v.magic.reaction(g,1,g.hero.position)
		for i in 40:
			v.magic.contact(g,0,1,g.hero.position)
			v.foes.emit(v.foes.GOLD,g.hero.position,45)
			v.emit(g,v.SWORD,g.hero.position,0.4,Vector2.ONE*33)
		for layer in [v,v.foes,v.magic]:assert(layer.live.size()==layer.budget)
		assert(v.magic.live.any(func(c):return c.row==v.magic.PAIR+1))
		await process_frame
	reload_current_scene()
	await scene_changed
	assert(current_scene.vfx.quality==0)
	print("PASS effect budgets, reaction priority and session settings")
	quit()
