extends SceneTree

func _initialize():run.call_deferred()

func key(code):
	var event=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=true
	current_scene._input(event)

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	key(KEY_I)
	assert(b.panel=="bag")
	b.cursor=0
	key(KEY_W)
	assert(b.cursor==b.bag.size()-1)
	key(KEY_S)
	assert(b.cursor==0)
	key(KEY_ESCAPE)
	b.refuge("court")
	key(KEY_T)
	assert(b.panel=="guide" and b.dest=="court")
	await process_frame
	key(KEY_T)
	g.hero.position.x=389
	key(KEY_E)
	assert(b.panel=="shop")
	var count=b.bag.size()
	b.purse=b.cost-1
	key(KEY_E)
	assert(b.panel=="shop" and b.bag.size()==count and not b.used[2])
	await process_frame
	b.purse=b.cost
	key(KEY_E)
	assert(b.panel=="bag" and b.cursor==count and b.purse==0 and b.used[2])
	await process_frame
	key(KEY_ENTER)
	assert(b.panel=="" and b.item()==b.offer)
	key(KEY_P)
	assert(b.panel=="arts")
	var a=g.arts
	a.points=0
	key(KEY_D)
	var id=g.pair[a.selected]
	key(KEY_E)
	assert(a.ranks[id]==0)
	a.points=2
	key(KEY_E)
	key(KEY_R)
	assert(a.ranks[id]==2 and a.echo[id] and a.points==0)
	await process_frame
	key(KEY_ESCAPE)
	assert(b.panel=="")
	print("PASS Paper UI inventory, upcoming zone, funds, purchase, equip and mask paths")
	g.queue_free()
	for i in 4:await process_frame
	quit()
