extends Node2D
const Model=preload("res://player/motion.gd")
const FLOOR_Y=262
const INK=Color("131e29")
const FAR=Color("516575")
var m=Model.new()
var paused=false
var slow=false
var zoom=false
var fx=true
var demo=false
var demo_time=0.0
var capture=false
var frame=0
var elapsed_acc=0.0
var bg=Node2D.new()

func _ready():
	capture=OS.get_cmdline_user_args().has("capture")
	demo=capture
	add_child(bg)
	bg.z_index=-2
	bg.draw.connect(city)
	m.step(0,0)

func _unhandled_key_input(e):
	if not e.pressed or e.echo:return
	match e.keycode:
		KEY_ESCAPE:get_tree().quit()
		KEY_SPACE:paused=not paused
		KEY_S:slow=not slow
		KEY_Z:zoom=not zoom
		KEY_V:fx=not fx
		KEY_PERIOD:
			paused=true
			for i in 4:tick()
		KEY_TAB:
			demo=not demo
			reset()
		KEY_R:reset()
		KEY_J:
			demo=false
			m.strike()
		KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT:demo=false

func reset():
	m=Model.new()
	m.step(0,0)
	paused=false
	demo_time=0
	zoom=false
	elapsed_acc=0

func tick():
	var axis=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	if demo:
		axis=0
		if demo_time<0.01:m.x=182
		if demo_time>0.6 and demo_time<1.8:axis=1
		for cue in [2.15,2.32,3.58,3.75,5.5,5.68]:
			if demo_time>=cue and demo_time<cue+1.0/240:m.strike()
		zoom=demo_time>=3.21 and demo_time<6.55
		demo_time+=1.0/240
		if demo_time>7.0:
			if capture:get_tree().quit()
			else:reset()
	m.step(1.0/240,axis)

func _process(dt):
	if not paused:
		var factor=.32 if slow or (demo and demo_time>3.39 and demo_time<4.53) else 1.0
		elapsed_acc+=minf(.06,dt)*factor
		while elapsed_acc>=1.0/240:
			tick()
			elapsed_acc-=1.0/240
	queue_redraw()
	if capture:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://captures/%04d.png"%frame)
		frame+=1

func rect(node,x,y,w,h,col):
	node.draw_rect(Rect2(round(x),round(y),w,h),Color(col))

func city():
	var rng=RandomNumberGenerator.new()
	rng.seed=109
	for y in 264:
		bg.draw_line(Vector2(0,y),Vector2(640,y),Color("a9bccb").lerp(Color("edf3f4"),y/264.0))
	bg.draw_circle(Vector2(431,101),38,Color("e8eff1"))
	for i in 2:
		var x=-10
		while x<640:
			var width=rng.randi_range(16,54)
			var y=rng.randi_range(61+i*38,183+i*20)+int(49*sin(x*.005))
			var color=["adc0cd","96adbd"][i]
			rect(bg,x,y,width,262-y,color)
			rect(bg,x+4,y-5,width/2,6,color)
			rect(bg,x+7,y-14,1,14,color)
			rect(bg,x,y,5,262-y,"718ea32e")
			for j in range(y+4,260,7):
				rect(bg,x+7,j,width-10,2,"e4f0f44a")
			x+=width+rng.randi_range(1,8)
	for y in range(110,262):
		rect(bg,0,y,640,1,Color("eef4f5",.18+.75*(y-110)/152.0))
	for x in [0,588]:
		rect(bg,x,35,52,227,"768d9e")
		for y in range(44,262,14):
			rect(bg,x,y,52,9,"9fb3c0")
			for i in 4:rect(bg,x+12*i,y,2,9,"778e9e")
		rect(bg,x+19,35,2,227,"586f80")
	rect(bg,0,262,640,98,"889faf")
	rect(bg,0,262,640,2,"435a6c")
	rect(bg,0,264,640,1,"d9e4ea")
	for i in 230:
		rect(bg,rng.randi_range(0,640),rng.randi_range(266,320),rng.randi_range(2,39),1,"c9d8df50")
	for x in range(0,640,32):
		rect(bg,x,264,1,5 if x%128==0 else 2,"566c79")

func chain(pts,c,w):
	for i in range(1,pts.size()):draw_line(pts[i-1],pts[i],c,w)
	for p in pts:draw_circle(p,w*.56,c)

func actor():
	var p=m.pose
	for i in [1,0]:
		var leg=p.legs[i]
		var foot=leg[2]
		chain([leg[0],leg[1],foot,foot+Vector2(3.8,.6)],FAR if i else INK,2.45)
	chain([p.shoulder,p.other,p.free],FAR,2.25)
	chain([p.hip,p.neck],INK,3.45)
	draw_circle(p.head,4.1,INK)
	draw_line(p.head+Vector2(1,-.5),p.head+Vector2(4,-.5),Color("e2edf2"),1)
	chain([p.shoulder,p.elbow,p.hand],INK,2.45)
	if fx:
		for i in range(1,m.trail.size()):
			var a=m.trail[i-1]
			var b=m.trail[i]
			var fade=clampf(1-(m.clock-a[2])/.075,0,1)
			draw_colored_polygon([a[0],b[0],b[0].lerp(b[1],.36),a[0].lerp(a[1],.36)],Color("fafcff",fade*.69))
			draw_line(a[0],b[0],Color("668294",fade),.9)
	var g=p.hand+p.blade*3
	var crossbar=p.blade.orthogonal()*3.4
	draw_line(p.hand-p.blade*3.6,p.tip,INK,2.15)
	draw_line(g,p.tip,Color.WHITE,.94)
	draw_line(g-crossbar,g+crossbar,INK,1.7)
	draw_circle(p.hand,1.8,INK)

func label(x,y,msg,size=11,c=INK):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func _draw():
	var z=2.55 if zoom else 1.0
	var pos=Vector2(clampf(m.x,124,516) if zoom else m.x,FLOOR_Y)
	draw_set_transform(pos,0,Vector2(z,.13*z))
	draw_circle(Vector2.ZERO,18,Color("40556970"))
	draw_set_transform(pos,0,Vector2(z*m.facing,z))
	actor()
	draw_set_transform(Vector2.ZERO)
	rect(self,0,0,640,35,"172631")
	label(16,22,"MIDNIGHT  /  MASQUERADE     +     V2",12,Color("e8f0f5"))
	label(450,22,"MOTION STUDY       0.1.0",12,Color("b3cad7"))
	var state=["RUN" if m.running else "IDLE","01   /   DOWN","02   /   RISE"][m.attack]
	rect(self,70,54,118,21,"e8f0f5dc")
	label(78,69,state)
	label(460,68,("PAUSE" if paused else ("DEMO" if demo else "LIVE"))+("   /   SLOW" if slow else ""))
	if m.attack:
		var span=m.CLIPS[m.attack][-1][0]
		rect(self,70,76,118,2,"90a4b0")
		rect(self,70,76,118*m.elapsed/span,2,"182735")
	rect(self,0,314,640,46,"172631")
	label(16,333,"A D   Move      J   Cut / Chain      TAB   Demo      Z   Zoom      V   Trail      R   Reset",12,Color("edf5fa"))
	label(16,351,"SPACE   Pause      .   Step      S   Slow      ESC   Exit",11,Color("a3bbc9"))
