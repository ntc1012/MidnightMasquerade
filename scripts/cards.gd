extends RefCounted
const ELEMENT=["Ember","Frost","Storm","Wind","Shadow","Holy","Venom","Tide"]
const COLORS=["ff895b","86e0ff","e1b2ff","88ebc0","c89aff","ffe29c","b1eb65","67baff"]
const SLOT=["Attack","Passive","Skill  K","Ultimate  U"]
const EFFECT=[
	["+1 damage and burn","Slow on contact","Every third hit arcs","Push foes back","+2 vs low HP","Break adds 12 energy","Add 1 poison stack","Pull enemies closer"],
	["Heal 1 every 4 kills","Dash recovers faster","Move 18% faster","Jump speed +12%","Longer hurt immunity","Block first hit per room","Dodge poisons foes","Kills refund 1s on K"],
	["Blast nearby foes","Freeze nearby foes","Lightning at range","Push and clear shots","Drain 10 HP on hit","Smite and gain guard","Poison nearby foes","Pull foes into range"],
	["Inferno across room","Blizzard and shield","Thunder across room","Vortex clears shots","Execute wounded foes","Smite and heal 20 HP","Poison the room","Tidal wave resets K"]]
const EVOLVED=[
	["+2 damage per hit","Freeze every third hit","Arc every second hit","Push and slow","+4 vs low HP","Break adds 24 energy","Add 2 poison stacks","Pull and slow"],
	["Heal 1 every 3 kills","Dash cooldown -45%","Move 30% faster","Jump speed +22%","2s immunity after hit","Block two hits per room","Dodge adds 2 stacks","Kills refund 2s on K"],
	["Wider blast, +3 damage","Freeze for 0.75s","Room-wide lightning","Clear shots, refill jumps","Drain up to 20 HP","Gain two guard charges","2 stacks and slow","Pull and slow"],
	["Inferno +6 damage","3 seconds of immunity","Thunder +6 damage","Vortex and slow","Stronger execution","Heal 30 HP and guard","Four poison stacks","Reset K and heal 20 HP"]]
const DIR="res://art/local_trial/skills/"
const ICONS=[[18,19,27,9,14,39,8,45],[16,22,30,10,20,36,12,49],[3,23,34,24,15,6,11,46],[5,47,28,25,13,53,35,48]]
const CLIPS=[
	["incinerate","frozen-chill","static-burst","wind-blade","shadow-claw","holy-smite","acid-splash","water-splash"],
	["healing-circle","frost-armor","volt-step-trail","angel-feathers","shadow-step","aegis-ward","poisoned","bubble-shield"],
	["fire-pillar","ice-spike","lightning-strike","wind-gust","shadow-spikes","divine-beam","poison-cloud","water-geyser"],
	["meteor-strike","blizzard","thunderclap","tornado","void-implosion","holy-sword-fall","toxic-explosion","tidal-wave"]]
const CAST=["fire-cast","ice-cast","lightning-cast","air-burst","shadow-cast","holy-cast","acid-spit","water-cast"]
const NOVA=["fire-nova","frost-nova","lightning-explosion","whirlwind","shadow-explosion","holy-explosion","toxic-explosion","whirlpool"]
var textures={}
var next_trail=0.0
var next_sound=0.0
var revealed=0
var light_color=Color.WHITE

func load_assets(g):
	for row in ICONS:
		for id in row:
			var path=DIR+str(id)+".png"
			if ResourceLoader.exists(path):textures[id]=load(path)
	for action in ["attack","skill","ultimate"]:
		for element in ELEMENT:
			var key=action+"-"+element.to_lower()
			var path=DIR+key+".wav"
			if ResourceLoader.exists(path):g.sounds[key]=load(path)

func sound(g,action,el):
	var key=action+"-"+ELEMENT[el].to_lower()
	if key in g.sounds:g.play(key,-19 if action=="attack" else -11)
	elif action!="attack":g.play("bolt",-11,[0.8,1.2,1.5,1.32,0.62,1.15,0.74,0.95][el])

var slots=[-1,-1,-1,-1]
var energy=0
var strikes=0
var feast=0
var flare=0.0
var span=0.55
var source=Vector2.ZERO

var shields=0
var wind_jump=false

func evolved(slot):
	return slots[slot]>=0 and slots.count(slots[slot])>=2

func links(choice):
	var result=[]
	for i in 4:
		if i!=choice[0] and slots[i]==choice[1]:result.append(i)
	return result

var banished=[]
var reserve=0

func deal(rng,exclude=[]):
	# Offer three distinct slots. Reserve the first for an empty slot if
	# possible, and a second path to an equipped element whenever possible.
	var free=[]
	var available=[0,1,2,3]
	for i in available:
		if slots[i]<0:free.append(i)
	var first=(free if not free.is_empty() else available)
	var initial=first[rng.randi_range(0,first.size()-1)]
	available.erase(initial)
	var pairs=[]
	for slot in available:
		for el in slots:
			if el>=0 and el!=slots[slot] and [slot,el] not in pairs and [slot,el] not in banished and [slot,el] not in exclude:pairs.append([slot,el])
	var linked=[]
	if not pairs.is_empty():
		linked=pairs[rng.randi_range(0,pairs.size()-1)]
		available.erase(linked[0])
	var chosen=[initial]
	for i in (2 if linked.is_empty() else 1):chosen.append(available.pop_at(rng.randi_range(0,available.size()-1)))
	var used=[] if linked.is_empty() else [linked[1]]
	var result=[]
	for slot in chosen:
		var candidates=[]
		for el in ELEMENT.size():
			if el!=slots[slot] and el not in used and [slot,el] not in banished and [slot,el] not in exclude:candidates.append(el)
		var el=candidates[rng.randi_range(0,candidates.size()-1)]
		used.append(el)
		result.append([slot,el])
	if not linked.is_empty():result.insert(rng.randi_range(1,2),linked)
	return result

func equip(choice):
	var old_guard=guard_limit()
	slots[choice[0]]=choice[1]
	if choice[0]==0:strikes=0
	if choice[0]==1:feast=0
	shields=clampi(shields+guard_limit()-old_guard,0,maxi(2,shields))

func guard_limit():
	return (2 if evolved(1) else 1) if slots[1]==5 else 0

func room_start():
	wind_jump=false
	shields=guard_limit()

func passive_kill(g):
	if slots[1]==0:
		feast+=1
		if feast%(3 if evolved(1) else 4)==0 and g.hp<g.relics.max_hp():
			g.hp=mini(g.relics.max_hp(),g.hp+10)
			if not g.vfx.magic.passive(g,0,g.hero.position-Vector2(0,26)):g.effect(CLIPS[1][0],g.hero.position,1.3,1.7)
	if slots[1]==7 and g.skill_cd>0:
		g.skill_cd=maxf(0,g.skill_cd-(2 if evolved(1) else 1))
		if not g.vfx.magic.passive(g,7,g.hero.position-Vector2(0,26)):g.effect("healing-wave",g.hero.position,1.0,1.8)

func perfect(g):
	if slots[1]!=6:return
	for m in g.mobs:
		if m.a.position.distance_to(g.hero.position)<180:
			g.reactions.poison(g,m,false,2 if evolved(1) else 1)
			if not g.vfx.magic.passive(g,6,m.a.position+Vector2(0,22)):g.effect("poisoned",m.a.position+Vector2(0,24),0.85,1.7)

func gain(amount):
	energy=mini(100,energy+amount)

func displace(g,m,amount):
	if m.boss or m.mini:return
	var dx=m.a.position.x-g.hero.position.x
	var distance=amount if amount>0 else -minf(-amount,maxf(absf(dx)-34,0))
	m.a.position.x=clampf(m.a.position.x+signf(dx)*distance,25,g.WIDTH-25)

func contact(g,m):
	gain(9)
	strikes+=1
	var el=slots[0]
	if el<0:return 0
	var boosted=evolved(0)
	if el==2 and strikes%(2 if boosted else 3)!=0:return 0
	var point=m.a.position+Vector2(0,0 if el in [2,3,4] else 25)
	if g.vfx.magic.enabled:g.vfx.magic.contact(g,0,el,m.a.position,boosted)
	else:
		var effect=g.effect(CLIPS[0][el],point,0.85,2.4)
		if el==3:effect.scale.x*=g.face
	if g.time>=next_sound:
		sound(g,"attack",el)
		next_sound=g.time+0.24
	match el:
		0:return 2 if boosted else 1
		2:
			for other in g.mobs:
				if not is_same(m,other):
					var delta=other.a.position-m.a.position
					var arc=g.effect("chain-lightning",m.a.position,1.0,2.0)
					arc.rotation=delta.angle()
					arc.scale.x=delta.length()/160.0
					g.harm(other,3,0,false,false,false,{"element":2})
					break
			return 2
		3,7:
			if boosted:m.slow_until=g.time+1.2
		4:
			if m.hp*2<=m.maxhp:return 4 if boosted else 2
	return 0

func cast(g,ultimate):
	var slot=3 if ultimate else 2
	var el=slots[slot]
	if el<0:
		g.message("NO CARD EQUIPPED")
		return
	if g.hurt>0 or g.combat.diving or g.combat.holding or g.mobs.is_empty():return
	var boosted=evolved(slot)
	if ultimate:
		if energy<g.relics.ult_cost():return
		if 17 in g.forge.slots:shields=maxi(1,shields)
		energy=energy-g.relics.ult_cost()+int(g.relics.CANDLE in g.relics.owned)*20
		if g.relics.REWIND in g.relics.owned:
			g.skill_cd=0
			g.lock=0
		flare=span
		source=g.hero.position
		g.inv=maxf(g.inv,(3.0 if boosted else 1.5) if el==1 else 0.45)
	else:
		if g.skill_cd>0:return
		g.skill_cd=g.relics.skill_time()
	var reach=900 if ultimate else [240 if boosted else 168,205,900 if boosted else 380,235,190,260,210,310][el]
	if not ultimate and g.relics.HORIZON in g.relics.owned:reach=900
	var damage=[17,11,14,12,11,10,9,12][el] if ultimate else [7,4,5,5,5,4,3,5][el]
	if boosted and el==0:damage+=6 if ultimate else 3
	if boosted and ultimate and el==2:damage+=6
	g.arena.touch(g,el,g.hero.position-Vector2(0,30),reach)
	g.visual.cast_time=0.32
	g.stage.splash=0.55
	light_color=Color(COLORS[el])
	sound(g,"ultimate" if ultimate else "skill",el)
	if g.vfx.magic.enabled:g.vfx.magic.cast(g,el,ultimate,boosted)
	else:
		var flash=g.effect(CAST[el],g.hero.position+Vector2(23*g.face,-32),1.1,1.65)
		flash.scale.x*=g.face
		if ultimate or boosted:g.effect(NOVA[el],g.hero.position-Vector2(0,22),1.9 if ultimate else 1.1,1.3)
	match el:
		3:
			g.bolts.clear()
			if boosted and not ultimate:
				g.air=2
				wind_jump=true
		5:
			if ultimate:g.hp=mini(g.relics.max_hp(),g.hp+(30 if boosted else 20))
			if not ultimate or boosted:shields=maxi(shields,2 if boosted and not ultimate else 1)
			g.reactions.twilight.sync(g)
		7:
			if ultimate:
				g.skill_cd=0
				if boosted:g.hp=mini(g.relics.max_hp(),g.hp+20)
	var drained=false
	for m in g.mobs.duplicate():
		if m not in g.mobs or m.a.position.distance_to(g.hero.position)>reach:continue
		var power=damage+g.book.magic
		if not ultimate and g.relics.SCROLL in g.relics.owned:power+=2
		var point=m.a.position+Vector2(0,24)
		if g.vfx.magic.enabled:g.vfx.magic.contact(g,slot,el,m.a.position,boosted)
		else:g.effect(CLIPS[slot][el],point,2.0 if ultimate else 1.35,1.0 if ultimate and el==2 else 1.6)
		match el:
			3:
				if ultimate and boosted:m.slow_until=g.time+3.0
			4:
				if ultimate and m.hp*2<=m.maxhp:power+=12 if boosted else 6
				if not ultimate and not drained:
					g.hp=mini(g.relics.max_hp(),g.hp+(20 if boosted else 10))
					drained=true
			6:
				if boosted and not ultimate:m.slow_until=g.time+2.0
			7:
				if not ultimate and boosted:m.slow_until=g.time+2.0
		if not ultimate and g.relics.CHIME in g.relics.owned:
			g.relics.echoes.append({"at":g.time+0.36,"target":m.a.get_instance_id(),"power":maxi(1,roundi(power*0.5)),"element":el})
		g.harm(m,power,0,true,false,false,{"slot":slot})
