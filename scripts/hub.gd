extends RefCounted
const Art=preload("res://scripts/night_art.gd")
const Paper=preload("res://scripts/paper.gd")
const LINES=["Supplies","Study","Hunting","Last stand"]
const GIFTS=[
	"Start with 8 coins","Start with 10 XP","Start with 25 energy","Start with a shield","One extra reroll",
	"One extra ban","Shop visits give 4 coins","Events give 5 XP","Hunt rooms give 10 energy","Gain 1 skill damage",
	"Elites pay 3 extra coins","Miniboss kills heal 10","Every fifth kill gives 5 XP","Every fourth kill gives 15 energy","Arena clear gives one reroll",
	"Final boss: one shield","Final boss: 30 energy","Final boss: heal 10","Final boss: +2 skill damage","Final boss: +1 weapon damage"]
const STATIONS=["Auntie Ba","Moon forge","Training","Library","Depart"]
var shards=0
var unlocked=0
var slots=[-1,-1,-1,-1]
var x=68.0
var page=""
var tab=0
var offset=0
var clock=0.0
var last=-10.0
var start_time=0.0
var damage=0
var chain=0
var weapon=0
var ready_at=0.0
var status=""
var extra={}
var tales=preload("res://scripts/tales.gd").new()
func load_data(data):
	shards=clampi(int(data.shards),0,999999)
	unlocked=int(data.bits)&1048575
	for i in 4:
		var id=int(data.slots[i])
		if id>=5*i and id<5*i+5 and unlocked&(1<<id):slots[i]=id
	if data.get("extra") is Dictionary:extra=data.extra

func data():
	return {"shards":shards,"bits":unlocked,"slots":slots,"extra":extra}

func buy(g,i):
	if i<0 or i>=20 or g.stall.broken:return
	var cost=2+int(i/5)
	var row=int(i/5)
	var old=data().duplicate(true)
	if not (unlocked&(1<<i)):
		if shards<cost:
			status="Not enough shards"
			return
		shards-=cost
		unlocked|=1<<i
	slots[row]=i if slots[row]!=i else -1
	status="Loadout saved"
	if not g.stall.save():
		slots=[-1,-1,-1,-1]
		load_data(old)
		status="Save failed"

func enter(g):
	var b=g.book
	if b.depth==0:
		if 0 in slots:b.purse+=8
		if 1 in slots:b.gain(10)
		if 2 in slots:g.cards.gain(25)
		if 3 in slots:g.cards.shields=mini(2,g.cards.shields+1)
		if 4 in slots:b.rerolls+=1
		if 5 in slots:b.bans+=1
		if 9 in slots:b.magic+=1
	match b.node().kind:
		"shop":
			if 6 in slots:b.purse+=4
		"event":
			if 7 in slots:b.xp+=5
		"hunt":
			if 8 in slots:g.cards.gain(10)
		"boss":
			if 15 in slots:g.cards.shields=mini(2,g.cards.shields+1)
			if 16 in slots:g.cards.gain(30)
			if 17 in slots:g.hp=mini(g.hp+10,g.relics.max_hp())
			if 18 in slots:b.magic+=2
			if 19 in slots:b.bonus+=1

func kill(g,m):
	if m.elite and 10 in slots:g.book.purse+=3
	if m.get("mini",false) and 11 in slots:g.hp=mini(g.hp+10,g.relics.max_hp())
	if not m.boss:
		if g.kills%5==0 and 12 in slots:g.book.gain(5)
		if g.kills%4==0 and 13 in slots:g.cards.gain(15)
		if 14 in slots and g.book.node().kind=="arena" and g.mobs.is_empty():g.book.rerolls+=1

func station():return clampi(roundi((x-68)/126),0,4)
func step(dt):
	clock+=dt
	if page=="":x=clampf(x+dt*195*(int(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))),35,605)

func key(g,k):
	var b=g.book
	if k==KEY_ESCAPE:
		if page!="":page=""
		else:b.panel="" if g.ended else "weapon"
		return
	var i=k-KEY_1
	if page=="Stories":tales.talk(g,k)
	elif page=="" and k==KEY_C:page="Stories"
	elif page=="Auntie Ba":
		if k in [KEY_A,KEY_D]:g.stall.read(k)
		elif i in [0,1,2]:g.stall.buy(g,i)
	elif page=="Moon forge":
		if k in [KEY_A,KEY_D]:tab=posmod(tab+(1 if k==KEY_D else -1),4)
		if i>=0 and i<5:buy(g,tab*5+i)
	elif page=="Library":
		if k in [KEY_A,KEY_D]:offset+=1 if k==KEY_D else -1
		if k==KEY_TAB:
			tab=(tab+1)%4
			offset=0
	elif page=="Training":
		if i>=0 and i<5:
			weapon=i
			last=-10
		if k==KEY_J and clock>=ready_at:
			if clock-last>2:
				start_time=clock
				damage=0
				chain=0
			last=clock
			ready_at=clock+[0.25,0.29,0.4][chain]*b.SPEED[weapon]
			damage+=b.ATK[weapon][chain]
			chain=(chain+1)%3
			g.play("swing")
	elif k in [KEY_E,KEY_ENTER]:
		tab=0
		offset=0
		status=""
		page=STATIONS[station()]
		if page=="Depart":
			page=""
			if g.ended:
				g.get_tree().set_meta("daily","")
				g.get_tree().set_meta("night_seed",randi_range(10000,99999))
				g.get_tree().reload_current_scene()
			else:b.panel="weapon"
		if page=="Auntie Ba" and g.stall.runs==0:page=""

func strip(g,id,cx,w,h,frames,zoom):
	var tex=Art.asset(id)
	if tex:g.hud.draw_texture_rect_region(tex,Rect2(cx-w*zoom/2,249-h*zoom,w*zoom,h*zoom),Rect2(int(clock*10)%frames*w,0,w,h))
	else:g.hud.draw_circle(Vector2(cx,219),16,Color("cb9457"))

func archive(g):
	var rows=[]
	match tab:
		0:
			for zone in g.enemies.ROSTER:
				for enemy in g.enemies.ROSTER[zone]:rows.append([enemy[0],enemy[5]])
		1:
			for i in 2:rows.append([g.champions.TITLES[i],g.champions.HINTS[i]])
			rows.append(["Madam Market","Jump between the two bids."])
		2:
			for item in g.relics.ITEMS:rows.append([item[1],item[2]+" / "+item[3]])
		3:
			for i in g.reactions.NAMES.size():
				var pair=g.reactions.PAIRS[i]
				rows.append([g.reactions.NAMES[i],g.cards.ELEMENT[pair[0]]+" + "+g.cards.ELEMENT[pair[1]]+"   /   "+g.reactions.journal.NOTES[i][1]])
	for id in g.enemies.Invaders.PROFILES:
		if tab==int(id in ["bringer","puppet"]):
			var profile=g.enemies.Invaders.PROFILES[id]
			rows.append([profile[0],profile[5]])
	return rows

func draw(ui,g):
	var b=g.book
	if page=="Stories":
		tales.draw(ui,g)
		return
	if page=="Auntie Ba":
		g.stall.draw(g)
		return
	if page in ["Moon forge","Library"]:
		var forge=page=="Moon forge"
		var group=LINES[tab] if forge else ["Enemies","Bosses","Relics","Reactions"][tab]
		Paper.page(b,page,group,"%d SHARDS"%shards)
		if forge:
			for i in 5:
				var id=5*tab+i
				var y=94+39*i
				Paper.text(b,52,y,str(i+1)+"    "+GIFTS[id],13,Paper.INK)
				Paper.text(b,474,y,"Active" if id in slots else ("Equip" if unlocked&(1<<id) else "%d shards"%(2+tab)),12,Paper.TEAL)
			Paper.text(b,52,287,status if status else "One active choice per row. A / D switch rows. Esc to leave.")
		else:
			var rows=archive(g)
			offset=posmod(offset,ceili(rows.size()/7.0))
			for i in mini(7,rows.size()-7*offset):
				var row=rows[7*offset+i]
				Paper.text(b,45,80+i*30,row[0],11,Paper.RED,144)
				Paper.text(b,191,80+i*30,row[1],10,Paper.INK,404)
			Paper.text(b,52,295,"Tab   Category      A / D   Page %d / %d      Esc   Back"%[offset+1,ceili(rows.size()/7.0)])
		return
	g.rect(0,0,640,360,"100e24b0")
	ui.center(0,43,640,"Night market   /   %d Moon Shards"%shards,18,ui.GOLD)
	g.rect(0,249,640,111,"191528")
	g.rect(0,249,640,3,"c79466")
	for i in 5:
		var cx=68+i*126
		ui.center(cx-62,116,124,STATIONS[i],13,ui.JADE if station()==i else ui.GOLD)
		if i==1:strip(g,"smith",cx,64,64,10,1.6)
		elif i==2:strip(g,"dummy_hit" if clock-last<0.5 else "dummy",cx,80,48,7 if clock-last<0.5 else 1,1.8)
		elif i==4:strip(g,"portal",cx,128,128,12,1)
		else:g.hud.draw_texture_rect_region(preload("res://art/portraits_sheet.png"),Rect2(cx-32,160,64,80),Rect2(128 if i==0 else 256,0,128,160))
	var walking=page=="" and (Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_RIGHT))
	var run=Art.asset("knight_Run") if walking else null
	if run:
		var left=Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
		g.hud.draw_texture_rect_region(run,Rect2(x-75,149,-150 if left else 150,100),Rect2(120*(int(clock*12)%10),0,120,80))
	elif not g.visual.fighter.preview(g.hud,weapon,Vector2(x,230)):
		var cell=g.actor.texture.get_size()/Vector2(g.actor.hframes,g.actor.vframes)
		var scale_factor=2 if g.visual.texture else 3
		var center=Vector2(x,249-g.visual.foot*scale_factor)
		g.hud.draw_texture_rect_region(g.actor.texture,Rect2(center-cell*scale_factor/2,cell*scale_factor),Rect2(Vector2.ZERO,cell))
	if extra.get("rescued",false):
		strip(g,"elf_archer",127,256,256,1,0.19)
		ui.center(96,188,62,"Linh",11,ui.JADE)
	g.hud.draw_circle(Vector2(x,253),4,Color(ui.JADE))
	if page=="Training":
		ui.center(0,285,640,"%s    /    Base combo   %d damage    %.1f DPS"%[b.NAMES[weapon],damage,damage/maxf(0.1,ready_at-start_time)],14)
		ui.center(0,320,640,"1-5 weapon     J strike     Esc back")
	else:
		ui.center(0,286,640,STATIONS[station()] if station()!=0 or g.stall.runs else "Auntie opens after your first night",14,ui.JADE)
		ui.center(0,322,640,"A / D   Walk       E   Interact     C   Stories       Esc   Return")
