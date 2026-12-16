extends RefCounted

# Adventurer cells are 50 x 37. Entries are grip X, grip Y and direction
# in degrees from the right. The glove is painted over the grip.
const MAIN={
	38:[17,26,151],39:[17,25,153],40:[16,24,155],41:[16,25,153],
	42:[14,26,155],43:[15,24,170],
	47:[28,12,210],48:[27,12,202],49:[26,12,193],
	52:[16,24,168],53:[23,18,46],54:[22,18,66],58:[16,21,180],
	59:[29,23,-47],60:[28,25,-49],61:[27,26,-53],
	96:[22,15,143],99:[16,10,211],102:[22,11,144],
	8:[34,21,43],9:[30,22,38],10:[27,23,35],
	11:[22,18,162],12:[27,22,41],13:[30,23,37],
	14:[20,27,151],15:[20,28,156],16:[29,9,-48],17:[28,9,-57],
	22:[24,9,-50],23:[24,9,-47],
	24:[18,33,179],25:[17,33,180],26:[17,33,180],27:[18,32,177],28:[19,31,173]
}
const SECOND={
	38:[31,24,31],39:[31,23,26],40:[31,22,20],41:[31,23,26],
	42:[32,24,8],43:[31,25,-22],44:[33,12,-50],45:[33,14,-39],
	46:[32,15,-20],47:[30,14,-36],48:[29,14,-26],49:[28,14,-10],
	50:[32,25,24],51:[32,26,38],52:[32,26,43],
	53:[34,22,-24],54:[34,22,-42],55:[32,26,6],56:[32,28,18],
	57:[32,28,25],58:[32,27,37],97:[32,19,8],98:[32,18,28],99:[32,18,42],
	8:[23,25,156],9:[24,24,167],10:[34,22,16],
	11:[36,19,10],12:[33,20,-16],13:[24,23,158]
}
const ARC=[44,45,46,50,51,55,56,57,97,98,100,101,103,104,105,106,107,108]
const METAL=[0xc2c8f0ff,0xa5aeeaff,0x85909fff,0xebc659ff]
var cache={}

func paint(cell,icon,grip,scale):
	var pivot=Vector2(grip[0],grip[1])
	var rot=deg_to_rad(grip[2])+3*PI/4
	var x_axis=Vector2.RIGHT.rotated(-rot)/scale
	var y_axis=Vector2(-x_axis.y,x_axis.x)
	for y in 37:
		var uv=Vector2(26,26)+x_axis*(0.5-pivot.x)+y_axis*(y+0.5-pivot.y)
		for x in 50:
			if uv.x>=0 and uv.y>=0 and uv.x<32 and uv.y<32:
				var pixel=icon.get_pixel(int(uv.x),int(uv.y))
				if pixel.a>0.5:cell.set_pixel(x,y,pixel)
			uv+=x_axis

func sheet(g,atlas,w):
	var el=g.cards.slots[0]
	var key=w*10+el+1
	if cache.has(key):return cache[key]
	var body=atlas.get_image()
	body.convert(Image.FORMAT_RGBA8)
	var icon=null
	var tint=Color(g.cards.COLORS[el]) if el>=0 else Color.WHITE
	if g.stage.steel[w]:
		var id=g.stage.SKINS[w][el+1]
		icon=g.stage.steel[w].get_image().get_region(Rect2i(id%6*32,int(id/6)*32,32,32))
	for frame in 109:
		var main=icon!=null and MAIN.has(frame)
		var second=icon!=null and w==2 and SECOND.has(frame)
		var arc=frame in ARC
		if not main and not second and not arc:continue
		var pos=Vector2i(frame%7*50,int(frame/7)*37)
		var cell=body.get_region(Rect2i(pos.x,pos.y,50,37))
		if arc or (main and frame>=38):
			for y in 37:
				for x in 50:
					var pixel=cell.get_pixel(x,y)
					if pixel.to_rgba32() not in METAL:continue
					if main:cell.set_pixel(x,y,Color.TRANSPARENT)
					elif el>=0:cell.set_pixel(x,y,pixel.lerp(tint,0.54))
		var layer=Image.create_empty(50,37,false,Image.FORMAT_RGBA8)
		if second:paint(layer,icon,SECOND[frame],0.36)
		if main:
			var grip=MAIN[frame]
			var scale=[0.46,0.60,0.36][w]
			# Fit the tip within the authored cell during low and rear guards.
			var ray=Vector2.RIGHT.rotated(deg_to_rad(grip[2]))
			var room_x=(49-grip[0]) if ray.x>0 else grip[0]-1
			var room_y=(36-grip[1]) if ray.y>0 else grip[1]-1
			scale=minf(scale,minf(room_x/maxf(absf(ray.x),0.01),room_y/maxf(absf(ray.y),0.01))/36.0)
			paint(layer,icon,grip,scale)
		layer.blend_rect(cell,Rect2i(0,0,50,37),Vector2i.ZERO)
		body.blit_rect(layer,Rect2i(0,0,50,37),pos)
	cache[key]=ImageTexture.create_from_image(body)
	return cache[key]
