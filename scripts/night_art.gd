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

static func backdrop(canvas,g):
	var corner=g.cam.position-Vector2(400,225)
	var altitude=clampf((156-g.cam.position.y)/480.0,0,1)
	if altitude>0 and asset("forest0"):
		for i in 4:
			var tex=asset("forest%d"%i)
			if not tex:continue
			var scroll=fposmod(g.stroll*g.framing.DRIFT[i],880)
			for j in 2:
				canvas.draw_texture_rect(tex,Rect2(corner+Vector2(j*880-scroll-40,-28),Vector2(880,495)),false,Color(0.76,0.8,1,altitude))
	if altitude>=1:return
	var forge=g.zone=="foundry"
	var strip=asset("shops28" if g.zone=="market" else "street28")
	if strip and not forge:
		for i in range(-1,3):
			var x=roundf(g.stroll*0.25)+i*800+floorf(g.stroll*0.75/800)*800
			canvas.draw_texture_rect(strip,Rect2(x,88,800,200),false,Color(0.62,0.69,0.89,0.58*(1-altitude)))
	if not forge and g.zone!="market":return
	var tex=asset("forge" if forge else "skyline")
	if not tex:return
	var size=Vector2(384,256) if forge else Vector2(735,540)
	var left=floorf(g.stroll*0.75/size.x)*size.x+roundf(g.stroll*0.25)
	var tint=Color("6093b286") if forge else Color("c89adbb0")
	for i in range(-1,4):
		var pos=Vector2(left+i*size.x,288-size.y)
		canvas.draw_texture_rect(tex,Rect2(pos,size),false,tint)

static func residents(g):
	if g.book.node().kind=="treasure" and not g.champions.secret and asset("trader"):
		var frame=int(g.time*6)%10
		g.draw_texture_rect_region(asset("trader"),Rect2(239,208,80,80),Rect2(frame*80,0,80,80))
	elif g.zone=="market" and asset("keeper") and not g.book.stop:
		g.draw_texture_rect_region(asset("keeper"),Rect2(700,240,48,48),Rect2(int(g.time*5)%4*32,0,32,32),Color("cba8b3"))
	if g.zone=="canal" and asset("water"):
		for i in range(int(g.stroll/64),int(g.stroll/64)+15):
			g.draw_texture_rect_region(asset("water"),Rect2(i*64,329,64,16),Rect2(int(g.time*6)%4*64,0,64,16),Color("78b8eaba"))

static func font(size):
	var key="body.ttf" if size>=18 else "title.ttf"
	if not cache.has(key):
		var variation=FontVariation.new()
		var path=ROOT+key
		if not ResourceLoader.exists(path):
			cache[key]=ThemeDB.fallback_font
			return cache[key]
		var source=load(path)
		variation.base_font=source
		variation.spacing_glyph=1
		variation.variation_transform=Transform2D.IDENTITY.scaled(Vector2(1.14,1.4))
		cache[key]=variation
	return cache[key]
