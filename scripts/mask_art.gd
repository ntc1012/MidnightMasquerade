extends RefCounted
const Paper=preload("res://scripts/paper.gd")

const ULT=["Sunfall","Thunder Road","Deep Winter","Eye of the Storm","Night Harvest","Stillness"]
const EFFECT=["Blast nearby foes for 10","Strike a wide lane for 8. Reset dash","Freeze normal foes for 2s. Deal 6","Repel foes for 7. Clear shots","Drain 8 damage. Heal up to 3 HP","Deal 5. Restore 35 ID and shield 2s"]
const PASSIVE=["Prime the next strike","Reset dash","Gain a 0.5s shield","Restore both jumps","Recover 1 HP","Charge 10 extra energy"]
# Key = smaller mask index * 10 + larger index.
const DUOS={
	1:["Stormfire","Arc to distant foes within 380 px"],
	2:["Thermal Shock","Deal +5 to stunned or frozen foes"],
	3:["Firestorm","Pull foes to the center"],
	4:["Blood Moon","Deal +5 below half enemy HP"],
	5:["Ashes","Recover 20 ID"],
	12:["Hailstorm","Freeze normal foes for 2.6s"],
	13:["Jetstream","Clear shots and restore both jumps"],
	14:["Heart Pulse","Heal 2 HP on contact"],
	15:["Live Wire","Reset skill and swap cooldowns"],
	23:["Avalanche","Push foes back and deal +3"],
	24:["Black Ice","Gain a 3s shield"],
	25:["Sanctuary","Heal 1 HP and restore 10 ID"],
	34:["Requiem","Deal +6 while airborne"],
	35:["Clear Sky","Clear shots and prime the next strike"],
	45:["Second Self","Gain 30 energy and heal 1 HP"]
}
var energy=0
var points=0
var ranks=[0,0,0,0,0,0]
var echo=[false,false,false,false,false,false]
var casting=false
var flare=0.0
var span=0.0
var source=Vector2.ZERO
var rays=[]
var colors=[]
var title=""
var selected=0
var transition=0.0
var previous=0

func shift(g,old):
	previous=old
	transition=0.38
	g.stage.splash=0.4

func link(a,b):
	return mini(a,b)*10+maxi(a,b)

func snapshot():
	return {"energy":energy,"points":points,"ranks":ranks.duplicate(),"echo":echo.duplicate()}

func restore(v):
	energy=v.get("energy",0)
	points=v.get("points",0)
	ranks=v.get("ranks",[0,0,0,0,0,0]).duplicate()
	echo=v.get("echo",[false,false,false,false,false,false]).duplicate()

func gain(amount):
	if not casting:energy=mini(100,energy+amount)

func on_hit(g,cracked):
	if casting or g.broken>0:return
	gain(8+int(cracked)*12)
	if not cracked:return
	match g.mask:
		0:g.empowered=true
		1:g.lock=0
		2:g.inv=maxf(g.inv,0.5)
		3:g.air=2
		4:g.hp=mini(6,g.hp+1)
		5:gain(10)

func recover(g,amount):
	if g.broken<=0 and g.mode<=0:g.identity=mini(100,g.identity+amount)

func unleash(g):
	if g.hurt>0 or g.broken>0 or g.dash>0 or g.swing>0 or g.combat.holding or g.combat.diving or g.book.stop or g.ended:return
	if energy<100:
		g.message("NEED 100 ENERGY")
		return
	var id=g.mask
	var key=link(g.pair[0],g.pair[1])
	var center=g.hero.position-Vector2(0,32)
	var targets=[]
	for m in g.mobs:
		var d=m.a.position-center
		if d.length()<=210 or (id==1 and absf(d.x)<=330 and absf(d.y)<96) or (key==1 and d.length()<=380):
			targets.append(m)
	if targets.is_empty():
		g.message("OUT OF RANGE")
		return
	energy=0
	casting=true
	g.inv=maxf(g.inv,0.65)
	g.stage.splash=0.72
	g.play("ring%d"%id,-7,0.78)
	g.play("bolt",-12,0.8)
	g.fx(g.DATA.ULTIMATE_START+id,center,g.face,1.6)
	source=center
	rays=[]
	colors=[Color(g.stage.TONES[id]),Color(g.stage.TONES[g.pair[1] if id==g.pair[0] else g.pair[0]])]
	title=ULT[id]+"  /  "+DUOS[key][0]
	span=0.6
	flare=span
	match id:
		1:g.lock=0
		3:g.bolts.clear()
		4:g.hp=mini(6,g.hp+mini(3,targets.size()))
		5:
			recover(g,35)
			g.inv=2.0
	match key:
		5:recover(g,20)
		13:
			g.bolts.clear()
			g.air=2
		14:g.hp=mini(6,g.hp+2)
		15:
			g.skill_cd=0
			g.mask_cd=0
		24:g.inv=3.0
		25:
			g.hp=mini(6,g.hp+1)
			recover(g,10)
		35:
			g.bolts.clear()
			g.empowered=true
		45:
			energy=30
			g.hp=mini(6,g.hp+1)
	for m in targets:
		var pos=m.a.position
		rays.append(pos)
		var power=[10,8,6,7,8,5][id]+2*int(ranks[id]==2 and not echo[id])
		var push=signf(pos.x-center.x)*(96 if id==3 else 12)
		match key:
			2:
				if m.state==3 or m.get("ice",0)>0:power+=5
			3:push=(center.x-pos.x)*0.8
			4:
				if m.hp*2<m.maxhp:power+=5
			23:
				push=signf(pos.x-center.x)*130
				power+=3
			34:
				if not g.hero.is_on_floor():power+=6
		g.fx([7,8,6,9,10,6][id],pos,g.face,1.8)
		g.harm(m,power,push,true,id)
		if (id==2 or key==12) and m in g.mobs and not m.boss:
			m.state=3
			m.wait=2.6 if key==12 else 2.0
			m.ice=m.wait
	casting=false
	if ranks[id]==2 and echo[id]:gain(20)

func draw(c,g):
	if transition>0:
		var p=1-transition/0.38
		var pivot=g.hero.position-Vector2(0,64)
		for i in 2:
			var id=previous if i==0 else g.mask
			var side=1 if i==0 else -1
			var pos=pivot+Vector2(side*52*sin(p*PI),-24*sin(p*PI))
			c.draw_arc(pivot,52*sin(p*PI)+1,p*TAU+i*PI,p*TAU+i*PI+2.6,24,Color(g.stage.TONES[id],1-p),2)
			g.stage.glyph(c,pos,id,1.35*sin(PI*p))
	if flare<=0:return
	var t=1-flare/span
	for i in 2:
		var col=Color(colors[i],1-t)
		var start=t*PI+i*PI
		c.draw_arc(source,18+115*t,start,start+2.9,36,col,3)
		for j in 7:
			var v=Vector2.RIGHT.rotated(start+j*TAU/7)
			c.draw_line(source+v*(23+t*110),source+v*(32+t*115),col,2)
	for dest in rays:
		var delta=dest-source
		var last=source
		for i in range(1,9):
			var pos=source+delta*i/8.0+delta.normalized().orthogonal()*sin(i*PI/8)*sin(i*4.1+t*13)*11
			c.draw_line(last,pos,Color(colors[i%2],1-t),2)
			last=pos

var reactions_open=false

func handle(g,k):
	if k==KEY_TAB:
		reactions_open=not reactions_open
		return
	if reactions_open and k not in [KEY_P,KEY_ESCAPE]:return
	if k in [KEY_P,KEY_ESCAPE]:
		reactions_open=false
		g.book.panel=""
	elif k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:selected=1-selected
	elif k in [KEY_ENTER,KEY_E,KEY_R] and (points>0 or g.practice):
		var id=g.pair[selected]
		if k==KEY_R and ranks[id]==0:return
		if ranks[id]<2 or g.practice:
			if not g.practice:points-=1
			ranks[id]=mini(2,ranks[id]+1)
			echo[id]=k==KEY_R
			g.play("swap")

func paint_reactions(g):
	var b=g.book
	Paper.page(b,"REACTIONS","MASK ARTS","10 COMBINATIONS")
	Paper.text(b,47,73,"Hit once, swap with Q and hit again before the aura fades. Either order works.",11,Paper.TEAL)
	var row=0
	for key in g.emo.RX:
		var info=g.emo.RX[key]
		var y=95+row*19
		var pair=int(key/10) in g.pair and key%10 in g.pair
		if pair:b.box(43,y-14,554,18,Paper.TEAL)
		var parts=info[1].split(": ")
		Paper.text(b,49,y,info[0],11,Paper.IVORY if pair else Paper.RED)
		Paper.text(b,167,y,parts[0],11,Paper.IVORY if pair else Paper.TEAL)
		Paper.text(b,326,y,parts[1],11,Paper.IVORY if pair else Paper.INK)
		row+=1
	Paper.text(b,47,293,"Blank has no element." if 5 in g.pair else "Your active pair is highlighted.",10,Paper.MUTED)
	Paper.keys(b,[["Tab","Mask Arts"],["P / Esc","Resume"]])

func paint(g):
	if reactions_open:
		paint_reactions(g)
		return
	var b=g.book
	var duo=DUOS[link(g.pair[0],g.pair[1])]
	Paper.page(b,"MASK ARTS","PAIR   /   "+duo[0].to_upper(),"FREE REHEARSAL" if g.practice else "%d  MASK POINTS"%points)
	for i in 2:
		var id=g.pair[i]
		var x=40+i*282
		var focus=i==selected
		var ink=Paper.IVORY if focus else Paper.INK
		var accent="ffdc99" if focus else Paper.RED
		Paper.image_at(b,Paper.CARD,x-39,44,354,196,"214e5d" if focus else "ebd8bf")
		Paper.text(b,x+17,85,g.stage.NAMES[id]+"   /   "+ULT[id],13,accent)
		g.stage.icon(g.hud,Vector2(x+219,70),0,id,36)
		Paper.text(b,x+17,106,"BREAK   "+PASSIVE[id],10,ink)
		Paper.text(b,x+17,125,"U    "+EFFECT[id],11,ink)
		for j in 3:
			var taken=ranks[id]>0 if j==0 else ranks[id]==2 and echo[id]==(j==2)
			var available=ranks[id]==0 if j==0 else ranks[id]==1 or (g.practice and ranks[id]==2)
			var y=135+j*29
			b.box(x+15,y,242,25,"12303b" if focus else "c8b294")
			var ready=available and not taken and (points>0 or g.practice)
			var hint="OWNED" if taken else (["E","E","R"][j] if ready else ("1 PT" if available else "LOCK"))
			if focus and ready:
				b.box(x+213,y+3,40,19,"ffe1a4")
			Paper.text(b,x+21,y+17,["I     Skill cooldown -20%","II    Ultimate damage +2","II    Refund 20 energy on cast"][j],10,accent if taken else ink)
			Paper.text(b,x+210,y+16,hint,9,Paper.INK if focus and ready else ink,46,HORIZONTAL_ALIGNMENT_CENTER)
	Paper.text(b,47,254,duo[0]+"    /    "+duo[1],13,Paper.RED)
	Paper.text(b,47,274,"U at 100 energy     /     Hits +8     Break +12     Perfect Dodge +15",11,Paper.TEAL)
	Paper.text(b,47,293,"Switch rank II freely during rehearsal." if g.practice else "Each Memory grants one point. Choose one rank II bonus per mask for this run.",10,Paper.MUTED)
	Paper.keys(b,[["A D","Select"],["E","Rank I / Power"],["R","Refund"],["Tab","Reactions"],["P / Esc","Resume"]])
