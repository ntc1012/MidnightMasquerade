extends RefCounted
# Emotion layer for Midnight Masquerade.
#
# 1. Every mask carries an emotion. Lam feeds it by playing the way that emotion wants,
#    and its level (0-3) changes how she fights.
# 2. Melee hits and skills leave an elemental aura on foes. A different element landing on
#    an aura causes a reaction. Swapping masks mid-combo is how you trigger them.
#
# Elements follow the mask index: 0 fire, 1 lightning, 2 ice, 3 wind, 4 shadow. Mask 5 is Numb.

const NAMES=["Anger","Joy","Sorrow","Serenity","Dread","Numb"]
const TONES=["ff493b","ffe066","5bdfd8","53eeb3","d658ef","ffedc4"]
const FEED=[
	"Feed: land hits, endure pain",
	"Feed: dash, dodge, finish foes",
	"Feed: stay calm, break guards",
	"Feed: stay airborne, glide",
	"Feed: be outnumbered, hunt the weak",
	"Nothing stirs"]
const PERK=[
	"Heavy hits +Lv   /   Lv3  Break ignites the crowd",
	"Faster, shorter dash reset   /   Lv3  kills reset K",
	"Cheaper skills, +Lv on frozen or broken foes",
	"Higher jumps, +Lv in the air   /   Lv3  reactions refill jumps",
	"+Lv on weakened foes   /   Lv3  kills give a brief shield",
	"No mood, no elements"]

const SHORT=[
	"Heavy hits +Lv",
	"Faster, dash resets sooner",
	"Cheaper K, +Lv vs frozen or broken",
	"Higher jumps, +Lv airborne",
	"+Lv vs foes under half HP",
	"None"]

const LEVEL_AT=[30.0,60.0,90.0]
const MOOD_MAX=100.0
const CARRY=0.4
const AURA_TIME=4.0
# Mood gained per event. calm, air and crowd are per second.
const GAIN=[
	{"hit":5.0,"hurt":24.0,"kill":8.0,"break":6.0},
	{"dash":9.0,"dodge":22.0,"kill":12.0,"break":8.0,"react":10.0},
	{"calm":6.0,"break":16.0,"react":10.0,"hit":1.5},
	{"air":9.0,"dash":6.0,"dodge":10.0,"hit":2.5,"react":10.0},
	{"crowd":8.0,"hurt":10.0,"kill":7.0,"dodge":12.0,"react":10.0},
	{}]
# Mood lost per second once the active emotion has not been fed for a moment.
const DECAY=[3.5,3.0,1.5,2.5,3.0,0.0]

# Key = smaller element * 10 + larger element.
const RX={
	1:["Overload","Fire + Lightning: blast around the foe"],
	2:["Shatter","Fire + Ice: guard shred, extra on frozen foes"],
	3:["Cinderstorm","Fire + Wind: ignites everyone nearby"],
	4:["Wither","Fire + Shadow: heavy hit and heal 1 HP"],
	12:["Superconduct","Lightning + Ice: guard shred, foe takes +1"],
	13:["Arc Gale","Lightning + Wind: chains to two foes"],
	14:["Siphon","Lightning + Shadow: restore 15 ID, stagger"],
	23:["Whiteout","Ice + Wind: freezes everyone nearby"],
	24:["Brittle","Ice + Shadow: big guard shred, brief shield"],
	34:["Terror","Wind + Shadow: nearby foes reel back"]}

var mood=[0.0,0.0,0.0,0.0,0.0,0.0]
var idle=0.0
var calm=0.0
var heal_cd=0.0
var shred=0
var reacts=0
var last_reaction=""
var toast=""
var toast_t=0.0
var fx=[]

func reset():
	mood=[0.0,0.0,0.0,0.0,0.0,0.0]
	idle=0.0
	calm=0.0
	heal_cd=0.0
	shred=0
	reacts=0
	last_reaction=""
	toast=""
	toast_t=0.0
	fx.clear()

func snapshot():
	return {"mood":mood.duplicate(),"idle":idle,"calm":calm,"heal_cd":heal_cd,"reacts":reacts}

func restore(data):
	reset()
	if data.is_empty():return
	mood=data.mood.duplicate()
	idle=data.idle
	calm=data.calm
	heal_cd=data.heal_cd
	reacts=data.reacts

func clear_fx():
	fx.clear()

# Index of the emotion Lam is wearing right now.
func cur(g):
	return 5 if g.broken>0 else g.mask

func level(i):
	if i<0 or i>4:return 0
	var n=0
	for v in LEVEL_AT:
		if mood[i]>=v:n+=1
	return n

func lv(g):
	return level(cur(g))

func is_soft(o):
	return not o.boss and not o.get("mini",false)

func _n(base,amp):
	return maxi(1,int(round(base*amp)))

func _dir(a,b):
	var d=signf(a-b)
	return 1.0 if d==0.0 else d

func add_fx(kind,pos,el,old,r,life,text,to=Vector2.ZERO):
	fx.append({"kind":kind,"pos":pos,"el":el,"old":old,"r":r,"life":life,"t":0.0,"text":text,"to":to})
	if fx.size()>48:fx.pop_front()

# ---- mood ---------------------------------------------------------------

func charge(g,event,amount=1.0):
	var i=cur(g)
	if i>4:return
	var gain=GAIN[i].get(event,0.0)*amount
	if gain<=0.0:return
	var before=level(i)
	mood[i]=minf(MOOD_MAX,mood[i]+gain)
	idle=0.0
	var after=level(i)
	if after>before:
		toast="%s   Lv %d"%[NAMES[i].to_upper(),after]
		toast_t=1.4
		g.play("swap",-14,1.0+0.12*after)
		add_fx("ring",g.hero.position-Vector2(0,30),i,i,34.0,0.5,"")

func tick(g,dt):
	idle+=dt
	calm+=dt
	heal_cd=maxf(0.0,heal_cd-dt)
	toast_t=maxf(0.0,toast_t-dt)
	var i=cur(g)
	if i<5 and not g.mobs.is_empty():
		match i:
			2:
				if calm>2.0:charge(g,"calm",dt)
			3:
				if not g.hero.is_on_floor():charge(g,"air",dt)
			4:
				var crowd=0
				for m in g.mobs:
					if m.a.position.distance_to(g.hero.position)<150.0:crowd+=1
				if crowd>=2:charge(g,"crowd",dt*minf(2.0,crowd-1.0))
	for k in 5:
		if k==i:
			if idle<1.5:continue
			mood[k]=maxf(0.0,mood[k]-DECAY[k]*dt)
		else:
			mood[k]=maxf(0.0,mood[k]-DECAY[k]*1.5*dt)
	for m in g.mobs:
		if m.get("aura_t",0.0)>0.0:
			m["aura_t"]=maxf(0.0,m["aura_t"]-dt)
			if m["aura_t"]<=0.0:m["aura"]=-1
		if m.get("vuln",0.0)>0.0:m["vuln"]=maxf(0.0,m["vuln"]-dt)
	var k2=0
	while k2<fx.size():
		fx[k2]["t"]+=dt
		if fx[k2]["t"]>=fx[k2]["life"]:fx.remove_at(k2)
		else:k2+=1

func on_hurt(g):
	calm=0.0
	charge(g,"hurt")

func on_kill(g,m):
	charge(g,"kill")
	var i=cur(g)
	var L=level(i)
	if i==1 and L>=3:g.skill_cd=0.0
	if i==4 and L>=3:g.inv=maxf(g.inv,0.4)

func on_break(g,m):
	charge(g,"break")
	var i=cur(g)
	var L=level(i)
	if i==0 and L>=3:
		for o in around(g,m,90.0):
			o["aura"]=0
			o["aura_t"]=AURA_TIME
		add_fx("pop",m.a.position-Vector2(0,26),0,0,40.0,0.45,"")
	if i==2 and L>=2:g.inv=maxf(g.inv,0.35)

# Feelings carry over a little when the mask changes.
func on_swap(g,old):
	var n=cur(g)
	if old<5 and n<5 and old!=n:
		mood[n]=maxf(mood[n],mood[old]*CARRY)
	idle=0.0
	if n<5:add_fx("ring",g.hero.position-Vector2(0,30),n,old,40.0,0.45,"")

# ---- modifiers read by the game ---------------------------------------

func speed_mult(g):
	if cur(g)==1:return 1.0+0.04*lv(g)
	return 1.0

func dash_mult(g):
	if cur(g)==1:return 1.0-0.08*lv(g)
	return 1.0

func jump_mult(g):
	if cur(g)==3:return 1.0+0.03*lv(g)
	return 1.0

func discount(g):
	if cur(g)==2:return [0,3,6,10][lv(g)]
	return 0

# Extra damage on one target, decided before the hit lands.
func target_bonus(g,m,heavy,melee):
	var i=cur(g)
	var L=level(i)
	var b=0
	if L>0:
		match i:
			0:
				if heavy:b+=L
				elif L>=3:b+=1
			2:
				if m.get("ice",0.0)>0.0 or m.immune>0.0:b+=L
			3:
				if not g.hero.is_on_floor():b+=L
			4:
				if m.hp*2<=m.maxhp:b+=L
	if m.get("vuln",0.0)>0.0:b+=1
	return b

# ---- aura and reactions ---------------------------------------------

# Called once per hit. Returns extra damage for this target and sets `shred`
# (extra guard damage) for the caller to apply.
func touch(g,m,el):
	shred=0
	if el<0 or el>4:return 0
	var old=m.get("aura",-1)
	if old>=0 and m.get("aura_t",0.0)>0.0 and old!=el:
		m["aura"]=-1
		m["aura_t"]=0.0
		return react(g,m,el,old)
	m["aura"]=el
	m["aura_t"]=AURA_TIME+0.5*level(el)
	add_fx("pop",m.a.position-Vector2(0,26),el,el,16.0,0.32,"")
	return 0

func around(g,m,r):
	var out=[]
	for o in g.mobs:
		if not is_same(o,m) and o.a.position.distance_to(m.a.position)<=r:out.append(o)
	return out

func splash(g,o,dmg,push):
	if o in g.mobs:g.harm(o,dmg,push,false,-1,false,false,true)

func react(g,m,el,old):
	var key=mini(el,old)*10+maxi(el,old)
	var info=RX[key]
	var amp=1.0+0.25*maxi(level(el),level(old))
	var pos=m.a.position-Vector2(0,26)
	var extra=0
	var radius=64.0
	match key:
		1:
			extra=_n(3,amp)
			radius=76.0
			for o in around(g,m,76.0):splash(g,o,_n(2,amp),_dir(o.a.position.x,m.a.position.x)*28.0)
		2:
			extra=_n(3,amp)+(_n(2,amp) if m.get("ice",0.0)>0.0 else 0)
			shred=2
		3:
			extra=_n(2,amp)
			radius=120.0
			for o in around(g,m,120.0):
				o["aura"]=0
				o["aura_t"]=AURA_TIME
				splash(g,o,1,0.0)
		4:
			extra=_n(3,amp)
			if heal_cd<=0.0:
				g.hp=mini(6,g.hp+1)
				heal_cd=2.5
		12:
			extra=_n(2,amp)
			shred=2
			m["vuln"]=3.5
		13:
			extra=_n(2,amp)
			radius=170.0
			var others=around(g,m,170.0)
			var here=m.a.position
			others.sort_custom(func(a,b):return a.a.position.distance_to(here)<b.a.position.distance_to(here))
			for n in mini(2,others.size()):
				var o=others[n]
				add_fx("arc",pos,el,old,0.0,0.28,"",o.a.position-Vector2(0,26))
				splash(g,o,_n(2,amp),0.0)
		14:
			extra=_n(2,amp)
			g.arts.recover(g,15)
			if is_soft(m):
				m.state=3
				m.wait=maxf(m.wait,0.8)
		23:
			extra=_n(1,amp)
			radius=96.0
			if not m.boss:m["ice"]=maxf(m.get("ice",0.0),1.2)
			for o in around(g,m,96.0):
				if not o.boss:o["ice"]=maxf(o.get("ice",0.0),1.2)
				splash(g,o,_n(1,amp),0.0)
		24:
			extra=_n(2,amp)
			shred=3
			g.inv=maxf(g.inv,0.5)
		34:
			extra=_n(2,amp)
			radius=120.0
			if is_soft(m):
				m.state=3
				m.wait=maxf(m.wait,1.1)
			for o in around(g,m,120.0):
				if is_soft(o):
					o.state=3
					o.wait=maxf(o.wait,1.1)
					o.a.position.x=clampf(o.a.position.x+_dir(o.a.position.x,g.hero.position.x)*26.0,25.0,g.WIDTH-25.0)
				splash(g,o,_n(1,amp),0.0)
	reacts+=1
	last_reaction=info[0]
	charge(g,"react")
	if cur(g)==3 and lv(g)>=3:g.air=2
	g.shake=maxf(g.shake,3.5)
	if key in g.sounds:g.play(key,-12)
	else:g.play("bolt",-10,0.85+0.06*(key%7))
	add_fx("react",pos,el,old,radius,0.75,info[0].to_upper())
	return extra

# ---- drawing ----------------------------------------------------------

func flavour(c,pos,el,u,r,a):
	var col=Color(TONES[el],a)
	match el:
		0:
			for i in 9:
				var rise=u*r*(0.55+0.12*(i%4))
				c.draw_rect(Rect2(pos+Vector2((i-4)*r*0.16,-rise),Vector2(2,3)),col)
		1:
			for i in 3:
				var d=Vector2.RIGHT.rotated(-PI/2+(i-1)*0.9)
				var pts=PackedVector2Array()
				for s in 5:
					var off=Vector2(-d.y,d.x)*(((s%2)*2)-1)*5.0*(1.0-u)
					pts.append(pos+d*r*0.22*s*(0.4+1.2*u)+off)
				c.draw_polyline(pts,col,2.0)
		2:
			for i in 6:
				var q=pos+Vector2.RIGHT.rotated(i*TAU/6.0)*r*(0.3+0.7*u)
				c.draw_colored_polygon(PackedVector2Array([q+Vector2(0,-4),q+Vector2(3,0),q+Vector2(0,4),q+Vector2(-3,0)]),col)
		3:
			for i in 2:
				var a0=u*TAU*1.5+i*PI
				c.draw_arc(pos,r*(0.35+0.5*u),a0,a0+2.2,16,col,2.0)
		4:
			c.draw_arc(pos,maxf(2.0,r*(1.0-0.8*u)),0,TAU,28,col,2.0)
			c.draw_circle(pos,3.0+4.0*u,col)

func aura(c,g,m,el,t):
	var base=1.0 if t>1.0 else 0.4+0.6*absf(sin(t*14.0))
	var col=Color(TONES[el],base)
	var mid=m.a.position-Vector2(0,26.0*m.a.scale.y)
	var r=17.0*m.a.scale.x+1.5*sin(g.time*6.0+m.home)
	c.draw_arc(mid,r,0,TAU,28,Color(TONES[el],0.45*base),1.5)
	for k in 3:
		var ang=g.time*(4.5 if el==3 else 2.2)+k*TAU/3.0
		var p=mid+Vector2(cos(ang),sin(ang)*0.8)*r
		match el:
			0:c.draw_rect(Rect2(p+Vector2(-1,-2.0*sin(g.time*9.0+k)-2.0),Vector2(2,3)),col)
			1:c.draw_line(p,p+Vector2(3.0*sin(g.time*30.0+k),5),col,1.5)
			2:c.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-3),p+Vector2(2,0),p+Vector2(0,3),p+Vector2(-2,0)]),col)
			3:c.draw_arc(p,3.0,ang,ang+2.2,6,col,1.5)
			4:c.draw_circle(mid.lerp(p,0.55+0.45*sin(g.time*5.0+k)),1.6,col)

func draw(c,g):
	var font=ThemeDB.fallback_font
	for m in g.mobs:
		var el=m.get("aura",-1)
		var t=m.get("aura_t",0.0)
		if el>=0 and t>0.0:aura(c,g,m,el,t)
		if m.get("vuln",0.0)>0.0:
			var top=m.a.position+Vector2(0,-(111 if m.boss else 74))
			c.draw_line(top+Vector2(-4,-4),top+Vector2(4,4),Color("ff5f62"),2.0)
			c.draw_line(top+Vector2(4,-4),top+Vector2(-4,4),Color("ff5f62"),2.0)
	for f in fx:
		var u=clampf(f["t"]/f["life"],0.0,1.0)
		match f["kind"]:
			"ring":
				c.draw_arc(f["pos"],10.0+f["r"]*u,0,TAU,32,Color(TONES[f["el"]],1.0-u),2.0)
			"pop":
				flavour(c,f["pos"],f["el"],u,f["r"],1.0-u)
			"arc":
				var from=f["pos"]
				var to=f["to"]
				var pts=PackedVector2Array()
				for s in 7:
					var p=from.lerp(to,s/6.0)
					var jag=Vector2(0,((s%2)*2-1)*6.0*sin(s/6.0*PI))
					pts.append(p+jag)
				c.draw_polyline(pts,Color(TONES[f["el"]],1.0-u),2.0)
			"react":
				var ca=Color(TONES[f["el"]],1.0-u)
				var cb=Color(TONES[f["old"]],1.0-u)
				var rad=f["r"]*(0.25+0.75*smoothstep(0.0,0.45,u))
				c.draw_arc(f["pos"],rad,0,TAU,40,ca,3.0)
				c.draw_arc(f["pos"],rad*0.62,0,TAU,32,cb,2.0)
				flavour(c,f["pos"],f["el"],u,f["r"],1.0-u)
				flavour(c,f["pos"],f["old"],u,f["r"]*0.7,1.0-u)
				for i in 12:
					var d=Vector2.RIGHT.rotated(i*TAU/12.0+0.3)
					c.draw_line(f["pos"]+d*rad*0.7,f["pos"]+d*(rad*0.7+10.0*(1.0-u)+rad*0.15),ca if i%2==0 else cb,2.0)
				var label=f["text"]
				var tp=f["pos"]+Vector2(-label.length()*3.2,-34.0-24.0*u)
				c.draw_string_outline(font,tp,label,0,-1,11,4,Color("140f24",1.0-u))
				c.draw_string(font,tp,label,0,-1,11,Color(TONES[f["el"]],1.0-u).lerp(Color.WHITE,0.4))

# Drawn on the HUD layer, under the energy bar.
func paint(g):
	var i=cur(g)
	var col=TONES[i]
	g.rect(9,77,146,19,"100c20ef")
	if i>4:
		g.label_at(14,90,"NUMB   /   no mood, no elements",9,Color(col))
		return
	g.label_at(14,89,"%s  %d"%[NAMES[i].to_upper(),level(i)],9,Color(col))
	g.rect(76,83,74,5,"49384e")
	g.rect(76,83,74.0*mood[i]/MOOD_MAX,5,col)
	for n in LEVEL_AT:g.rect(76+74.0*n/MOOD_MAX,81,1,9,"fff0cd")
	if toast_t>0.0:
		g.rect(9,98,165,25,"100c20e6")
		g.label_at(14,108,toast,9,Color(col))
		g.label_at(14,119,SHORT[i],8,Color("cfc1e4"))
	elif mood[i]<1.0 and idle>2.0:
		g.rect(9,98,165,14,"100c20c0")
		g.label_at(14,108,FEED[i],8,Color(col))
