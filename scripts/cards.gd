extends RefCounted
const ELEMENT=["Ember","Frost","Storm"]
const COLORS=["ff895b","86e0ff","e1b2ff"]
const SLOT=["Attack","Passive","Skill  K","Ultimate  U"]
const EFFECT=[
	["Hits deal +1 damage","Slow on contact","Every third hit arcs"],
	["Heal 1 every 4 kills","Dash recovers faster","Move 18% faster"],
	["Blast nearby foes","Freeze nearby foes","Lightning at range"],
	["Inferno across room","Blizzard and shield","Thunder across room"]]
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
		if feast%4==0:g.hp=mini(g.hp+1,6)

func gain(amount):
	energy=mini(100,energy+amount)

func contact(g,m):
	gain(9)
	strikes+=1
	match slots[0]:
		0:return 1
		1:m["slow"]=1.1
		2:
			if strikes%3==0:
				for other in g.mobs:
					if not is_same(m,other):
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
	g.stage.splash=0.55
	var sound=[3,23,13][el]
	g.play(sound if sound in g.sounds else "bolt")
	for m in g.mobs.duplicate():
		if m.a.position.distance_to(g.hero.position)>reach:continue
		g.fx(g.DATA.ULTIMATE_START+el if ultimate else [7,6,8][el],m.a.position,1,1.6)
		if el==1:m["ice"]=1.4 if not m.boss else 0.35
		g.harm(m,damage+g.book.magic,0,true)
