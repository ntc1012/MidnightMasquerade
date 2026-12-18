extends SceneTree

func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	var r=g.reactions
	var j=r.journal
	assert(j.known.is_empty() and j.NOTES.size()==r.PAIRS.size())
	g.cards.slots=[0,-1,1,-1]
	var m=g.mobs.front()
	r.mark(g,m,0)
	assert(j.known.is_empty())
	g.harm(m,1,0,false,false,false,{"slot":2})
	assert(j.known==[r.SHOCK] and r.discovery==r.SHOCK)
	assert(not j.discover(r,r.SHOCK))
	r.reset()
	assert(j.known==[r.SHOCK] and r.discovery==-1)
	g.book.handle(KEY_I)
	assert(g.book.panel=="journal" and not j.opened)
	g.book.handle(KEY_TAB)
	assert(j.opened)
	g.book.handle(KEY_LEFT)
	assert(j.cursor==27)
	g.book.handle(KEY_DOWN)
	assert(j.cursor==6)
	g.book.handle(KEY_W)
	g.book.handle(KEY_D)
	assert(j.cursor==0)
	var stamp=g.time
	for id in r.PAIRS.size():
		assert(j.cursor==id and j.NOTES[id].size()==3)
		for line in j.NOTES[id]:
			assert(ThemeDB.fallback_font.get_string_size(line,0,-1,11).x<284,line)
		j.discover(r,id)
		await physics_frame
		g.book.handle(KEY_RIGHT)
	assert(g.time==stamp and j.known.size()==28)
	g.book.handle(KEY_TAB)
	assert(not j.opened)
	g.book.handle(KEY_ESCAPE)
	assert(g.book.panel=="")
	g.emo.event(g,1)
	g.emo.event(g,1)
	reload_current_scene()
	await scene_changed
	g=current_scene
	assert(g.reactions.journal.known.size()==28 and 1 in g.emo.known)
	assert(g.reactions.stats.fires.count(0)==28)
	print("PASS discovery only on trigger, page navigation, pause, text widths and independent persistent journals")
	quit()
