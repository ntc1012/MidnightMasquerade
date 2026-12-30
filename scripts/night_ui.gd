extends RefCounted
const Art=preload("res://scripts/night_art.gd")
const Paper=preload("res://scripts/paper.gd")
const PORTRAITS=preload("res://art/portraits_sheet.png")
const FLASH=preload("res://art/onemore_cutin.png")
const MIRROR=preload("res://art/mirror.png")
const GOLD="ffd58a"
const JADE="79f5d5"
var REWARDS={"event":["Encounter","Choose once",2,"d6a3ff"],"vault":["Hidden vault","3 seals / Relic + 28 XP",0,"deabff"],"elite":["Elite patrol","Win a relic",4,"ff805f"],"treasure":["Treasure","Relic + 20 XP",0,GOLD],
	"coin":["Coin cache","+9 coins",5,GOLD],"xp":["Insight","+8 XP",1,JADE],"hunt":["Hunt","Restore 10 HP",3,"ff8f90"],"shop":["Auntie Ba","Spend coins",0,GOLD],"boss":["Madam Market","Final encounter",4,"ff819b"]}
var g

func text(x,y,s,size=11,c="fff0d5",width=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
	var font=Art.font(size) if s.length()==s.to_utf8_buffer().size() else ThemeDB.fallback_font
	if width>0 and font.get_string_size(s,0,-1,size).x>width:font=ThemeDB.fallback_font
	g.hud.draw_string(font,Vector2(x,y),s,align,width,size,Color(c))

func center(x,y,w,s,size=11,c="fff0d5"):
	text(x,y,s,size,c,w,HORIZONTAL_ALIGNMENT_CENTER)

func preview(name,pos,size,elapsed=-1.0,opacity=1.0):
	var frames=g.clips[g.fx_ids[name]]
	var count=frames.get_frame_count("default")
	var frame=int(count*0.42) if elapsed<0 else int(elapsed*frames.get_animation_speed("default"))
	if frame>=count:return
	var tex=frames.get_frame_texture("default",frame)
	var dim=tex.get_size()
	dim*=size/maxf(dim.x,dim.y)
	g.hud.draw_texture_rect(tex,Rect2((pos-dim/2).round(),dim.round()),false,Color(1,1,1,opacity))

func icon(pos,slot,el,size):
	var a=g.cards
	var tint=Color(a.COLORS[el] if el>=0 else "534662")
	var at=pos-Vector2.ONE*size/2
	g.hud.draw_rect(Rect2(at-Vector2.ONE*2,Vector2.ONE*(size+4)),tint)
	g.hud.draw_rect(Rect2(at,Vector2.ONE*size),Color("110e21"))
	if el<0:return
	var id=a.ICONS[slot][el]
	if a.textures.has(id):
		g.hud.draw_texture_rect(a.textures[id],Rect2(at,Vector2.ONE*size),false)
	else:preview(a.CLIPS[slot][el],pos,size)


func reward_mark(kind,p,r):
	var c=Color(REWARDS[kind][3])
	var h=g.hud
	h.draw_circle(p,r,Color("231b34"))
	h.draw_arc(p,r,0,TAU,32,c,1.3)
	if kind in g.book.passage.ROOMS:
		var icon_tex=preload("res://scripts/night_art.gd").asset("node_"+REWARDS[kind][6])
		if icon_tex:h.draw_texture_rect(icon_tex,Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r),false)
		else:center(p.x-r,p.y+5,r*2,REWARDS[kind][0][0],14)
		return
	match kind:
		"event":
			h.draw_circle(p,r*0.8,Color("59265a"))
			center(p.x-r,p.y+r*0.42,r*2,"?",int(r*1.24),"fff2c6")
		"vault","treasure":g.relics.icon(h,-1,p,1.72*r)
		"elite":
			g.hud.draw_texture_rect_region(preload("res://art/relics.png"),Rect2(p-Vector2.ONE*r*0.82,Vector2.ONE*r*1.64),Rect2(288,160,32,32))
		"coin":
			h.draw_circle(p,r*0.69,c)
			h.draw_circle(p,r*0.54,Color("b36233"))
			h.draw_rect(Rect2(p-Vector2(0.11,0.32)*r,Vector2(0.22,0.64)*r),c)
		"xp":
			for dy in [0.15,0.62]:
				h.draw_polyline(PackedVector2Array([p+Vector2(-0.5,dy)*r,p+Vector2(0,dy-0.52)*r,p+Vector2(0.5,dy)*r]),c,r*0.17)
			h.draw_circle(p+Vector2(0,-0.68)*r,0.09*r,c)
		"hunt":
			for s in [-1,1]:
				h.draw_line(p+Vector2(-0.57*s,-0.61)*r,p+Vector2(0.53*s,0.55)*r,c,r*0.16)
				h.draw_line(p+Vector2(0.12*s,0.53)*r,p+Vector2(0.55*s,0.1)*r,c,r*0.12)
		"shop":
			h.draw_rect(Rect2(p-Vector2(0.55,0.1)*r,Vector2(1.1,0.68)*r),c)
			h.draw_line(p+Vector2(-0.7,-0.34)*r,p+Vector2(0.7,-0.34)*r,c,r*0.32)
		"boss":
			h.draw_colored_polygon(PackedVector2Array([p+Vector2(-0.7,-0.5)*r,p+Vector2(-0.28,-0.1)*r,p+Vector2(0,-0.75)*r,p+Vector2(0.28,-0.1)*r,p+Vector2(0.7,-0.5)*r,p+Vector2(0.5,0.46)*r,p+Vector2(-0.5,0.46)*r]),c)

func backdrop(title,sub):
	g.rect(0,0,640,360,"0a0819c9")
	center(0,34,640,sub,10,GOLD)
	center(0,66,640,title,23)
	g.rect(256,78,128,1,"c0836c")

func card(i,count,tint,title,body,note):
	var x=320-98*count+i*196+6
	if g.book.panel=="weapon":x+=(-74 if i==0 else 74)
	g.rect(x+3,100,184,190,"090814")
	g.rect(x,96,184,190,"211932")
	g.rect(x,96,184,3,tint)
	g.rect(x+8,106,168,171,"19152a")
	for side in [-1,1]:
		var corner=x+(11 if side<0 else 173)
		for edge in [-1,1]:
			var y=109 if edge<0 else 274
			g.hud.draw_polyline(PackedVector2Array([Vector2(corner-12*side,y),Vector2(corner,y),Vector2(corner,y-12*edge)]),Color(tint),1)
	g.rect(x+15,113,21,21,tint)
	center(x+15,128,21,str(i+1),12,"211533")
	center(x,211,184,title,13 if g.book.panel=="level" else 15,tint)
	center(x,235,184,body,11)
	center(x,260,184,note,10,"c0b1ce")
	return x+92

func hero_preview():
	var v=g.visual
	if v.selected==0 and v.fighter.preview(g.hud,g.gear if v.fighter.active else 0,Vector2(58,48)):return
	var sheet=g.actor.texture
	var cell=sheet.get_size()/Vector2(g.actor.hframes,g.actor.vframes)
	var tick=int(Time.get_ticks_msec()/140)
	var frame=tick%4 if v.adventurer else (10+tick%10 if v.texture else tick%8)
	var src=Vector2(frame%g.actor.hframes,int(frame/g.actor.hframes))*cell
	var scale_factor=2 if v.texture else 3
	var origin=Vector2(58,75-v.foot*scale_factor)
	g.hud.draw_circle(Vector2(58,48),37,Color("110f24cf"))
	g.hud.draw_arc(Vector2(58,48),37,0,TAU,48,Color("cca676"),1)
	g.hud.draw_texture_rect_region(sheet,Rect2((origin-cell*scale_factor/2).round(),cell*scale_factor),Rect2(src,cell))

const DEMOS=[
	[38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,41],
	[38,39,40,41,53,53,54,54,55,56,57,58,58,41,40,39],
	[38,39,40,41,42,43,44,45,49,50,51,52,53,55,56,58],
	[0,0,1,2,3,4,5,6,6,6,7,8,8,8,0,0],
	[0,0,1,2,3,4,5,6,7,15,16,17,18,19,20,0]]

func weapon_demo(w,pos):
	var v=g.visual
	if v.selected==0 and v.fighter.preview(g.hud,w,pos):return true
	if not v.adventurer:return false
	var sheet=v.blades.sheet(g,v.texture,w) if w<3 else (v.bow if w==3 else v.hands)
	if not sheet:return false
	var columns=4 if w==3 else 7
	var clock=int(Time.get_ticks_msec()/[100,140,80,110,90][w])
	var frame=DEMOS[w][clock%DEMOS[w].size()]
	var src=Rect2(frame%columns*50,int(frame/columns)*37,50,37)
	g.hud.draw_texture_rect_region(sheet,Rect2(pos-Vector2(50,37),Vector2(100,74)),src)
	return true

func arsenal(b):
	var hues=[JADE,GOLD,"ff8b9b","90cafe","deacff"]
	var traits=["Air combos","Rear sweep","Double hit","Piercing shot","Guard punish"]
	var cues=g.technique.HINTS
	for i in b.NAMES.size():
		var x=12+124*i
		var tint=hues[i]
		g.rect(x,99,116,185,"211932")
		g.rect(x+4,103,108,177,"171327")
		g.rect(x,99,116,3,tint)
		g.rect(x+9,110,20,19,tint)
		center(x+9,124,20,str(i+1),12,"211533")
		g.hud.draw_circle(Vector2(x+58,162),36,Color("0c0c1e"))
		g.hud.draw_arc(Vector2(x+58,162),36,0,TAU,48,Color(tint,0.32),1)
		if not weapon_demo(i,Vector2(x+58,162)):
			var offset=[Vector2(-17,16),Vector2(-18,18),Vector2(-9,23),Vector2(4,0),Vector2.ZERO][i]
			g.stage.emblem(g.hud,i,Vector2(x+58,162)+offset,[-0.8,-0.8,-0.26,0.28,0.18][i],[1.6,1.9,1.47,1.16,1.55][i],-1,Color(tint))
		center(x,219,116,b.NAMES[i],13,tint)
		center(x,243,116,traits[i],11)
		center(x,262,116,cues[i],10,"b7aaca")
		center(x,278,116,g.combat.COUNTERS[i],10,GOLD)

func pick():
	var b=g.book
	var a=g.cards
	var num=b.exits().size() if b.panel=="route" else (b.NAMES.size() if b.panel=="weapon" else 3)
	match b.panel:
		"weapon":
			g.hud.draw_texture_rect(MIRROR,Rect2(0,0,640,360),false)
			backdrop("Choose your weapon",("DAILY "+g.ascent.daily if g.ascent.daily else "ASCENSION %d"%g.ascent.rank)+"     /     NIGHT %05d"%g.run_id)
			hero_preview()
			arsenal(b)
			var resume="C   Continue room %d"%(g.archive.saved.state[1].depth+1) if not g.archive.saved.is_empty() else g.archive.warning
			var stance="Q   "+("Swift" if g.stall.swift else "Standard") if g.stall.has(1) else ""
			center(0,300,640,"I   History      Y   Legends      "+resume+"      "+stance,11,JADE)
			center(0,320,640,"1–5   Choose for this run      /      F   Parry a rush or shot      J   Counter",12)
			center(0,346,640,"P   Ascension    /    U   Hub    /    "+("H   Auntie Ba      /      " if g.stall.runs>0 else "")+("V   Change hero      /      " if g.visual.outfits.size()>1 else "")+g.visual.credit(),10,GOLD)
		"level":
			backdrop("Choose an element","LEVEL %d     /     %d PICK%s LEFT"%[b.level,b.pending,"S" if b.pending>1 else ""])
			for i in 3:
				var slot=b.choices[i][0]
				var el=b.choices[i][1]
				var old=a.slots[slot]
				var linked=a.links(b.choices[i])
				var upgrade=not linked.is_empty()
				var note="Empty slot" if old<0 else "Replaces "+a.ELEMENT[old]
				if old>=0 and a.slots.count(old)==2:note="Breaks "+a.ELEMENT[old]+" pair"
				elif upgrade and old<0:note="Pairs with "+a.SLOT[linked[0]]
				var proposed=a.slots.duplicate()
				proposed[slot]=el
				var added=0
				for id in g.reactions.links(proposed):
					if not g.reactions.unlocked(g,id):added+=1
				var body=a.EVOLVED[slot][el] if upgrade else a.EFFECT[slot][el]
				var x=card(i,3,a.COLORS[el],a.ELEMENT[el]+"   "+a.SLOT[slot],body,note)
				center(x+21,123,64,"EVOLVE   II" if upgrade else "RANK   I",10,GOLD if upgrade else "c0b1ce")
				var elapsed=(Time.get_ticks_msec()-a.revealed)/1000.0
				var pos=Vector2(x,155)
				if g.vfx.magic.enabled:
					g.vfx.magic.frame(g.hud,slot*8+el,pos,Vector2.ONE*90,fmod(elapsed+i*0.3,1.0),0.78)
				else:preview(a.NOVA[el],pos,92.0,fmod(elapsed+i*0.3,1.5),0.62)
				icon(pos,slot,el,48)
				if added>0:center(x-81,151,53,"+%d LINK%s"%[added,"S" if added>1 else ""],9,JADE)
				var change=g.bonds.preview(g,slot,el)
				if change!="":center(x-89,279,178,change,10,JADE if change.begins_with("+") else "ff9191")
				preview("card-reveal-flash",pos,76.0,elapsed*1.3,0.7)
			for slot in 4:
				var el=a.slots[slot]
				var label="Empty" if el<0 else a.ELEMENT[el]+(" II" if a.evolved(slot) else "")
				center(12+slot*154,313,154,a.SLOT[slot]+"  /  "+label,10,"a699bd" if el<0 else a.COLORS[el])
			center(0,342,640,"1 2 3   Pick      Q   Reroll (%d)      Z X C   Banish left / middle / right (%d)"%[b.rerolls,b.bans],11)
		"route":
			backdrop("Act %d    /    Choose a passage"%b.node().act,"ROOM %02d  /  12     ·     %d COINS     ·     LV %d    %d / %d XP"%[b.depth+1,b.purse,b.level,b.xp,b.threshold()])
			for i in num:
				var room=b.exits()[i]
				var info=REWARDS[room.reward]
				if room.get("trial","")=="flawless":info=["Flawless","9 coins / +12 if unhurt",5,GOLD]
				if room.get("trial","")=="survive":info=["Survival","Last 10s / 12 coins",5,"ff9574"]
				if room.kind=="event":info=[b.event.NAMES[room.event],b.event.HINTS[room.event],2,"d6a3ff"]
				var mini=room.kind=="mini"
				if mini:info=[g.champions.title(room,b.depth+1),info[1]+(" + relic" if b.depth==2 else ""),info[2],"ff9479"]
				var x=card(i,num,info[3],info[0],info[1],("Boss   /   " if mini else "")+g.Routes.ZONES[room.zone].title)
				if room.kind in ["shop","boss"]:
					g.hud.draw_texture_rect_region(PORTRAITS,Rect2(x-32,114,64,80),Rect2(128 if room.kind=="shop" else 384,0,128,160))
				else:reward_mark(room.reward,Vector2(x,152),25.0)
				if room.kind=="event":center(x-88,187,176,"+%d XP"%(g.Routes.PARTS[room.part][1].size()*10),10,JADE)
				elif room.kind not in ["shop","treasure","vault","boss"]:
					center(x-92,187,184,g.arena.NAMES[room.zone],10,JADE)
			if b.node().kind=="mini":center(0,281,640,g.stall.hub.tales.voice(g,5 if b.depth==3 else 7),11,JADE)
			elif b.node().kind=="arena" and g.stall.hub.tales.rescued_now:center(0,281,640,"Linh   /   +3 Moon Shards",11,JADE)
			elif g.stall.hub.tales.completed:
				center(0,281,640,"Black Scarf   /   +4 Moon Shards",11,JADE)
			elif g.arena.paths.door:center(0,281,640,"G    Enter the hidden stall",11,JADE)
			var deal=b.pact()
			if not deal.is_empty():
				var hint="C   Pact   /   -15 max HP for "+a.ELEMENT[deal[1]]+" II in "+["Attack","Passive","Skill","Ultimate"][deal[0]]
				center(0,298,640,hint+("   [ON]" if b.wager else "   [OFF]"),11,"ff9191" if b.wager else GOLD)
			var clue=""
			if g.archive.warning!="":clue="   "+g.archive.warning
			elif g.secrets.available():clue="     E   "+("Hidden chamber" if g.secrets.opened else "Search cracks   /   Esc return")
			center(0,342,640,"F   Night forge      Y   Legendary paths"+clue,11,JADE)
			center(0,320,640,"Press 1 to face Madam Market" if num==1 else "1 - 3   Choose     /     Tab   Preview route",12)

func shop():
	var b=g.book
	Paper.page(b,"AUNTIE BA","F   NIGHT FORGE","%d COINS"%b.purse)
	g.hud.draw_texture_rect_region(PORTRAITS,Rect2(48,81,128,160),Rect2(128,0,128,160))
	for i in 3:
		var y=73+58*i
		var sold=i in b.bought
		g.rect(191,y,393,51,"c9b18b" if sold else "f6dfb5")
		Paper.text(b,204,y+20,str(i+1)+"     "+b.STOCK[i],13,Paper.RED)
		Paper.text(b,232,y+39,"Restore 20% HP" if i==0 and g.ascent.rank>=4 else b.BENEFIT[i],11)
		Paper.text(b,501,y+28,"Sold" if sold else "%d coins"%g.relics.cost(b.COST[i]),12,Paper.TEAL)
	if g.stall.hub.extra.get("offer",false) and g.stall.hub.tales.trades==0:Paper.text(b,54,297,"G   Gipsy   /   10 HP for 16 coins",11,Paper.RED)
	Paper.text(b,54,274,"HP   %d / %d      ·      "%[g.hp,g.relics.max_hp()]+b.status,12)
	Paper.keys(b,[["1 2 3","Buy"],["Enter","Next passage"]])

func relic_pick():
	var r=g.relics
	backdrop("Choose a relic","KEEP UNTIL DAWN     /     %d OF %d HELD"%[r.owned.size(),r.LIMIT])
	for i in r.offers.size():
		var id=r.offers[i]
		var item=r.ITEMS[id]
		var tint="ff827f" if id in r.CURSED else r.COLORS[r.RANK[id]]
		var x=card(i,3,tint,item[1],item[2],item[3])
		center(x-76,187,152,("CURSED  /  " if id in r.CURSED else "")+r.RARITY[r.RANK[id]].to_upper(),10,tint)
		var p=Vector2(x,143)
		for j in 4:g.hud.draw_circle(p,34-j*6,Color(tint,0.055))
		g.hud.draw_arc(p,32,0,TAU,40,Color(tint,0.65),1)
		r.icon(g.hud,id,p,46)
		center(x-87,278,174,g.bonds.preview(g,-1,-1,id),10,JADE)
	for id in r.owned:
		if id not in r.polished:
			center(0,299,640,"P   Forgo reward to duplicate "+r.ITEMS[id][1]+"   /   +1 weapon damage",10,GOLD)
			break
	center(0,320,640,"1 - 3   Take or replace      S   Salvage for 25 coins",12)

func bag():
	var b=g.book
	var r=g.relics
	Paper.page(b,"RELICS","THIS RUN","%d / %d HELD"%[r.owned.size(),r.LIMIT])
	for i in r.LIMIT:
		var y=67+i*60
		g.rect(49,y,46,46,"251a33")
		if i<r.owned.size():
			var id=r.owned[i]
			var item=r.ITEMS[id]
			r.icon(g.hud,id,Vector2(72,y+23),36)
			Paper.text(b,110,y+18,item[1]+(" +" if id in r.polished else ""),14,Paper.RED)
			Paper.text(b,289,y+18,r.hint(id) if r.hint(id)!="" else r.RARITY[r.RANK[id]],10,Paper.TEAL)
			Paper.text(b,110,y+38,item[2]+"   /   "+item[3],11,Paper.TEAL)
			if (id==r.MIRROR and r.mirror_used) or (id==r.PHOENIX and r.phoenix_used):Paper.text(b,511,y+18,"Spent",12,Paper.RED)
			if id==r.FLASK:
				var interval=4 if g.bonds.on(g,g.bonds.HARVEST) else 5
				Paper.text(b,511,y+18,"%d / %d"%[r.kills%interval,interval],12,Paper.RED)
		else:
			Paper.text(b,49,y+29,str(i+1),14,Paper.IVORY,46,HORIZONTAL_ALIGNMENT_CENTER)
			Paper.text(b,110,y+27,"Find a treasure chest or defeat an elite patrol.",11,Paper.MUTED)
	Paper.keys(b,[["B / Esc","Resume"],["Tab","Synergies"],["F2","Music"],["F3","SFX"],["F4","VFX"]])

func journal():
	if g.reactions.journal.opened:
		g.reactions.journal.draw(self,g)
		return
	var b=g.book
	var e=g.emo
	Paper.page(b,"NIGHT JOURNAL","DISCOVERIES","%d / 3"%e.known.size())
	for i in 3:
		var y=63+i*78
		var seen=i in e.known
		g.rect(48,y,5,63,e.TONES[i] if seen else Paper.RULE)
		Paper.text(b,69,y+17,e.NAMES[i] if seen else "Unknown",14,Paper.RED)
		Paper.text(b,69,y+37,e.TRIGGERS[i] if seen else e.SIGNS[i],11,Paper.TEAL)
		if seen:Paper.text(b,69,y+56,e.DEAL[i],12)
	Paper.keys(b,[["Tab","Reactions  %d/28"%g.reactions.journal.known.size()],["I / Esc","Resume"]])

func route_map():
	var b=g.book
	backdrop("The night market","YOUR PATH     /     #%05d"%g.run_id)
	for depth in b.graph.size():
		var layer=b.graph[depth]
		for i in layer.size():
			var p=Vector2(45+depth*50,163+(i-(layer.size()-1)*0.5)*56)
			for link in layer[i].next:
				var q=Vector2(p.x+50,163+(link-(b.graph[depth+1].size()-1)*0.5)*56)
				g.hud.draw_line(p,q,Color(GOLD if b.history.size()>depth+1 and b.history[depth]==i and b.history[depth+1]==link else "59455e"),2)
	for depth in b.graph.size():
		var layer=b.graph[depth]
		for i in layer.size():
			var x=45+depth*50
			var y=163+(i-(layer.size()-1)*0.5)*56
			var here=depth==b.depth and i==b.index
			g.rect(x-17,y-17,34,34,JADE if here else ("80582b" if b.depth<depth and depth<=b.depth+3 else "3a2947"))
			reward_mark(layer[i].reward,Vector2(x,y),13.0)
			if here:center(x-30,y+29,60,"YOU",9,JADE)
	for i in 4:
		var el=g.cards.slots[i]
		icon(Vector2(46+i*150,288),i,el,24)
		text(68+i*150,284,g.cards.SLOT[i],11,GOLD)
		text(68+i*150,301,"Empty" if el<0 else g.cards.ELEMENT[el]+(" II" if g.cards.evolved(i) else ""),12)
	var links=g.reactions.links(g.cards.slots)
	if not links.is_empty():
		for i in links.size():
			var n=mini(3,links.size()-3*int(i/3))
			var x=320-n*96+(i%3)*192
			var id=links[i]
			var y=319+15*int(i/3)
			for j in 2:g.rect(x+12+j*9,y-7,7,7,g.cards.COLORS[g.reactions.PAIRS[id][j]])
			center(x+30,y,151,g.reactions.NAMES[id],11,JADE)
	center(0,351,640,"Tab   /   Resume",11)

func overlay(game):
	if not REWARDS.has("smith"):REWARDS.merge(game.book.passage.ROOMS)
	g=game
	var b=g.book
	var e=g.emo
	var a=g.cards
	if g.training.active:
		g.training.draw(self,g)
		return
	if g.finale.active():
		var t=g.finale.elapsed
		if t>0.5:center(0,74,640,"DAWN",22,GOLD)
		return
	if b.panel=="history":
		g.archive.draw(self,g)
		return
	if b.panel=="secret":
		g.secrets.menu(self,g)
		return
	if b.panel=="legend":
		g.legend.draw(self,g)
		return
	if b.panel=="forge":
		g.forge.draw(self,g)
		return
	if b.panel=="ascent":
		g.ascent.draw(self,g)
		return
	if b.panel=="hub":
		g.stall.hub.draw(self,g)
		return
	if b.panel=="passage":
		b.passage.draw(self,g)
		return
	if b.panel=="stall" or (g.ended and g.stall.settled and (g.hp>0 or g.combat.death>=1)):
		if g.report.visible:g.report.draw(g)
		else:g.stall.draw(g)
		return
	if not e.full or e.banner<=0:
		match b.panel:
			"smuggler":
				g.arena.paths.shop(self,g)
				return
			"event":
				b.event.draw(g)
				return
			"mastery":
				g.mastery.pick(self,g)
				return
			"weapon","level","route":
				pick()
				return
			"replace":
				g.loot.replace_menu(self,g)
				return
			"relic":
				relic_pick()
				return
			"bonds":
				g.bonds.draw(g)
				return
			"bag":
				bag()
				return
			"shop":
				shop()
				return
			"journal":
				journal()
				return
			"guide":
				g.enemies.guide(g)
				return
			"map","forecast":
				route_map()
				return
	if g.flash>0 and not g.framing.reduced:g.rect(0,0,640,360,Color(1,0.1,0.15,g.flash))
	vitals(b)
	g.champions.banner(self,g)
	if g.stall.hub.tales.intro>0:
		g.rect(153,88,334,21,"120e20dd")
		center(153,103,334,g.stall.hub.tales.voice(g,8 if b.depth==11 else (4 if b.depth==3 else 6)),12,GOLD)
	var paths=g.arena.paths
	if paths.trial=="survive":center(194,51,240,"SURVIVE    %.1f s"%maxf(0,10-paths.clock),12,JADE)
	if paths.trial=="flawless":center(194,51,240,"UNHURT   +12" if paths.unhurt else "BONUS LOST",11,GOLD)
	for i in g.relics.owned.size():
		var id=g.relics.owned[i]
		var x=144+i*23
		g.rect(x,295,22,22,"160e24dc")
		g.relics.icon(g.hud,id,Vector2(x+11,306),20)
		if id==g.relics.MIRROR and g.relics.mirror_used:g.rect(x,295,22,22,"160e24ae")
	var shields=a.shields+g.reactions.twilight.wards.size()
	if shields>0:g.rect(12,326,mini(181,shields*32),3,"60e8ff")
	radar(b)
	for slot in 4:
		var el=a.slots[slot]
		var x=25+slot*31
		icon(Vector2(x,306),slot,el,26)
		if el<0:center(x-13,310,26,["AT","PS","K","U"][slot],10,"b89bcc")
		if a.evolved(slot):center(x+4,299,14,"II",9,GOLD)
		if slot<2 or el<0:continue
		var charge=clampf(1-g.skill_cd/g.relics.skill_time() if slot==2 else float(a.energy)/g.relics.ult_cost(),0,1)
		g.rect(x-13,293,26,26*(1-charge),"090519b0")
		g.rect(x-13,319,26*charge,2,a.COLORS[el])
		center(x-14,313,28,("K" if slot==2 else "U") if charge==1 else ("%.1f"%g.skill_cd if slot==2 else str(a.energy)),10)
	var r=g.reactions
	if r.discovery>=0 and g.time<r.discovery_until:
		var id=r.discovery
		var offset=40 if g.notice_t>0 or (not g.mobs.is_empty() and g.mobs[0].boss) else 0
		g.rect(222,6+offset,196,38,"140e25ee")
		for j in 2:g.rect(222+193*j,6+offset,3,38,a.COLORS[r.PAIRS[id][j]])
		center(225,20+offset,190,"NEW REACTION    /    I then Tab",9,GOLD)
		center(225,36+offset,190,r.NAMES[id],12,JADE)
	for burst in r.flashes:
		var point=g.get_global_transform_with_canvas()*burst.point/g.render_scale
		var x=clampi(roundi(point.x)-60,6,514)
		var y=clampi(roundi(point.y-114+18*(burst.until-g.time)),104,282)
		g.rect(x,y,120,20,"130e23f2")
		g.rect(x,y,3,20,a.COLORS[burst.inner])
		g.rect(x+117,y,3,20,a.COLORS[burst.outer])
		center(x,y+14,120,r.NAMES[burst.id].to_upper(),11,a.COLORS[burst.outer])
	var leader=g.mobs.filter(func(m):return m.has("champion"))
	if not leader.is_empty():
		var chief=leader.front()
		g.rect(218,5,202,34,"110e21ed")
		center(218,20,202,chief.title.to_upper()+("   II" if chief.hp*2<=chief.maxhp else "   I"),11,GOLD)
		g.rect(227,27,184.0*chief.hp/chief.maxhp,5,"ff5d7b")
		if chief.state==1:center(218,52,202,chief.pattern.to_upper(),11,JADE if chief.pattern in g.enemies.RUNS+g.enemies.SHOTS else "ff8d70")
	elif not g.mobs.is_empty() and g.mobs[0].boss:
		g.rect(218,5,202,34,"110e21ed")
		center(218,20,202,"LAST COLLECTOR" if g.mobs[0].has("true_form") else "MADAM MARKET",11,GOLD)
		g.rect(227,27,184*float(g.mobs[0].hp)/g.mobs[0].maxhp,5,"ff5d7b")
	elif g.notice_t>0:center(196,29,238,g.notice,12,GOLD)
	if b.passage.wave>0 and b.panel=="":
		var cue="Wave %d / 3"%b.passage.wave if b.node().kind!="mimic" else "Mimic"
		if b.passage.trial:cue+="   /   No hits!"
		if b.passage.cursed:cue+="   /   Cursed: -1 attack"
		center(181,54,278,cue,12,JADE)
	if b.node().kind=="vault":center(0,309,640,"SEALS    %d / 3"%(3-g.tokens.size()),12,GOLD)
	if g.arena.zone!="" and g.arena.elapsed<3.0 and g.combat.reply<=0:
		center(0,311,640,g.arena.NOTES[g.arena.zone],11,GOLD)
	if e.active>=0:
		g.rect(6,58,140,20,"120e20ed")
		text(13,72,e.NAMES[e.active].to_upper()+"    %.1fs"%e.remaining,11,e.tone())
	else:
		for i in 3:
			if e.windows[i]>0:
				g.rect(6,58,234,20,"120e20ed")
				text(13,72,e.HINTS[i],10,e.TONES[i])
				break
	if g.combat.reply>0:
		g.rect(240,298,160,22,"100d21ed")
		center(240,312,160,"J   "+g.combat.COUNTERS[g.gear].to_upper(),11,GOLD)
		g.rect(240,317,160*g.combat.reply/g.combat.REPLY,2,GOLD)
	elif g.combat.cooldown>0:
		g.rect(290,319,60,3,"302d43")
		g.rect(290,319,60*(1-g.combat.cooldown/g.combat.COOLDOWN),3,JADE)
	if b.depth==0 and g.stall.runs<2 and g.time<7:
		center(240,332,260,"A D   Move     Space   Jump     Shift   Dash",10)
		center(240,348,260,"J   Attack     F   Parry     L   Charge     Tab   Map",10,JADE)
	if e.banner>0 and e.active>=0:
		var i=e.active
		if e.full:
			g.rect(0,0,640,360,"090718a9")
			var slide=maxf(0,e.banner-1)*92
			g.hud.draw_texture_rect(FLASH,Rect2(-slide,106,674,120),false,Color(e.tone()))
			for side in [-1,1]:
				for j in 4:
					var p=Vector2(320+side*(212+j*38+slide),225)
					var v=Vector2(side*48,-119)
					var color=Color(e.tone(),0.6)
					match i:
						0:g.hud.draw_colored_polygon(PackedVector2Array([p,p+v,p+Vector2(side*18,-5)]),color)
						1:g.hud.draw_arc(p+v/2,22+sin(e.banner*7)*9,0,TAU,24,color,2)
						2:g.hud.draw_polyline(PackedVector2Array([p,p+v/2-Vector2(side*22,0),p+v]),color,4)
			g.rect(0,224,640,50,"100c22")
			g.rect(0,224,640,2,e.tone())
			center(0,245,640,e.NAMES[i].to_upper()+"   /   DISCOVERED",16,e.tone())
			center(0,264,640,e.DEAL[i],12)
		else:
			g.rect(200,68,240,25,"120e20ef")
			center(200,86,240,e.NAMES[i].to_upper()+"   /   9s",13,e.tone())
	if g.ended and (g.hp>0 or g.combat.death>=1):
		backdrop("Night cleared" if g.hp>0 else "Night fallen","MIDNIGHT MASQUERADE")
		center(0,173,640,"%d foes    /    Level %d    /    %d coins"%[g.kills,b.level,b.purse],18,GOLD)
		center(0,223,640,"R   Replay this seed       N   New night",13,JADE)

func radar(b):
	g.rect(512,297,120,56,"110e21de")
	center(512,310,120,"%02d / 12   %s"%[b.depth+1,g.Routes.ZONES[g.zone].title],10,GOLD)
	var scale_x=108.0/g.WIDTH
	var high=g.WIDTH>2400
	if not b.history.is_empty():
		for ledge in g.layout.ledges:
			g.rect(518+ledge[0]*32*scale_x,(327+ledge[1]*0.55 if high else 314+ledge[1]*2),ledge[2]*32*scale_x,1,"918aa6")
		g.rect(518,332,108,1,"918aa6")
		for token in g.tokens:g.hud.draw_circle(Vector2(518+token.x*scale_x,327+token.y/58 if high else 314+token.y/16),1.5,Color(GOLD))
		for foe in g.mobs:g.hud.draw_circle(Vector2(518+foe.a.position.x*scale_x,(327+foe.a.position.y/58 if high else 314+foe.a.position.y/16)),2,Color("ff6e74"))
		g.hud.draw_circle(Vector2(518+g.hero.position.x*scale_x,(327+g.hero.position.y/58 if high else 314+g.hero.position.y/16)),2.5,Color(JADE))
	center(512,348,120,"%d coins   /   %d shards"%[b.purse,g.stall.hub.shards],10,GOLD)

func vitals(b):
	var hp=g.hp
	var reclaim=g.life.available(g)
	if reclaim>0:text(214,341,"+%d"%reclaim,11,"ffb46d")
	var cap=g.relics.max_hp()
	var accent="ff7566" if hp*4<=cap else GOLD
	g.rect(6,323,203,31,"110e21ee")
	var track=Art.asset("health_track")
	if track:g.hud.draw_texture_rect(track,Rect2(7,326,201,20),false)
	g.life.bar(g,12,330,191,12)
	center(12,340,191,"%d / %d"%[hp,cap],11,"ffffff")
	g.rect(48,347,155,3,"49405e")
	g.rect(48,347,155.0*b.xp/b.threshold(),3,JADE)
	text(11,352,"Lv %d"%b.level,10,accent)
