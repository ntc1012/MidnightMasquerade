extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	b.panel="route"
	b.handle(KEY_F)
	b.handle(KEY_1)
	var f=g.forge
	var first=f.slots[0]
	assert(first>=0)
	b.purse=20
	b.handle(KEY_Q)
	b.handle(KEY_1)
	b.handle(KEY_2)
	assert(f.slots[0]==first and f.slots[1]!=first and b.purse==8)
	f.slots=[0,19]
	f.sync(g)
	g.hp=50
	f.drain(g,41)
	assert(g.hp==53 and g.relics.max_hp()==85)
	f.slots=[3,7]
	var m=g.mobs[0]
	m.hp=100
	for i in 5:f.strike(g,m,2,false,{})
	g.time+=1
	b.panel=""
	f.step(g)
	assert(m.hp==94)
	f.slots=[4,15]
	m.hp=10
	m.maxhp=100
	assert(f.strike(g,m,1,true,{})==10 and m.venom==1)
	m.mini=true
	assert(f.strike(g,m,1,false,{})==1)
	m.mini=false
	m.boss=true
	assert(f.strike(g,m,1,false,{})==1)
	for i in 30:f.schedule(g,m,5,2)
	assert(f.queue.size()==24)
	m.state=0
	m.hp=1000
	g.time+=1
	f.step(g)
	m.boss=false
	assert(m.hp==1000-24*2 and f.queue.is_empty())
	print("PASS forge")
	quit()
