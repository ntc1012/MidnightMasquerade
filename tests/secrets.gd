extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var b=g.book
	b.handle(KEY_1)
	var s=g.secrets
	for i in 500:
		s.generate(i)
		assert(s.plan.size()>=2 and s.plan.size()<=4)
		var plan=s.plan.duplicate()
		s.generate(i)
		assert(plan==s.plan)
	b.cleared=true
	for id in 8:
		s.plan[0]=id
		s.enter(g)
		b.panel="route"
		b.handle(KEY_E)
		assert(b.panel=="")
		for j in 3:g.arena.touch(g,2,s.point,25)
		b.handle(KEY_E)
		assert(b.panel=="secret")
		b.handle(KEY_ENTER)
		assert(s.taken and b.panel in ["route","relic","level"])
		s.claim(g)
		assert(s.found==id+1)
	print("PASS secrets")
	quit()
