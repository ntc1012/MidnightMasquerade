extends RefCounted
const Art=preload("res://scripts/night_art.gd")
const LABELS=["Weapon","Attack","Passive","Skill","Ultimate","Affix I","Affix II","Relic I","Relic II","Relic III","Relic IV","Legend"]
var active=false
var cursor=0
var config=[0,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1]
var previous=0.0
var started=false

func launch(g,weapon):
	g.get_tree().set_meta("practice29",weapon)
	g.get_tree().reload_current_scene()

func start(g):
	var tree=g.get_tree()
	if tree.has_meta("return29"):
		tree.remove_meta("return29")
		g.book.panel="hub"
		g.stall.hub.x=320
		return
	if not tree.has_meta("practice29"):return
	active=true
	g.archive.paused=true
	g.reactions.journal.practice=true
	config[0]=tree.get_meta("practice29")
	tree.remove_meta("practice29")
	g.ascent.rank=0
	g.book.stop=true
	g.secrets.plan.clear()
	reset(g)

func reset(g):
	if started:previous=g.report.dps()
	started=false
	g.report=preload("res://scripts/run_report.gd").new()
	g.forge=preload("res://scripts/forge.gd").new()
	g.forge.rng.seed=123
	g.forge.slots=config.slice(5,7)
	g.legend=preload("res://scripts/legend.gd").new()
	g.legend.active=config[11]
	g.gear=config[0]
	g.relics=preload("res://scripts/relics.gd").new()
	g.relics.owned=config.slice(7,11).filter(func(id):return id>=0)
	g.cards.slots=config.slice(1,5)
	g.cards.strikes=0
	g.cards.feast=0
	g.cards.energy=100
	g.book.encore=0
	g.skill_cd=0
	g.forge.sync(g)
	g.hp=g.relics.max_hp()
	g.emo.active=-1
	g.emo.banner=0
	g.emo.windows.fill(0)
	g.actor.self_modulate=Color.WHITE
	g.enter("market")
	g.tokens.clear()
	g.hero.position=Vector2(240,288)
	g.spawn_enemy(0,280)
	var m=g.mobs[0]
	m.hp=1000000
	m.maxhp=m.hp
	m.a.position=Vector2(280,258)
	m.ground_y=258
	m.a.modulate=Color.WHITE
	m.a.self_modulate=Color.WHITE
	m.a.material=null
	m.a.visible=false
	g.book.panel=""
	g.framing.reset(g)
	g.notice_t=0

func options(g):
	return [g.book.NAMES,g.cards.ELEMENT,g.forge.NAMES,g.relics.ITEMS.map(func(r):return r[1]),g.legend.LIST.map(func(r):return r[0])]

func group(i):
	return 0 if i==0 else (1 if i<=4 else (2 if i<=6 else (3 if i<=10 else 4)))

func cycle(g,direction):
	var idx=group(cursor)
	var size=options(g)[idx].size()
	var pad=int(cursor!=0)
	for i in size+1:
		var id=posmod(config[cursor]+pad+direction*(i+1),size+pad)-pad
		if id>=0:
			if idx==4 and not (int(g.stall.hub.extra.get("legends",0))&(1<<id)):continue
			if idx==2 and id in config.slice(5,7):continue
			if idx==3 and id in config.slice(7,11):continue
		config[cursor]=id
		return

func key(g,k):
	if g.book.panel=="loadout":
		if k in [KEY_ENTER,KEY_T,KEY_ESCAPE]:reset(g)
		elif k in [KEY_UP,KEY_DOWN]:cursor=posmod(cursor+(1 if k==KEY_DOWN else -1),12)
		elif k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:cycle(g,1 if k in [KEY_D,KEY_RIGHT] else -1)
		return true
	if k==KEY_ESCAPE:
		g.get_tree().set_meta("return29",true)
		g.get_tree().reload_current_scene()
		return true
	if k==KEY_T:
		g.combat.cancel()
		g.book.panel="loadout"
		return true
	if k in [KEY_R,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:
		if k!=KEY_R:config[0]=k-KEY_1
		reset(g)
		return true
	if k in [KEY_J,KEY_K,KEY_L,KEY_U,KEY_SHIFT]:started=true
	return k in [KEY_N,KEY_I,KEY_Y,KEY_B,KEY_TAB,KEY_E,KEY_X]

func dummy(g,m):
	m.a.position=Vector2(280,258)
	var tex=Art.asset("dummy_hit" if m.get("hit_flash",0)>0 else "dummy")
	if not tex:
		g.draw_circle(m.a.position,22,Color("c98355"))
		g.draw_circle(m.a.position,12,Color("803d37"))
		return
	var frame=int(g.time*28)%7 if tex.get_width()>80 else 0
	g.draw_texture_rect_region(tex,Rect2(m.a.position-Vector2(60,36),Vector2(120,72)),Rect2(80*frame,0,80,48))

func draw(ui,g):
	if g.book.panel=="loadout":
		ui.backdrop("Practice loadout","UP / DOWN   SELECT     A / D   CHANGE     ENTER   APPLY")
		var lists=options(g)
		for i in config.size():
			var x=34+int(i/6)*286
			var y=106+(i%6)*32
			var name=lists[group(i)][config[i]] if config[i]>=0 else "-"
			ui.center(x,y,286,("> " if cursor==i else "")+LABELS[i]+"    /    "+name,12,"ffdd84" if cursor==i else "ccdfeb")
		ui.center(0,318,640,"Only discovered legends are available. No progress is saved.",11)
		return
	g.rect(0,0,640,52,"120e23e0")
	ui.center(0,20,640,"%s    /    %d damage    /    %.1f DPS    /    Previous %.1f"%[g.book.NAMES[g.gear],g.report.damage,g.report.dps(),previous],13,"ffdc88")
	ui.center(0,41,640,"T   Loadout     1 - 5   Weapon     R   Reset     Esc   Hub     /     K %.1fs     U %d"%[g.skill_cd,g.cards.energy],11,"94efde")
