extends RefCounted

const CHARGE_TIME=0.72
const PITCH=[1.0,0.68,1.48,1.26,0.82,1.13,0.75,1.33]
const TIMING=[0.26,0.39,0.22,0.45,0.27,0.31,0.36,0.29]
const PARRY=0.15
const RECOVER=0.13
const COOLDOWN=0.85
const REPLY=0.8
const COUNTERS=["Flash cut","Guard cleave","Slipstream","Shooting star","Iron drive"]
const RIPOSTE_TIME=[0.19,0.43,0.26,0.32,0.29]
var recovery=0.0
var parry=0.0
var cooldown=0.0
var reply=0.0
var counter=false
var holding=false
var charge=0.0
var charged=false
var diving=false
var air_hits=0
var aerial=false
var shock=0.0
var impact_at=Vector2.ZERO
var bursts=[]
var arrows=[]
var death=0.0
var impact_at_tick=-1
var break_at_tick=-1
var dive_recovery=0.0

# Overlapping enemies share the same impact and guard-break audio layers.
func impact(g,melee,heavy,critical,cracked):
	var tick=Engine.get_physics_frames()
	if impact_at_tick!=tick:
		impact_at_tick=tick
		var pitch=PITCH[g.family()] if melee else 1.0
		var cue=["blade","heavy","light","impact","punch"][g.gear] if melee else "impact"
		g.accent("crit" if critical else cue,"impact",-9 if heavy else -12,pitch*(1+0.035*g.combo))
		if critical:g.play("ring0",-16,1.38)
		elif heavy and melee:g.play("fall",-17,0.72)
	if cracked and break_at_tick!=tick:
		break_at_tick=tick
		g.accent("break","land",-11,0.93)

func guarding():
	return recovery>0

func brace(g):
	if reply>0 or cooldown>0 or g.hurt>0 or g.dash>0 or g.swing>0 or diving or holding or g.inv>0:return
	parry=PARRY+(0.05 if g.mastery.branch==g.mastery.RIPOSTE else 0)
	recovery=parry+RECOVER
	cooldown=COOLDOWN
	reply=0
	g.queued=0
	g.chain=0
	g.play("swing",-17,1.6)

func deflect(g,direction):
	if parry<=0 or direction==0 or signf(direction)!=g.face:return false
	parry=0
	recovery=0
	reply=REPLY
	g.inv=0.28
	g.hit_stop(5)
	g.framing.pulse=0.05
	g.lighting.flare(g.hero.position-Vector2(0,26),Color("7affff"),true)
	g.shake=maxf(2,g.shake)
	var point=g.hero.position+Vector2(g.face*26,-31)
	if g.vfx.enabled:g.vfx.emit(g,g.vfx.PARRY,point,0.24,Vector2.ONE*108,Color.WHITE,g.face)
	else:g.effect("perfect-parry-flash",point,1.25,1.75)
	g.technique.flash(g,"bubble",point,82)
	g.accent("parry","swap",-10,1.15)
	if g.relics.TEA in g.relics.owned:g.cards.gain(15)
	g.report.parries+=1
	g.relics.advance(g,g.relics.MIRROR,1)
	if g.relics.MIRROR in g.relics.evolved and g.relics.MIRROR in g.relics.owned:g.cards.gain(12)
	if g.legend.active==2:
		g.cards.shields=maxi(1,g.cards.shields)
		g.legend.chill(g,g.hero.position)
	if g.bonds.on(g,g.bonds.CAPACITOR):g.skill_cd=maxf(0,g.skill_cd-1)
	if g.relics.THUNDER in g.relics.owned:g.relics.burst(g,2)
	g.message("PARRY")
	return true

func cancel():
	recovery=0
	parry=0
	reply=0
	counter=false
	holding=false
	charge=0.0
	charged=false
	diving=false
	aerial=false

func reset():
	cancel()
	cooldown=0
	air_hits=0
	shock=0
	dive_recovery=0
	bursts.clear()
	arrows.clear()

func start_charge(g):
	if reply>0 or guarding() or g.swing>0 or diving or g.hurt>0 or g.dash>0 or not g.hero.is_on_floor():return
	g.technique.over=0
	holding=true
	charge=0
	g.queued=0
	g.chain=0

func release(g):
	if not holding:return
	var perfect=g.technique.release_window(g)
	var full=charge>=CHARGE_TIME or perfect
	cancel()
	if g.ended or g.book.panel!="" or g.book.stop:return
	g.queued=0.18
	g.try_attack()
	if full and g.swing>0:
		charged=true
		g.technique.perfect=perfect
		if perfect:g.message("PERFECT RELEASE")
		g.duration=0.44*g.book.SPEED[g.family()]
		g.swing=g.duration
		g.chain=0
		g.play("fall",-13,0.83)

func dive(g):
	if guarding() or g.hero.is_on_floor() or diving or g.hurt>0 or g.dash>0:return
	cancel()
	diving=true
	g.swing=0
	g.chain=0
	g.queued=0
	g.buffer=0
	g.play("dash",-10,0.76)

func land(g):
	air_hits=0
	if not diving:return
	diving=false
	shock=0.28
	impact_at=g.hero.position
	g.shake=4.0
	dive_recovery=0.13
	g.accent("slam","fall",-11,0.95)
	if g.vfx.enabled:g.vfx.emit(g,g.vfx.SLAM,impact_at-Vector2(0,33),0.28,Vector2(248,150))
	else:g.effect("ground-slam",impact_at,1.6,2.1)
	var slam_hits={}
	for m in g.mobs.duplicate():
		var d=m.a.position-impact_at
		if absf(d.x)<=96 and d.y>=-80 and d.y<=5:
			g.harm(m,3+g.book.bonus,signf(d.x)*32,true,false,true,{"attack":slam_hits})

func shoot(g,origin,power,crit):
	var pierce=charged or g.combo==2 or g.mastery.branch==g.mastery.PIERCE
	var offset=36 if g.visual.adventurer and g.visual.bow else 18
	var nock=origin-Vector2(0,6 if aerial else 4)
	arrows.append({"credit":{},"counter":counter,"born":g.time,"at":nock+Vector2(g.face*offset,0),"previous":nock,
		"charged":charged,"slope":0.0,"element":g.cards.slots[0],"speed":880 if counter else 580,"dir":g.face,"left":g.book.REACH[3]-offset,"power":power,
		"crit":crit,"pierce":pierce,"seen":[],"tone":g.stage.weapon_color()})

	if g.mastery.branch==g.mastery.FAN:
		var main=arrows.back()
		for slope in [-0.31,0.31]:
			var side=main.duplicate()
			side.slope=slope
			side.power=ceili(power*0.5)
			side.pierce=false
			arrows.append(side)

func advance_arrows(g,dt):
	for arrow in arrows.duplicate():
		var travel=minf(arrow.left,dt*arrow.speed)
		# Sweep from the body on release so point-blank targets still count.
		var start=arrow.previous
		arrow.at+=Vector2(arrow.dir,arrow.slope)*travel
		g.arena.touch(g,arrow.get("element",-1),arrow.at,12)
		arrow.previous=arrow.at
		arrow.left-=travel
		var contacts=[]
		for m in g.mobs:
			var gap=m.a.position-start
			if absf(gap.y-14-gap.x*arrow.dir*arrow.slope)>34 or gap.x*arrow.dir < -14 or gap.x*arrow.dir>absf(arrow.at.x-start.x)+14:continue
			if m.a.get_instance_id() not in arrow.seen:contacts.append(m)
		contacts.sort_custom(func(a,b):return (a.a.position.x-b.a.position.x)*arrow.dir<0)
		for m in contacts:
			if not arrow.pierce:arrows.erase(arrow)
			arrow.seen.append(m.a.get_instance_id())
			var bonus=arrow.seen.size()-1 if g.mastery.branch==g.mastery.PIERCE else 0
			g.harm(m,arrow.power+bonus,arrow.dir*9,arrow.pierce,arrow.crit,true,{"attack":arrow,"credit":arrow.credit,"counter":arrow.counter,"charged":arrow.charged,"direction":arrow.dir})
			if g.ended or g.book.panel!="":return
			if not arrow.pierce:break
		if arrow.left<=0:arrows.erase(arrow)

func tick(g,dt):
	recovery=maxf(0,recovery-dt)
	parry=maxf(0,parry-dt)
	cooldown=maxf(0,cooldown-dt)
	reply=maxf(0,reply-dt)
	if holding:
		if not g.hero.is_on_floor():cancel()
		elif charge<CHARGE_TIME:
			charge=minf(CHARGE_TIME,charge+dt)
			if charge>=CHARGE_TIME:
				g.accent("charge","swap",-16,1.15)
				var flash=Vector2(20,-38) if g.gear==3 else Vector2(-18,-48)
				var point=g.hero.position+Vector2(flash.x*g.face,flash.y)
				if g.vfx.enabled:g.vfx.emit(g,g.vfx.READY,point,0.23,Vector2.ONE*96,Color.WHITE,g.face,0,true)
				else:g.effect("weapon-charge-glint",point,1.0,1.9)
	dive_recovery=maxf(0,dive_recovery-dt)
	shock=maxf(0,shock-dt)
	for burst in bursts:burst[1]+=dt
	while not bursts.is_empty() and bursts[0][1]>0.62:bursts.pop_front()

func register_hit(at,amount,crit,dead,direction):
	bursts.append([at,0.0,amount,crit,dead,direction,bursts.size()%3])
	if bursts.size()>32:bursts.pop_front()

func draw(c,g):
	g.technique.draw(c,g)
	g.mastery.draw(c,g)
	g.vfx.draw(c,g)
	for arrow in arrows:
		var v=Vector2(arrow.dir,arrow.slope).normalized()
		var tip=arrow.at
		c.draw_line(tip-v*28,tip,Color(arrow.tone,0.45),4 if arrow.pierce else 2)
		c.draw_line(tip-v*22,tip,Color.WHITE,1)
		for side in [-1,1]:
			c.draw_line(tip-v*6+Vector2(0,side*4),tip,arrow.tone,2)
	var mid=g.hero.position-Vector2(0,32)
	var gold=Color("ffce69")
	var tone=Color(g.emo.tone())
	if parry>0 or reply>0:
		var shield=Color("80fff1") if parry>0 else gold
		var angle=0 if g.face>0 else PI
		var radius=33 if parry>0 else 38
		c.draw_arc(mid,radius,angle-1.12,angle+1.12,16,Color(shield,0.38),6)
		c.draw_arc(mid,radius,angle-1.12,angle+1.12,16,shield,2)
		var center=mid+Vector2(g.face*radius,0)
		c.draw_colored_polygon(PackedVector2Array([center+Vector2(0,-7),center+Vector2(4,0),center+Vector2(0,7),center-Vector2(4,0)]),shield)
	if holding:
		var ratio=charge/CHARGE_TIME
		c.draw_arc(mid,32,-PI/2,TAU*ratio-PI/2,36,gold if ratio>=1 else tone,2)
		for i in 6:
			var v=Vector2.RIGHT.rotated(i*TAU/6+g.time*5)
			c.draw_line(mid+v*39,mid+v*(37-11*ratio),gold,1)
		if ratio>=1:c.draw_string(ThemeDB.fallback_font,mid-Vector2(19,40),"READY",0,-1,10,gold)
	if diving:
		for i in [-1,1]:c.draw_line(mid+Vector2(21*i,-44),mid+Vector2(9*i,25),tone,3)
	if shock>0:
		var t=1-shock/0.28
		c.draw_set_transform(impact_at,0,Vector2(1,0.22))
		c.draw_arc(Vector2.ZERO,10+86*t,0,TAU,36,Color(gold,1-t),4)
		c.draw_set_transform(Vector2.ZERO)
	for b in bursts:
		var t=b[1]/0.62
		var alpha=1-smoothstep(0.58,1.0,t)
		var color=gold if b[3] else (Color("ff8171") if b[4] else Color.WHITE)
		var pos=b[0]+Vector2((t*23-6)*b[5],-21-36*t-10*b[6])
		var text=("CRIT " if b[3] else "")+str(b[2])
		var size=15 if b[3] else 12
		c.draw_string_outline(ThemeDB.fallback_font,pos,text,0,-1,size,4,Color("140f24",alpha))
		c.draw_string(ThemeDB.fallback_font,pos,text,0,-1,size,Color(color,alpha))
		if t<0.52:
			for i in (12 if b[4] else 6):
				var ray=Vector2.RIGHT.rotated(i*2.4)*((72 if b[4] else 42)+i%3*18)
				var tip=b[0]+ray*t+Vector2(0,t*t*40)
				c.draw_line(tip-ray*0.09,tip,Color(color,1-t/0.52),2)

# Each trajectory crosses its contact pose at the weapon's hit frame.
func angle(w,p,combo):
	var k=TIMING[w]
	var wind=smoothstep(0,k,p)
	var follow=smoothstep(k,k+0.32,p)
	var side=-1 if combo==1 else 1
	match w:
		0:return side*(-1.65+1.65*wind+1.12*follow)
		1:return -2.48+2.28*wind+1.35*follow
		2:return side*(-1.1+1.1*wind+1.4*follow)
		3:return -0.45*(1-wind)+0.48*follow
		4:return 1.0-1.2*wind-1.28*follow
		5:return -1.9*(1-wind)+0.45*sin(follow*TAU)
		6:return side*(-PI+PI*wind+PI*follow)
		_:return -1.48*(1-wind)-0.52*sin(follow*PI)

# Add a short, weapon-specific resonant layer to the existing swing samples.
func resonance(w):
	var clip=AudioStreamWAV.new()
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=22050
	var pcm=PackedByteArray()
	var hz=[580,116,860,1170,240,420,175,698][w]
	var decay=[21,13,32,19,16,30,17,10][w]
	var frames=int(clip.mix_rate*0.38)
	pcm.resize(frames*2)
	for i in frames:
		var t=float(i)/clip.mix_rate
		var phase=TAU*hz*t
		var env=minf(1,t*480)*exp(-t*decay)
		var wave=sin(phase)+0.42*sin(phase*(1.5 if w==7 else 2.73))
		if w==2:wave*=0.65+0.35*cos(82*t)
		if w==5:wave=sin(phase*(2.1-4*t))
		pcm.encode_s16(2*i,int(18000*wave*env))
	clip.data=pcm
	return clip

func pose(g):
	var scale_x=1.0
	var lean=0.0
	g.actor.position.x=0
	if g.hurt>0:lean=-0.21*g.hurt/0.17
	elif g.dash>0:scale_x=1.14
	elif guarding():
		lean=-0.13
		scale_x=1.08
	elif diving:scale_x=0.88
	elif holding:
		lean=-0.14*charge/CHARGE_TIME
		scale_x=1.06
	elif g.swing>0:
		var phase=1-g.swing/g.duration
		var w=g.family()
		var k=TIMING[w]
		var wind=sin(PI*minf(phase/k,1.0))
		var thrust=smoothstep(k*0.52,k,phase)*(1-smoothstep(k,1.0,phase))
		var weight=1.35 if charged or counter else (1.16 if g.combo==2 else 1.0)
		var stride=[6,8,5,-4,9][w]*thrust-[2,5,2,0,4][w]*wind
		g.actor.position.x=round(stride*weight)*g.face
		lean=([0.09,0.18,0.08,-0.10,0.14][w]*thrust-0.09*wind)*weight
		scale_x=1+0.035*wind-0.025*thrust
		if aerial:lean+=0.12*sin(TAU*phase)
	elif not g.hero.is_on_floor():scale_x=1.0-0.07*minf(1,absf(g.hero.velocity.y)/313)
	elif g.landed>0:scale_x=1+0.13*sin(PI*g.landed/0.13)
	elif absf(g.hero.velocity.x)>30:lean=0.06
	g.actor.rotation=lean*g.face
	g.actor.scale=Vector2(scale_x,1.0/scale_x)
	g.actor.position.y=-36/scale_x
