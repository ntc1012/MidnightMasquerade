extends RefCounted
const Paper=preload("res://scripts/paper.gd")
var fires=[]
var elements=[]
var damage=0
var parries=0
var dodges=0
var visible=false
var result=""
var detail=""
var best={}

func _init():
	fires.resize(28)
	fires.fill(0)
	elements.resize(8)
	elements.fill(0)

func hit(amount,el):
	damage+=amount
	if el>=0:elements[el]+=amount

func finish(g,cause):
	result={"dawn":"Victory","fall":"Fell into the gap","attack":"Rush or projectile","hazard":"Arena hazard","battle":"Area attack"}.get(cause,"Battle")
	if cause!="dawn" and detail not in ["","battle"]:result=detail
	for k in ["damage","parries","dodges","kills"]:
		best[k]=maxi(best.get(k,0),g.kills if k=="kills" else get(k))

func draw(g):
	var b=g.book
	Paper.page(b,"NIGHT REPORT","SEED %05d"%g.run_id,result)
	Paper.text(b,48,77,"DAMAGE BY SOURCE",12,Paper.RED)
	Paper.text(b,295,77,str(damage),13,Paper.TEAL)
	for i in 9:
		var y=98+17*i
		var amount=elements[i] if i<8 else damage-elements.reduce(func(a,n):return a+n,0)
		Paper.text(b,48,y,g.cards.ELEMENT[i] if i<8 else "Other",11)
		b.box(106,y-8,154,7,"bca182")
		if amount>0:b.box(106,y-8,maxi(2,roundi(154.0*amount/maxi(1,damage))),7,g.cards.COLORS[i] if i<8 else Paper.TEAL)
		Paper.text(b,265,y,str(amount),11,Paper.INK,55,HORIZONTAL_ALIGNMENT_RIGHT)
	Paper.text(b,341,77,"THIS NIGHT   /   PERSONAL BEST",11,Paper.RED)
	var i=0
	for k in ["damage","parries","dodges","kills"]:
		var y=98+i*17
		Paper.text(b,341,y,["Damage","Parries","Perfect dodges","Foes"][i],11)
		Paper.text(b,484,y,"%d   /   %d"%[g.kills if k=="kills" else get(k),best[k]],11,Paper.TEAL)
		i+=1
	var top=fires.max()
	Paper.text(b,341,173,"Top reaction    "+(g.reactions.NAMES[fires.find(top)]+" ×"+str(top) if top else "None"),11,Paper.RED)
	Paper.text(b,341,205,b.NAMES[g.gear]+("   /   Swift" if g.stall.swift else "")+"   /   Lv "+str(b.level),12)
	for j in 4:
		var el=g.cards.slots[j]
		if el>=0:g.stage.ui.icon(Vector2(361+54*j,228),j,el,31)
	Paper.text(b,341,190,g.mastery.chosen(),10,Paper.TEAL)
	b.box(46,249,548,1,Paper.RULE)
	for j in g.relics.owned.size():
		var id=g.relics.owned[j]
		g.relics.icon(g.hud,id,Vector2(60+j*137,274),24)
		Paper.text(b,76+j*137,278,g.relics.ITEMS[id][1],10)
	Paper.keys(b,[["Tab","Auntie Ba"],["R","Replay"],["Enter","New night"]])
