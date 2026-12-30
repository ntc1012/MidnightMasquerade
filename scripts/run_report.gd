extends RefCounted
const Paper=preload("res://scripts/paper.gd")
var fires=[]
var elements=[]
var damage=0
var seconds=0.0
var by_source=false
const LABELS=["Weapon","Skill","Ultimate","Reaction","Over time","Relic","Other"]
var sources=[0,0,0,0,0,0,0]

func category(source,melee):
	if source.get("environment",false):return 6
	if melee or source.get("weapon",false):return 0
	if source.get("slot",-1)==2:return 1
	if source.get("slot",-1)==3:return 2
	if source.get("affix",false):return 0
	if source.get("echo",false) or source.get("relic",false):return 5
	if source.get("dot",false) or source.has("poison_kill"):return 4
	if source.has("reaction_guard"):return 3
	return 6

func dps():
	return float(damage)/maxf(0.01,seconds) if seconds>0 else 0.0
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

func hit(amount,el,kind=6,breakdown={}):
	# Attribute merged reaction hits proportionally after boss reduction and overkill.
	var bonus=clampi(roundi(amount*float(breakdown.get("reaction",0))/maxi(1,breakdown.get("total",1))),0,amount)
	sources[kind]+=amount-bonus
	sources[3]+=bonus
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
	Paper.text(b,48,77,"SOURCE   /   %.1f DPS"%dps() if by_source else "ELEMENT   /   %.1f DPS"%dps(),12,Paper.RED)
	Paper.text(b,295,77,str(damage),13,Paper.TEAL)
	for i in (LABELS.size() if by_source else 9):
		var y=98+17*i
		var amount=elements[i] if i<8 else damage-elements.reduce(func(a,n):return a+n,0)
		if by_source:amount=sources[i]
		Paper.text(b,48,y,LABELS[i] if by_source else (g.cards.ELEMENT[i] if i<8 else "Other"),11)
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
	Paper.keys(b,[["A/D","Sources"],["Tab","Auntie Ba"],["R","Replay"],["Enter","New night"]])
