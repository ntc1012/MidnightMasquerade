extends SceneTree
func _initialize():run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var s=g.stage
	for title in s.TRACKS:
		var stream=load("res://sound/"+title+".ogg")
		assert(stream.loop and stream.get_length()>15)
	s.setup_music()
	s.blend(1)
	assert(s.track=="looking-glass" and s.players[s.active].playing)
	g.book.handle(KEY_1)
	assert(s.track=="full-ensemble")
	s.blend(0.4)
	assert(is_equal_approx(s.mix[0],0.5) and is_equal_approx(s.mix[1],0.5))
	s.room_song("court","elite")
	s.blend(1)
	assert(s.track=="deep-drums" and not s.players[1-s.active].playing)
	s.room_song("market","treasure")
	s.blend(1)
	assert(s.track=="thin-ocarina")
	var db=s.players[s.active].volume_db
	g.book.panel="relic"
	s.blend(1)
	assert(s.players[s.active].volume_db<db-6)
	s.adjust(KEY_F2)
	s.adjust(KEY_F3)
	assert(s.bgm==3 and s.sfx==3)
	g.book.depth=11
	g.book.index=0
	g.book.visit()
	g.mobs[0].hp=39
	s.blend(1)
	assert(s.track=="last-bid" and s.players[s.active].pitch_scale>1.05)
	print("PASS six looping tracks, crossfade, ducking, independent volumes and boss escalation")
	g.queue_free()
	await process_frame
	# The dummy audio mixer drains playbacks in real time even with fixed FPS.
	OS.delay_msec(180)
	await process_frame
	quit()
