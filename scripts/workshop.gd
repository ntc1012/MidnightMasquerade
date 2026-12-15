extends RefCounted

const ACTIONS=["Temper","Bleed","Leech","Burn","Sell"]
const HELP=["+1 ATK per hit and +1 effect level","Extra damage on combo III","Heal per target on combo III","Extra damage on skill hits","Remove from this run"]
var choice=0
var receipt=""

func open(b):
	b.panel="workshop"
	choice=0
	receipt=""

# Both preview and purchase use the same quote. Positive prices spend coins.
func quote(b,i):
	var v=b.bag[b.cursor]
	var result=v.duplicate()
	var price=0
	var reason=""
	if i==0:
		if v[1]>=2:reason="Max rank"
		else:
			price=[10,18][v[1]]
			result[1]+=1
			result[3]+=1
	elif i==4:
		if b.cursor<8:reason="Starter"
		elif b.cursor in b.worn:reason="Equipped"
		else:price=-[2,4,7][v[1]]
	else:
		if v[3]>0 and v[2]==i-1:reason="Current"
		price=5
		result[2]=i-1
		result[3]=maxi(1,v[3])
	if b.g.practice:price=0
	if reason=="" and b.purse<price:reason="Need %d more"%(price-b.purse)
	return [result,price,reason]

func handle(b,k):
	if k in [KEY_ESCAPE,KEY_B]:
		b.panel="bag"
		return
	if k==KEY_I:
		b.panel=""
		return
	receipt=""
	if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		choice=posmod(choice+(-1 if k in [KEY_W,KEY_UP] else 1),ACTIONS.size())
	elif k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		b.cursor=posmod(b.cursor+(-1 if k in [KEY_LEFT,KEY_A] else 1),b.bag.size())
		choice=0
	elif k in [KEY_ENTER,KEY_E]:
		var q=quote(b,choice)
		if q[2]!="":return
		b.purse-=q[1]
		if choice==4:
			receipt="Sold "+b.NAMES[b.bag[b.cursor][0]]
			b.bag.remove_at(b.cursor)
			for slot in b.worn.size():
				if b.worn[slot]>b.cursor:b.worn[slot]-=1
			b.cursor=mini(b.cursor,b.bag.size()-1)
			choice=0
		else:
			b.bag[b.cursor]=q[0]
			receipt="Applied   /   "+b.desc(q[0])
		b.loot_t=0
		b.g.play("swap")

func paint(b):
	var v=b.bag[b.cursor]
	var q=quote(b,choice)
	var gold="ffca7b"
	var mint="82ead8"
	var tone=b.COLORS[v[1]]
	b.box(0,0,640,360,"0d091bf9")
	b.box(26,22,4,24,"ff526c")
	b.txt(41,41,"MIDNIGHT WORKSHOP",18)
	b.txt(460,40,"REHEARSAL   /   FREE" if b.g.practice else "%d   COINS"%b.purse,12,gold)
	b.box(26,62,266,216,"211932")
	b.box(26,62,266,3,tone)
	b.txt(40,85,"<    %02d / %02d    >"%( [b.cursor+1,b.bag.size()] ),11)
	b.txt(178,85,"SLOT %d"%(1+b.worn.find(b.cursor)) if b.cursor in b.worn else "IN BAG",10,mint)
	for r in [40,46]:
		b.g.hud.draw_arc(Vector2(159,139),r,0,TAU,8,Color(tone,0.36),1)
	b.g.stage.icon(b.g.hud,Vector2(125,105),1,v[0],68)
	b.txt(40,201,b.RANK[v[1]]+"   /   "+b.NAMES[v[0]],13,tone)
	b.txt(40,224,b.desc(v),11)
	b.box(38,236,242,1,"473851")
	var preview="After   /   "+b.desc(q[0])
	if choice==4:preview="Permanently remove this item"
	if q[2]!="":preview=q[2]
	b.txt(40,260,preview,11,mint if q[2]=="" else gold)
	for i in ACTIONS.size():
		var y=62+i*44
		var row=quote(b,i)
		var selected=i==choice
		var c=gold if selected else "ded2e7"
		b.box(306,y,308,40,"503047" if selected else "201931")
		if selected:b.box(306,y,3,40,gold)
		if i<4:b.g.stage.icon(b.g.hud,Vector2(316,y+8),2,mini(v[1]+1,2) if i==0 else i+2,24)
		b.txt(348,y+17,ACTIONS[i],12,c)
		b.txt(348,y+32,HELP[i],9,"c9bad6")
		var price="FREE" if row[1]==0 else "%+d coins"%(-row[1])
		b.txt(527,y+17,row[2] if row[2]!="" else price,10,"c3a6ae" if row[2]!="" else mint)
	b.txt(27,303,receipt if receipt!="" else "Changes apply to this run only.",11,mint)
	b.txt(27,335,"A D   Item       W S   Action       E   Apply       B / Esc   Bag       I   Close",12,gold)
