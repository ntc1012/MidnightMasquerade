extends SceneTree
const R=preload("res://scripts/routes.gd")
func _initialize():run.call_deferred()
func key(k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=true
	current_scene._input(e)
func run():
	var found={}
	for seed_id in 500:
		var layers=R.graph(seed_id)
		assert(layers==R.graph(seed_id) and layers.size()==12)
		for d in layers.size():
			for node in layers[d]:
				if d==11:assert(node.kind=="boss" and node.next.is_empty())
				else:
					assert(node.next.size() in ([1] if d==10 else [2,3]))
					for j in node.next:assert(j<layers[d+1].size())
				var a=R.room(node.part)
				found[node.part]=true
				for ledge in a.ledges:assert(ledge[0]>=0 and ledge[0]+ledge[2]<=25)
				for f in a.foes:assert(f[1]>=0 and f[1]<800 and f[0] in [0,1,2])
				var t=a.shards[0]
				assert(a.ledges.any(func(p):return p[0]*32<t.x and (p[0]+p[2])*32>t.x and p[1]*32==t.y+24))
	assert(found.size()==16)
	print("PASS 500 seeded graphs, 16 rooms, spawns and reachable shards")
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var game=current_scene
	key(KEY_1)
	for i in 36:await physics_frame
	var initial=game.layout.ids.duplicate()
	for m in game.mobs:
		m.home=1750
		m.a.position.x=1750
	key(KEY_SHIFT)
	game.damage()
	assert(game.hp==100 and game.cards.energy==15 and game.perfect)
	for i in 18:await physics_frame
	for i in 3:
		key(KEY_J)
		assert(game.combo==i)
		for n in 26:await physics_frame
	
	for n in 12:await physics_frame
	key(KEY_X)
	assert(game.gear==0)
	key(KEY_TAB)
	var t=game.time
	for n in 9:await physics_frame
	assert(game.time==t)
	key(KEY_TAB)
	print("PASS combo, fixed weapon, perfect dodge and map pause")
	key(KEY_R)
	await scene_changed
	key(KEY_1)
	assert(current_scene.layout.ids==initial)
	key(KEY_3)
	assert(current_scene.book.depth==0)
	for n in 7:
		current_scene.inv=0
		current_scene.damage()
	assert(current_scene.ended)
	print("Replay, locked route and defeat passed")
	quit()


