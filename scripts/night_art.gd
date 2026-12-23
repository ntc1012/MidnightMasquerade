extends RefCounted

const ROOT="res://art/local_trial/night/"
static var cache={}

static func asset(id):
	if not cache.has(id):
		var path=ROOT+id+".png"
		cache[id]=load(path) if ResourceLoader.exists(path) else null
	return cache[id]

static func weather(canvas,g,near):
	if g.vfx.quality==0 or not g.vfx.weather.enabled:return false
	var sheet=asset(g.zone)
	if not sheet:return false
	if not near and g.vfx.quality<2:return true
	var side=sheet.get_height()
	var step=side*2
	var drift=1.17 if near else 0.62
	var origin=g.cam.position-Vector2(400,225)
	var start=origin-Vector2(fposmod(origin.x*drift,step),fposmod(origin.y*drift,step))
	var fps=16 if g.zone=="roofs" else 9
	var color=Color("d3a6ff") if g.zone=="court" else Color.WHITE
	color.a=0.48 if near else 0.24
	for x in range(0,800+step,step):
		for y in range(0,450+step,step):
			var frame=int(g.time*fps+(0 if near else 5))%int(sheet.get_width()/side)
			canvas.draw_texture_rect_region(sheet,Rect2(start.round()+Vector2(x,y),Vector2.ONE*step),Rect2(frame*side,0,side,side),color)
	if near and g.zone=="roofs" and asset("splash"):
		for block in g.layout.ledges:
			for i in range(0,block[2],4):
				var w=mini(4,block[2]-i)*32
				canvas.draw_texture_rect_region(asset("splash"),Rect2((block[0]+i)*32,block[1]*32-15,w,16),Rect2((int(g.time*16)+i+block[0])%8*128,0,w,16),Color(1,1,1,0.65))
	return true
