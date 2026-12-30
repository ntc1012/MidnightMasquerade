extends SceneTree
# Offline pass over the optional trial sheets. Keep normals out of Git.
const ROOT="res://art/local_trial/night/"
func _initialize():
	var count=0
	for file in DirAccess.get_files_at(ROOT):
		if not file.ends_with(".png"):continue
		if not (file.begins_with("HeroKnight_") or file in ["wind.png","leaf.png","fire.png","earth.png"]):continue
		var src=Image.new()
		if src.load_png_from_buffer(FileAccess.get_file_as_bytes(ROOT+file))!=OK:
			quit(1)
			return
		# A grayscale height field on the native grid keeps the original frame layout.
		src.convert(Image.FORMAT_L8)
		src.bump_map_to_normal_map(2.2)
		if src.save_png(ROOT+"normal_"+file)!=OK:
			quit(1)
			return
		count+=1
	print("Baked ",count," local hero normal sheets")
	quit()
