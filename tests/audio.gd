extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	for wav in game.feed.sounds.values():assert(wav.get_length()>.05)
	game.feed.play("perfect")
	await create_timer(.08).timeout
	print("Audio OK")
	game.shutdown()
