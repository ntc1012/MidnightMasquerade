extends SceneTree
func _initialize():run.call_deferred()
func run():
	var args=OS.get_cmdline_user_args()
	assert("savecheck" in args)
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var a=current_scene
	var b=a.book
	if "read" in args:
		assert(b.panel=="resume")
		b.handle(KEY_F)
		assert(a.practice and a.zone=="foundry")
		a.hp=0
		b.finish()
		a.get_tree().reload_current_scene()
		await scene_changed
		a=current_scene
		b=a.book
		assert(b.panel=="resume")
		b.handle(KEY_C)
		assert(a.emo.mood[2]==73.0 and a.emo.heal_cd==2.5)
		assert(a.zone=="roofs" and a.route=="roofs" and a.run_id==43617)
		assert(b.purse==19-b.cost or b.purse in [2,7])
		assert(b.owned==[2] and b.bag.size()==10 and b.worn[a.gear]==9)
		assert(a.hp==4 and a.identity==50 and a.kills==6)
		print("PASS resume from a different process ",a.zone," ",b.bag," ",b.purse)
		a.score=3
		a.hp=0
		b.finish()
		assert(b.bank==4 and b.saved.is_empty() and not b.failed)
	elif "meta" in args:
		assert(b.bank==4 and b.purse==4 and b.bag.size()==8 and b.panel=="")
		print("PASS permanent rewards after defeat")
	else:
		assert(a.run_id==43617)
		b.bank=0
		b.bank_start=0
		b.bag.resize(8)
		b.serial=0
		var m=a.mobs[0]
		a.harm(m,1,0,false,m.weak)
		assert(m.guard==0 and b.encore>0)
		a.strike()
		assert(b.encore==0)
		for foe in a.mobs:foe.a.queue_free()
		a.mobs.clear()
		a.kills=6
		a.route="roofs"
		b.owned=[2]
		b.purse=19
		b.refuge("roofs")
		a.hero.position.x=247
		b.interact()
		assert(b.bag.size()==9)
		b.handle(KEY_E)
		a.hero.position.x=389
		b.interact()
		b.handle(KEY_E)
		b.handle(KEY_E)
		assert(b.bag.size()==10 and b.purse==19-b.cost)
		b.interact()
		assert(b.panel=="")
		a.hp=4
		a.identity=50
		a.emo.mood[2]=73.0
		a.emo.heal_cd=2.5
		a.hero.position.x=557
		b.interact()
		assert(not b.failed)
		print("PASS Break, Encore, chest, purchase, checkpoint")
	for i in 3:await physics_frame
	quit()

