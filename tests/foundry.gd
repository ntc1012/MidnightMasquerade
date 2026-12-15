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
	assert(g.stage.hub)
	var old=b.bank
	b.saved={"seed":10002}
	key(KEY_F)
	assert(g.zone=="foundry" and g.practice and not g.stage.hub)
	assert(b.saved.seed==10002)
	var target=g.mobs[0]
	for foe in g.mobs:foe.a.position.x=1500
	for w in 8:
		key(KEY_I)
		assert(b.panel=="bag")
		b.cursor=w
		key(KEY_E)
		assert(g.family()==w)
		g.combo=0
		target.hp=100
		target.guard=100
		target.a.position=Vector2(g.hero.position.x+b.REACH[w]+2,256)
		g.strike()
		assert(target.hp==100)
		target.a.position.x-=4
		g.strike()
		assert(target.hp==100-b.ATK[w][0]-(2 if w==3 else 0))
		if w==5:assert(target.a.position.x<g.hero.position.x+120)
		if w==6:
			target.a.position.x=g.hero.position.x-40
			g.strike()
			assert(target.hp==96)
	print("PASS 8 inventory selections, reach, power, pull, rear sweep")
	for foe in g.mobs:foe.a.queue_free()
	g.mobs.clear()
	g.boss_arrive()
	var m=g.mobs[0]
	for threshold in [80,40]:
		g.harm(m,200,0,true)
		assert(m.hp==threshold)
		g.update_boss(m,0.01)
		assert(int(m.a.frame/8)==(2 if threshold==40 else 1))
	g.harm(m,200,0,true)
	assert(g.ended and b.bank==old and b.saved.seed==10002)
	print("PASS three Maskmaker phases and practice isolation")
	g.queue_free()
	for i in 8:await process_frame
	quit()
