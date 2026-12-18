extends Node
const Paper=preload("res://scripts/paper.gd")
const SPEED=[1.0,1.48,0.72,1.32,0.86]
const REACH=[83,111,62,440,54]
const ATK=[[1,1,3],[3,3,5],[1,1,2],[2,2,4],[1,2,3]]
const NAMES=["Short Sword","Greatsword","Twin Blades","Longbow","Iron Fists"]
const STOCK=["Hot noodles","Honing stone","Star ink"]
const BENEFIT=["Restore 3 HP","+1 weapon damage","+3 skill damage"]
const COST=[10,18,14]
var g
var graph=[]
var depth=0
var index=0
var panel="weapon":
	set(value):
		panel=value
		if g:
			for child in g.get_children():
				if child is AnimatedSprite2D:child.speed_scale=child.get_meta("rate",1.0) if value=="" else 0.0
var stop=false
var purse=0
var level=1
var xp=0
var pending=0
var choices=[]
var rng=RandomNumberGenerator.new()
var encore=0.0
var bonus=0
var magic=0
var bought=[]
var cleared=false
var history=[]
var status=""

func start(owner_node):
	g=owner_node
	rng.seed=g.run_id*53
	graph=g.Routes.graph(g.run_id)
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
		pending+=1
	if pending>0 and panel!="level":offer()

func offer():
	panel="level"
	choices=g.cards.deal(rng)
	g.cards.revealed=Time.get_ticks_msec()
	g.play("win",-14)

func defeat(m):
	purse+=5 if m.boss or m.get("mini",false) else 3
	g.cards.passive_kill(g)
	if m.boss:
		g.ended=true
		g.play("win")
		return
	gain(20 if m.mini else 10)
	if not g.mobs.is_empty():return
	g.bolts.clear()
	cleared=true
	match node().reward:
		"coin":purse+=9
		"xp":gain(8)
		"hunt":g.hp=mini(6,g.hp+1)
	if pending==0:panel="route"
	g.play("win",-10)

func visit():
	cleared=false
	stop=node().kind=="shop"
	history.append(index)
	encore=0
	status=""
	bought=[]
	panel="shop" if stop else ""
	g.enter(node().zone)
	if stop:g.stage.song("looking-glass")

func buy(i):
	if i in bought:status="Sold out"
	elif purse<COST[i]:status="Not enough coins"
	elif i==0 and g.hp==6:status="Already at full health"
	else:
		purse-=COST[i]
		bought.append(i)
		match i:
			0:g.hp=mini(6,g.hp+3)
			1:bonus+=1
			2:magic+=3
		status="Purchased "+STOCK[i]
		g.play("swap")

func handle(k):
	if g.ended:return false
	var i=k-KEY_1
	if panel=="":
		if k==KEY_T:panel="guide"
		elif k==KEY_I:
			g.reactions.journal.opened=false
			panel="journal"
		elif k==KEY_TAB:panel="map"
		else:return false
		return true
	match panel:
		"weapon":
			if k==KEY_V:g.visual.switch_actor(g.actor)
			if i>=0 and i<NAMES.size():
				g.gear=i
				visit()
		"level":
			if i in [0,1,2]:
				g.cards.equip(choices[i])
				g.reactions.twilight.sync(g)
				if g.cards.evolved(choices[i][0]):
					g.message(g.cards.ELEMENT[choices[i][1]].to_upper()+"  II")
					g.play("swap")
				pending-=1
				if pending>0:offer()
				else:
					panel="route" if cleared else ""
					if not cleared:g.effect("level-up",g.hero.position,1.1,1.8)
		"route":
			if i>=0 and i<node().next.size():
				index=node().next[i]
				depth+=1
				visit()
		"shop":
			if i in [0,1,2]:buy(i)
			elif k in [KEY_E,KEY_ENTER]:panel="route"
		"journal":
			if k in [KEY_ESCAPE,KEY_I]:panel=""
			else:g.reactions.journal.handle(k)
		"guide","map":
			if k==KEY_ESCAPE or k=={"guide":KEY_T,"map":KEY_TAB}[panel]:panel=""
	return true

func box(x,y,w,h,c):g.rect(x,y,w,h,c)
