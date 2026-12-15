extends SceneTree

func _initialize():run.call_deferred()

func key(k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=true
	current_scene._input(e)

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	key(KEY_B)
	assert(b.panel=="")
	for foe in g.mobs:foe.a.queue_free()
	g.mobs.clear()
	b.refuge("roofs")
	b.purse=9
	key(KEY_B)
	assert(b.panel=="workshop")
	await process_frame
	key(KEY_E)
	assert(b.purse==9 and b.item()==[0,0,0,0])
	b.purse=33
	key(KEY_E)
	key(KEY_E)
	key(KEY_E)
	assert(b.item()==[0,2,0,2] and b.purse==5)
	key(KEY_S)
	key(KEY_S)
	key(KEY_E)
	assert(b.modval(1)==2 and b.purse==0)
	key(KEY_W)
	key(KEY_E)
	assert(b.modval(1)==2)
	key(KEY_W)
	key(KEY_W)
	key(KEY_E)
	assert(b.bag.size()==8)
	b.add([1,1,0,2])
	b.add([3,2,1,3])
	b.add([6,1,0,1])
	b.worn=[9,10]
	b.cursor=9
	key(KEY_E)
	assert(b.bag.size()==11)
	b.cursor=8
	key(KEY_E)
	assert(b.worn==[8,9] and b.purse==4 and b.item()[0]==3)
	key(KEY_B)
	assert(b.panel=="bag")
	key(KEY_I)
	g.hero.position.x=557
	key(KEY_E)
	assert(not b.failed and b.saved.bag[0]==[0,2,1,2])
	b.bag[0][1]=0
	b.restore()
	assert(b.bag[0]==[0,2,1,2] and b.worn==[8,9] and b.purse==4)
	print("PASS workshop costs, limits, protected items, slots and checkpoint")
	g.practice=true
	key(KEY_B)
	key(KEY_S)
	key(KEY_S)
	key(KEY_S)
	key(KEY_E)
	assert(b.modval(2)==3 and b.purse==4 and b.saved.bag[8][2]==1)
	print("PASS free rehearsal and isolated inventory")
	quit()
