extends Node
# Lives under the level. No enemy nodes or textures enter the save file.
const MEM=[
	["Second Breath","Heal 2 HP on each Break."],
	["Afterimage","Dash recovers 35% faster."],
	["Night Choir","One More deals +3 damage."],
	["Paper Moon","Mask casts cost 20 ID."],
	["Final Bow","Combo III deals +2 damage."],
	["Static Bloom","Perfect Dodge heals 1 HP."],
	["House Lights","Skills deal +1 damage."],
	["Silver Lining","Gain 2 coins per foe."],
	["Fever Dream","Masquerade lasts 11s."]]
const RANK=["COMMON","RARE","LEGENDARY"]
const COLORS=["cbcadc","6feee5","ffc063"]
const NAMES=["Short Sword","Greatsword","Twin Daggers","Rapier","Halberd","Whip-Chain","Scythe","Scepter"]
const SPEED=[1.0,1.48,0.67,0.9,1.28,1.12,1.34,1.18]
const REACH=[83,111,65,112,139,159,107,202]
const ATK=[[1,1,3],[3,3,5],[1,1,2],[1,2,3],[2,2,4],[1,1,2],[2,2,4],[1,2,2]]
const STYLE=["Quick three-hit chain","Staggers on every hit","Fast chain, double finisher","Bonus beyond 75 px","Catches airborne targets","Pulls enemies closer","Sweeps both sides","Piercing pulse"]
const MODS=["Bleed","Leech","Burn"]
const STOPS=["REST","CACHE","SHOP","EXIT"]
var g
var panel=""
var purse=0
var bank=0
var owned=[]
var bag=[]
var worn=[0,1]
var cursor=0
var work=preload("res://scripts/workshop.gd").new()
var pick=[]
var serial=0
var offer
var stop=false
var dest=""
var used=[false,false,false]
var cost=12
var encore=0.0

var saved={}
var ended_once=false
var just_looted=""
var loot_t=0.0
var file_path="user://foundry06.save"
var failed=false
var bank_start=0
func start(owner_node):
	g=owner_node
	if DisplayServer.get_name()=="headless" or "test" in OS.get_cmdline_user_args() or "movie" in OS.get_cmdline_user_args():file_path="user://test06.save"
	if "savecheck" in OS.get_cmdline_user_args():file_path="user://savecheck06.save"
	var testing=file_path=="user://test06.save"
	if DisplayServer.get_name()=="headless" and OS.has_environment("MM_TEST_DIR"):
		file_path=OS.get_environment("MM_TEST_DIR").path_join(file_path.get_file())
	if FileAccess.file_exists(file_path):
		var f=FileAccess.open(file_path,FileAccess.READ)
		if f:
			var v=f.get_var(false)
			if v is Dictionary and v.get("version")==6:
				bank=v.get("bank",0)
				saved=v.get("run",{})
	if "fresh" in OS.get_cmdline_user_args() and testing:bank=0
	bank_start=bank
	purse=4 if bank>=3 else 0
	bag=[]
	for i in 8:bag.append([i,0,0,0])
	if not saved.is_empty() and not g.get_tree().has_meta("night_seed") and not testing and not Array(OS.get_cmdline_user_args()).any(func(arg):return arg.begins_with("seed=")):
		panel="resume"
	else:saved={}

func flush():
	var f=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if not f:
		failed=true
		return
	f.store_var({"version":6,"bank":bank,"run":saved})
	f.flush()
	if f.get_error()!=OK:
		failed=true
		return
	f.close()
	var target=ProjectSettings.globalize_path(file_path)
	failed=DirAccess.rename_absolute(target+".tmp",target)!=OK

func checkpoint():
	if g.practice:return
	saved={"pair":g.pair.duplicate(),"seed":g.run_id,"zone":g.zone,"route":g.route,"purse":purse,"bag":bag.duplicate(true),"worn":worn.duplicate(),"owned":owned.duplicate(),"serial":serial,"start":bank_start}
	saved["arts"]=g.arts.snapshot()
	for k in ["hp","identity","kills","score","gear","style","mask","mode","broken","skill_cd","empowered"]:
		saved[k]=g.get(k)
	flush()

func restore():
	var v=saved.duplicate(true)
	panel=""
	for m in g.mobs:m.a.queue_free()
	g.mobs.clear()
	g.run_id=v.seed
	g.route=v.route
	g.pair=v.pair
	g.arts.restore(v.get("arts",{"points":v.owned.size()}))
	for k in ["hp","identity","kills","score","gear","style","mask","mode","broken","skill_cd","empowered"]:
		g.set(k,v[k])
	g.actor.texture=g.looks[g.style]
	bank_start=v.start
	for k in ["bag","worn","owned","serial","purse"]:set(k,v[k])
	g.enter(v.zone)
	loot_t=0.0
	cursor=0

func finish():
	if ended_once:return
	ended_once=true
	if g.practice:return
	bank=bank_start+g.score+int(g.kills/4)+(3 if g.hp>0 else 0)
	saved={}
	flush()

func item():
	return bag[worn[g.gear]]
func modval(idx):
	var v=item()
	return v[3] if v[2]==idx else 0
func roll(minimum=0):
	serial+=1
	var rng=RandomNumberGenerator.new()
	rng.seed=g.run_id*1019+serial*37
	var x=rng.randi_range(1,100)
	var rank=maxi(minimum,2 if x<=8 else (1 if x<=34 else 0))
	return [rng.randi_range(0,7),rank,rng.randi_range(0,2),rng.randi_range(1,rank+1)]
func add(v):
	bag.append(v)
	cursor=bag.size()-1
	just_looted=RANK[v[1]]+"   "+NAMES[v[0]]+"    /    I"
	loot_t=2.0
	g.play("swap",-15)

func reward(m):
	purse+=2+int(7 in owned)*2+int(m.elite)*4
	if not m.boss and (m.elite or g.kills%2==1):add(roll(1 if m.elite else 0))

func memory():
	var rng=RandomNumberGenerator.new()
	rng.seed=g.run_id+g.kills*97
	pick=[]
	while pick.size()<3:
		var id=rng.randi_range(0,MEM.size()-1)
		if id not in owned and id not in pick:pick.append(id)
	panel="memory"
	g.hud.queue_redraw()

func refuge(next):
	g.combat.reset()
	g.arts.flare=0
	g.arts.transition=0
	stop=true
	dest=next
	used=[false,false,false]
	offer=roll(1)
	cost=12 if offer[1]==1 else 17
	g.walkway.clear()
	g.Places.rest(g.walkway)
	for x in 20:
		for y in range(9,12):g.walkway.set_cell(Vector2i(x,y),0,Vector2i(x%4 if y==9 else 4+x%2,0))
	g.tokens.clear()
	g.bolts.clear()
	g.hero.position=Vector2(49,288)
	g.hero.velocity=Vector2.ZERO
	g.dash=0
	g.swing=0
	g.stage.song("looking-glass")
	g.stroll=0
	g.cam.position=Vector2(320,180)
	g.cam.offset=Vector2.ZERO
	g.shake=0
	g.notice_t=0
	for bg in g.layers:
		bg.position.x=0
		bg.modulate=Color("7e7694")
	g.queue_redraw()

func station():
	for i in 4:
		if absf(g.hero.position.x-[111,247,389,557][i])<50:return i
	return -1

func interact():
	var idx=station()
	if idx<0:return
	if idx==3:
		stop=false
		encore=0
		g.enter(dest)
		checkpoint()
	elif not used[idx]:
		if idx==0:
			g.hp=mini(6,g.hp+2)
			g.identity=mini(100,g.identity+25)
			g.mode=0
			g.broken=0
			g.play("swap")
			used[0]=true
		elif idx==1:
			add(roll(1))
			used[1]=true
			panel="bag"
		else:panel="shop"

func handle(k):
	if panel=="resume":
		if k==KEY_C:restore()
		elif k==KEY_F:
			panel=""
			g.stage.begin()
			g.stage.handle(KEY_F)
		elif k==KEY_N:
			panel=""
			saved={}
			flush()
			g.stage.begin()
		return true
	if panel=="memory":
		if k in [KEY_1,KEY_2,KEY_3]:
			owned.append(pick[k-KEY_1])
			g.arts.points+=1
			panel=""
			g.play("swap")
		return true
	if panel=="guide":
		if k in [KEY_T,KEY_ESCAPE]:panel=""
		return true
	if k==KEY_T and panel=="" and not g.map_open and not g.ended:
		panel="guide"
		return true
	if panel=="arts":
		g.arts.handle(g,k)
		return true
	if k==KEY_P and panel=="" and not g.map_open and not g.ended:
		g.arts.selected=g.pair.find(g.mask)
		panel="arts"
		return true
	if panel=="workshop":
		work.handle(self,k)
		return true
	if panel=="bag":
		if k in [KEY_ESCAPE,KEY_I]:panel=""
		elif k==KEY_B and (stop or g.practice):work.open(self)
		elif k in [KEY_W,KEY_UP]:cursor=posmod(cursor-1,bag.size())
		elif k in [KEY_S,KEY_DOWN]:cursor=(cursor+1)%bag.size()
		elif k in [KEY_E,KEY_ENTER]:
			if cursor in worn:g.gear=worn.find(cursor)
			worn[g.gear]=cursor
			g.chain=0
			g.play("swap")
			panel=""
		return true
	if panel=="shop":
		if k in [KEY_ESCAPE,KEY_I]:panel=""
		elif k in [KEY_E,KEY_ENTER] and purse>=cost:
			purse-=cost
			used[2]=true
			add(offer)
			panel="bag"
		return true
	if k==KEY_B and (stop or g.practice) and not g.map_open and not g.ended and g.swing<=0:
		cursor=worn[g.gear]
		work.open(self)
		return true
	if k==KEY_I and not g.map_open and not g.ended and g.swing<=0:
		panel="bag"
		return true
	if stop and k==KEY_E and not g.map_open:
		interact()
		return true
	return false

func box(x,y,w,h,c):g.rect(x,y,w,h,c)
func txt(x,y,s,size=10,c="fff0da"):g.label_at(x,y,s,size,Color(c))
func desc(v):
	if v[3]==0:return NAMES[v[0]]+"    /    Standard"
	return "%s   +%d ATK   /   %s +%d"%[NAMES[v[0]],v[1],MODS[v[2]],v[3]]
func paint():
	if failed:txt(230,95,"SAVE ERROR",12,"ff5957")
	if g.ended:
		if g.practice or (g.hp<=0 and g.combat.death<1):return
		txt(205,273,"PERMANENT SHARDS   %d  (+%d)"%[bank,bank-bank_start],11,"8befe0")
		txt(164,299,"3   /   Start with 4 coins        8   /   Start with a rare item",10)
		return
	if g.map_open:return
	box(435,45,205,16,"130e22e8")
	txt(444,56,"%02d COINS     I   BAG %d     %s"%( [purse,bag.size(),RANK[item()[1]]] ),9,COLORS[item()[1]])
	if loot_t>0 and not stop:
		box(12,295,179,20,"140f28ec")
		txt(19,309,just_looted,10,"f3bc6d")
	if encore>0 and panel=="":
		g.hud.draw_texture_rect_region(g.stage.ui,Rect2(231,39,178,25),Rect2(0,64,256,64))
		txt(272,56,"ONE MORE!   J     %.1f s"%encore,10)
	if stop:
		box(173,62,296,35,"110e21ed")
		txt(192,77,"THE QUIET ARCADE    /    E    INTERACT",12,"ffc37f")
		if dest=="foundry":
			g.hud.draw_texture_rect_region(g.stage.cast_art,Rect2(22,54,60,75),Rect2(128,0,128,160))
		txt(195,91,"Next    "+g.Routes.ZONES[dest].title+"     P   Masks +%d"%g.arts.points,10)
		for i in 4:
			var x=[111,247,389,557][i]
			var c=["72e3dc","ffc665","ff6876","c9befc"][i]
			var done=i<3 and used[i]
			if done:c="898397"
			box(x-48,133,96,40,"140e24ef")
			box(x-48,133,96,2,c)
			txt(x-37,150,("E   " if i==station() else "")+STOPS[i],11,c)
			txt(x-37,165,"TAKEN" if done else ["+2 HP  +25 ID","RARE +","%d COINS"%cost,"NEXT FLOOR"][i],9)
			box(x-28,206,56,81,"130f24bc")
			box(x-32,203,64,5,c)
			for side in [-1,1]:
				box(x+side*27-1,208,3,79,c)
				box(x+side*19-3,213,7,15,c)
			g.hud.draw_arc(Vector2(x,245),11,0,TAU,8,Color(c),2)
	if panel=="":return
	if panel=="guide":
		g.enemies.guide(g)
		return
	if panel=="arts":
		g.arts.paint(g)
		return
	if panel=="workshop":
		work.paint(self)
		return
	box(0,0,640,360,"0b0819f6")
	box(24,25,4,27,"fb405a")
	txt(39,43,{"bag":"WARDROBE","shop":"THE BROKER","memory":"CHOOSE A MEMORY","resume":"THE MIRROR REMEMBERS"}[panel],17)
	txt(492,42,"%02d COINS"%(saved.purse if panel=="resume" else purse),12,"ffc369")
	if panel=="resume":
		g.hud.draw_texture_rect_region(g.stage.cast_art,Rect2(452,79,128,160),Rect2(0,0,128,160))
		txt(65,117,"# %05d      /      %s"%[saved.seed,g.Routes.ZONES[saved.zone].title],18)
		txt(65,155,"HP  %d / 6      •      %d memories      •      %d items"%[saved.hp,saved.owned.size(),saved.bag.size()],12)
		txt(65,236,"C    Continue from floor start",14,"86edda")
		txt(65,298,"F    Practise Foundry without saving",11,"f9bb67")
		txt(65,267,"N    Discard checkpoint and begin a new run",11)
	elif panel=="memory":
		for i in 3:
			var x=26+198*i
			var tone=COLORS[(i+1)%3]
			box(x,79,186,191,"231c36")
			box(x,79,186,3,tone)
			txt(x+12,105,"0%d    /    MEMORY"%(i+1),10,tone)
			for j in 3:
				g.hud.draw_arc(Vector2(x+92,151),14+7*j,0,TAU,3+i+j,Color(tone),1)
			txt(x+12,212,MEM[pick[i]][0],14)
			txt(x+12,239,MEM[pick[i]][1],10)
		txt(91,310,"1    /    2    /    3       Choose a Memory and earn 1 Mask Point (P).",12)
	else:
		var shop=panel=="shop"
		var v=offer if shop else bag[cursor]
		var current=item()
		if not shop:
			var first=clampi(cursor-3,0,maxi(0,bag.size()-7))
			for i in range(first,mini(first+7,bag.size())):
				var y=78+(i-first)*26
				box(26,y-16,222,23,"65304a" if i==cursor else "221b34")
				g.stage.icon(g.hud,Vector2(28,y-14),1,bag[i][0],19)
				txt(51,y,"%02d   %s    %s"%( [i+1,NAMES[bag[i][0]],RANK[bag[i][1]]] ),11,COLORS[bag[i][1]])
				if i in worn:txt(214,y,"LIVE" if worn[g.gear]==i else "X",9)
		else:
			txt(31,113,"PRICE     %d"%cost,18,"ffbb65")
			txt(31,149,"In stock" if purse>=cost else "Not enough coins",12)
		box(262,62,351,186,"211933")
		box(262,62,351,3,COLORS[v[1]])
		var steel=Color(COLORS[v[1]])
		var pt=Vector2(551,137)
		for i in 3:g.hud.draw_arc(pt,36+6*i,0,TAU,6,Color(steel,0.22),1)
		g.stage.icon(g.hud,pt-Vector2(27,27),1,v[0],54)
		g.stage.icon(g.hud,Vector2(466,119),2,v[1],19)
		if v[3]>0:g.stage.icon(g.hud,Vector2(466,144),2,v[2]+3,19)
		txt(276,84,"EQUIPPED",10,"b9a9ca")
		txt(276,107,desc(current),13)
		txt(276,140,RANK[v[1]],10,COLORS[v[1]])
		txt(276,165,desc(v),14,COLORS[v[1]])
		txt(276,190,"%s    /    %d px"%[STYLE[v[0]],REACH[v[0]]],11)
		txt(276,211,"Damage %s    /    Slot %d"%[str(ATK[v[0]]),g.gear+1],10)
		if v[3]>0:txt(276,234,["Bleed on combo III","Heal on combo III","Bonus fire on skill hit"][v[2]],10,"99ece0")
		txt(27,271,"MEMORIES   /   "+"   •   ".join(owned.map(func(i):return MEM[i][0])),11,"9ce6da")
		txt(27,295,"Vault   %d     /     3 shards unlock starting coins. 8 unlock a rare drop."%bank,10)
		var hint="W S   Browse      E   Equip      I / Esc   Close"
		if stop or g.practice:hint+="      B   Workshop"
		txt(27,329,"E   Buy      Esc   Leave" if shop else hint,12,"ffc076")



