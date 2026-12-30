extends RefCounted
const Art=preload("res://scripts/night_art.gd")
const ROOMS={
	"smith":["Blacksmith","Temper your weapon",0,"ffbb73","1   Heavy edge   /   +2 damage","2   Light grip   /   20% faster attacks","battle"],
	"curse":["Cursed chest","Rare relic trial",0,"da86ff","1   Defeat five without taking damage for a rare relic","2   Leave with 8 coins","treasure"],
	"arena":["Ring of fire","Three waves",0,"ff8969","1   Fight three waves for 20 coins","","elite"],
	"mimic":["Strange chest","A suspicious lock",0,"bdd483","E   Open the chest","","treasure"],
	"altar":["Blood shrine","Trade life for power",0,"ff627a","1   Pay 20 HP for +2 weapon damage","2   Pay 10 HP for +4 skill damage","event"],
	"rest":["Sanctuary","Recover or cleanse",0,"6fffd4","1   Recover 30% HP","2   Clear all pact debt and the chest curse","rest"]}
var wave=0
var cursed=false
var trial=false
var speed=1.0

func open(b):
	wave=0
	b.panel="passage"

func choose(b,k):
	var g=b.g
	var kind=b.node().kind
	if kind=="mimic" and k==KEY_E:k=KEY_1
	if k==KEY_ENTER and kind in ["altar","rest","smith"]:b.panel="route"
	if k not in [KEY_1,KEY_2] or (k==KEY_2 and ROOMS[kind][5]==""):return
	var first=k==KEY_1
	match kind:
		"smith":
			if first:b.bonus+=2
			else:speed=0.8
		"altar":
			var price=20 if first else 10
			if g.hp<=price:return
			g.hp-=price
			if first:b.bonus+=2
			else:b.magic+=4
		"rest":
			if first:g.hp=mini(g.relics.max_hp(),g.hp+g.life.meal(g)-int(g.ascent.rank>=4))
			else:
				g.relics.debt=0
				cursed=false
		"curse":
			if not first:
				b.purse+=8
				b.panel="route"
				return
			trial=true
	if kind in ["arena","mimic","curse"]:
		b.panel=""
		b.stop=false
		spawn(g)
	else:b.panel="route"

func spawn(g):
	wave+=1
	var kind=g.book.node().kind
	var count=1 if kind=="mimic" or (kind=="curse" and wave==3) else 2
	for i in count:
		g.spawn_enemy(0 if kind=="mimic" else (g.run_id+i+wave)%3,330+i*190+(wave-1)*225)
		if kind=="mimic":
			var m=g.mobs.back()
			m.title="Mimic"
			m.erase("skin")
			m.profile=[m.profile[0],"feint",151,67,0.7,"Watch the lid and parry the lunge."]
			m.hp*=3
			m.maxhp=m.hp
			m.mimic=true

func next(g):
	var b=g.book
	if wave==0 or not g.mobs.is_empty():return
	if b.node().kind!="mimic" and wave<3:
		spawn(g)
		return
	if b.node().kind=="arena":b.purse+=20
	if b.node().kind=="mimic":b.purse+=12

func draw(ui,g):
	var kind=g.book.node().kind
	var row=ROOMS[kind]
	ui.backdrop(row[0],"ACT III    /    %d HP    /    %d COINS"%[g.hp,g.book.purse])
	var tex=Art.asset("chest_idle" if kind=="mimic" else "node_"+row[6])
	if tex:g.hud.draw_texture_rect_region(tex,Rect2(276,100,88,88),Rect2(0,0,tex.get_height(),tex.get_height()))
	else:ui.reward_mark(kind,Vector2(320,144),32)
	ui.center(0,216,640,"1   Recover 20% HP" if kind=="rest" and g.ascent.rank>=4 else row[4],14,row[3])
	ui.center(0,250,640,row[5],14)
	if kind in ["altar","rest","smith"]:ui.center(0,313,640,"Enter   /   Pass")
	if kind=="curse":ui.center(0,313,640,"Taking a hit leaves a curse (-1 weapon damage). Full bag pays 25 coins.")
