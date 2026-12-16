extends SceneTree

func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var v=g.visual
	var first=g.actor.texture
	if "local-combat" in OS.get_cmdline_user_args():
		assert(v.adventurer)
		for cue in ["charge","parry","slam","break"]:
			assert(g.sounds[cue].get_length()>0)
	if v.outfits.size()>1:
		g.book.handle(KEY_V)
		assert(g.actor.texture!=first and g.actor.hframes==10)
		g.book.handle(KEY_V)
		assert(g.actor.texture==first)
	g.book.handle(KEY_1)
	g.book.handle(KEY_V)
	assert(g.actor.texture==first)
	for weapon in 2:
		g.gear=weapon
		for aerial in [false,true]:
			g.combat.aerial=aerial
			for combo in 3:
				g.combo=combo
				for step in 15:
					var frame=v.pose(g,[5,8,9][combo],step)
					assert(frame>=0 and frame<g.actor.hframes*g.actor.vframes)
					if v.adventurer:
						assert(v.baked(frame))
						if step==5:assert(frame==([97,100,104] if aerial else [44,50,55])[combo])
	if v.adventurer:
		assert(g.actor.texture.get_size()==Vector2(350,592))
		for i in 109:
			var src=Rect2i((i%7)*50,int(i/7)*37,50,37)
			assert(v.texture.atlas.get_image().get_region(src).get_used_rect().has_area())
		g.dash=0.1
		assert(v.pose(g,4,0) in [18,19,20,21,24,25])
		g.dash=0
		g.combat.diving=true
		assert(v.pose(g,9,0) in [104,105])
		g.combat.cancel()
		v.cast_time=0.32
		assert(v.pose(g,0,0)==85)
	print("PASS hero selection, melee and aerial animation contacts")
	for name in ["crit-hit","guard-crush-shatter","clash-sparks","perfect-parry-flash","ground-slam","landing-dust","skid-dust","hammer-smash","weapon-charge-glint"]:
		assert(g.fx_ids.has(name))
	var m=g.mobs[0]
	m.hp=100
	m.guard=1
	g.harm(m,1,0,true,true,true)
	assert(m.hit_flash>0 and m.guard==0)
	assert(g.combat.break_at_tick==Engine.get_physics_frames())
	g.update_mobs(0.08)
	assert(m.a.self_modulate==m.base_light)
	print("PASS combat VFX, guard accent and flash recovery")
	g.queue_free()
	for i in 5:await process_frame
	quit()
