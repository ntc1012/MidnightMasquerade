extends RefCounted
const TITLES=["The Executioner","The Necromancer"]
const HINTS=["Parry the rush. Jump the delayed axe.","Defeat the thrall. Leave the hex before it bursts."]
const MOVES=[["rush","axe","hook"],["summon","fan","hex"]]
const VARIANTS=[["Cutpurse","feint",144,88,0.53],["Stormcaller","fan",288,55,0.81],["Gravedigger","vents",226,52,0.9]]

func title(room,depth):
	if room.has("rival"):return preload("res://scripts/invaders.gd").PROFILES[room.rival][0]
	return TITLES[int(depth==7)]

func recruit(g,m):
	var room=g.book.node()
	if m.mini and room.kind=="mini":
		var id=0 if g.book.depth==3 else 1
		m.champion=id
		m.title=TITLES[id]
		m.profile=["Glass Knight" if id==0 else "Glass Regent","rush" if id==0 else "fan",360,68,0.72,HINTS[id]]
		m.hp=48 if id==0 else 72
		m.maxhp=m.hp
		m.cap=6
		m.guard=m.cap
		m.cd=1.1
		m.tint=Color("ffb18d" if id==0 else "d9b1ff")
		m.erase("pose")
		g.enemies.Cast.animate(m,g.time)
	elif not m.mini and room.kind in ["elite","xp"] and g.book.depth>0 and g.mobs.size()==1:
		var variant=VARIANTS[(g.book.depth+g.run_id)%3]
		m.title=variant[0]
		m.profile=m.profile.duplicate()
		for i in range(1,5):m.profile[i]=variant[i]

func move(m):
	var id=m.champion
	if id==2:return ["fan","mirror","ray","fan"][m.beat%4]
	if id==1 and m.beat%3==2:return "hex"
	var sequence=MOVES[id]
	if m.hp*2<=m.maxhp:
		sequence=["axe","rush","rush","bell"] if id==0 else ["hex","summon","ray","fan"]
	return sequence[m.beat%sequence.size()]

func prepare(g,m):
	var action=m.pattern
	if action=="axe":
		m.wait=1.08 if m.hp*2>m.maxhp else 0.83
		var center=m.a.position.x+78*m.dir
		m.zones=[Rect2(center-103,235,206,57)]
	elif action=="hex":
		m.wait=1.18
		m.zones=[Rect2(g.hero.position.x-47,114,94,180)]
		if m.hp*2<=m.maxhp:
			var side=1 if g.hero.position.x<400 else -1
			m.zones.append(Rect2(g.hero.position.x+side*155-47,114,94,180))
	elif action=="summon":
		m.wait=0.94
		m.sigil=clampf(g.hero.position.x+(120 if g.hero.position.x<400 else -120),50,735)
		if m.sigil>565 and m.sigil<680:m.sigil=700
	elif action=="rush":
		m.travel=0.48
		m.speed=505
		m.wait=0.62
	m.wind=m.wait

func summon(g,m):
	for other in g.mobs:
		if other.get("thrall",false):
			g.bolts.append([other.a.position,(g.hero.position-Vector2(0,26)-other.a.position).normalized()*185,3.0])
			return
	g.spawn_enemy(0,m.sigil)
	var add=g.mobs.back()
	add.thrall=true
	add.title="Grave thrall"
	add.hp=5
	add.maxhp=5
	add.tint=Color("c280ff")
	add.cd=0.7

func draw(g,m,clock):
	var at=m.a.position
	var wind=clampf(1-m.wait/m.wind,0,1) if m.state==1 else 0
	if m.champion==2:
		g.draw_circle(at,53,Color("ac60ff34"))
		if m.state==1 or echo_time>0:
			var a=m.a
			var size=a.texture.get_size()/Vector2(a.hframes,a.vframes)
			var src=Rect2(Vector2(a.frame%a.hframes,int(a.frame/a.hframes))*size,size)
			g.draw_texture_rect_region(a.texture,Rect2(clone-size*a.scale/2,size*a.scale),src,Color("d087f5a9"))
			g.draw_dashed_line(clone,g.game.hero.position-Vector2(0,27),Color("e18eff"),1,7)
		return
	if m.has("invader") and m.pattern!="summon":return
	if m.champion==1 or m.get("invader","")=="puppet":
		var orb=at+Vector2(25*m.dir,-23+sin(clock*6)*5)
		g.draw_circle(orb,13,Color("bb4dff55"))
		g.draw_arc(orb,8,clock*3,clock*3+5,16,Color("ff85ff"),2)
		if m.state==1 and m.pattern=="summon":
			var p=Vector2(m.sigil,275)
			g.draw_arc(p,34,0,TAU*wind,24,Color("de83ff"),3)
			g.draw_dashed_line(orb,p,Color("c794ff"),2,5)
		return
	if m.a.texture is AtlasTexture:return
	var angle=-0.8
	if m.state==1:angle=lerpf(-0.8,-2.15,wind)
	elif m.state==2:angle=0.55 if m.pattern=="axe" else 0.12
	elif m.state==3:angle=1.2
	var dir=Vector2(cos(angle)*m.dir,sin(angle))
	var grip=at+Vector2(19*m.dir,6)
	var tip=grip+dir*57
	var normal=dir.orthogonal()
	g.draw_line(grip-dir*12,tip,Color("371b23"),7)
	g.draw_line(grip-dir*12,tip,Color("d68e53"),3)
	for side in [-1,1]:
		var edge=normal*side
		var blade=PackedVector2Array([tip-dir*8,tip-dir*13+edge*18,tip+edge*23,tip+dir*14+edge*18,tip+dir*8])
		g.draw_colored_polygon(blade,Color("ff714e" if m.state==1 else "8585aa"))
		g.draw_polyline(blade,Color("ffe4af"),2)

func reprise(g,m):
	var at=m.a.position
	var lane=Vector2(m.target,260)
	if m.wait>0:
		for side in [-1,1]:
			var from=lane+Vector2(side*190,0)
			g.draw_dashed_line(from,lane,Color("8efffa"),2,6)
			g.draw_circle(from,7,Color("81fff4"))
			g.draw_line(at,from,Color("ff9a7944"),1)

var secret=false
var intro=""
var started=0.0
var curse_end=0.0
var curse_x=0.0
var clone=Vector2.ZERO
var echo_time=0.0

func announce(g,title):
	intro=title
	started=g.time
	g.vfx.foes.emit(g.vfx.foes.ARRIVAL,Vector2(400,184),148,0.65)

func reset(g):
	secret=false
	curse_end=0
	echo_time=0
	intro=""
	if g.book.node().kind=="boss":announce(g,"MADAM MARKET")
	elif g.book.node().kind=="mini":announce(g,title(g.book.node(),g.book.depth).to_upper())

func challenge(g):
	if secret or g.book.node().kind!="treasure" or not g.relics.near(g) or g.relics.opening>=0:return
	secret=true
	g.spawn_enemy(0,525,true)
	var m=g.mobs.back()
	m.champion=2
	m.title="SPECTROX"
	m.profile=["Glass Regent","fan",340,82,0.82,"Jump the shadow lane. Parry both volleys."]
	m.hp=64
	m.maxhp=64
	m.cd=1.2
	m.erase("pose")
	g.enemies.Cast.animate(m,g.time)
	g.stage.duel("veil","last-bid")
	announce(g,"SPECTROX")

func hex(g,m):
	for other in g.mobs:
		if other.get("thrall",false):
			m.hp=mini(m.maxhp,m.hp+5)
			g.defeat(other,false)
			curse_x=m.zones[0].get_center().x
			curse_end=g.time+2.4
			g.message("SACRIFICE   /   LEAVE THE HEX")
			break

func blink(g,m):
	clone=m.a.position
	var x=clampf(g.hero.position.x+(-179 if clone.x>g.hero.position.x else 179),56,550)
	if absf(x-clone.x)<136:x=520 if clone.x<285 else 87
	m.a.position.x=x
	m.dir=1 if g.hero.position.x>x else -1
	m.aim=(g.hero.position-Vector2(0,28)-m.a.position).normalized()
	g.technique.flash(g,"bubble",clone,125)

func tick(g):
	if curse_end>g.time and absf(g.hero.position.x-curse_x)<47 and g.hero.position.y>236:
		g.damage(false,0,"Sacrifice")
	if echo_time>0 and g.time>=echo_time:
		echo_time=0
		g.bolts.append([clone,(g.hero.position-Vector2(0,24)-clone).normalized()*189,3.0])

func hazards(g):
	if curse_end>g.time:
		g.draw_rect(Rect2(curse_x-47,235,94,53),Color("c034c44a"))
		g.draw_line(Vector2(curse_x-47,286),Vector2(curse_x+47,286),Color("ffa0ff"),4)
	if g.mobs.is_empty() or not g.mobs[0].boss:return
	var boss=g.mobs[0]
	if boss.hp>80:return
	var hot=stage_lane(g,boss)
	g.draw_rect(hot,Color("ff483250") if fposmod(g.time-started,4.0)>3.2 else Color("edab3021"))
	g.draw_rect(Rect2(hot.position.x,285,hot.size.x,3),Color("ff9466"))

func stage_lane(g,m):
	var w=150 if m.hp>40 else 245
	var left=int((g.time-started)/4)%2==0
	return Rect2(0 if left else g.WIDTH-w,240,w,48)

func banner(ui,g):
	var age=g.time-started
	if intro=="" or age>=1.15:return
	var width=roundi(220*minf(1,minf(age,1.15-age)*6))
	g.rect(320-width/2,62,width,22,"160f24ea")
	g.rect(320-width/2,84,width,2,"e99a64")
	if width>160:ui.center(210,78,220,intro,13,ui.GOLD)
