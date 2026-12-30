extends RefCounted
const Paper=preload("res://scripts/paper.gd")
enum {ALTAR,SMITH,DICE,SHRINE,DEALER,REST}
const NAMES=["Blood Altar","Blacksmith","Gambler","Forgotten Shrine","Veiled Merchant","Rest Site"]
const HINTS=["HP for a rare relic","Temper a weapon","Bet coins","Exchange a card","Cursed goods","Heal or train"]
const STORY=[
	"The bowl is dry. Three names rise from its rim.",
	"One blow before the bell. Choose where it lands.",
	"The dealer cups a coin. Heads pays double your stake.",
	"An old mask whispers the name of a different element.",
	"Every bargain here leaves a mark. Read the small print.",
	"Auntie Ba left a bowl of soup beside a whetstone."]
const ICONS=[0,6,4,15,3,16]
var id=-1
var entries=[]
var result=""
var error=""
var reward=0
var rng=RandomNumberGenerator.new()

func open(g):
	var b=g.book
	id=b.node().event
	reward=10*g.Routes.PARTS[b.node().part][1].size()
	rng.seed=g.run_id*197+b.depth
	result=""
	error=""
	entries=[]
	var r=g.relics
	match id:
		ALTAR,DEALER:
			var pool=[]
			for item in r.ITEMS.size():
				if not r.eligible(item):continue
				if id==DEALER and item in r.CURSED:pool.append(item)
				if id==ALTAR and r.RANK[item]>=1 and item not in r.CURSED:pool.append(item)
			for i in mini(3,pool.size()):
				var item=pool.pop_at(rng.randi_range(0,pool.size()-1))
				var desc=r.ITEMS[item]
				entries.append([desc[1],desc[2]+" / "+desc[3],"10 HP" if id==ALTAR else "8 coins",item])
		SMITH:entries=[["Hone","+1 weapon damage","8 coins"],["Engrave","+3 skill and ultimate damage","10 coins"]]
		DICE:
			for stake in [5,10,15]:entries.append(["Stake "+str(stake),"50%% to win %d or lose %d coins"%[stake,stake],str(stake)+" coins",stake])
		SHRINE:
			for slot in 4:
				var old=g.cards.slots[slot]
				if old<0:continue
				var el=(old+rng.randi_range(1,7))%8
				entries.append([g.cards.SLOT[slot],g.cards.ELEMENT[old]+"  >  "+g.cards.ELEMENT[el]+(" II" if el in g.cards.slots else ""),"Swap",[slot,el]])
		REST:entries=[["Hot soup","Recover %d HP"%g.life.meal(g),"Free"],["Training","+1 weapon damage","Free"]]
	if entries.is_empty():error="No eligible trades. Continue to the next passage."

func handle(g,key):
	var b=g.book
	if key in [KEY_ENTER,KEY_E,KEY_ESCAPE]:
		if b.cleared:return
		b.cleared=true
		b.gain(reward)
		if b.pending==0:b.finish_room()
		return
	var i=key-KEY_1
	if result!="" or i<0 or i>=entries.size():return
	var entry=entries[i]
	var r=g.relics
	var cost=0
	match id:
		SMITH:cost=[8,10][i]
		DICE:cost=entry[3]
		DEALER:cost=8
	if b.purse<cost:
		error="Not enough coins."
		return
	if id==ALTAR and g.hp<=10:
		error="Keep your last HP."
		return
	if id in [ALTAR,DEALER] and r.owned.size()>=r.LIMIT:
		error="Relic bag full."
		return
	error=""
	result=entry[0]+" taken."
	match id:
		ALTAR,DEALER:
			r.offers=[entry[3]]
			if id==ALTAR:g.hp-=10
			r.take(g,0)
		SMITH:
			if i==0:b.bonus+=1
			else:b.magic+=3
		DICE:
			var win=rng.randi_range(0,1)==1
			if win:b.purse+=2*cost
			result=("Heads!  +" if win else "Tails.  -")+str(cost)+" coins"
		SHRINE:
			g.cards.equip(entry[3])
			g.reactions.twilight.sync(g)
			result=entry[1]
		REST:
			if i==0:g.hp=mini(g.hp+g.life.meal(g),r.max_hp())
			else:b.bonus+=1
	b.purse-=cost
	g.play("swap")

func draw(g):
	var b=g.book
	Paper.page(b,NAMES[id].to_upper(),"PASSAGE   /   +%d XP"%reward,"%d HP     %d COINS"%[g.hp,b.purse])
	g.relics.icon(g.hud,ICONS[id],Vector2(72,88),44)
	Paper.text(b,110,93,STORY[id],12,Paper.INK)
	for i in entries.size():
		var y=123+i*35
		var e=entries[i]
		b.box(46,y-4,544,1,Paper.RULE)
		b.box(48,y,23,24,Paper.TEAL if result=="" else Paper.MUTED)
		Paper.text(b,56,y+17,str(i+1),12,Paper.IVORY)
		Paper.text(b,80,y+17,e[0],12,Paper.RED)
		Paper.text(b,210,y+17,e[1],10,Paper.INK)
		Paper.text(b,508,y+17,e[2],11,Paper.TEAL)
	Paper.text(b,51,282,result if result!="" else error,12,Paper.TEAL if result!="" else Paper.RED)
	Paper.keys(b,[["1 - "+str(entries.size()),"Choose once"],["Enter","Leave"] ] if result=="" and not entries.is_empty() else [["Enter","Continue"]])
