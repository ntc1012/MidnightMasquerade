extends RefCounted
const ELEMENT=["Ember","Frost","Storm"]
const COLORS=["ff895b","86e0ff","e1b2ff"]
const SLOT=["Attack","Passive","Skill  K","Ultimate  U"]
const EFFECT=[
	["Hits deal +1 damage","Slow on contact","Every third hit arcs"],
	["Heal 1 every 4 kills","Dash recovers faster","Move 18% faster"],
	["Blast nearby foes","Freeze nearby foes","Lightning at range"],
	["Inferno across room","Blizzard and shield","Thunder across room"]]
const DIR="res://art/local_trial/skills/"
const ICONS=[[18,19,27],[16,22,30],[3,23,34],[5,47,28]]
const CLIPS=[
	["incinerate","frozen-chill","static-burst"],
	["healing-circle","frost-armor","volt-step-trail"],
	["fire-pillar","ice-spike","lightning-strike"],
	["meteor-strike","blizzard","thunderclap"]]
const CAST=["fire-cast","ice-cast","lightning-cast"]
const NOVA=["fire-nova","frost-nova","lightning-explosion"]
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
	elif action!="attack":g.play("bolt",-11,[0.8,1.2,1.5][el])

var slots=[-1,-1,-1,-1]
var energy=0
var strikes=0
var feast=0
var flare=0.0
var span=0.55
var source=Vector2.ZERO

func deal(rng):
	var options=[]
	var missing=[]
	for i in 4:
		if slots[i]<0:missing.append(i)
	var start=rng.randi_range(0,2)
	var available=[0,1,2,3]
	for i in 3:
		var pool=missing if i==0 and not missing.is_empty() else available
		var slot=pool[rng.randi_range(0,pool.size()-1)]
		available.erase(slot)
		var el=(i+start)%3
		if slots[slot]==el:el=(el+1)%3
		options.append([slot,el])
	return options

func equip(choice):
	slots[choice[0]]=choice[1]
	if choice[0]==0:strikes=0
	if choice[0]==1:feast=0

func passive_kill(g):
	if slots[1]==0:
		feast+=1
		if feast%4==0 and g.hp<6:
			g.hp=mini(g.hp+1,6)
			g.effect(CLIPS[1][0],g.hero.position,1.3,1.7)

func gain(amount):
	energy=mini(100,energy+amount)

func contact(g,m):
	gain(9)
	strikes+=1
	var el=slots[0]
	if el<0:return 0
	if el!=2 or strikes%3==0:
		var point=m.a.position+Vector2(0,25 if el!=2 else 0)
		g.effect(CLIPS[0][el],point,0.85,2.4)
		if g.time>=next_sound:
			sound(g,"attack",el)
			next_sound=g.time+0.24
	match el:
		0:return 1
		1:m["slow"]=1.1
		2:
			if strikes%3==0:
				for other in g.mobs:
					if not is_same(m,other):
						var delta=other.a.position-m.a.position
						var arc=g.effect("chain-lightning",m.a.position,1.0,2.0)
						arc.rotation=delta.angle()
						arc.scale.x=delta.length()/160.0
						g.harm(other,3,0,false)
						break
				return 2
	return 0

func cast(g,ultimate):
	var el=slots[3 if ultimate else 2]
	if el<0:
		g.message("NO CARD EQUIPPED")
		return
	if g.hurt>0 or g.combat.diving or g.combat.holding or g.mobs.is_empty():return
	if ultimate:
		if energy<100:return
		energy=0
		flare=span
		source=g.hero.position
		g.inv=maxf(g.inv,1.5 if el==1 else 0.45)
	else:
		if g.skill_cd>0:return
		g.skill_cd=4.0
	var reach=900 if ultimate else [168,205,380][el]
	var damage=[17,11,14][el] if ultimate else [7,4,5][el]
	g.visual.cast_time=0.32
	g.stage.splash=0.55
	light_color=Color(COLORS[el])
	sound(g,"ultimate" if ultimate else "skill",el)
	g.effect(CAST[el],g.hero.position+Vector2(23*g.face,-32),1.1,1.65)
	if ultimate:g.effect(NOVA[el],g.hero.position-Vector2(0,22),1.9,1.3)
	for m in g.mobs.duplicate():
		if m.a.position.distance_to(g.hero.position)>reach:continue
		var point=m.a.position+Vector2(0,24)
		g.effect(CLIPS[3 if ultimate else 2][el],point,2.0 if ultimate else 1.35,1.0 if ultimate and el==2 else 1.6)
		if el==1:m["ice"]=1.4 if not m.boss else 0.35
		g.harm(m,damage+g.book.magic,0,true)
