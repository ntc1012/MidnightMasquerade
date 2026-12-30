extends RefCounted

const NAMES={"market":"Oil lanterns","roofs":"Bell updraft","canal":"Flood channel","court":"Mirror gate","foundry":"Belt press"}
const NOTES={"market":"Ember ignites oil. Tide puts it out.","roofs":"Ride the bell. Wind calls a gust.","canal":"Storm electrifies water. Frost seals it.","court":"Holy turns shots on foes. Shadow breaks the mirror.","foundry":"Frost jams the press. Storm reverses the belt."}
const STEPS={
	"market":[[4,7,3],[8,5,3],[14,7,3],[18,6,4]],
	"roofs":[[3,7,4],[6,5,4],[10,3,5],[15,5,4],[19,7,4]],
	"canal":[[3,7,4],[8,6,2],[14,6,2],[17,7,5]],
	"court":[[4,6,5],[10,7,3],[14,6,5],[19,5,3]],
	"foundry":[[2,7,4],[6,5,3],[13,5,4],[17,7,5]]}
var paths=preload("res://scripts/crossroads.gd").new()
var props=preload("res://scripts/breakables.gd").new()
var zone=""
var second=Rect2()
var area=Rect2()
var elapsed=0.0
var mode=""
var remaining=0.0
var delay=0.0
var period=4.5
var active=false

func setup(g,room):
	zone="" if room.kind in ["shop","event","treasure","vault","boss"] else g.zone
	elapsed=0
	mode=""
	remaining=0
	delay=0
	active=false
	props.items.clear()
	paths.reset(room)
	second=Rect2()
	if zone=="":return
	var variant=g.Routes.ZONES[zone].pool.find(room.part)
	var offset=32*(posmod(variant,3)-1)
	var width={"market":108,"roofs":106,"canal":228,"court":22,"foundry":92}[zone]
	area=Rect2(363+offset-width/2,240,width,48)
	if zone=="court":area=Rect2(375+offset,102,width,186)
	g.layout.ledges=STEPS[zone].duplicate(true)
	paths.build(g,2 if room.kind=="arena" else posmod(variant+g.book.depth,3))
	var ledge=g.layout.ledges[1]
	if not is_instance_valid(paths.platform):ledge[0]+=posmod(variant,2)
	if variant>=2:g.layout.ledges[0][1]-=1
	g.layout.shards=[Vector2((ledge[0]+1)*32,ledge[1]*32-24)]
	props.setup(g,zone)
	period=5.2 if zone=="market" else 4.2
	if g.ascent.rank>=6:period*=0.84
	if g.ascent.rank>=8 and zone!="court":second=Rect2(150,240,66,48)

func touch(g,el,at,reach):
	g.secrets.touch(g,el,at,reach)
	props.touch(g,el,at,reach)
	if zone=="" or el<0 or not (area.grow(reach).has_point(at) or (second.has_area() and second.grow(reach).has_point(at))):return
	var next={"market":{0:"burn",7:"wet"},"roofs":{3:"gust",1:"still"},
		"canal":{2:"charge",1:"ice",6:"toxic"},"court":{5:"holy",4:"broken"},
		"foundry":{1:"jam",2:"reverse"}}[zone].get(el,"")
	if next=="" or mode==next:return
	mode=next
	remaining=2.6
	elapsed=0
	g.message(NAMES[zone].to_upper()+"   /   "+mode.to_upper())
	if g.vfx.magic.enabled:g.vfx.magic.contact(g,0,el,area.get_center())

func inside(p):
	return p.y>=237 and ((p.x>=area.position.x and p.x<=area.end.x) or (second.has_area() and p.x>=second.position.x and p.x<=second.end.x))

func reflect(g,bolt,old):
	if zone!="court" or mode=="broken" or (bolt.size()>3 and bolt[3]!=null):return
	var mid=area.get_center().x
	if bolt[0].y<area.position.y or (old-mid)*(bolt[0].x-mid)>0:return
	bolt[1].x*=-1
	if bolt.size()==3:bolt.append(mode=="holy")
	else:bolt[3]=mode=="holy"
	g.play("swap",-18)

func tick(g,dt):
	if zone=="":return
	paths.step(g,dt)
	if g.book.cleared:return
	props.tick(dt)
	elapsed=fposmod(elapsed+dt,period)
	remaining=maxf(0,remaining-dt)
	delay=maxf(0,delay-dt)
	if remaining==0:mode=""
	var cycle=elapsed>period-0.62
	active=cycle if mode=="" else mode in ["burn","gust","charge","toxic"]
	if zone=="court":return
	var pos=g.hero.position
	if zone=="foundry" and mode!="jam":
		var drift=dt*(-78 if mode=="reverse" else 56)
		if pos.x>175 and pos.x<532 and pos.y>=285:g.hero.position.x+=drift
		for m in g.mobs:
			if m.a.position.x>175 and m.a.position.x<532 and m.a.position.y>=235:m.a.position.x+=drift
	if not active or delay>0:return
	delay=0.55 if zone=="roofs" else 0.8
	if inside(pos):
		if zone=="roofs":g.hero.velocity.y=-485
		else:g.damage(false,0,"hazard")
	if g.ended:return
	for m in g.mobs.duplicate():
		if m not in g.mobs or not inside(m.a.position):continue
		if zone=="roofs":g.reactions.control.apply(g,m,"lift",0.35)
		else:g.harm(m,3 if zone=="foundry" else 2,0,false,false,false,{"dot":true,"environment":true})
		if g.book.panel!="" or g.ended:break

func draw(g):
	props.draw(g)
	paths.draw(g)
	if zone=="":return
	var mid=area.get_center().x
	var warn=mode=="" and period-elapsed<1.52
	var tone=Color("ff4d5d" if active else ("ffc05a" if warn else "f5b968"))
	if mode in ["ice","jam","wet","still"]:tone=Color("80edff")
	if zone=="roofs":tone=Color("7effdc")
	if zone=="court":
		if mode=="broken":return
		tone=Color("ffda6b" if mode=="holy" else "ce8cff")
		g.draw_rect(area,Color(tone,0.18))
		for side in [-1,1]:
			g.draw_line(Vector2(mid+side*10,102),Vector2(mid+side*10,288),tone,2)
		for i in 7:
			var p=Vector2(mid,120+i*24)
			g.draw_arc(p,6+sin(elapsed*4+i),0,TAU,4,tone,1.5)
		return
	if zone=="foundry":
		for i in 16:
			var x=180+fposmod(i*22+(0 if mode=="jam" else elapsed*(-78 if mode=="reverse" else 56)),352)
			g.draw_line(Vector2(x,281),Vector2(x+6,287),tone,3)
		var y=263 if active else (135 if warn else 84)
		for side in [-1,1]:g.draw_line(Vector2(mid+side*26,0),Vector2(mid+side*26,y),Color("584964"),6)
		g.draw_rect(Rect2(mid-46,y-12,92,24),Color("30293e"))
		for i in 8:g.draw_line(Vector2(mid-44+i*11,y+9),Vector2(mid-36+i*11,y-9),tone,5)
	if zone=="canal":
		if mode=="toxic":tone=Color("a3ff4b")
		var water=Color("369be4aa") if mode!="ice" else Color("99f3ffff")
		g.draw_rect(Rect2(area.position.x,266,area.size.x,22),water)
		for i in 38:
			var p=Vector2(area.position.x+6*i,266+(0 if mode=="ice" else sin(i+elapsed*6)*3))
			g.draw_line(p,p+Vector2(6,0),tone if active else Color("aeffff"),2)
	if zone=="market":
		for side in [-1,1]:
			var p=Vector2(mid+side*45,212)
			g.draw_line(p-Vector2(0,84),p,Color("311e36"),2)
			g.draw_rect(Rect2(p-Vector2(6,9),Vector2(12,18)),tone)
			g.draw_rect(Rect2(p-Vector2(9,12),Vector2(18,4)),Color("321f30"))
	if second.has_area():
		g.draw_rect(second,Color(tone,0.42 if active else (0.25 if warn else 0.09)))
		g.draw_line(Vector2(150,286),Vector2(216,286),tone,3)
	if active or warn:g.draw_rect(area,Color(tone,0.25 if active else 0.12))
	g.draw_line(Vector2(area.position.x,286),Vector2(area.end.x,286),tone,3)
	for i in 15:
		var t=fposmod(i*0.43+elapsed*1.8,1.0)
		var p=Vector2(area.position.x+i*area.size.x/15,285-t*((122 if zone=="roofs" else 44) if active else 10))
		g.draw_line(p,p-Vector2(0,9 if active else 3),Color(tone,1-t),3)
	if warn and not active:
		g.draw_line(Vector2(mid-40,228),Vector2(mid+40,228),Color("28192e"),4)
		g.draw_line(Vector2(mid-40,228),Vector2(mid-40+80*(elapsed-period+1.52)/0.9,228),tone,3)
