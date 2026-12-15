extends RefCounted

const DESK=preload("res://art/paper/desk.png")
const PAGE=preload("res://art/paper/page.png")
const RIBBON=preload("res://art/paper/ribbon.png")
const SEAL=preload("res://art/paper/seal.png")
const SLIP=preload("res://art/paper/slip.png")
const CARD=preload("res://art/paper/card.png")
const INK="332332"
const MUTED="674d48"
const RED="862b3d"
const TEAL="105458"
const IVORY="fff1ce"
const RULE="b69873"
const RARITY=["524557",TEAL,"904310"]

static func image_at(b,tex,x,y,w,h,tint="ffffff"):
	b.g.hud.draw_texture_rect(tex,Rect2(x,y,w,h),false,Color(tint))

static func text(b,x,y,value,size=11,color=INK,width=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
	b.g.hud.draw_string(ThemeDB.fallback_font,Vector2(x,y),value,align,width,size,Color(color))

static func page(b,title,context,status):
	image_at(b,DESK,0,0,640,360,"765575")
	image_at(b,PAGE,-18,-18,676,354)
	image_at(b,RIBBON,20,1,244,68,"9d3454")
	text(b,48,38,title,15,IVORY,188,HORIZONTAL_ALIGNMENT_CENTER)
	text(b,266,42,context,11,MUTED)
	text(b,422,42,status,12,TEAL,169,HORIZONTAL_ALIGNMENT_RIGHT)
	b.box(43,55,554,1,RULE)

static func keys(b,actions):
	var font=ThemeDB.fallback_font
	var widths=[]
	var total=0
	for action in actions:
		var cap=ceili(font.get_string_size(action[0],0,-1,11).x)+14
		widths.append(cap)
		total+=cap+6+ceili(font.get_string_size(action[1],0,-1,11).x)+18
	var x=roundi((658-total)*0.5)
	for i in actions.size():
		var w=widths[i]
		b.box(x,329,w,19,"e7cea1")
		text(b,x,343,actions[i][0],11,INK,w,HORIZONTAL_ALIGNMENT_CENTER)
		text(b,x+w+6,343,actions[i][1],11,IVORY)
		x+=w+24+ceili(font.get_string_size(actions[i][1],0,-1,11).x)

static func stock(b):
	var g=b.g
	var shop=b.panel=="shop"
	var v=b.offer if shop else b.bag[b.cursor]
	var id=v[0]
	var tone=RARITY[v[1]]
	var context="QUIET ARCADE" if shop else "ITEM  %02d / %02d"%[b.cursor+1,b.bag.size()]
	page(b,"THE BROKER" if shop else "WARDROBE",context,"%02d  COINS"%b.purse)
	if shop:
		g.hud.draw_texture_rect_region(g.stage.cast_art,Rect2(102,63,112,140),Rect2(256,0,128,160))
		image_at(b,SLIP,41,185,232,77,"553d52")
		text(b,57,218,"PRICE    %d COINS"%b.cost,14,IVORY,200,HORIZONTAL_ALIGNMENT_CENTER)
		var need=b.cost-b.purse
		text(b,57,237,"Need %d more coins"%need if need>0 else "%d coins after purchase"%(-need),11,"ffb692" if need>0 else "a7f3de",200,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		var first=clampi(b.cursor-3,0,maxi(0,b.bag.size()-7))
		for i in range(first,mini(first+7,b.bag.size())):
			var y=63+(i-first)*27
			var item=b.bag[i]
			var active=i==b.cursor
			if active:b.box(43,y,231,25,TEAL)
			else:b.box(43,y+25,231,1,"cfb894")
			g.stage.icon(g.hud,Vector2(47,y+2),1,item[0],21)
			text(b,74,y+17,b.NAMES[item[0]],11,IVORY if active else INK)
			text(b,165,y+16,b.RANK[item[1]],9,IVORY if active else RARITY[item[1]])
			if i in b.worn:
				text(b,225,y+16,"LIVE" if b.worn[g.gear]==i else "S%d"%(b.worn.find(i)+1),9,"ffe19a" if active else RED,42,HORIZONTAL_ALIGNMENT_RIGHT)
	b.box(284,65,1,184,RULE)
	text(b,301,80,b.RANK[v[1]],10,tone)
	text(b,301,104,b.NAMES[id],18,INK)
	text(b,301,123,b.STYLE[id],11,MUTED)
	image_at(b,SEAL,518,61,74,74)
	g.stage.icon(g.hud,Vector2(535,78),1,id,40)
	b.box(301,136,291,1,RULE)
	text(b,301,154,"BASE DMG   %d / %d / %d"%b.ATK[id],11,INK)
	text(b,459,154,"REACH   %d px"%b.REACH[id],11,INK)
	if v[3]>0:
		g.stage.icon(g.hud,Vector2(301,162),2,v[2]+3,20)
		text(b,327,177,"+%d ATK    %s +%d"%[v[1],b.MODS[v[2]],v[3]],11,tone)
		text(b,301,195,["Bleed on combo III","Heal on combo III","Bonus fire on skill hit"][v[2]],11,MUTED)
	else:text(b,301,179,"Standard equipment",11,MUTED)
	b.box(301,205,291,1,RULE)
	text(b,301,222,"EQUIPPED    /    SLOT %d"%(g.gear+1),10,RED)
	text(b,301,242,b.desc(b.item()),11,INK)
	b.box(43,256,554,1,RULE)
	text(b,46,274,"MEMORIES",10,RED)
	var memories="   ·   ".join(b.owned.map(func(i):return b.MEM[i][0]))
	text(b,122,274,"None collected" if memories.is_empty() else memories,11,INK,470)
	text(b,46,293,"VAULT   %d     /     3 shards unlock starting coins. 8 unlock a rare drop."%b.bank,10,MUTED)
	var actions=[["W S","Browse"],["E","Equip"]]
	if b.stop or g.practice:actions.append(["B","Workshop"])
	actions.append(["I / Esc","Close"])
	if shop:
		actions=[["Esc","Leave"]]
		if b.purse>=b.cost:actions.push_front(["E","Buy"])
	keys(b,actions)
