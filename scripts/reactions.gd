extends RefCounted

enum { SHOCK, OVERCHARGE, SHARDS, FIREWHIRL, BLIZZARD, STEP, FLARE, NUMB, NERVE, MIASMA, STEAM, GLACIER, CONDUCTION, WHIRLPOOL, BOG,
	BLACKFLAME, PHOENIX, DEATHFROST, AEGIS, SHADOW_BOLT, JUDGMENT, GALE, SKY, ECLIPSE, PLAGUE, ABYSS, ALCHEMY, BLESSED }
const PAIRS=[[0,1],[0,2],[1,2],[0,3],[1,3],[2,3],[0,6],[1,6],[2,6],[3,6],[0,7],[1,7],[2,7],[3,7],[6,7],
	[0,4],[0,5],[1,4],[1,5],[2,4],[2,5],[3,4],[3,5],[4,5],[4,6],[4,7],[5,6],[5,7]]
const NAMES=["Thermal Shock","Overcharge","Static Shards","Firewhirl","Blizzard Field","Thunder Step","Toxic Flare",
	"Numbing Venom","Nerve Toxin","Miasma","Steam Veil","Glacier Spread","Conduction","Whirlpool","Bog",
	"Blackflame","Phoenix Bloom","Deathfrost","Frost Aegis","Shadow Bolt","Judgment Bolt","Gale Shade",
	"Skywing","Eclipse","Plague Rising","Abyss","Alchemy","Blessed Tide"]
const FX=["frost-nova","lightning-explosion","ice-spike","tornado","blizzard","volt-step-trail","toxic-explosion",
	"frost-armor","poisoned","poison-cloud","water-splash","ice-spike","lightning-explosion","whirlpool","acid-splash",
	"soul-harvest","healing-circle","shadow-claw","frost-armor","shadow-step","holy-smite","shadow-cast",
	"angel-feathers","holy-nova","poisoned","void-implosion","healing-wave","water-splash"]
const DURATION=[2.4,2.0,3.0,2.0,3.0,3.0,3.0,4.0]
const RADIUS=[70,60,140,40,90,60,100,0,0,60,70,160,0,80,80, 0,50,0,70,0,0,100,60,0,200,80,0,70]
const COOLDOWN=[3,3,3,4,6,4,3,3,3,2,6,6,3,4,6, 4,4,3,8,4,0,5,3,6,5,6,3,6]
const STOPS=[7,7,5,5,0,5,5,0,0,0,0,5,5,5,0, 0,0,7,7,0,7,0,5,0,0,0,0,0]
const EVENTS=[STEP,NERVE,MIASMA,PHOENIX,AEGIS,JUDGMENT,GALE,SKY,ECLIPSE,PLAGUE]
const Twilight=preload("res://scripts/twilight.gd")
var twilight
const LOCK=1.2
const RECOVERY=3.0
const LIMIT=4
var control=preload("res://scripts/control.gd").new()
var fields=preload("res://scripts/reaction_fields.gd").new()
var ready=[]
var last=[]
var global_ready=0.0
var passive_hits=0
var carry=0
var passive_element=-1
var journal=preload("res://scripts/reaction_journal.gd").new()
var discovery_until=0.0
var discovery=-1
var flashes=[]
var stats={}

func _init():reset()

func reset():
	fields.active.clear()
	twilight=Twilight.new()
	ready.resize(PAIRS.size())
	ready.fill(0.0)
	last.resize(PAIRS.size())
	last.fill(-1.0)
	global_ready=0.0
	passive_hits=0
	carry=0
	passive_element=-1
	flashes.clear()
	discovery=-1
	var fires=[]
	fires.resize(PAIRS.size())
	fires.fill(0)
	stats={"poison_damage":0,"hits":0,"fires":fires,"blocked":0,"resisted":0,"controls":0,
		"control_seconds":0.0,"stagger_seconds":0.0,"target_seconds":0.0,
		"stop_requested":0.0,"frozen_seconds":0.0,"blocked_global":0,"seconds":0.0,"targets":0,"burn_damage":0}

func unlocked(g,id):
	return PAIRS[id][0] in g.cards.slots and PAIRS[id][1] in g.cards.slots

func live(g,m,el):
	return m.get("marks",{}).get(el,0.0)>g.time

func mark(g,m,el,inert=false):
	if not m.has("marks"):
		m.marks={}
		m.inert={}
	if el==0 and m.get("black_end",0)>g.time:return
	if el==0 and (not live(g,m,0) or not m.has("next_burn")):m.next_burn=g.time+1.2
	if el==0:m.direct_fire=not inert
	if el==2:m.direct_spark=not inert
	m.marks[el]=g.time+DURATION[el]
	m.inert[el]=g.time+(1.0 if inert else 0.0)

func tick(g,dt):
	stats.seconds+=dt
	while not flashes.is_empty() and flashes.front().until<=g.time:flashes.pop_front()
	fields.tick(g,dt)
	if g.ended or g.book.panel!="":return
	twilight.tick(g,dt)
	if g.ended or g.book.panel!="":return
	for m in g.mobs.duplicate():
		if m.get("venom",0)>0:
			poison_tick(g,m,dt)
			if g.ended or g.book.panel!="":return
			if m not in g.mobs:continue
		stats.target_seconds+=dt
		if m.state==3 and m.get("cc","")=="":stats.stagger_seconds+=dt
		if not m.has("next_burn"):continue
		if m.next_burn>m.marks.get(0,0.0)+0.0001:
			m.erase("next_burn")
			continue
		if g.time+0.0001<m.next_burn:continue
		m.next_burn+=1.2
		stats.burn_damage+=1
		g.harm(m,1,0,false,false,false,{"dot":true,"element":0,"burn_kill":m.get("direct_fire",false)})
		if g.ended or g.book.panel!="":return

func choose(g,m,incoming,power=0):
	var best=-1
	var order=99
	for i in PAIRS.size():
		if i in EVENTS:continue
		var pair=PAIRS[i]
		if not unlocked(g,i):continue
		if i==DEATHFROST:
			if m.boss or m.hp-power>ceili(m.maxhp*0.15):continue
			if not live(g,m,4) or not (live(g,m,1) or m.get("cc","")=="freeze"):continue
		elif not (pair[0] in incoming or pair[1] in incoming) or not live(g,m,pair[0]) or not live(g,m,pair[1]):continue
		if 6 in pair and m.get("venom",0)==0:continue
		if m.inert.get(pair[0],0)>g.time or m.inert[pair[1]]>g.time:continue
		if global_ready>g.time or ready[i]>g.time or m.get("pair_cd",{}).get(i,0.0)>g.time:
			if global_ready>g.time:stats.blocked_global+=1
			stats.blocked+=1
			continue
		var priority=0
		for slot in [0,2,3,1]:
			priority=priority*2+int(g.cards.slots[slot] not in pair)
		if best<0 or last[i]<last[best] or (last[i]==last[best] and priority<order):
			best=i
			order=priority
	return best

# Third trigger unlocks a run-long bonus. Never extend crowd control or bypass immunity.
func rank_note(id):
	if id in [STEAM,PHOENIX,AEGIS,SKY,ECLIPSE,BLESSED]:return "Dash -0.35s"
	if id in [FIREWHIRL,BLIZZARD,MIASMA,GLACIER,WHIRLPOOL,BOG,ABYSS]:return "K -0.45s"
	if id in [SHOCK,OVERCHARGE,SHARDS,FLARE,NUMB,CONDUCTION,BLACKFLAME,DEATHFROST,ALCHEMY]:return "+1 damage"
	return "+6 energy"

func begin(g,id,point,incoming):
	if id not in [SKY,AEGIS,ECLIPSE]:global_ready=g.time+LOCK
	ready[id]=g.time+COOLDOWN[id]
	last[id]=g.time
	stats.fires[id]+=1
	g.report.fires[id]+=1
	if g.report.fires[id]>=3:
		match rank_note(id):
			"Dash -0.35s":g.lock=maxf(0,g.lock-0.35)
			"K -0.45s":g.skill_cd=maxf(0,g.skill_cd-0.45)
			"+6 energy":g.cards.gain(6)
		if g.report.fires[id]==3:g.message(NAMES[id].to_upper()+" II")
	if g.bonds.on(g,g.bonds.CONCERTO):g.skill_cd=maxf(0,g.skill_cd-0.4)
	if g.relics.LYRE in g.relics.owned:g.cards.gain(12)
	if journal.discover(self,id):
		discovery=id
		discovery_until=g.time+2.2
	feedback(g,point,id,incoming)

func event(g,id,point,m=null):
	if not unlocked(g,id):return false
	if global_ready>g.time or ready[id]>g.time or (m!=null and m.get("pair_cd",{}).get(id,0.0)>g.time):
		stats.blocked+=1
		if global_ready>g.time:stats.blocked_global+=1
		return false
	begin(g,id,point,PAIRS[id])
	if m!=null:tag(g,m,id)
	if id in [STEP,MIASMA,PHOENIX]:fields.spawn(g,id,point)
	return true

func on_kill(g,m,source):
	if not m.boss and source.get("poison_kill",false) and twilight.raise_shade(g,m):return
	if ((live(g,m,0) and m.get("direct_fire",false)) or source.get("burn_kill",false)) and not source.get("poison_kill",false):
		if event(g,PHOENIX,m.a.position):return
	if not m.boss and m.get("venom",0)>0 and m.get("direct_poison",false):
		event(g,MIASMA,m.a.position)

func poison(g,m,inert=false,amount=1):
	var cap=4 if g.cards.slots.count(6)>=2 else 3
	if m.get("venom",0)==0:
		m.poison_tick=1.0
	m.direct_poison=not inert
	m.venom=mini(cap,m.get("venom",0)+amount)
	m.poison_left=3.0
	mark(g,m,6,inert)

func clear_poison(m):
	m.venom=0
	m.direct_poison=false
	m.numb=false
	m.marks.erase(6)

func poison_tick(g,m,dt):
	if not (m.get("numb",false) and m.get("cc","")=="freeze"):
		m.poison_left-=dt
	m.marks[6]=g.time+maxf(0,m.poison_left)
	m.poison_tick-=dt
	if m.poison_tick<=0.0001:
		m.poison_tick+=1.0
		var guard=0
		var charged=live(g,m,2) and m.inert[2]<=g.time and m.inert[6]<=g.time
		var direct_source=m.direct_poison or m.get("direct_spark",false)
		if direct_source and charged and event(g,NERVE,m.a.position,m):
			m.marks.erase(2)
			m.nerve_until=g.time+2.0
			guard=control.apply(g,m,"stun")
		var damage=m.venom+int(m.venom>=2 and g.relics.VENOM in g.relics.owned)
		if m.get("nerve_until",0)>g.time+0.0001:damage=ceili(damage*1.5)
		stats.poison_damage+=damage
		g.harm(m,damage,0,false,false,false,{"reaction_guard":guard,"element":6,"poison_kill":m.direct_poison})
	if m.poison_left<=0.0001:clear_poison(m)

func reduction(g):
	var count=links(g.cards.slots).size()
	return 2 if count>=5 else (1 if count>=3 else 0)

func spread(g,m,id,bonus,scale):
	if id==FLARE:
		var amount=mini(6,m.venom*ceili(maxf(0,m.poison_left-0.0001)))
		clear_poison(m)
		bonus.x+=scaled(amount,scale)
		if m.boss:return bonus
		var nearby=[]
		for other in g.mobs:
			if not is_same(m,other) and other.a.position.distance_to(m.a.position)<=100 and other.get("pair_cd",{}).get(id,0)<=g.time:
				nearby.append(other)
		nearby.sort_custom(func(a,b):return a.a.position.distance_squared_to(m.a.position)<b.a.position.distance_squared_to(m.a.position))
		for i in mini(2,nearby.size()):
			tag(g,nearby[i],id)
			poison(g,nearby[i],true)
			g.effect("acid-spit",nearby[i].a.position,0.85,1.8)
	elif id==NUMB:
		poison(g,m,true)
		m.numb=true
		m.slow_until=g.time+3.0
	elif id==CONDUCTION:
		var origin=m.a.position
		var point=origin
		var chained=false
		bonus.x+=scaled(2,scale)
		for i in LIMIT-1:
			var next=null
			for other in g.mobs:
				if not live(g,other,7) or other.get("pair_cd",{}).get(id,0)>g.time:continue
				if next==null or point.distance_squared_to(other.a.position)<point.distance_squared_to(next.a.position):next=other
			if next==null:break
			chained=true
			tag(g,next,id)
			arc(g,point,next.a.position)
			point=next.a.position
			g.harm(next,scaled(2,scale),0,false,false,false,{"reaction_guard":0})
		if chained:
			arc(g,point,origin)
			bonus.x+=scaled(1,scale)
	return bonus

func arc(g,point,end):
	var bolt=g.effect("chain-lightning",point,1.0,2.2)
	var delta=end-point
	bolt.rotation=delta.angle()
	bolt.scale.x=delta.length()/160.0

# Direct hits only. Merge primary bonuses into the original damage transaction
# so death, phase transitions and guard breaks occur once even on lethal hits.
func direct(g,m,slot,attack=null,power=1,breakdown=null):
	var el=g.cards.slots[slot]
	var incoming=[]
	if el>=0:incoming.append(el)
	if slot==0:
		if passive_element!=g.cards.slots[1]:
			passive_element=g.cards.slots[1]
			passive_hits=0
		if attack==null:attack={}
		if not attack.has("passive"):
			stats.hits+=1
			passive_hits+=1
			attack.passive=passive_hits%3==0
		if attack.passive and g.cards.slots[1]>=0 and g.cards.slots[1]!=el:
			incoming.append(g.cards.slots[1])
	for element in incoming:
		if element==6:
			var layers=1
			if el==6:
				if slot==3:layers=4 if g.cards.evolved(slot) else 2
				elif g.cards.evolved(slot):layers=2
			poison(g,m,false,layers)
		else:mark(g,m,element)
	var bonus=Vector3i(1 if m.get("exposed",0.0)>g.time else 0,0,0)
	var freezes=el==1 and (slot!=0 or (g.cards.evolved(0) and g.cards.strikes%3==0))
	if m.get("shatter",false) and m.get("cc","")=="freeze":
		bonus.x+=2
		control.finish(g,m)
	bonus.x+=twilight.contact(g,m,slot,power+bonus.x)
	# Resolve Judgment after the direct hit removes any dead target.
	var id=-1 if twilight.hits==5 and global_ready<=g.time else choose(g,m,incoming,power+bonus.x)
	# A field created earlier in this cast owns its control, including the
	# advancing edge of a glacier before it reaches a nearby foe.
	var field_control=id in [ABYSS,WHIRLPOOL,FIREWHIRL,GLACIER,BOG,STEAM,BLIZZARD]
	if not field_control and slot in [2,3]:
		for f in fields.active:
			if f.age>0:continue
			if f.id==GLACIER and m.a.position.x>=f.floor.x and m.a.position.x<=f.floor.y:
				field_control=true
			elif f.id in [ABYSS,WHIRLPOOL,FIREWHIRL,BLIZZARD,STEAM,BOG] and fields.contains(g,f,m):
				field_control=true
	if freezes and not field_control:
		if slot!=0:
			bonus.y+=control.apply(g,m,"freeze",(0.8 if slot==3 else 0.6)+(0.15 if g.cards.evolved(slot) else 0.0))
		else:bonus.y+=control.apply(g,m,"freeze")
	var pulls=(el==7 and slot in [0,2]) or (el==3 and slot==3)
	if pulls and not field_control:
		bonus.y+=control.apply(g,m,"pull",0.0,55 if slot==0 else (230 if slot==2 else 190))
	if el==3 and slot in [0,2] and not field_control and m.get("cc","")=="":
		g.cards.displace(g,m,90 if slot==2 else 20)
	if id<0:return bonus
	var extra=resolve(g,m,id,incoming,freezes)
	if g.report.fires[id]>=3 and rank_note(id)=="+1 damage":extra.x+=1
	if breakdown!=null:breakdown.reaction=extra.x
	g.relics.echo(g,m,extra.x)
	return bonus+extra

func resolve(g,m,id,incoming,freezes):
	var bonus=Vector3i.ZERO
	var point=m.a.position
	begin(g,id,point,incoming)
	var pair=PAIRS[id]
	for element in pair:
		if element!=6:m.marks.erase(element)
	if 0 in pair:m.erase("next_burn")
	var frozen=m.get("cc","")=="freeze"
	tag(g,m,id)
	var scale=reduction(g)
	if id in [FLARE,NUMB,CONDUCTION]:return spread(g,m,id,bonus,scale)
	if id in [ABYSS,BLESSED]:return bonus+fields.spawn(g,id,point,m)
	if id>=BLACKFLAME:return bonus+twilight.activate(g,m,id,scale)
	if id>=FIREWHIRL:return bonus+fields.spawn(g,id,point,m)
	var candidates=[]
	for other in g.mobs:
		if is_same(other,m) or other.a.position.distance_to(point)>RADIUS[id]:continue
		if other.get("pair_cd",{}).get(id,0.0)<=g.time:candidates.append(other)
	candidates.sort_custom(func(a,b):return a.a.position.distance_squared_to(point)<b.a.position.distance_squared_to(point))

	match id:
		0:
			var remaining=maxf(0,m.get("cc_end",0)-g.time) if frozen else 0.0
			bonus.x+=scaled(3+mini(2,int((remaining+0.0001)/0.15)),scale)
			if m.boss and not freezes:bonus.y+=control.apply(g,m,"freeze")
		1:
			bonus.x+=scaled(3,scale)
			bonus.y+=2
			bonus.z=knock(g,m,point)
		2:
			# The impact also hits the source when shards have secondary targets.
			bonus.x+=scaled(3 if frozen else 2,scale)
	if frozen and id!=1 and not m.mini:control.finish(g,m)
	for j in mini(LIMIT-1,candidates.size()):
		var other=candidates[j]
		if other not in g.mobs:continue
		tag(g,other,id)
		var amount=[2,3,3 if frozen else 2][id]
		if id==2:
			mark(g,other,1,true)
			arc(g,point,other.a.position)
		if g.vfx.magic.enabled:g.vfx.magic.reaction(g,id,other.a.position,true)
		else:g.effect(FX[id],other.a.position,0.78,2.0)
		g.harm(other,scaled(amount,scale),knock(g,other,point) if id==1 else 0,false,false,false,{"reaction_guard":2 if id==1 else 0})
	return bonus

# Carry fractional damage between hits at 90% or 80% efficiency.
func scaled(amount,scale):
	if not scale:return amount
	carry+=amount*int(scale)
	var result=amount-int(carry/10)
	carry%=10
	return result

func knock(g,m,point):
	if m.boss:return 0
	var side=signi(roundi(m.a.position.x-point.x))
	return (12 if m.mini else 25)*(g.face if side==0 else side)

func tag(g,m,id):
	if not m.has("pair_cd"):m.pair_cd={}
	m.pair_cd[id]=g.time+RECOVERY
	stats.targets+=1

func feedback(g,point,id,incoming):
	var ticks=STOPS[id]
	stats.stop_requested+=ticks/60.0
	if ticks>0:
		g.hit_stop(ticks)
		g.shake=maxf(g.shake,3.2)
	if g.vfx.magic.enabled:g.vfx.magic.reaction(g,id,point)
	else:g.effect(FX[id],point,1.5,1.75)
	var pair=PAIRS[id]
	var outer=pair[1] if pair[1] in incoming else pair[0]
	flashes.append({"id":id,"point":point,"until":g.time+0.75,"outer":outer,"inner":pair[0]+pair[1]-outer})
	for el in pair:g.cards.sound(g,"attack",el)
	g.play("swap",-15,1.2)

func links(slots):
	var found=[]
	for i in PAIRS.size():
		if PAIRS[i][0] in slots and PAIRS[i][1] in slots:found.append(i)
	return found

func draw(g):
	fields.draw(g)
	twilight.draw(g)
	for burst in flashes:
		var age=0.75-(burst.until-g.time)
		var center=burst.point
		var outer=Color(g.cards.COLORS[burst.outer])
		var inner=Color(g.cards.COLORS[burst.inner])
		if age<0.45:
			# Two alternating sets of sparks identify the pair even without the label.
			for i in 12:
				var el=burst.outer if i%2 else burst.inner
				var t=age/0.45
				var dir=Vector2.RIGHT.rotated(TAU*i/12+0.24)
				var p=center+dir*(12+(1-pow(1-t,3))*(33+i%3*9))
				var c=Color(outer if i%2 else inner,1-t*t)
				match el:
					0,6:
						p.y-=36*t*t
						g.draw_circle(p,3*(1-t)+1,c)
					1,4:
						var cross=dir.orthogonal()*2
						g.draw_colored_polygon(PackedVector2Array([p+dir*7,p+cross,p-dir*5,p-cross]),c)
					2:
						g.draw_polyline(PackedVector2Array([p-dir*9,p+dir.orthogonal()*3,p+dir*6]),c,2)
					5:
						g.draw_line(p-Vector2(0,5),p+Vector2(0,5),c,2)
						g.draw_line(p-Vector2(3,0),p+Vector2(3,0),c,2)
					3,7:
						g.draw_arc(center,p.distance_to(center),dir.angle()-0.28,dir.angle(),6,c,2)
		if age<0.35:
			var t=age/0.35
			for i in 2:
				g.draw_arc(center,(18+52*t)*(1-0.23*i),0,TAU,32,Color(outer if i==0 else inner,1-t),3)
