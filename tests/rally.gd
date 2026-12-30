extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	g.inv=0
	g.damage(false,0,"battle",30)
	assert(g.hp==70 and g.life.available(g)==18)
	var token={}
	var m=g.mobs[0]
	m.hp=100
	m.state=1
	g.harm(m,1,0,false,false,true,{"attack":token})
	assert(g.hp==75 and m.state==3 and is_equal_approx(m.wait,0.25))
	g.harm(m,1,0,false,false,true,{"attack":token})
	g.harm(m,1,0,false,false,false,{"dot":true})
	assert(g.hp==75)
	g.time+=2.5
	assert(g.life.available(g)==6)
	g.life.repay(g,{},true)
	assert(g.hp==81 and g.life.available(g)==0)
	g.damage(true)
	assert(g.life.available(g)==0)
	g.life.wound(g,60,true)
	assert(g.life.available(g)==25)
	g.time+=3.1
	assert(g.life.available(g)==0)
	print("PASS rally caps, decay, counter, exclusions and breach")
	quit()
