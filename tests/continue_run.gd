extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	var a=g.archive
	b.purse=88
	g.relics.owned=[2,21]
	g.forge.slots=[3,19]
	g.legend.active=8
	g.cards.slots=[1,2,3,5]
	b.cleared=true
	b.panel="route"
	assert(FileAccess.file_exists(a.path) and not a.read_save(g).is_empty())
	var state=b.rng.state
	a.launch(g,g.run_id,0,"",true)
	await scene_changed
	g=current_scene
	b=g.book
	assert(b.panel=="route" and g.mobs.is_empty() and b.purse==88)
	assert(g.legend.active==8 and g.forge.slots==[3,19] and g.cards.slots==[1,2,3,5] and b.rng.state==state)
	b.handle(KEY_1)
	assert(b.depth==1)
	g.hp=0
	g.stall.finish(g,"attack")
	assert(not FileAccess.file_exists(g.archive.path) and g.archive.records(g).size()==1)
	var f=FileAccess.open(g.archive.path,FileAccess.WRITE)
	f.store_string("invalid")
	f.close()
	assert(g.archive.read_save(g).is_empty())
	print("PASS continue_run")
	quit()
