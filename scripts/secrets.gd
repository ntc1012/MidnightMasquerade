extends RefCounted
const NAMES=["Smuggler vault","Moon shrine","Bell trial","Quiet teahouse","Locked cell","Element cache","Rooftop nest","Sealed crypt"]
const PAY=["Take 24 coins","Trade 10 HP for 15 maximum HP","Beat the clock for an epic relic","Recover 35 HP","Free the prisoner for 4 shards","Take an elemental relic","Gain 25 XP","Claim an epic relic"]
var plan={}
var kind=-1
var point=Vector2.ZERO
var opened=false
var taken=false
var strikes=0
var start=0.0
var element=-1
var found=0

func generate(seed_id):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_id*277
	var floors=[0,1,3,7]
	var kinds=range(8)
	plan.clear()
	for i in rng.randi_range(2,4):
		plan[floors.pop_at(rng.randi_range(0,floors.size()-1))]=kinds.pop_at(rng.randi_range(0,kinds.size()-1))

func enter(g):
	kind=plan.get(g.book.depth,-1)
	opened=false
	taken=false
	strikes=0
	start=g.time
	element=-1
	point=Vector2(310+g.book.index*76,259)
	if kind==6:
		for ledge in g.layout.ledges:
			if ledge[1]<9:
				point=Vector2((ledge[0]+1)*32,ledge[1]*32-24)
				break

func available():return kind>=0 and not taken

func touch(g,el,at,reach):
	if not available() or opened or at.distance_to(point)>reach+24:return
	if kind==5 and el<0 and g.cards.slots.any(func(x):return x>=0):
		el=g.cards.slots.max()
	strikes+=1
	g.technique.flash(g,"spark",point,74)
	g.accent("break","impact",-15)
	if kind==7 and strikes<3:return
	element=el
	opened=true
	g.message("PASSAGE FOUND")

func key(g,k):
	var b=g.book
	if b.panel=="secret":
		if k==KEY_ESCAPE:b.panel="route"
		elif k in [KEY_ENTER,KEY_1]:claim(g)
		return true
	if not available() or not b.cleared:return false
	if b.panel=="route" and k==KEY_E:
		b.panel="secret" if opened else ""
		return true
	if b.panel=="" and k in [KEY_E,KEY_ESCAPE]:
		b.panel="secret" if opened and k==KEY_E else "route"
		return true
	return false

func claim(g):
	if not available() or not opened:return
	var b=g.book
	if kind==1 and (g.hp<=10 or g.relics.max_hp()>=200):return
	taken=true
	found+=1
	g.accent("treasure","swap",-12)
	match kind:
		0:b.purse+=24
		1:
			g.hp-=10
			g.relics.growth+=15
		2,7:
			if kind==7 or g.time-start<=35:
				g.relics.roll(2)
				b.panel="relic"
				return
			b.purse+=6
		3:g.hp=mini(g.relics.max_hp(),g.hp+35)
		4:g.stall.hub.shards+=4
		5:
			g.relics.roll()
			var id=g.relics.COAL+maxi(0,element)
			if g.relics.eligible(id) and id not in g.relics.offers:g.relics.offers[0]=id
			b.panel="relic"
			return
		6:
			b.gain(25)
			if b.pending>0:return
	b.panel="route"

func menu(ui,g):
	ui.backdrop(NAMES[kind],"HIDDEN CHAMBER   /   %02d"%(found+1))
	g.relics.icon(g.hud,[36,5,13,20,18,26,8,24][kind],Vector2(320,146),65)
	var text=PAY[kind]
	if kind==2:text="Within 35s   /   Epic relic" if g.time-start<=35 else "Bell expired   /   6 coins"
	if kind==1 and (g.hp<=10 or g.relics.max_hp()>=200):text="Requires over 10 HP and room to grow"
	ui.center(0,223,640,text,15,"ffda8a")
	ui.center(0,308,640,"Enter   Accept       Esc   Leave")

func draw(g):
	if not available():return
	var tex=preload("res://scripts/night_art.gd").asset("rubble")
	if tex:g.draw_texture_rect(tex,Rect2(point-Vector2(32,5),Vector2(64,34)),false)
	if opened:
		g.draw_arc(point,28,0,TAU,32,Color("ffcc74"),3)
		g.draw_circle(point,25,Color("351e4daa"))
	else:
		g.draw_polyline(PackedVector2Array([point+Vector2(-6,-21),point+Vector2(5,-6),point+Vector2(-4,1),point+Vector2(6,17)]),Color("ffd07d"),2)
		g.draw_circle(point,6+sin(g.time*4)*3,Color("ffd17d55"))
	if g.book.cleared or kind==2:
		var clue="E   ENTER" if opened else ("HIT   %d / 3"%strikes if kind==7 else "STRIKE")
		if kind==2:clue+="  %ds"%maxi(0,ceili(35-g.time+start))
		g.world_text(point-Vector2(28,35),clue,11,Color("ffdd95"))
