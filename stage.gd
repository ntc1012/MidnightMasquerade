extends Node2D
const Model=preload("res://player/motion.gd")
const FLOOR_Y=262
const INK=Color("131e29")
const FAR=Color("516575")
var m=Model.new()
var skin=preload("res://player/silhouette.gd").new()
var stick=false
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
		KEY_B:stick=not stick
		KEY_L:m.begin(11)
		KEY_W,KEY_SHIFT,KEY_K,KEY_H,KEY_F:
			demo=false
			m.action({KEY_W:5,KEY_SHIFT:6,KEY_K:7,KEY_H:8,KEY_F:9}[e.keycode])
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
		if demo_time<0.01:m.x=98
		if demo_time>0.6 and demo_time<1.8:axis=1
		for cue in [2.04,2.22,2.46,2.72,4.1,4.28,4.52,4.78]:
			if demo_time>=cue and demo_time<cue+1.0/240:m.strike()
		for cue in [[6.0,5],[6.8,6],[7.28,7],[7.86,8],[8.36,9]]:
			if demo_time>=cue[0] and demo_time<cue[0]+1.0/240:m.action(cue[1])
		zoom=demo_time>=3.79
		demo_time+=1.0/240
		if demo_time>9.58:
			if capture:get_tree().quit()
			else:reset()
	m.step(1.0/240,axis)

func _process(dt):
	if not paused:
		var factor=.32 if slow or (demo and demo_time>4.04 and demo_time<5.54) else 1.0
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
	if fx:
		for i in range(1,m.trail.size()):
			var a=m.trail[i-1]
			var b=m.trail[i]
			var va=a[0]+Vector2((a[3]-m.x)*m.facing,0)
			var vb=b[0]+Vector2((b[3]-m.x)*m.facing,0)
			var fade=clampf(1-(m.clock-a[2])/.075,0,1)
			var inner=(va-p.hand).normalized()
			var outer=(vb-p.hand).normalized()
			if m.attack in [3,4,11]:
				inner=Vector2.UP
				outer=Vector2.UP
			var w=(6 if m.attack==4 else (3 if m.attack==3 else 9))*fade
			if va.distance_to(vb)>0.001:
				draw_colored_polygon([va,vb,vb-outer*w,va-inner*w],Color("fafcff",fade*.85))
				draw_line(va,vb,Color("668294",fade),.9)
	if stick:
		for i in [1,0]:
			var leg=p.legs[i]
			chain([leg[0],leg[1],leg[2],leg[2]+Vector2(3.8,.6)],FAR if i else INK,2.45)
		chain([p.shoulder,p.other,p.free],FAR,2.25)
		chain([p.hip,p.neck],INK,3.45)
		draw_circle(p.head,4.1,INK)
		chain([p.shoulder,p.elbow,p.hand],INK,2.45)
	else:
		skin.draw_body(self,m)
	var g=p.hand+p.blade*3
	var crossbar=p.blade.orthogonal()*3.4
	draw_line(p.hand-p.blade*3.6,p.tip,INK,2.6)
	var edge=p.blade.orthogonal()
	draw_colored_polygon([g+edge*1.6,p.tip-p.blade*4+edge*1.6,p.tip-edge,p.tip-p.blade*16-edge*1.4,g-edge],Color("253644"))
	draw_line(g+edge*.83,p.tip,Color.WHITE,1.0)
	for i in 3:draw_line(p.hand-p.blade*i-edge,p.hand-p.blade*(i+1)+edge,Color("a4b1b8"),.55)
	draw_line(g-crossbar,g+crossbar,INK,1.7)
	draw_circle(p.hand,1.8,INK)

func label(x,y,msg,size=11,c=INK):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func _draw():
	var z=2.25 if zoom else 1.0
	var pos=Vector2(clampf(m.x,124,516) if zoom else m.x,FLOOR_Y)
	draw_set_transform(pos,0,Vector2(z,.13*z))
	draw_circle(Vector2.ZERO,18,Color("40556970"))
	draw_set_transform(pos-Vector2(0,m.lift*z),0,Vector2(z*m.facing,z))
	actor()
	draw_set_transform(Vector2.ZERO)
	rect(self,0,0,640,35,"172631")
	label(16,22,"PHONG    /    PHÒNG THỬ      F1  TRỞ VỀ",12,Color("e8f0f5"))
	label(450,22,"TỊCH THÀNH       0.3.5",12,Color("b3cad7"))
	var state="CHẠY" if m.running else ["ĐỨNG","01   /   BỔ","02   /   HẤT","03   /   ĐÂM","04   /   XOAY","NHẢY","NÉ","ĐỠ","TRÚNG ĐÒN","NGÃ","TRÊN KHÔNG","PHẢN KÍCH"][m.attack]
	rect(self,70,54,118,21,"e8f0f5dc")
	label(78,69,state)
	label(410,68,("RIG    " if stick else "INK    ")+("PAUSE" if paused else ("DEMO" if demo else "LIVE"))+("   /   SLOW" if slow or (demo and demo_time>4.04 and demo_time<5.54) else ""))
	if m.attack:
		var span=m.CLIPS[m.attack][-1][0]
		rect(self,70,76,118,2,"90a4b0")
		rect(self,70,76,118*minf(1,m.elapsed/span),2,"182735")
	rect(self,0,314,640,46,"172631")
	label(16,333,"A D  Chạy    J  Chém    W  Nhảy    SHIFT  Né    K  Đỡ    L  Phản kích    H / F  Đau / Ngã    R  Đặt lại",12,Color("edf5fa"))
	label(16,351,"TAB  Tự diễn     B  Xương     Z  Phóng to     V  Vệt kiếm     SPACE  Dừng     .  Bước     S  Chậm",11,Color("a3bbc9"))
