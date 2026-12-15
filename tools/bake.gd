extends SceneTree
func _initialize():
	bake.call_deferred()
func bake():
	var vp=SubViewport.new()
	vp.size=Vector2i(160,112)
	vp.transparent_bg=true
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var r=preload("res://tools/rig.gd").new()
	vp.add_child(r)
	r.position=Vector2(80,88)
	r.scale=Vector2.ONE/3
	var points=[]
	for style in 3:
		r.style=style
		var sheet=Image.create(1440,1120,false,Image.FORMAT_RGBA8)
		for row in 10:
			for i in 15:
				var t=i/15.0
				r.clock=t*TAU/2.55
				r.phase=t
				r.run=float(row==1)
				r.air=float(row in [2,3])
				r.second=row==3
				r.falling=smoothstep(0.2,0.82,t)
				r.rush=sin(t*PI) if row==4 else 0.0
				r.strike=[-0.2,-0.44,-0.52,0.45,1.0,1.0,0.95,0.9,0.82,0.72,0.58,0.38,0.22,0.1,0.0][i] if row in [5,8,9] else 0.0
				r.combo=2 if row==9 else (1 if row==8 else 0)
				r.recoil=sin(t*PI) if row==6 else 0.0
				r.land=t if row==7 else 0.0
				r.queue_redraw()
				await RenderingServer.frame_post_draw
				if style==0:points.append([snappedf(r.palm.x,0.1),snappedf(r.palm.y,0.1),snappedf(r.brow.x,0.1),snappedf(r.brow.y,0.1)])
				var img=vp.get_texture().get_image()
				sheet.blit_rect(img,Rect2i(32,0,96,112),Vector2i(96*i,112*row))
		sheet.save_png("res://art/lam%d.png"%style)
	var f=FileAccess.open("res://scripts/sockets.gd",FileAccess.WRITE)
	f.store_string("extends RefCounted\nconst DATA = "+JSON.stringify(points)+"\n")
	quit()
