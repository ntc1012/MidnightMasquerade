extends SceneTree
func _initialize():run.call_deferred()
func key(k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=true
	current_scene._input(e)
func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var a=current_scene
	var roof="upper" in OS.get_cmdline_user_args()
	var record="movie" in OS.get_cmdline_user_args()
	if a.stage.hub:
		for frame in 50:await physics_frame
		key(KEY_V)
		for frame in 91:await physics_frame
		key(KEY_1)
		key(KEY_2)
		for frame in 15:await physics_frame
		key(KEY_ENTER)
	var gate_tick=0
	var last=""
	var counter=0
	var previous=""
	var visited=[]
	var seen={}
	for i in 9600:
		if last!=a.zone:
			last=a.zone
			print(i," ",last," ",a.layout.ids," ",a.hp)
			gate_tick=0
		if i==35 or i==120:key(KEY_TAB)
		if i==230 or i==900:key(KEY_X)
		if i==500 or i==1140:key(KEY_Q)
		if i==340:key(KEY_3)
		if i==950:key(KEY_2)
		if record and i in [10,72,231,600]:
			root.get_texture().get_image().save_png(OS.get_environment("APPDATA")+"/v5screen%d.png"%i)
		var tag=a.book.panel
		if tag=="":tag="stop" if a.book.stop else ("boss" if a.mobs.size()==1 and a.mobs[0].boss else "field")
		if previous!=tag:
			counter=0
			previous=tag
		counter+=1
		if record and counter==15 and not seen.has(tag):
			seen[tag]=true
			root.get_texture().get_image().save_png(OS.get_environment("APPDATA")+"/v6preview_"+tag+".png")
		if a.book.panel!="":
			a.demo_axis=0
			if counter==80:
				match tag:
					"memory":key(KEY_1)
					"bag":key(KEY_E)
					"shop":key(KEY_E if a.book.purse>=a.book.cost else KEY_ESCAPE)
		elif a.book.stop:
			if a.hero.position.x<70:visited=[]
			var id=a.book.station()
			if id!=-1 and not id in visited:
				visited.append(id)
				a.demo_axis=0
				key(KEY_E)
			else:a.demo_axis=1
		elif i>125:
			if a.mobs.size():
				var nearest=a.mobs[0]
				for m in a.mobs:
					if abs(m.a.position.x-a.hero.position.x)<abs(nearest.a.position.x-a.hero.position.x):nearest=m
				var d=nearest.a.position.x-a.hero.position.x
				a.demo_axis=sign(d) if abs(d)>49 or sign(d)!=a.face else 0
				if abs(d)<144 and sign(d)==a.face and i%5==0:key(KEY_K)
				if abs(d)<82 and sign(d)==a.face:
					if a.zone!="foundry" and nearest.kind==1 and i%49==0:key(KEY_SPACE)
					if i%7==0:key(KEY_J)
				if nearest.boss and nearest.state==1 and nearest.wait<0.10:key(KEY_SHIFT)
			else:
				a.demo_axis=1 if a.hero.position.x<1830 else 0
				if a.hero.position.x>=1790:
					gate_tick+=1
					if roof and a.zone=="market":
						if gate_tick in [2,22]:key(KEY_SPACE)
						if gate_tick>70 and a.hero.position.y<=205:key(KEY_E)
					elif gate_tick>44 and a.hero.position.y>263:key(KEY_E)
		await physics_frame
		if i%700==0:print(i," ",a.hero.position," ",a.hp," ",a.kills)
		if a.ended:
			print("END ",i," bank ",a.book.bank," items ",a.book.bag.size()," memories ",a.book.owned," save_err ",a.book.failed," HP ",a.hp," kills ",a.kills," route ",a.route)
			for n in 100:await physics_frame
			break
	current_scene.queue_free()
	for n in 8:await process_frame
	quit()
