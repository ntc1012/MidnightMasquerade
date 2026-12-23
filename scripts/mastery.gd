extends RefCounted

enum {FLURRY, RIPOSTE, SUNDER, QUAKE, KEEN, BLEED, PIERCE, FAN, FLOW, RISE}
const PATHS=[
	["Silk Flurry","20% shorter swings","Keep attacking with J"],
	["Mirror Edge","+4 counter damage","Parry window +0.05s"],
	["Iron Splitter","+2 guard damage","On every sword hit"],
	["Fault Line","Finisher sends a wave","3 damage up to 244 px"],
	["Keen Rhythm","Critical hit for +3","Every third landed cut"],
	["Crimson Thread","Bleed for 3 damage","Cuts refresh duration"],
	["Needle Rain","All arrows pierce","Extra 1 per target hit"],
	["Split Sky","Fire three arrows","Side shots deal half"],
	["Unbroken Flow","Chain hits add 1 to 2","Keep hitting within 1s"],
	["Rising Palm","Launch on finisher","Expose for 2 seconds"]]
var branch=-1
var streak=0
var until=0.0
var wave_at=Vector2.ZERO
var wave_start=-1.0
var wave_dir=1

func reset():
	streak=0
	until=0
	wave_start=-1

func chosen():
	return PATHS[branch][0] if branch>=0 else "Untrained"

func impact(g,m):
	match branch:
		KEEN:
			streak=(streak+1)%3
			if streak==0:return 3
		BLEED:
			if m.get("bleed",0)==0:m.next_bleed=g.time+0.5
			m.bleed=3
		FLOW:
			streak=mini(2,streak+1) if g.time<until else 0
			until=g.time+1.0
			return streak
		RISE:
			if g.combo==2 or g.combat.charged:
				g.reactions.control.apply(g,m,"lift",0.35)
				m.exposed=maxf(m.get("exposed",0.0),g.time+2)
	return 0

func wave(g):
	wave_at=g.hero.position
	wave_dir=g.face
	wave_start=g.time
	for m in g.mobs.duplicate():
		var d=m.a.position-wave_at
		if d.x*wave_dir>=0 and absf(d.x)<=244 and absf(d.y)<66:
			g.harm(m,3,0,false,false,false,{"dot":true,"weapon":true})

func tick(g):
	if branch!=BLEED:return
	for m in g.mobs.duplicate():
		if m.get("bleed",0)>0 and g.time>=m.next_bleed:
			m.next_bleed+=0.5
			m.bleed-=1
			g.harm(m,1,0,false,false,false,{"dot":true})
			if g.ended or g.book.panel!="":return

func draw(c,g):
	if branch==QUAKE and wave_start>=0:
		var t=(g.time-wave_start)/0.32
		if t<1:
			for i in 16:
				var pos=wave_at+Vector2(wave_dir*(i*15+5),-3)
				var height=12+32*sin(PI*clampf(t*1.7-i*0.045,0,1))
				c.draw_line(pos,pos+Vector2(wave_dir*11,-height),Color(1,0.63,0.22,1-t),5)
	elif branch==BLEED:
		for m in g.mobs:
			for i in m.get("bleed",0):
				c.draw_circle(m.a.position+Vector2(i*6-6,-42),2.5,Color("ff3959"))
	elif branch==FLOW or branch==KEEN:
		if branch==FLOW and g.time>=until:return
		for i in streak:c.draw_circle(g.hero.position+Vector2(-6+i*6,-70),2.5,Color("ffe799"))

func pick(ui,g):
	ui.backdrop("Choose a weapon path",g.book.NAMES[g.gear].to_upper()+"   /   LEVEL 3")
	for i in 2:
		var id=g.gear*2+i
		var info=PATHS[id]
		var tint=ui.JADE if i==0 else ui.GOLD
		var x=ui.card(i,2,tint,info[0],info[1],info[2])
		var p=Vector2(x,154)
		g.hud.draw_circle(p,36,Color("0d0b1f"))
		g.hud.draw_arc(p,36,0,TAU,32,Color(tint),1.5)
		g.stage.emblem(g.hud,g.gear,p+[Vector2(-15,13),Vector2(-12,14),Vector2(-4,17),Vector2(4,0),Vector2.ZERO][g.gear],[-0.8,-0.8,-0.3,0.28,0.18][g.gear],[1.45,1.75,1.3,1.1,1.4][g.gear],-1,Color(tint))
	ui.center(0,318,640,"1 or 2    /    This path lasts until dawn",12)
