extends RefCounted
const RULES=["Extra patrols","Sturdier foes","Twin elites","Smaller meals","New boss moves","Faster hazards","Tough guards","Double hazards","Faster volleys","The Last Collector"]
const FEATS=["First dawn","Ten kills","Five parries","Five perfect dodges","Daily victory","True dawn","Rescue Linh","All five weapons"]
var rank=0
var daily=""
var limit=0
var selected=0
var flags=0
var weapons=0
var best_daily=0
var date=""
var extra={}
func start(g):
	extra=g.stall.hub.extra
	limit=clampi(int(extra.get("limit",int(g.stall.wins>0))),0,10)
	rank=clampi(int(g.get_tree().get_meta("rank",0)),0,limit)
	selected=rank
	daily=g.get_tree().get_meta("daily","")
	flags=int(extra.get("feats",0))
	weapons=int(extra.get("weapons",0))
	date=Time.get_date_string_from_system(true)
	if extra.get("date","")==date:best_daily=int(extra.get("score",0))
func day_seed(day):
	return 10000+posmod(day.hash(),90000)
func finish(g):
	var won=g.hp>0
	if won:
		limit=mini(10,maxi(limit,rank+1))
		weapons|=1<<g.gear
	if daily!="":
		best_daily=maxi(best_daily,(g.book.depth+int(won))*1000+g.kills)
		extra.date=daily
		extra.score=best_daily
	var earned=[won,g.kills>=10,g.report.parries>=5,g.report.dodges>=5,won and daily!="",won and rank==10,extra.get("rescued",false),weapons==31]
	for i in earned.size():
		if earned[i]:flags|=1<<i
	extra.feats=flags
	extra.limit=limit
	extra.weapons=weapons
func launch(g,is_daily):
	var tree=g.get_tree()
	tree.set_meta("rank",0 if is_daily else selected)
	tree.set_meta("daily",date if is_daily else "")
	tree.set_meta("night_seed",day_seed(date) if is_daily else (g.run_id if daily=="" else randi_range(10000,99999)))
	tree.reload_current_scene()
func key(g,k):
	match k:
		KEY_A,KEY_D:selected=clampi(selected+(1 if k==KEY_D else -1),0,limit)
		KEY_Y:launch(g,true)
		KEY_ENTER:launch(g,false)
		KEY_ESCAPE,KEY_P:g.book.panel="weapon"
func draw(ui,g):
	ui.backdrop("Ascension %d   /   %d unlocked"%[selected,limit],"WIN AT YOUR HIGHEST RANK TO CLIMB")
	for i in 10:
		ui.text(58,104+i*19,"%02d    "%(i+1)+RULES[i],12,ui.GOLD if selected>i else "93869f")
	for i in FEATS.size():
		var done=flags&(1<<i)
		ui.text(335,104+i*19,("+   " if done else "-   ")+FEATS[i],12,ui.JADE if done else "93869f")
	ui.text(335,262,"%d wins / %d runs"%[g.stall.wins,g.stall.runs])
	ui.text(335,283,"Daily UTC %s   /   Best %d"%[date,best_daily],11,ui.GOLD)
	ui.center(0,325,640,"A D   Rank     Enter   Apply     Y   Daily seed (A0)     Esc   Back",12)

func awaken(g,m):
	if rank!=10 or not m.boss or m.get("true_form",false):return false
	m.true_form=true
	m.hp=40
	m.maxhp=40
	m.guard=m.cap
	m.immune=1.2
	m.state=0
	m.beat=3
	m.cd=1.25
	m.base_light=Color("98b2ff")
	m.a.self_modulate=m.base_light
	g.bolts.clear()
	g.message("THE LAST COLLECTOR")
	g.play("warn")
	return true

