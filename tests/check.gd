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
	for seed_id in range(1000):
		for z in R.ZONES:
			var a=R.make(seed_id,z)
			assert(a==R.make(seed_id,z))
			assert(a.ids.size()==3 and a.shards.size()==3)
			for id in a.ids:found[id]=true
			for ledge in a.ledges:
				assert(ledge[0]>=0 and ledge[0]+ledge[2]<=60 and ledge[1]>=0 and ledge[1]<9)
			assert(a.shards[1].y<=8)
			for f in a.foes:assert(f[1]>=0 and f[1]<1920 and f[0] in [0,1,2])
			for t in a.shards:
				var reachable=false
				for g in a.ledges:
					if g[0]*32<t.x and (g[0]+g[2])*32>t.x and g[1]*32==t.y+24:reachable=true
				assert(reachable)
	assert(found.size()==16)
	print("5000 zone checks passed, 16 pieces covered")
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var game=current_scene
	for i in 36:await physics_frame
	var initial=game.layout.ids.duplicate()
	for m in game.mobs:
		m.home=1750
		m.a.position.x=1750
	game.identity=55
	key(KEY_SHIFT)
	game.damage()
	assert(game.hp==6 and game.identity==70 and game.perfect)
	for i in 18:await physics_frame
	for i in 3:
		key(KEY_J)
		assert(game.combo==i)
		for n in 26:await physics_frame
	
	for n in 12:await physics_frame
	key(KEY_X)
	assert(game.gear==1)
	key(KEY_Q)
	assert(game.mask==1)
	game.identity=25
	key(KEY_K)
	assert(game.mode>0 and game.identity==0)
	key(KEY_TAB)
	var t=game.time
	for n in 9:await physics_frame
	assert(game.time==t)
	key(KEY_TAB)
	game.mode=0.01
	for n in 2:await physics_frame
	assert(game.broken>0)
	for n in 185:await physics_frame
	assert(game.broken==0 and game.identity==65)
	print("Combo, swap, dash, ID, recovery and map checks passed")
	key(KEY_R)
	await scene_changed
	assert(current_scene.layout.ids==initial)
	current_scene.hero.position.x=1820
	key(KEY_E)
	assert(current_scene.zone=="market")
	for n in 7:
		current_scene.inv=0
		current_scene.damage()
	assert(current_scene.ended)
	print("Replay, locked gate and defeat passed")
	quit()


