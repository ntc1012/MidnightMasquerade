extends RefCounted

const PAIRS=[[0,1],[0,2],[1,2]]
const NAMES=["Thermal Shock","Overcharge","Static Shards"]
const FX=["frost-nova","lightning-explosion","ice-spike"]
const DURATION=[2.4,2.0,3.0,2.0,3.0,3.0,4.0,4.0]
const RADIUS=[70,60,140]
const LOCK=1.2
const RECOVERY=3.0
const LIMIT=4
var control=preload("res://scripts/control.gd").new()
var ready=[0.0,0.0,0.0]
var global_ready=0.0
var passive_hits=0
var carry=0
var passive_element=-1
var flashes=[]
var stats={}

func _init():reset()

func reset():
	ready.fill(0.0)
	global_ready=0.0
	passive_hits=0
	carry=0
	passive_element=-1
	flashes.clear()
	stats={"hits":0,"fires":[0,0,0],"blocked":0,"resisted":0,"controls":0,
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
	if el==0 and (not live(g,m,0) or not m.has("next_burn")):m.next_burn=g.time+1.2
	m.marks[el]=g.time+DURATION[el]
	m.inert[el]=g.time+(1.0 if inert else 0.0)

func tick(g,dt):
	stats.seconds+=dt
	while not flashes.is_empty() and flashes.front().until<=g.time:flashes.pop_front()
	for m in g.mobs.duplicate():
		stats.target_seconds+=dt
		if m.state==3 and m.get("cc","")=="":stats.stagger_seconds+=dt
		if not m.has("next_burn"):continue
		if m.next_burn>m.marks.get(0,0.0)+0.0001:
			m.erase("next_burn")
			continue
		if g.time+0.0001<m.next_burn:continue
		m.next_burn+=1.2
		stats.burn_damage+=1
		g.harm(m,1,0,false,false,false,{"dot":true})
		if g.ended or g.book.panel!="":return

func choose(g,m,incoming):
	var best=-1
	var order=99
	for i in PAIRS.size():
		var pair=PAIRS[i]
		if not unlocked(g,i) or not (pair[0] in incoming or pair[1] in incoming):continue
		if not live(g,m,pair[0]) or not live(g,m,pair[1]):continue
		if m.inert[pair[0]]>g.time or m.inert[pair[1]]>g.time:continue
		if global_ready>g.time or ready[i]>g.time or m.get("pair_cd",{}).get(i,0.0)>g.time:
			if global_ready>g.time:stats.blocked_global+=1
			stats.blocked+=1
			continue
		var priority=0
		for slot in [0,2,3,1]:
			priority=priority*2+int(g.cards.slots[slot] not in pair)
		if best<0 or ready[i]<ready[best] or (ready[i]==ready[best] and priority<order):
			best=i
			order=priority
	return best

# Direct hits only. Merge primary bonuses into the original damage transaction
# so death, phase transitions and guard breaks occur once even on lethal hits.
func direct(g,m,slot,attack=null):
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
	for element in incoming:mark(g,m,element)
	var bonus=Vector3i(1 if m.get("exposed",0.0)>g.time else 0,0,0)
	var freezes=el==1 and (slot!=0 or (g.cards.evolved(0) and g.cards.strikes%3==0))
	if freezes:
		if slot!=0:
			bonus.y+=control.apply(g,m,"freeze",(0.8 if slot==3 else 0.6)+(0.15 if g.cards.evolved(slot) else 0.0))
		else:bonus.y+=control.apply(g,m,"freeze")
	if (el==7 and slot in [0,2]) or (el==3 and slot==3):
		bonus.y+=control.apply(g,m,"pull",0.0,55 if slot==0 else (230 if slot==2 else 190))
	var id=choose(g,m,incoming)
	if id<0:return bonus
	global_ready=g.time+LOCK
	ready[id]=g.time+RECOVERY
	stats.fires[id]+=1
	var pair=PAIRS[id]
	for element in pair:m.marks.erase(element)
	if 0 in pair:m.erase("next_burn")
	var frozen=m.get("cc","")=="freeze"
	var point=m.a.position
	var candidates=[]
	for other in g.mobs:
		if is_same(other,m) or other.a.position.distance_to(point)>RADIUS[id]:continue
		if other.get("pair_cd",{}).get(id,0.0)<=g.time:candidates.append(other)
	candidates.sort_custom(func(a,b):return a.a.position.distance_squared_to(point)<b.a.position.distance_squared_to(point))
	tag(g,m,id)
	var three=unlocked(g,0) and unlocked(g,1) and unlocked(g,2)
	match id:
		0:
			var remaining=maxf(0,m.get("cc_end",0)-g.time) if frozen else 0.0
			bonus.x+=scaled(3+mini(2,int((remaining+0.0001)/0.15)),three)
			if m.boss and not freezes:bonus.y+=control.apply(g,m,"freeze")
		1:
			bonus.x+=scaled(3,three)
			bonus.y+=2
			bonus.z=knock(g,m,point)
		2:
			# A solitary enemy receives one returning shard.
			if candidates.is_empty():bonus.x+=scaled(3 if frozen else 2,three)
	if frozen and id!=1 and not m.mini:control.finish(g,m)
	feedback(g,point,id,incoming)
	for j in mini(LIMIT-1,candidates.size()):
		var other=candidates[j]
		if other not in g.mobs:continue
		tag(g,other,id)
		var amount=[2,3,3 if frozen else 2][id]
		if id==2:
			mark(g,other,1,true)
			var arc=g.effect("chain-lightning",point,1.0,2.2)
			var delta=other.a.position-point
			arc.rotation=delta.angle()
			arc.scale.x=delta.length()/160.0
		g.effect(FX[id],other.a.position,0.78,2.0)
		g.harm(other,scaled(amount,three),knock(g,other,point) if id==1 else 0,false,false,false,{"reaction_guard":2 if id==1 else 0})
	return bonus

# Carry tenths across hits so small integer hits really average 90%.
func scaled(amount,three):
	if not three:return amount
	carry+=amount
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
	var ticks=5 if id==2 else 7
	stats.stop_requested+=ticks/60.0
	g.hit_stop(ticks)
	g.shake=maxf(g.shake,3.2)
	g.effect(FX[id],point,1.5,1.75)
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
	for burst in flashes:
		var age=0.75-(burst.until-g.time)
		var center=burst.point
		var outer=Color(g.cards.COLORS[burst.outer])
		var inner=Color(g.cards.COLORS[burst.inner])
		if age<0.35:
			var t=age/0.35
			for i in 2:
				g.draw_arc(center,(18+52*t)*(1-0.23*i),0,TAU,32,Color(outer if i==0 else inner,1-t),3)
