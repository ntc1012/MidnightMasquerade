extends Node2D

const Routes=preload("res://scripts/routes.gd")
const TOWN=preload("res://art/places/town.png")
const IRON=preload("res://art/places/iron.png")
const FACTORY=preload("res://art/places/factory.png")
const COLUMN=preload("res://art/places/columns.png")
const STONE=preload("res://art/places/textures.png")
# Source grid, frame count, seconds per frame and opacity.
const AIR={
	"market":[preload("res://art/places/fireflies.png"),96,64,40,0.08,0.65],
	"roofs":[preload("res://art/places/snowfall.png"),128,128,96,0.07,0.52],
	"canal":[preload("res://art/places/rising-embers.png"),64,96,30,0.08,0.8],
	"court":[preload("res://art/places/magic-motes.png"),64,64,24,0.08,0.75]
}

var zone
var ledges

static func attach(map,id,groups):
	var decor=new()
	decor.name="Scenery"
	map.z_index=-1
	decor.zone=id
	decor.ledges=groups
	if id not in ["market","foundry"]:
		# The original one-way cells remain the authority for physics.
		map.self_modulate.a=0
	map.add_child(decor)

static func rest(map):
	var decor=map.get_node_or_null("Scenery")
	if decor==null:return
	map.self_modulate.a=1
	decor.zone="arcade"
	decor.ledges=[]
	decor.queue_redraw()

static func atmosphere(canvas,id,clock,scroll):
	if not AIR.has(id):return
	var clip=AIR[id]
	var size=Vector2(clip[1],clip[2])
	var step=192 if id=="roofs" else 144
	for j in range(maxi(0,int(scroll/step)-1),int((scroll+800)/step)+1):
		var frame=(int(clock/clip[4])+j*13)%clip[3]
		var source=Rect2(Vector2(frame%8,int(frame/8))*size,size)
		var y=80 if id=="roofs" else 155+(j*39)%60
		if id=="canal":y=144
		canvas.draw_texture_rect_region(clip[0],Rect2(j*step,y,size.x*1.5,size.y*1.5),source,Color(1,1,1,clip[5]))

func stamp(tex,src,x,y,w,h,tint=Color.WHITE):
	draw_texture_rect_region(tex,Rect2(x,y,w,h),src,tint)

func crossings():
	var gap=Routes.GAP
	var bridge=Routes.BRIDGE
	for hole in [gap,bridge]:
		var left=hole.position.x
		var width=hole.size.x
		draw_rect(Rect2(left,288,width,132),Color("120e25"))
		for i in 6:
			draw_rect(Rect2(left+i*3,288,width-i*6,132),Color("07041829"))
		for x in [left-4,left+width]:
			draw_rect(Rect2(x,288,4,120),Color("744856"))
			draw_rect(Rect2(x,288,4,6),Color("ffd898"))
	for i in 6:
		var x=gap.position.x+8+i*16
		draw_colored_polygon(PackedVector2Array([Vector2(x-7,349),Vector2(x,311),Vector2(x+7,349)]),Color("d45866"))
		draw_line(Vector2(x,311),Vector2(x-3,326),Color("ffb398"),2)
	var start=bridge.position.x
	for x in [start,start+bridge.size.x]:
		draw_rect(Rect2(x-3,246,6,49),Color("4f3442"))
		draw_rect(Rect2(x-4,243,8,5),Color("ffca79"))
	for i in 10:
		var x=start+i*16
		var y=248+round(21*sin(i*PI/10))
		var next=248+round(21*sin((i+1)*PI/10))
		draw_line(Vector2(x,y),Vector2(x+16,next),Color("cd9368"),2)
		draw_line(Vector2(x,y),Vector2(x,288),Color("785666"),2)
		draw_rect(Rect2(x,288,15,12),Color("995345" if i%2 else "764353"))
		draw_rect(Rect2(x,288,15,3),Color("ffcd86"))
		draw_rect(Rect2(x+6,293,3,3),Color("371930"))

func _draw():
	if zone=="arcade":
		for x in [111,247,389,557]:
			stamp(TOWN,Rect2(544,32,160,128),x-64,186,128,102,Color("ab89b9"))
			stamp(TOWN,Rect2(496,0,160,16),x-68,174,136,14)
		return
	for group in ledges:
		if group[1]>3:continue
		var left=group[0]*32
		var y=group[1]*32
		var width=group[2]*32
		for i in range(4,width,16):
			draw_rect(Rect2(left+i,y-31,3,31),Color("211930"))
			draw_rect(Rect2(left+i,y-32,3,3),Color("f4bd7b"))
		draw_rect(Rect2(left,y-29,width,3),Color("3a2439"))
		draw_rect(Rect2(left,y-28,width,1),Color("b78365"))
		for x in [left+5,left+width-10]:
			draw_line(Vector2(x,y+12),Vector2(x,y+42),Color("251728"),2)
			draw_rect(Rect2(x-4,y+40,10,15),Color("241832"))
			draw_rect(Rect2(x-2,y+42,6,10),Color("ffce81"))
	if zone=="foundry":
		crossings()
		return
	if zone=="market":
		for i in 8:
			if i in [2,5]:continue
			stamp(TOWN,Rect2(272,96,32,64),138+i*236,240,24,48,Color("f7cb9fc9"))
		crossings()
		return
	if zone=="canal":
		for i in 9:
			if i in [2,5]:continue
			var x=120+i*211
			var height=[82,112,64][i%3]
			stamp(FACTORY,Rect2(199,0,62,104),x,288-height,62,height,Color("d585689c"))
			stamp(IRON,Rect2(176,128,32,32),x-21,256,32,32,Color("b9899db3"))
	elif zone=="court":
		for group in ledges:
			if group[1]<4 or group[0]==17:continue
			var y=group[1]*32+16
			var x=group[0]*32
			var width=group[2]*32
			var pillars=[x+width/2-20] if width<150 else [x+12,x+width-52]
			for left in pillars:
				stamp(COLUMN,Rect2(224,48,32,54),left,y,40,288-y,Color(1.4,1.1,1.65,0.84))
	elif zone=="roofs":
		for i in 9:
			if i in [2,5]:continue
			var x=156+i*210
			var height=[37,53,42][i%3]
			stamp(TOWN,Rect2(272,64,32,32),x,288-height,36,height,Color("988fc6"))
			if i%2==1:
				stamp(TOWN,Rect2(461,37,27,42),x+4,249-height,27,42,Color("bbb9ef"))
	draw_rect(Rect2(0,288,1920,96),Color("100d20"))
	for x in range(0,1920,32):
		match zone:
			"roofs":
				stamp(TOWN,Rect2(496+x%224,0,32,16),x,288,32,16,Color("c9caff"))
				stamp(TOWN,Rect2(488,32,32,48),x,304,32,48,Color("6567a8"))
			"canal":
				stamp(IRON,Rect2(96+x%64,128,32,32),x,288,32,32)
				stamp(IRON,Rect2(176,128,32,32),x,320,32,32,Color("975967"))
			"court":
				stamp(STONE,Rect2(112+x%64,0,32,32),x,288,32,32,Color("9857ac"))
				stamp(STONE,Rect2(112+x%64,0,32,32),x,320,32,32,Color("4f386c"))
	rim(0,288,1920)
	crossings()
	for group in ledges:
		var x=group[0]*32
		var y=group[1]*32
		var width=group[2]*32
		for i in group[2]:
			var at=x+i*32
			match zone:
				"roofs":
					stamp(TOWN,Rect2(32+i%2*32,16,32,16),at,y,32,16,Color("b7caff"))
				"canal":
					stamp(IRON,Rect2(80,96,32,16),at,y,32,16)
				"court":
					stamp(STONE,Rect2(48,176,16,16),at,y,32,10,Color("d980ed"))
					stamp(COLUMN,Rect2(224,48,32,6),at,y+10,32,6)
		for edge in [x+6,x+width-14]:
			if zone=="court":
				draw_colored_polygon(PackedVector2Array([Vector2(edge,y+16),Vector2(edge+8,y+16),Vector2(edge+4,y+25)]),Color("edacff"))
			elif zone=="canal":
				stamp(IRON,Rect2(112,128,8,16),edge,y+15,8,13)
			else:
				draw_line(Vector2(edge+4,y+15),Vector2(edge+4,y+21),Color("f9be77"),2)
		rim(x,y,width)

func rim(x,y,width):
	var hue={"roofs":"a5e9ff","canal":"ffaf57","court":"ffceff"}[zone]
	draw_rect(Rect2(x,y,width,2),Color(hue))
	draw_rect(Rect2(x,y+2,width,1),Color("271729"))
