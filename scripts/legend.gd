extends RefCounted
# Name, weapon, elements, affix, effect. A completed oath survives later swaps.
const LIST=[
	["Storm Archer",3,[2,7],-1,"Arrows arc to nearby foes"],
	["Blood Reaper",2,[4],-1,"Every third cut causes a delayed rupture"],
	["Frozen Fortress",0,[1],-1,"Parry raises a ward and chills nearby foes"],
	["Shadow Assassin",2,[3,4],-1,"Dash sends a shadow after nearby foes"],
	["Inferno Titan",1,[0],-1,"Heavy hits open a fiery fissure"],
	["Holy Fist",4,[5],-1,"Charged punches deal +8 and restore energy"],
	["Plague Doctor",-1,[6,4],-1,"Kills spread poison"],
	["Tempest Dancer",-1,[3,2],-1,"Aerial hits unleash a whirlwind"],
	["Eclipse Knight",-1,[5,4],-1,"Alternate between +4 damage and +10 energy"],
	["Immortal Berserker",1,[],8,"Recover the full Rally pool on hit"],
	["Tidal Hunter",3,[7,1],-1,"Arrows chill an area for 1.5s"],
	["Divine Counter",0,[],9,"Counters send a radiant wave"]]
var active=-1
var back=""
var cursor=0
var count_hits=0
var ready_at=0.0

func missing(g,id):
	var r=LIST[id]
	var needs=[]
	if r[1]>=0 and r[1]!=g.gear:needs.append(g.book.NAMES[r[1]])
	for el in r[2]:
		if el not in g.cards.slots:needs.append(g.cards.ELEMENT[el])
	if r[3]>=0 and r[3] not in g.forge.slots:needs.append(g.forge.NAMES[r[3]])
	return needs

func assist(g,choices):
	if active>=0:return
	for row in LIST:
		if row[1] not in [-1,g.gear] or row[2].size()!=2:continue
		var have=row[2].filter(func(el):return el in g.cards.slots)
		if have.size()!=1:continue
		var need=row[2][1-row[2].find(have[0])]
		for c in choices:
			if c[1]==need:return
		for c in choices:
			if g.cards.slots[c[0]]<0 and [c[0],need] not in g.cards.banished:
				c[1]=need
				return

func key(g,k):
	if k in [KEY_ESCAPE,KEY_Y]:g.book.panel=back
	elif k in [KEY_A,KEY_D]:cursor=posmod(cursor+(1 if k==KEY_D else -1),LIST.size())
	elif k==KEY_ENTER and back not in ["weapon","hub"] and active<0 and missing(g,cursor).is_empty():
		active=cursor
		var extra=g.stall.hub.extra
		extra.legends=int(extra.get("legends",0))|(1<<active)
		g.accent("legend","win",-10)
		g.book.panel=back

func draw(ui,g):
	ui.backdrop("Legendary paths","A / D   BROWSE     ENTER   BIND ONCE PER RUN     Y   BACK")
	for i in LIST.size():
		var x=40+int(i/6)*280
		var seen=int(g.stall.hub.extra.get("legends",0))&(1<<i)
		var mark="* " if seen else ""
		var color="ffcf72" if cursor==i else ("75efd6" if missing(g,i).is_empty() else "b1a9bd")
		ui.center(x,102+(i%6)*24,280,("> " if i==cursor else "")+mark+LIST[i][0]+("   [BOUND]" if active==i else ""),13,color)
	var needs=missing(g,cursor)
	ui.center(0,270,640,LIST[cursor][4],13,"ffe9ba")
	ui.center(0,300,640,"Missing   /   "+" + ".join(needs) if needs else "All requirements met",12,"80ddd5")
	ui.center(0,333,640,"* Discovered     /     Bound effects persist through swaps",10)

func chill(g,p):
	for m in g.mobs:
		if not m.boss and m.a.position.distance_to(p)<145:m.slow_until=maxf(m.get("slow_until",0),g.time+1.5)

func strike(g,m,source,heavy):
	if active<0:return 0
	count_hits+=1
	var p=m.a.position
	match active:
		0:g.forge.area(g,p,m,4,2,200)
		1:
			if count_hits%3==0:g.forge.schedule(g,m,8,4,0.24)
		4:
			if heavy:g.forge.area(g,p,null,4,0)
		5:
			if source.get("charged",false):
				g.cards.gain(8)
				return 8
		7:
			if not g.hero.is_on_floor() and g.time>=ready_at:
				g.forge.area(g,p,null,5,3,175)
				ready_at=g.time+0.45
		8:
			if count_hits%2==1:return 4
			g.cards.gain(10)
		10:chill(g,p)
		11:
			if source.get("counter",g.combat.counter):g.forge.area(g,p,null,9,5,240)
	return 0
