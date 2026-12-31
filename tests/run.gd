extends SceneTree
var game
var record=false
var index=0
var age=0.0
var previous=""
func _initialize():
	call_deferred("run")

func key(code):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	game._unhandled_key_input(event)

func run():
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	record=OS.get_cmdline_user_args().has("film") or OS.has_feature("movie")
	if not record:
		key(KEY_ENTER)
		key(KEY_ENTER)
		var before=game.m
		key(KEY_F1)
		assert(game.lab)
		key(KEY_F1)
		assert(not game.lab and game.m==before)
		key(KEY_SPACE)
		assert(game.paused)
		key(KEY_SPACE)
		for i in 16000:
			game.tick()
			if game.mode=="lost":break
		assert(game.mode=="lost")
		key(KEY_R)
		assert(game.mode=="station" and game.fight.hp==100)
	for frame in 5400:
		if previous!=game.mode:
			print(game.mode," ",game.room," hp ",game.fight.hp," kills ",game.fight.kills)
			previous=game.mode
			age=0
		age+=1.0/60
		if game.mode=="fight":
			control()
		elif age>(1.6 if record else .01):
			if game.mode in ["lost","won"]:break
			key(KEY_ENTER)
		for j in 4:game.tick()
		if record and OS.get_cmdline_user_args().has("movie"):
			game.queue_redraw()
			await process_frame
		elif record and frame%2==0:
			game.queue_redraw()
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://captures/run%04d.png"%index)
			index+=1
	print("Activations ",game.fight.emotion.wakes," casts ",game.fight.emotion.casts," phases ",game.office.boss.transitions+1)
	print("Run ",game.mode," kills ",game.fight.kills," parries ",game.fight.parries," hp ",game.fight.hp)
	if game.mode!="won" or game.fight.kills!=6 or game.office.boss.transitions!=2:
		quit(1)
		return
	game.shutdown()

func control():
	game.test_axis=0
	var m=game.m
	if game.fight.emotion.charges>0 and game.fight.emotion.cooldown<=0:key(KEY_E)
	var target
	for a in game.office.crowd:
		if a.hp>0 and (target==null or absf(a.x-m.x)<absf(target.x-m.x)):target=a
	if not target:return
	var d=target.x-m.x
	var dir=1 if d>0 else -1
	if m.attack==0:
		for shot in game.office.paper:
			if not shot.back and absf(shot.x-m.x)<22:
				key(KEY_K)
				return
		if absf(d)>39 or m.facing!=dir:
			game.test_axis=dir
		elif target.state!="spawn":key(KEY_J)
	elif m.attack in [1,2,3] and m.elapsed>=170 and m.buffer<=0:key(KEY_J)
