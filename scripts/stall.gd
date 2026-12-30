extends RefCounted

const Paper=preload("res://scripts/paper.gd")
const GOODS=[
	["Tea tin","Adds a parry relic to the pool",1],
	["Red thread","Unlocks the Swift stance for all weapons",3],
	["Brass key","Opens a hidden vault after the Executioner",4]]
const TALES=[
	"I keep two bowls warm. You used to come here with a friend.",
	"Your friend bought a mask on credit. I still have the receipt.",
	"Look at the signature. That's Madam's handwriting.",
	"The bell rang thirteen times the night she took this market.",
	"The last bell has no clapper. Someone hid it in my tea tin.",
	"If it rings again, promise you'll remember my real name."]
const AFTER=[
	"That second bowl is still warm. Someone was here.",
	"A coin rolled uphill this morning. Straight into your bowl.",
	"I heard a thirteenth chime. Did you hear it too?"]
var hub=preload("res://scripts/hub.gd").new()
var file=""
var records={}
var stamps=0
var runs=0
var wins=0
var best=0
var bits=0
var earned=0
var settled=false
var swift=false
var line=""
var status=""
var chapter=0
var seen=[]
var broken=false

func has(i):return (bits & (1<<i))!=0

func start(g):
	file=g.emo.path.get_base_dir().path_join("auntie23.json")
	if FileAccess.file_exists(file):
		var data=JSON.parse_string(FileAccess.get_file_as_string(file))
		if valid(data):
			if data.has("moon"):hub.load_data(data.moon)
			stamps=int(data.stamps)
			runs=int(data.runs)
			wins=int(data.wins)
			best=int(data.best)
			bits=int(data.bits)
			line=data.line
			var old=data.get("records",{})
			if old is Dictionary:
				for k in ["damage","parries","dodges","kills"]:
					if typeof(old.get(k)) in [TYPE_FLOAT,TYPE_INT]:g.report.best[k]=maxi(0,int(old[k]))
			records=g.report.best
			seen=data.seen
		else:
			broken=true
			status="Save unreadable. Original retained."
	chapter=maxi(0,mini(TALES.size()+1,runs)-1)
	apply_unlocks(g)

func apply_unlocks(g):
	g.relics.tea_open=has(0)
	if has(2):
		var room=g.book.graph[4][1]
		room.kind="vault"
		room.reward="vault"
		for node in g.book.graph[3]:
			if 1 not in node.next:node.next.insert(1,1)

func valid(data):
	if not data is Dictionary or data.get("version",0)!=1:return false
	for k in ["stamps","runs","wins","best","bits"]:
		if typeof(data.get(k)) not in [TYPE_FLOAT,TYPE_INT] or data[k]<0 or data[k]!=floor(data[k]):return false
	if data.has("moon"):
		var moon=data.moon
		if not moon is Dictionary or not moon.get("slots") is Array or moon.slots.size()!=4:return false
		for v in moon.slots+[moon.get("shards"),moon.get("bits")]:
			if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or v!=floor(v):return false
	if data.bits>7 or data.best>12 or data.wins>data.runs:return false
	if not data.get("line") is String or not data.get("seen") is Array:return false
	for s in data.seen:
		if not s is String:return false
	return true

func save():
	if broken:return false
	var temp=file+".tmp"
	var out=FileAccess.open(temp,FileAccess.WRITE)
	if out:
		out.store_string(JSON.stringify({"version":1,"moon":hub.data(),"records":records,"stamps":stamps,"runs":runs,"wins":wins,"best":best,"bits":bits,"line":line,"seen":seen}))
		out.flush()
		var ok=out.get_error()==OK
		out.close()
		if ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(file))==OK:return true
	status="Could not save progress."
	return false

func finish(g,cause):
	if settled:return
	settled=true
	hub.tales.memory(g,cause)
	g.report.finish(g,cause)
	g.ascent.finish(g)
	g.archive.finish(g)
	records=g.report.best
	var won=g.hp>0
	runs+=1
	wins+=int(won)
	best=maxi(best,g.book.depth+1)
	earned=1+int(g.book.depth/4)+int(won)*2
	stamps+=earned
	hub.shards+=earned
	chapter=mini(runs-1,TALES.size())
	var lines=[]
	if won:lines.append("Madam left a silver coin in your bowl. She never tips.")
	if cause=="fall":lines.append("Mind the broken bridge. My delivery boy went the same way.")
	if g.book.depth==11:lines.append("When Madam claps twice, jump between the two bids.")
	if g.book.depth==7:lines.append("The dead will answer him. Cut down the one that answers.")
	if g.book.depth==3:lines.append("Watch his axe. Jump when it drops, parry when he runs.")
	if g.emo.active>=0:lines.append("I saw "+g.emo.NAMES[g.emo.active]+" in your eyes. So did the market.")
	if cause=="hazard":lines.append("The floor warns you first. Try a little elemental mischief.")
	if cause=="attack":lines.append("Face the blue flash. I'll count the beat for you.")
	if lines.is_empty():lines.append("A little soup first. Then tell me how it happened.")
	line=lines.front()
	for phrase in lines:
		if phrase not in seen:
			line=phrase
			break
	if line not in seen:seen.append(line)
	save()
	g.stage.song("thin-ocarina")

func buy(g,i):
	if i<0 or i>=GOODS.size() or broken:return
	if has(i):
		status="Already unlocked."
		return
	var cost=GOODS[i][2]
	if stamps<cost:
		status="Need %d more stamp(s)."%(cost-stamps)
		return
	stamps-=cost
	bits|=1<<i
	if not save():
		bits&=~(1<<i)
		stamps+=cost
		return
	if not settled:apply_unlocks(g)
	status=GOODS[i][0]+" unlocked."
	g.play("swap")

func read(key):
	var count=mini(runs,TALES.size())+int(runs>TALES.size())
	chapter=posmod(chapter+(1 if key==KEY_D else -1),count)

func draw(g):
	var b=g.book
	Paper.page(b,"AUNTIE BA'S STALL","NIGHT %d    /    BEST %d"%[runs,best],"+%d    /    %d STAMPS"%[earned,stamps])
	g.hud.draw_texture_rect_region(preload("res://art/portraits_sheet.png"),Rect2(45,62,92,115),Rect2(128,0,128,160))
	Paper.text(b,151,77,(("DAWN" if g.hp>0 else "NIGHT FALLEN") if settled else "BY THE FIRE")+"    /    %d FOES    /    %d WINS"%[g.kills,wins],11,Paper.RED)
	Paper.text(b,151,99,hub.tales.voice(g,9) if settled and g.hp>0 else line,11,Paper.INK)
	Paper.text(b,151,122,"MARKET TALES    "+str(chapter+1)+" / "+str(TALES.size()) if chapter<TALES.size() else "AFTER HOURS",10,Paper.TEAL)
	var story=AFTER[(runs-1)%AFTER.size()] if chapter==TALES.size() else TALES[chapter]
	Paper.text(b,151,141,story,11,Paper.INK)
	for i in GOODS.size():
		var y=168+34*i
		b.box(44,y,550,1,Paper.RULE)
		b.box(46,y+5,22,22,Paper.TEAL if has(i) else Paper.RED)
		Paper.text(b,54,y+21,str(i+1),12,Paper.IVORY)
		Paper.text(b,78,y+21,GOODS[i][0],12,Paper.RED)
		Paper.text(b,181,y+21,GOODS[i][1],11,Paper.INK)
		Paper.text(b,507,y+21,"Owned" if has(i) else "%d stamp%s"%[GOODS[i][2],"" if i==0 else "s"],11,Paper.TEAL)
	Paper.text(b,48,290,status if status!="" else "Stamps carry over. Coins and cards stay here.",11,Paper.MUTED)
	var keys=[["1 2 3","Unlock"],["A D","Stories"]]
	if b.panel=="hub":keys.append(["Esc","Market"])
	else:
		if settled:keys.append_array([["Tab","Report"],["R","Replay"],["N","New night"]])
		else:keys.append(["Esc","Weapons"])
		keys.append(["U","Hub"])
	Paper.keys(b,keys)
