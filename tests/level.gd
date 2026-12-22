extends SceneTree
func _initialize():run.call_deferred()
func has_effect(g,id):
	for node in g.get_children():
		if node is AnimatedSprite2D and node.sprite_frames==g.clips[g.fx_ids[id]]:return true
	return false

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	var ids={}
	for row in g.cards.ICONS:
		for id in row:ids[id]=true
	assert(ids.size()==32)
	if "local-skills" in OS.get_cmdline_user_args():
		assert(g.cards.textures.size()==32)
		for tex in g.cards.textures.values():assert(tex.get_size()==Vector2(24,24))
		for action in ["attack","skill","ultimate"]:
			for el in g.cards.ELEMENT:
				assert(g.sounds[action+"-"+el.to_lower()].get_length()>0)
		print("PASS 32 Quintino icons and 24 sounds")
	assert(b.panel=="weapon")
	b.handle(KEY_2)
	b.gain(107)
	assert(b.pending==3 and b.level==4 and b.xp==2)
	var clock=g.time
	var pos=g.mobs[0].a.position
	for i in 10:await physics_frame
	assert(clock==g.time and pos==g.mobs[0].a.position)
	for n in 3:
		assert(b.choices.size()==3 and b.panel=="level")
		var first=b.choices.front()
		assert(g.cards.slots[first[0]]==-1)
		b.handle(KEY_1)
		assert(g.cards.slots[first[0]]==first[1])
		if n==1:
			assert(b.panel=="mastery")
			b.handle(KEY_1)
			assert(g.mastery.branch==g.mastery.SUNDER)
	assert(b.panel=="" and b.pending==0 and g.gear==1)
	print("PASS frozen level queue and three consecutive picks")
	# Keep the legacy AnimatedSprite2D assertions for Classic mode.
	if g.vfx.enabled:g.vfx.toggle(g)
	for i in g.cards.ELEMENT.size():
		for j in 4:
			g.cards.equip([j,i])
			assert(g.cards.slots[j]==i)
		var t=g.mobs[0]
		t.a.position=g.hero.position
		t.hp=999
		g.skill_cd=0
		g.cards.cast(g,false)
		assert(has_effect(g,g.cards.CLIPS[2][i]))
		var hp=t.hp
		assert(hp<999 and g.skill_cd==4.0)
		g.cards.cast(g,false)
		assert(t.hp==hp)
		g.cards.energy=100
		g.cards.cast(g,true)
		assert(t.hp<hp and g.cards.energy==0)
		assert(has_effect(g,g.cards.NOVA[i]))
		assert(has_effect(g,g.cards.CLIPS[3][i]))
	print("PASS 32 card bindings, cooldown and ultimate charge")
	b.xp=b.threshold()-1
	for m in g.mobs.duplicate():g.harm(m,2000,0,true)
	assert(b.cleared and b.panel=="level")
	b.handle(KEY_2)
	assert(b.panel=="route")
	print("PASS last kill offers a level before routing")
	quit()
