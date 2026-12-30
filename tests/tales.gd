extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var h=g.stall.hub
	var t=h.tales
	for row in t.VOICES:
		assert(row.size()==6)
		for phrase in row:assert(phrase.split("|").size()==2)
	t.talk(g,KEY_D)
	t.talk(g,KEY_1)
	t.bargain(g)
	t.bargain(g)
	assert(g.hp==90 and g.book.purse==16)
	t.talk(g,KEY_D)
	t.talk(g,KEY_1)
	for i in 3:t.kill(g,{"elite":true})
	assert(h.shards==4)
	g.book.depth=9
	g.book.passage.wave=3
	t.kill(g,{"elite":false})
	t.talk(g,KEY_D)
	assert(t.npc==3 and h.shards==7)
	var line=t.voice(g,3)
	t.talk(g,KEY_V)
	assert(t.voice(g,3)!=line)
	print("PASS 60 bilingual lines, hunt, rescue, bargain")
	quit()
