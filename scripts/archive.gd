extends RefCounted
var path=""
var saved={}
var paused=false
var broken=false
var cursor=0
var rallied=0
var warning=""

# Store only plain data at the route boundary. Never deserialize objects.
func groups(g):
	return [
		[g,"gear hp kills time skill_cd tokens"],
		[g.book,"depth index history xp level bonus magic purse rerolls bans cleared wager"],
		[g.book.passage,"speed cursed"],
		[g.relics,"owned growth debt polished clean progress evolved kills mirror_used phoenix_used fraction"],
		[g.cards,"slots energy banished reserve shields strikes feast"],
		[g.mastery,"branch"],[g.stall,"swift"],
		[g.stall.hub,"shards slots"],[g.stall.hub.tales,"npc trades rescued_now completed"],
		[g.forge,"slots locked hits blood"],[g.legend,"active count_hits ready_at"],
		[g.secrets,"opened taken strikes start element found"],
		[g.emo,"active remaining windows"],[g.arena.paths,"door stock"],
		[g.report,"fires elements damage seconds parries dodges sources"],
		[self,"rallied"]]

func streams(g):
	return [g.book.rng,g.forge.rng,g.relics.rng,g.relics.echo_rng,g.relics.spark_rng]

func start(g):
	path=ProjectSettings.globalize_path(g.emo.path.get_base_dir().path_join("passage29.dat"))
	if FileAccess.file_exists(path):
		saved=read_save(g)
		broken=saved.is_empty()
		if broken:warning="Unreadable checkpoint retained"
	var tree=g.get_tree()
	if tree.has_meta("resume29"):
		tree.remove_meta("resume29")
		if not broken and saved.get("seed",-1)==g.run_id:restore(g)

func read_save(g):
	var data=FileAccess.get_file_as_bytes(path)
	if data.size()<20 or data.size()>262144:return {}
	var raw=data.slice(4)
	if data.decode_u32(0)!=hash(raw):return {}
	var d=bytes_to_var(raw)
	if not d is Dictionary or d.get("version")!=1:return {}
	for k in ["seed","rank","legends","runs"]:
		if not d.get(k) is int:return {}
	if not d.get("daily") is String or not d.get("state") is Array or not d.get("rng") is Array:return {}
	if d.state.size()!=groups(g).size() or d.rng.size()!=streams(g).size():return {}
	for i in d.state.size():
		if not d.state[i] is Dictionary:return {}
		for key in groups(g)[i][1].split(" "):
			if not d.state[i].has(key):return {}
			var expected=typeof(groups(g)[i][0].get(key))
			var actual=typeof(d.state[i][key])
			if actual!=expected and not (actual in [TYPE_INT,TYPE_FLOAT] and expected in [TYPE_INT,TYPE_FLOAT]):return {}
	var b=d.state[1]
	if b.depth<0 or b.depth>=11 or b.index<0 or b.index>=g.book.graph[b.depth].size():return {}
	if d.state[0].gear not in range(5) or d.state[4].slots.size()!=4:return {}
	if d.runs!=g.stall.runs:return {}
	return d

func save(g):
	if paused or broken or path=="" or g.ended or g.book.history.size()!=g.book.depth+1 or g.book.depth>=11:return
	var d={"version":1,"seed":g.run_id,"runs":g.stall.runs,"rank":g.ascent.rank,"daily":g.ascent.daily,"legends":int(g.stall.hub.extra.get("legends",0)),"state":[],"rng":[]}
	for group in groups(g):
		var row={}
		for key in group[1].split(" "):row[key]=group[0].get(key)
		d.state.append(row)
	for stream in streams(g):d.rng.append(stream.state)
	var raw=var_to_bytes(d)
	var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
	warning="Checkpoint write failed"
	if not file:return
	file.store_32(hash(raw))
	file.store_buffer(raw)
	file.flush()
	var ok=file.get_error()==OK
	file.close()
	if not ok or DirAccess.rename_absolute(path+".tmp",path)!=OK:return
	saved=d.duplicate(true)
	warning=""

func launch(g,seed_id,rank,daily,resume):
	var tree=g.get_tree()
	tree.set_meta("night_seed",int(seed_id))
	tree.set_meta("rank",int(rank))
	tree.set_meta("daily",daily)
	if resume:tree.set_meta("resume29",true)
	tree.reload_current_scene()

func restore(g):
	paused=true
	var b=g.book
	b.depth=saved.state[1].depth
	b.index=saved.state[1].index
	g.gear=saved.state[0].gear
	b.stop=true
	g.enter(b.node().zone)
	b.stop=false
	var list=groups(g)
	for i in list.size():
		for key in list[i][1].split(" "):list[i][0].set(key,saved.state[i][key])
	g.stall.hub.extra.legends=int(g.stall.hub.extra.get("legends",0))|saved.legends
	if g.emo.active>=0:g.actor.self_modulate=Color(g.emo.TONES[g.emo.active]).lightened(0.28)
	var rng=streams(g)
	for i in rng.size():rng[i].state=saved.rng[i]
	g.forge.sync(g)
	g.reactions.twilight.sync(g)
	b.panel="route"
	paused=false

func finish(g):
	if paused:return
	if not broken and FileAccess.file_exists(path):DirAccess.remove_absolute(path)
	saved={}
	var history=records(g)
	history.push_front({"seed":g.run_id,"rank":g.ascent.rank,"weapon":g.gear,"depth":g.book.depth+1,"kills":g.kills,"result":g.report.result,"damage":g.report.damage,"seconds":g.report.seconds,"parries":g.report.parries,"rally":rallied,"build":g.legend.active,"relics":g.relics.owned.duplicate(),"affixes":g.forge.slots.duplicate()})
	g.stall.hub.extra.history29=history.slice(0,10)

func records(g):
	var rows=g.stall.hub.extra.get("history29",[])
	return rows if rows is Array else []

func key(g,k):
	var rows=records(g)
	if k in [KEY_ESCAPE,KEY_I]:g.book.panel="weapon"
	elif not rows.is_empty():
		if k in [KEY_A,KEY_D]:cursor=posmod(cursor+(1 if k==KEY_D else -1),rows.size())
		if k==KEY_R:launch(g,rows[cursor].seed,rows[cursor].rank,"",false)

func draw(ui,g):
	var rows=records(g)
	ui.backdrop("Run history","A / D   BROWSE     R   REPLAY SEED     ESC   BACK")
	if rows.is_empty():
		ui.center(0,171,640,"Finish a night to record it here",14)
		return
	var row=rows[cursor]
	ui.center(0,106,640,"%d / %d     NIGHT %05d    ·    ROOM %d    ·    %s"%[cursor+1,rows.size(),row.seed,row.depth,row.result],14,"ffda82")
	ui.center(0,142,640,"%s     /     %s"%[g.book.NAMES[int(row.weapon)],g.legend.LIST[int(row.build)][0] if row.build>=0 else "Unbound"],14)
	ui.center(0,171,640,"%d kills    %d damage    %ds    %d parries    %d Rally HP"%[row.kills,row.damage,row.seconds,row.parries,row.rally],12,"8edccb")
	var names=[]
	for id in row.affixes:
		if id>=0:names.append(g.forge.NAMES[int(id)])
	ui.center(0,205,640,"   +   ".join(names),12)
	for i in row.relics.size():g.relics.icon(g.hud,int(row.relics[i]),Vector2(320+(i-(row.relics.size()-1)*0.5)*65,259),45)
