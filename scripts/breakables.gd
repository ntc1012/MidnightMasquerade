extends RefCounted

const Night=preload("res://scripts/night_art.gd")
const COLORS={"wood":"fda85a","ice":"88e8ff","venom":"adf65c","pot":"ffd66d"}
var items=[]

func setup(g,zone):
	items.clear()
	if zone=="":return
	var ledge=g.layout.ledges.back()
	var kind={"market":"wood","roofs":"ice","canal":"venom","court":"ice","foundry":"venom"}[zone]
	items=[{"kind":kind,"p":Vector2(196,272),"age":-1.0},
		{"kind":"pot","p":Vector2((ledge[0]+1)*32,ledge[1]*32-16),"age":-1.0}]

func touch(g,element,at,radius):
	for item in items:
		if item.age>=0 or at.distance_to(item.p)>radius+17:continue
		item.age=0.0
		g.play("ring0",-18,1.3)
		if item.kind=="pot":
			g.book.purse+=1
			g.arena.paths.door=true
			g.message("HIDDEN STALL   /   G AFTER CLEAR")
			continue
		var ignite=item.kind=="wood" and element==0
		var toxic=item.kind=="venom" and element!=7
		var chill=item.kind=="ice" and element!=0
		if ignite or toxic or chill:
			g.effect("fire-pillar" if ignite else ("poison-cloud" if toxic else "ice-spike"),item.p,0.8,1.5)
			var count=0
			for m in g.mobs.duplicate():
				if m.a.position.distance_to(item.p)>100:continue
				if toxic:g.reactions.poison(g,m,false,2 if element==6 else 1)
				elif chill and not m.boss:m.slow_until=maxf(m.get("slow_until",0.0),g.time+(1.6 if element==1 else 0.8))
				else:g.harm(m,3 if ignite else 1,0,false,false,false,{"dot":true,"environment":true})
				count+=1
				if count>=3 or g.book.panel!="" or g.ended:break

func tick(dt):
	for item in items:
		if item.age>=0:item.age+=dt

func draw(g):
	for item in items:
		var t=item.age
		if t>=0.48:continue
		var p=item.p
		var tex=Night.asset(item.kind)
		var color=Color(COLORS[item.kind])
		if tex and item.kind!="pot":
			g.draw_texture_rect_region(tex,Rect2(p-Vector2(32,32),Vector2(64,64)),Rect2(maxi(0,int(t*16))*64,0,64,64))
		elif t<0:
			var box=Rect2(p-Vector2(16,16),Vector2(32,32))
			if tex:g.draw_texture_rect_region(tex,box,Rect2(0,0,16,16))
			else:
				g.draw_rect(box,color.darkened(0.68))
				g.draw_rect(box,color,false,2)
				g.draw_line(box.position,box.end,color,2)
		if t>=0:
			for j in 6:
				var q=p+Vector2(55*cos(j*2.4),-100+10*j+180*t)*t
				g.draw_rect(Rect2(q,Vector2.ONE*4),Color(color,1-t*2))
			if item.kind=="pot":g.world_text(p-Vector2(12,25+t*55),"+1",13,color)
