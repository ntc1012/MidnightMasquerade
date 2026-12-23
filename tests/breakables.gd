extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	g.enter("market")
	var a=g.arena
	var objects=a.props.items
	var old=g.book.purse
	for i in 2:a.touch(g,-1,objects[1].p,10)
	assert(g.book.purse==old+1)
	var m=g.mobs.front()
	m.hp=20
	m.a.position=objects[0].p
	a.touch(g,0,objects[0].p,10)
	assert(m.hp==17)
	a.tick(g,0.6)
	assert(objects[0].age>0.48)
	g.enter("roofs")
	m=g.mobs.front()
	m.a.position=a.props.items[0].p
	a.touch(g,1,m.a.position,8)
	assert(m.slow_until>g.time)
	a.props.setup(g,"")
	assert(a.props.items.is_empty())
	print("PASS one-shot pot, fire burst, ice slow, room reset")
	quit()
