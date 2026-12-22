extends SceneTree

# Fixed-distance three-foe drill, enemy attacks disabled.
func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	g.book.handle(KEY_1)
	for i in 5:await physics_frame
	var args=OS.get_cmdline_user_args()
	var durable="durable" in args or "paths" in args
	var count=1 if "solo" in args else 3
	var builds=[[-1,-1,-1,-1],[0,1,-1,-1],[0,2,-1,-1],[1,2,-1,-1],[0,3,-1,-1],[6,0,-1,-1],[6,7,-1,-1],[3,7,-1,-1],[0,4,-1,-1],[2,5,-1,-1],[4,5,-1,-1],[4,7,-1,-1]]
	if "paths" in args:
		builds=[[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1]]
	elif durable:
		builds=[[-1,-1,-1,-1]]
		for pair in g.reactions.PAIRS:
			builds.append(pair+[-1,-1])
	for index in builds.size():
		var loadout=builds[index]
		var path=index-1 if "paths" in args else -1
		var times=[]
		var fires=[]
		for w in 5:
			g.gear=w
			g.mastery.branch=2*w+path if path>=0 else -1
			g.book.panel=""
			g.book.cleared=false
			g.book.xp=0
			g.book.pending=0
			g.book.level=20
			g.cards.slots=loadout.duplicate()
			g.cards.strikes=0
			g.enter("market")
			for m in g.mobs:m.a.queue_free()
			g.mobs.clear()
			for kind in count:
				g.spawn_enemy(kind,118+kind*8)
				var m=g.mobs.back()
				if durable:
					m.hp=40
					m.maxhp=40
				m.cd=100
				m.trait=-1
			g.emo.windows.fill(0.0)
			g.emo.active=-1
			g.emo.banner=0
			g.book.encore=0
			var frames=0
			while not g.mobs.is_empty() and frames<(2400 if durable else 300):
				for m in g.mobs:
					m.a.position=Vector2(118+8*m.kind,260)
				g.emo.banner=0
				g.queued=0.18
				frames+=1
				await physics_frame
			if not g.mobs.is_empty():
				print(w,g.hero.position,g.hp,g.ended,g.book.panel,g.mobs[0].hp,g.face,g.swing,g.combat.air_hits)
				quit(1)
				return
			fires.append(g.reactions.stats.fires.reduce(func(x,y):return x+y))
			times.append(snappedf(frames/60.0,0.01))
		print(["Base","Path A","Path B"][index] if "paths" in args else loadout," seconds ",times," reactions ",fires)
	quit()
