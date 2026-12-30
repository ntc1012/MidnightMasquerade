extends RefCounted
const Paper=preload("res://scripts/paper.gd")

# Name, pattern, activation distance, approach speed, wind-up, field notes.
const ROSTER={
	"market":[
		["Hawker","jab",72,58,0.45,"Short lunge. Step back at the flash."],
		["Lantern","single",235,46,0.65,"Keeps its distance and aims one shot."],
		["Porter","rush",175,48,0.68,"Charges through the marked lane."],
		["Toll Collector","fan",245,64,0.78,"Three shots, then a rush. Jump the lane."]],
	"roofs":[
		["Bell Monk","bell",119,66,0.64,"A bell pulse strikes both sides."],
		["Kite","twin",250,61,0.72,"Sidesteps and fires paired shots."],
		["Ringer","mend",164,58,0.82,"Heals a wounded ally or slams the ground."],
		["Choirmaster","twin",285,68,0.67,"Alternates twin shots and a wide pulse."]],
	"canal":[
		["Ferryman","hook",128,52,0.57,"Long sweep. Cross behind the caster."],
		["Cinder","fan",233,46,0.84,"Fans out three slow embers."],
		["Boiler","vent",197,40,0.79,"Steam erupts at your last position."],
		["Ash Warden","vents",260,54,0.87,"Twin vents alternate with a ground slam."]],
	"court":[
		["Mirror Dancer","feint",141,86,0.49,"Dodges your wind-up, then dashes."],
		["Prism","ward",243,55,0.68,"Repairs allied guard or fires a fast ray."],
		["Glass Knight","slam",127,54,0.71,"A forward shock wave. Jump or cross over."],
		["Glass Regent","mirror",270,70,0.74,"Mirrored strikes alternate with a fan."]],
	"foundry":[
		["Apprentice","hammer",76,66,0.44,"Close double-sided hammer blow."],
		["Running Mask","sprint",210,108,0.56,"Fast, long sprint. Dodge through it."],
		["Piston","press",115,38,0.81,"Ground press with a long recovery."],
		["Foreman","press",172,77,0.66,"Piston press, then a high-speed sprint."]]
}
const SECOND={"market":"rush","roofs":"bell","canal":"slam","court":"fan","foundry":"sprint"}
const TRAITS=["HASTE","IRON","ECHO","VAMPIRIC","EXPLOSIVE","SHIELDED"]
const INFO=["Faster movement and recovery","+2 guard points","Fires one extra shot","Drains life near wounds","Flee the death ring","First hit is blocked"]
const PALETTE={"market":"ffbd75","roofs":"90eaff","canal":"ff7756","court":"dc9bff","foundry":"88baff"}
const SHOTS=["single","twin","fan","ray"]
const RUNS=["rush","feint","sprint","jab"]
const Invaders=preload("res://scripts/invaders.gd")
const Cast=preload("res://scripts/cast.gd")

func setup(g,m,mini):
	var row=ROSTER[g.zone][3 if mini else m.kind]
	m.mini=mini
	m.profile=row
	m.trait=-1
	m.beat=0
	m.dodge=0.0
	m.pattern=""
	m.ally=null
	m.tint=Color.WHITE.lerp(Color(PALETTE[g.zone]),0.28)
	if mini:
		m.elite=true
		m.hp=24+4*g.Routes.ZONES[g.zone].tier
		m.maxhp=m.hp
		m.cap=5
		m.a.position.y=239
		m.a.scale=Vector2(1.52,1.52)
		m.tint=Color(PALETTE[g.zone])
	elif m.elite:
		m.trait=posmod(g.run_id*17+int(m.home/32)+g.Routes.ZONES.keys().find(g.zone),3 if g.book.depth==0 else TRAITS.size())
		m.barrier=m.trait==5
		if m.trait==1:m.cap+=2
		m.tint=Color("ffbf70")
	m.guard=m.cap
	if row[0] in ["Hawker","Porter"]:
		m.a.self_modulate=Color(1.35,1.4,1.4)
	m.a.modulate=m.tint
	m.ground_y=m.a.position.y
	recruit(g,m)
	Cast.animate(m,g.time)

func support_target(g,m):
	var best=null
	var distance=360.0
	for other in g.mobs:
		if other==m or other.boss:continue
		var d=m.a.position.distance_to(other.a.position)
		if d>=distance:continue
		if m.profile[1]=="mend" and other.hp>=other.maxhp:continue
		if m.profile[1]=="ward" and (other.guard>=other.cap or other.immune>0):continue
		best=other
		distance=d
	return best

func prepare(g,m,d):
	var action=m.profile[1]
	if m.mini and m.beat%2==1:action=SECOND[g.zone]
	if m.has("champion"):action=g.champions.move(m)
	if m.has("invader"):action=Invaders.action(m)
	if m.get("champion",-1)==2:g.champions.blink(g,m)
	m.ally=null
	if action in ["mend","ward"]:
		var friend=support_target(g,m)
		if friend!=null:m.ally=friend.a
		else:action="slam" if action=="mend" else "ray"
	m.pattern=action
	m.state=1
	m.wait=m.profile[4]*(0.80 if m.mini and m.hp*2<=m.maxhp else 1.0)
	if m.get("steam_until",0)>g.time:m.wait*=1.15 if m.mini else 1.3
	m.wind=m.wait
	m.aim=d.normalized() if d.length()>0 else Vector2(m.dir,0)
	m.zones=[]
	m.angles=[]
	m.speed=0
	var x=m.a.position.x
	var target=g.hero.position.x
	match action:
		"vent","vents","mirror":
			m.zones.append(Rect2(target-29,211,58,77))
			if action!="vent":
				var second=2*x-target if action=="mirror" else target+92*m.dir
				m.zones.append(Rect2(second-29,211,58,77))
		"press","slam","bell","hammer","hook":
			var radius={"press":72,"slam":84,"bell":127,"hammer":77,"hook":72}[action]
			var offset={"press":48,"slam":58,"bell":0,"hammer":0,"hook":64}[action]
			var top=246 if action in ["press","slam"] else 206
			m.zones.append(Rect2(x+offset*m.dir-radius,top,radius*2,288-top+2))
		"single","twin","fan","ray":
			m.angles={"single":[0.0],"twin":[-0.12,0.12],"fan":[-0.26,0.0,0.26],"ray":[0.0]}[action]
		"rush","feint","sprint","jab":
			m.speed={"rush":370,"feint":455,"sprint":487,"jab":132}[action]
			m.travel={"rush":0.55,"feint":0.32,"sprint":0.44,"jab":0.18}[action]
	if m.has("champion"):g.champions.prepare(g,m)
	g.play("warn",-15,1.32 if action in RUNS else (1.08 if action in SHOTS else 0.76))

func launch(g,m):
	var at=m.a.position
	m.state=2
	m.wait=0.2
	m.beat+=1
	if m.get("champion",-1)==2:g.champions.echo_time=g.time+0.48
	if m.pattern=="axe":
		for side in [-1,1]:g.bolts.append([Vector2(m.zones[0].get_center().x,269),Vector2(side*195,0),1.4])
	if m.get("invader","")=="stone" and m.pattern=="slam":Invaders.break_ground(g,m)
	if m.pattern=="hex":g.champions.hex(g,m)
	if m.pattern=="summon":g.champions.summon(g,m)
	elif m.pattern in RUNS:
		g.vfx.foes.emit(g.vfx.foes.JAB if m.pattern=="jab" else g.vfx.foes.RUSH,at+Vector2(m.dir*22,0),70,0.19)
		m.wait=m.travel
		g.play("swing",-13)
	elif m.pattern in SHOTS:
		g.vfx.foes.emit(g.vfx.foes.SHOT,at+m.aim*16,45,0.16)
		for angle in m.angles:
			g.bolts.append([at,m.aim.rotated(angle)*(282 if m.pattern=="ray" else 172),2.9,null,g.life.strength(m)])
		g.play("bolt",-15)
	elif m.pattern in ["mend","ward"]:
		for ally in g.mobs:
			if ally.a!=m.ally or at.distance_to(ally.a.position)>390:continue
			if m.pattern=="mend":ally.hp=mini(ally.maxhp,ally.hp+2)
			elif ally.immune<=0:ally.guard=ally.cap
			if g.vfx.foes.enabled:g.vfx.foes.emit(g.vfx.foes.MEND if m.pattern=="mend" else g.vfx.foes.WARD,ally.a.position,78)
			else:g.fx(6,ally.a.position,1,2)
			g.play("swap",-16)
	else:
		for box in m.zones:
			g.fx(7,box.get_center(),m.dir,2)
			if box.has_point(g.hero.position-Vector2(0,5)):g.damage(false,0,m.pattern.capitalize(),g.life.strength(m))
		g.play("impact",-13)
	if m.trait==2:g.bolts.append([at,m.aim*132,2.5])

func tick(g,m,dt):
	var a=m.a
	var p=m.profile
	var flying=not m.has("invader") and m.kind==1 and not m.mini and g.zone!="foundry"
	if flying:a.position.y=205+sin(g.time*3+m.home)*11
	var d=g.hero.position-Vector2(0,29)-a.position
	var distance=absf(d.x)
	m.cd-=dt
	m.wait-=dt
	m.dodge-=dt
	a.modulate=m.tint
	if m.state==0:
		formation(g,m,dt)
		m.dir=1 if d.x>=0 else -1
		var speed=p[3]*(1.34 if m.trait==0 else 1.0)
		var action=SECOND[g.zone] if m.mini and m.beat%2==1 else p[1]
		if m.has("champion"):action=g.champions.move(m)
		if m.has("invader"):action=Invaders.action(m)
		var reach=p[2]
		if action=="hammer":reach=74
		if action in ["axe","hook"]:reach=146
		if action=="rush" and m.has("champion"):reach=254
		if action=="bell":reach=120
		if action=="slam":reach=132
		if action=="press":reach=116
		if action=="mend" and support_target(g,m)==null:reach=136
		if distance>maxf(340,reach+45) and not m.has("champion"):
			a.position.x=move_toward(a.position.x,m.home+sin(g.time*1.6+m.home)*31,dt*34)
		elif p[1] in ["feint","twin"] and g.swing>0 and not g.hit and distance<103 and m.dodge<=0:
			a.position.x-=m.dir*34
			m.dodge=2.8
			g.fx(0,a.position,-m.dir,2)
		elif distance<=reach and m.cd<=0 and available(g,m):
			prepare(g,m,d)
		elif (flying or action in SHOTS or not available(g,m)) and distance<110:
			a.position.x-=m.dir*speed*dt
		elif distance>minf(reach*0.7,118):
			a.position.x+=m.dir*speed*dt
	elif m.state==1 and m.wait<=0:launch(g,m)
	elif m.state==2:
		if m.pattern in RUNS:
			a.position.x+=m.dir*m.speed*dt
			if m.get("champion",-1)==0 and m.pattern=="rush" and (a.position.x<=24 or a.position.x>=g.WIDTH-24):
				a.position.x=clampf(a.position.x,24,g.WIDTH-24)
				m.state=3
				m.wait=1.05
				m.exposed=g.time+1.5
				g.technique.flash(g,"ring",a.position,135)
				g.shake=4
				g.message("WALL STUN")
				return
			if distance<(48 if m.pattern=="jab" else 34) and absf(d.y)<39:g.damage(false,-m.dir,m.pattern.capitalize(),g.life.strength(m))
		if m.wait<=0:
			m.state=0
			m.cd=0.7 if m.trait==0 or m.mini else (1.55 if m.pattern=="press" else 1.15)
	elif m.state==3 and m.wait<=0:
		m.state=0
		m.cd=0.16
	a.position.x=clampf(a.position.x,24,g.WIDTH-24)
	if not flying:
		var gap=g.Routes.GAP
		if a.position.x>gap.position.x and a.position.x<gap.end.x:
			if not m.has("leap"):m.leap=1 if a.position.x<gap.get_center().x else -1
			a.position.x+=m.leap*dt*220
			var progress=clampf((a.position.x-gap.position.x)/gap.size.x,0,1)
			a.position.y=m.ground_y-160*progress*(1-progress)
		else:
			m.erase("leap")
			a.position.y=m.ground_y
	Cast.animate(m,g.time)

func mark(c,m,labels):
	var at=m.a.position
	var tone=Color("ffc665") if m.elite else Color("e5e5fc")
	var text=m.get("title",m.profile[0])
	if m.get("barrier",false):c.draw_arc(at,36,0,TAU,24,Color("86eaff"),2)
	if m.mini:text="◆ "+text+"  %d/%d"%[m.hp,m.maxhp]
	elif m.elite:text=TRAITS[m.trait]+"  /  "+text
	var width=ThemeDB.fallback_font.get_string_size(text,0,-1,10).x*c.render_scale/c.cam.zoom.x
	var pos=at-Vector2(width/2,74)
	var bounds=Rect2(pos.x-4,pos.y-14,width+8,18)
	var show=m.elite and m.state!=1
	for label in labels:
		if label.intersects(bounds):
			show=false
			break
	if show:
		labels.append(bounds)
		c.draw_rect(bounds,Color("100d21ed"))
		c.world_text(pos,text,10,tone)
	if m.mini:
		c.draw_arc(at,46,0,TAU,8,Color("ffb45594"),2)
		c.draw_arc(at,46,0,TAU*m.hp/m.maxhp,36,Color("ff7557"),2)
	if m.state==3:
		c.draw_arc(at-Vector2(0,41),8,c.time*9,c.time*9+4.3,10,Color("ffcf73"),2)
	if m.state!=1:return
	var progress=clampf(1-m.wait/m.wind,0,1)
	var alert=Color("ffb75e") if progress<0.72 else Color("ff4062")
	if m.pattern in RUNS or m.pattern in SHOTS:alert=Color("82fbed") if progress>=0.72 else Color("6eaadb")
	var cue=at-Vector2(0,75)
	var parry=m.pattern in RUNS or m.pattern in SHOTS
	var symbol="!" if parry else ("*" if m.pattern in ["hex","summon","vent","vents"] else "X")
	if symbol=="*":alert=Color("de92ff")
	c.draw_circle(cue,11 if progress>=0.72 else 9,Color("160d24"))
	c.draw_arc(cue,11,0,TAU*progress,20,alert,2)
	c.world_text(cue-Vector2(4 if parry else 6,-6),symbol,14,alert)
	c.draw_arc(at,38,-PI/2,TAU*progress-PI/2,28,alert,2)
	for box in m.zones:
		c.draw_rect(box,Color(alert,0.12+0.22*progress))
		c.draw_rect(box,alert,false,1)
		c.draw_line(box.position+Vector2(0,box.size.y-3),box.end-Vector2(0,3),alert,3)
	for angle in m.angles:c.draw_dashed_line(at,at+m.aim.rotated(angle)*256,alert,1.5,5)
	if m.pattern in RUNS:
		var end=at+Vector2(m.dir*(m.speed*m.travel+32),0)
		c.draw_dashed_line(at,end,alert,2,6)
		for i in [-1,1]:c.draw_line(end,end+Vector2(-m.dir*10,i*7),alert,2)
	if is_instance_valid(m.ally):
		c.draw_dashed_line(at,m.ally.position,Color("74ffbd"),3,5)
		c.draw_arc(m.ally.position,33,0,TAU,20,Color("74ffbd"),2)

func guide(g):
	var b=g.book
	var zone=g.zone
	Paper.page(b,"FIELD NOTES",("NEXT  /  " if b.stop else "")+g.Routes.ZONES[zone].title.to_upper(),"FOE PATTERNS")
	var roster=ROSTER[zone].duplicate()
	for m in g.mobs:
		if m.has("champion"):roster[3]=m.profile
		elif m.has("skin") or m.has("invader"):roster[m.kind]=m.profile
	for i in 4:
		var y=58+i*47
		var boss=i==3
		if boss:b.box(42,y,556,46,Paper.RED)
		elif i>0:b.box(43,y,554,1,Paper.RULE)
		Paper.image_at(b,Paper.SEAL,46,y+1,44,44)
		Cast.portrait(g.hud,roster[i][0],y-2,68)
		var name=roster[i][0]
		for m in g.mobs:
			if (m.has("skin") or m.has("invader")) and not m.mini and m.kind==i:name=m.title
		if boss and b.node().kind=="mini":name=g.champions.title(b.node(),b.depth)
		Paper.text(b,99,y+20,name,13,Paper.IVORY if boss else Paper.INK)
		Paper.text(b,99,y+36,"MINI-BOSS" if boss else "WIND-UP   %.2f s"%roster[i][4],10,"ffdda1" if boss else Paper.TEAL)
		Paper.text(b,234,y+28,roster[i][5],11,Paper.IVORY if boss else Paper.INK)
	for j in 3:
		var i=j+3 if g.mobs.any(func(m):return m.get("trait",-1)>=3) else j
		var x=45+j*185
		Paper.text(b,x,266,"ELITE   /   "+TRAITS[i],10,Paper.RED)
		Paper.text(b,x,285,INFO[i],10,Paper.INK)
	Paper.keys(b,[["T / Esc","Resume"]])

var blasts=[]

func recruit(g,m):
	if m.mini or g.book.depth==0:return
	if g.zone=="canal" and m.kind==0:
		m.skin="crab"
		m.title="Crystal Crab"
		m.profile=[m.profile[0],"press",110,39,0.84,"Jump its claw. Heavy hits break its shell."]
		m.cap+=2
		m.guard=m.cap
	elif g.zone=="court" and m.kind==2:
		m.skin="hand"
		m.title="Dark Hand"
		m.profile=[m.profile[0],"vent",268,56,0.79,"A hand erupts below your last position."]

func available(g,m):
	var busy=0
	for other in g.mobs:
		if other!=m and other.state in [1,2]:busy+=1
	return busy<2

func formation(g,m,dt):
	if m.mini or m.state!=0 or m.has("leap"):return
	var x=m.a.position.x
	for ally in g.mobs:
		if ally==m or ally.state==3:continue
		var gap=x-ally.a.position.x
		if absf(gap)<44:
			var side=signf(gap) if gap!=0 else (1 if m.home>ally.home else -1)
			m.a.position.x+=side*dt*50
		elif m.profile[1] in RUNS and ally.state==1 and (x-g.hero.position.x)*(ally.a.position.x-g.hero.position.x)>0 and absf(x-g.hero.position.x)<100:
			m.a.position.x=move_toward(x,g.hero.position.x+signf(g.hero.position.x-x)*72,dt*120)
			m.cd=maxf(m.cd,0.12)
			break

func blood(g):
	for m in g.mobs:
		if m.get("trait",-1)==3 and m.a.position.distance_to(g.hero.position)<290:
			m.hp=mini(m.maxhp,m.hp+2)
			g.technique.flash(g,"bubble",m.a.position,76)

func tick_blasts(g,dt):
	for bomb in blasts.duplicate():
		bomb[1]-=dt
		if bomb[1]>0:continue
		blasts.erase(bomb)
		g.technique.flash(g,"ring",bomb[0],152)
		g.play("impact")
		if bomb[0].distance_to(g.hero.position-Vector2(0,26))<76:g.damage(false,0,"Volatile elite")

func warnings(g):
	for bomb in blasts:
		g.draw_circle(bomb[0],76,Color("ff34142b"))
		g.draw_arc(bomb[0],76,-PI/2,TAU*(1-bomb[1]/0.78)-PI/2,36,Color("ff8061"),3)
