extends Node
const Paper=preload("res://scripts/paper.gd")
const SPEED=[0.90,1.48,0.72,1.22,0.86]
const REACH=[83,111,62,440,54]
const ATK=[[1,1,3],[3,3,5],[1,1,2],[2,2,4],[1,2,3]]
const NAMES=["Short Sword","Greatsword","Twin Blades","Longbow","Iron Fists"]
const STOCK=["Hot noodles","Honing stone","Star ink"]
const BENEFIT=["Restore 30% HP","+1 weapon damage","+3 skill damage"]
const COST=[10,18,14]
var g
var event=preload("res://scripts/night_event.gd").new()
var graph=[]
var depth=0
var index=0
var panel="weapon":
	set(value):
		panel=value
		if g and value=="route":g.archive.save(g)
		if g:
			for child in g.get_children():
				if child is AnimatedSprite2D:child.speed_scale=child.get_meta("rate",1.0) if value=="" else 0.0
var relic_due=false
var stop=false
var purse=0
var level=1
var xp=0
var pending=0
var choices=[]
var rerolls=2
var bans=1
var rng=RandomNumberGenerator.new()
var encore=0.0
var bonus=0
var magic=0
var bought=[]
var cleared=false
var history=[]
var status=""
var wager=false
var passage=preload("res://scripts/passages.gd").new()

func pact():
	if g.relics.max_hp()<=15 or depth<1 or depth>=7 or g.relics.debt>=2:return []
	var slots=g.cards.slots
	for i in 4:
		if slots[i]>=0 and not g.cards.evolved(i):
			var dest=slots.find(-1)
			if dest<0:dest=(i+1)%4
			return [dest,slots[i]]
	return []

func start(owner_node):
	g=owner_node
	rng.seed=g.run_id*53
	g.forge.rng.seed=g.run_id*131
	graph=g.Routes.graph(g.run_id)
	g.secrets.generate(g.run_id)
	g.relics.rng.seed=g.run_id*97
	g.relics.spark_rng.seed=g.run_id*103
	g.relics.echo_rng.seed=g.run_id*101
	g.emo.start()
	g.reactions.journal.start(g.emo.path.get_base_dir(),g.reactions)

func node():return graph[depth][index]
func exits():
	var result=[]
	for link in node().next:result.append(graph[depth+1][link])
	return result

func threshold():return 30+(level-1)*5

func gain(amount):
	xp+=amount
	while xp>=threshold():
		xp-=threshold()
		level+=1
		var old_cap=g.relics.max_hp()
		g.relics.growth=maxi(g.relics.growth,mini(100,g.relics.growth+12))
		if g.hp>0:g.hp+=g.relics.max_hp()-old_cap
		pending+=1
	if pending>0 and panel!="level":offer()

func offer():
	panel="level"
	g.vfx.foes.emit(g.vfx.foes.LEVEL,g.hero.position-Vector2(0,48),130,0.65)
	choices=g.cards.deal(rng)
	g.legend.assist(g,choices)
	g.cards.revealed=Time.get_ticks_msec()
	g.play("win",-14)

func defeat(m):
	if g.arena.paths.trial=="survive":return
	g.loot.reward(g,m)
	g.relics.kill(g)
	g.cards.passive_kill(g)
	if m.boss:
		g.ended=true
		g.emo.banner=0
		g.stall.finish(g,"dawn")
		g.play("win")
		return
	passage.next(g)
	g.stall.hub.tales.kill(g,m)
	g.stall.hub.kill(g,m)
	gain(20 if m.mini else 10)
	if not g.mobs.is_empty():return
	g.bolts.clear()
	if g.arena.paths.trial=="flawless" and g.arena.paths.unhurt:purse+=12
	if g.bonds.on(g,g.bonds.SALVAGE):purse+=4
	cleared=true
	match node().reward:
		"coin":purse+=9
		"xp":gain(8)
		"hunt":g.hp=mini(g.relics.max_hp(),g.hp+10)
	var prize=node().kind=="mimic" or (node().kind=="curse" and passage.trial)
	if prize:
		passage.trial=false
	relic_due=prize or g.champions.secret or node().kind=="elite" or (node().kind=="mini" and depth==3)
	if pending==0:finish_room()
	g.play("win",-10)

func finish_room():
	if relic_due:
		g.relics.roll(2 if g.champions.secret or node().kind=="curse" else (1 if node().kind in ["mini","elite"] else 0))
		if g.relics.offers.is_empty():g.relics.roll()
		panel="relic"
	else:panel="route"
	relic_due=false

func visit():
	relic_due=false
	cleared=false
	g.stall.hub.tales.completed=false
	passage.wave=0
	stop=node().kind in passage.ROOMS or node().kind in ["shop","event"]
	history.append(index)
	encore=0
	status=""
	bought=[]
	panel="shop" if stop else ""
	g.enter(node().zone)
	g.stall.hub.enter(g)
	g.stall.hub.tales.intro=2.4 if node().kind in ["mini","boss"] else 0.0
	if node().kind in passage.ROOMS:passage.open(self)
	if node().kind=="event":
		panel="event"
		event.open(g)

func buy(i):
	if i in bought:status="Sold out"
	elif purse<g.relics.cost(COST[i]):status="Not enough coins"
	elif i==0 and g.hp==g.relics.max_hp():status="Already at full health"
	else:
		purse-=g.relics.cost(COST[i])
		bought.append(i)
		match i:
			0:g.hp=mini(g.relics.max_hp(),g.hp+g.life.meal(g))
			1:bonus+=1
			2:magic+=3
		status="Purchased "+STOCK[i]
		g.play("swap")

func resume_rewards():
	if pending>0:offer()
	elif cleared:finish_room()
	else:
		panel=""
		g.effect("level-up",g.hero.position,1.1,1.8)

func handle(k):
	if g.ended:return false
	var i=k-KEY_1
	if g.secrets.key(g,k):return true
	if panel=="forge":
		g.forge.key(g,k)
		return true
	if panel in ["route","shop"] and k==KEY_F:
		g.forge.back=panel
		panel="forge"
		return true
	if panel=="":
		if k==KEY_X and node().kind=="treasure":g.champions.challenge(g)
		elif k==KEY_E and node().kind=="treasure" and not g.champions.secret:g.relics.open(g)
		elif k==KEY_B:panel="bag"
		elif k==KEY_T:panel="guide"
		elif k==KEY_I:
			g.reactions.journal.opened=false
			panel="journal"
		elif k==KEY_TAB:panel="map"
		else:return false
		return true
	match panel:
		"passage":passage.choose(self,k)
		"event":event.handle(g,k)
		"stall":
			if k in [KEY_ESCAPE,KEY_H]:panel="weapon"
			elif k in [KEY_A,KEY_D]:g.stall.read(k)
			else:g.stall.buy(g,i)
		"ascent":g.ascent.key(g,k)
		"history":g.archive.key(g,k)
		"weapon":
			if k==KEY_C and not g.archive.saved.is_empty():
				var save=g.archive.saved
				g.archive.launch(g,save.seed,save.rank,save.daily,true)
				return true
			if k==KEY_I:panel="history"
			if k==KEY_P:panel="ascent"
			if k==KEY_H and g.stall.runs>0:panel="stall"
			if k==KEY_Q and g.stall.has(1):g.stall.swift=not g.stall.swift
			if k==KEY_V:g.visual.switch_actor(g.actor)
			if i>=0 and i<NAMES.size():
				g.gear=i
				visit()
		"level":
			if k==KEY_Q and rerolls>0:
				rerolls-=1
				choices=g.cards.deal(rng,choices)
				g.cards.revealed=Time.get_ticks_msec()
				g.play("swap")
			elif k in [KEY_Z,KEY_X,KEY_C] and bans>0:
				var index_to_ban=[KEY_Z,KEY_X,KEY_C].find(k)
				var slot=choices[index_to_ban][0]
				g.cards.banished.append(choices[index_to_ban])
				bans-=1
				var options=[]
				for el in 8:
					if g.cards.slots[slot]!=el and not choices.any(func(card):return card[1]==el):options.append(el)
				choices[index_to_ban]=[slot,options[rng.randi_range(0,options.size()-1)]]
				g.cards.revealed=Time.get_ticks_msec()
				g.play("swap")
			elif i in [0,1,2]:
				g.cards.equip(choices[i])
				g.reactions.twilight.sync(g)
				if g.cards.evolved(choices[i][0]):
					g.message(g.cards.ELEMENT[choices[i][1]].to_upper()+"  II")
					g.play("swap")
				pending-=1
				if level-pending==3 and g.mastery.branch<0:panel="mastery"
				else:resume_rewards()
		"mastery":
			if i in [0,1]:
				g.mastery.branch=g.gear*2+i
				g.play("swap")
				resume_rewards()
		"relic","replace":g.loot.choose(self,k,i)
		"bag":
			if k in [KEY_B,KEY_ESCAPE]:panel=""
			elif k==KEY_TAB:
				g.bonds.page=0
				panel="bonds"
		"bonds":
			if k in [KEY_B,KEY_ESCAPE]:panel=""
			elif k==KEY_TAB:panel="bag"
			elif k in [KEY_A,KEY_D]:g.bonds.page=posmod(g.bonds.page+(1 if k==KEY_D else -1),4)
		"smuggler":g.arena.paths.buy(g,k)
		"route":
			if k==KEY_TAB:
				panel="forecast"
				return true
			if k==KEY_G and g.arena.paths.door:
				panel="smuggler"
				return true
			if k==KEY_C and not pact().is_empty():wager=not wager
			if i>=0 and i<node().next.size():
				if wager and not pact().is_empty():
					var pact_before_payment=pact()
					g.relics.debt+=1
					g.hp=mini(g.hp,g.relics.max_hp())
					g.cards.equip(pact_before_payment)
				wager=false
				index=node().next[i]
				depth+=1
				visit()
		"shop":
			if k==KEY_G:g.stall.hub.tales.bargain(g)
			elif i in [0,1,2]:buy(i)
			elif k in [KEY_E,KEY_ENTER]:panel="route"
		"journal":
			if k in [KEY_ESCAPE,KEY_I]:panel=""
			else:g.reactions.journal.handle(k)
		"forecast":
			if k in [KEY_TAB,KEY_ESCAPE]:panel="route"
		"guide","map":
			if k==KEY_ESCAPE or k=={"guide":KEY_T,"map":KEY_TAB}[panel]:panel=""
	return true

func box(x,y,w,h,c):g.rect(x,y,w,h,c)
