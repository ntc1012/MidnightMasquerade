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
	var a=current_scene
	assert(a.stage.hub)
	var sheet=a.visual.texture if a.visual.texture else a.visual.SOLDIER_IDLE
	for i in 4:
		key(KEY_1+i)
		assert(a.stage.little.texture==sheet)
	for npc in [[84,"ba"],[544,"do"]]:
		a.stage.x=npc[0]
		key(KEY_E)
		assert(a.stage.talk==npc[1])
		key(KEY_E)
	for idx in [0,2,4]:
		key(KEY_V)
		key(KEY_1+idx)
		key(KEY_1+idx)
		assert(a.stage.chooser)
		key(KEY_2+idx)
		assert(a.mask==idx and a.pair==[idx,idx+1])
	key(KEY_ENTER)
	assert(not a.stage.hub)
	for i in 4:
		key(KEY_1+i)
		assert(a.actor.texture==sheet)
	print("PASS fixed hero in Mirror Room and combat")
	var mob=a.mobs[0]
	mob.hp=200
	for id in 6:
		a.pair=[(id+1)%6,id]
		a.mask=a.pair[0]
		a.mask_cd=0
		key(KEY_Q)
		assert(a.mask==id)
		a.hp=3
		a.identity=50
		a.skill_cd=0
		mob.a.position=a.hero.position+Vector2(a.face*43,-30)
		var before=mob.hp
		key(KEY_K)
		assert(a.skill_cd>0)
		if id<5:assert(mob.hp<before and a.identity==25)
		if id==2:assert(mob.ice>0)
		if id==3:assert(a.hero.velocity.y<0)
		if id==4:assert(a.hp>=4)
		if id==5:assert(a.identity==70 and mob.hp==before)
	print("PASS Mirror Room, both conversations, pairs, six swaps and skills")
	a.queue_free()
	for frame in 8:await process_frame
	quit()
