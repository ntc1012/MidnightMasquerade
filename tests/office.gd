extends SceneTree
func _init():
	var m=preload("res://player/motion.gd").new()
	var f=preload("res://player/combat.gd").new()
	var o=preload("res://office.gd").new()
	m.x=170
	o.populate([0,1,2])
	for i in 2400:
		if f.update(m,1.0/240,0):o.update(m,f,1.0/240)
	assert(f.hp<100)
	f=preload("res://player/combat.gd").new()
	o.populate([1])
	m.x=180
	m.begin(7)
	o.paper.append({"x":m.x,"y":-25,"back":false,"v":-180.0})
	o.update(m,f,.004)
	assert(o.paper[0].back)
	for i in 250:o.update(m,f,.004)
	assert(f.kills==1)
	o.populate([2])
	var a=o.crowd[0]
	o.change(a,"wind",.5)
	m.x=382
	m.begin(4)
	m.step(.292,0)
	o.update(m,f,.004)
	assert(not a.shield and a.state=="stun")
	print("Office OK")
	quit()
