extends RefCounted
const R=preload("res://scripts/relics.gd")
const Paper=preload("res://scripts/paper.gd")
enum {KINDLE, RIME, CAPACITOR, TAILWIND, AMBUSH, GRACE, HARVEST, RIPPLE, SALVAGE, REPRISAL, CONCERTO, TEMPER}
# Primary relic, required element (-1 for a relic pair), optional second relic.
const LIST=[
	[R.SPARK,0,-1,"Kindle","Kills grant 5 extra energy"],
	[R.HAMMER,1,-1,"Rime","Slow foes on guard break for 1.4s"],
	[R.TEA,2,-1,"Capacitor","Parry cuts K cooldown by 1s"],
	[R.FEATHER,3,-1,"Tailwind","Air hits cut dash lock by 0.1s"],
	[R.FANG,4,-1,"Ambush","Critical hits deal +2 below half enemy HP"],
	[R.PEARL,5,-1,"Grace","First perfect dodge per room grants a ward"],
	[R.FLASK,6,-1,"Harvest","Heal every fourth kill instead of fifth"],
	[R.LANTERN,7,-1,"Ripple","Start combat with 15 extra energy"],
	[R.PURSE,-1,R.BELL,"Salvage","Receive 4 coins after clearing a fight"],
	[R.GLASS,-1,R.SHARD,"Reprisal","Critical hits at full HP gain 2 damage"],
	[R.LYRE,-1,R.TWIN,"Concerto","Reactions cut K cooldown by 0.4s"],
	[R.RING,-1,R.HAMMER,"Temper","Fully charged strikes deal +1 guard damage"],
	[R.ASH,0,-1,"Cinder","+2 direct fire damage"],
	[R.FROST,1,-1,"Glacier","+2 direct ice damage"],
	[R.TOPAZ,2,-1,"Beacon","+2 direct lightning damage"],
	[R.SKY,3,-1,"Zephyr","+2 direct wind damage"],
	[R.VOID,4,-1,"Abyss","+2 direct shadow damage"],
	[R.STAR,5,-1,"Halo","+2 direct light damage"],
	[R.JADE,6,-1,"Viper","+2 direct poison damage"],
	[R.TIDE,7,-1,"Undertow","+2 direct water damage"],
	[R.SOUL,-1,R.DREAM,"Lucid","Gain 8 energy on kill"],
	[R.GILT,-1,R.MINT,"Dividend","Gain 2 coins on kill"],
	[R.LEAF,-1,R.RUBY,"Bloom","Heal 3 HP on kill"],
	[R.IRON,-1,R.PYRE,"Anvil","Kills reduce K cooldown by 1s"]]
var page=0
var grace=true

func on(g,i):
	return matches(g.relics.owned,g.cards.slots,i)

func matches(bag,slots,i):
	var row=LIST[i]
	return row[0] in bag and (row[1] in slots if row[1]>=0 else row[2] in bag)

func preview(g,slot,el,relic=-1):
	var bag=g.relics.owned.duplicate()
	var slots=g.cards.slots.duplicate()
	if slot>=0:slots[slot]=el
	if relic>=0:bag.append(relic)
	var names=[]
	for i in LIST.size():
		var future=matches(bag,slots,i)
		if future!=on(g,i):names.append(("+" if future else "-")+LIST[i][3])
	return "  ".join(names)

func draw(g):
	var b=g.book
	var r=g.relics
	var order=[]
	for i in LIST.size():
		if on(g,i):order.append(i)
	var count=order.size()
	for i in LIST.size():
		if i not in order:order.append(i)
	Paper.page(b,"SYNERGIES","%d ACTIVE"%count,"PAGE %d / 4"%(page+1))
	for j in 6:
		var i=order[j+page*6]
		var row=LIST[i]
		var y=61+j*41
		var active=on(g,i)
		var need=g.cards.ELEMENT[row[1]] if row[1]>=0 else r.ITEMS[row[2]][1]
		r.icon(g.hud,row[0],Vector2(64,y+18),29)
		Paper.text(b,87,y+14,row[3],12,Paper.TEAL if active else Paper.RED)
		Paper.text(b,87,y+29,"ACTIVE" if active else "Missing",10,Paper.TEAL if active else Paper.MUTED)
		Paper.text(b,187,y+14,r.ITEMS[row[0]][1]+" + "+need,11,Paper.TEAL if active else Paper.INK)
		Paper.text(b,187,y+29,row[4],11,Paper.MUTED)
		b.box(46,y+37,545,1,Paper.RULE)
	Paper.keys(b,[["A / D","Page"],["Tab","Relics"],["B / Esc","Resume"]])
