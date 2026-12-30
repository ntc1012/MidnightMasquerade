extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	var l=g.legend
	for i in 12:
		var row=l.LIST[i]
		g.gear=maxi(row[1],0)
		g.cards.slots=[-1,-1,-1,-1]
		for j in row[2].size():g.cards.slots[j]=row[2][j]
		g.forge.slots=[row[3],-1]
		assert(l.missing(g,i).is_empty())
		l.cursor=i
		l.active=-1
		l.key(g,KEY_ENTER)
		assert(l.active==i)
		l.strike(g,g.mobs[0],{"counter":true,"charged":true},true)
	assert(g.stall.hub.extra.legends==4095)
	l.active=-1
	g.gear=3
	g.cards.slots=[2,-1,-1,-1]
	var picks=[[1,1],[2,2],[3,3]]
	l.assist(g,picks)
	assert(picks[0]==[1,7])
	print("PASS legend")
	quit()
