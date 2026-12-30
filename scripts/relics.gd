extends RefCounted

const SHEET=preload("res://art/relics.png")
const LIMIT=4
const CHEST=Vector2(286,288)
enum { BLOOD, HOURGLASS, TWIN, GLASS, GREED, BOOTS, HAMMER, FANG, FEATHER, LENS, RING, LANTERN, HORN, LYRE, SPARK, SCROLL, FLASK, PEARL, MIRROR, CANDLE }
# Atlas cell, title, effect, condition or cost.
enum {TEA=20, PHOENIX, THUNDER, FROZEN, PACT, ECLIPSE, COAL, ICE, COIL, GALE, SHADE, SUN, VENOM, SHELL, TAX, INK, BELL, SHARD, PURSE, FUSE, CHIME, REWIND, HORIZON, WICK}
const RARITY=["Common","Rare","Epic","Legendary"]
const COLORS=["bde4d7","82c5ff","d7a2ff","ffd275"]
const RANK=[1,1,2,1,0,0,1,1,0,1,1,0,1,2,0,0,1,0,2,2,1,3,3,2,3,3,0,1,1,1,1,1,0,1,2,2,0,1,0,2,2,2,2,3]
const CURSED=[BLOOD,GREED,PACT,TAX,INK,HORIZON,WICK]
var tea_open=false
var phoenix_used=false
var spark_rng=RandomNumberGenerator.new()
var fraction=0.0
var sun_ready=true
var freeze_ready=0.0
var ITEMS=[
	[16,"Blood Contract","+1 weapon damage","Lose 15 maximum HP"],
	[175,"Broken Hourglass","Cut K cooldown by 2s","On a perfect dodge"],
	[206,"Twin Core","25% to echo 40% damage","Reaction hits only"],
	[133,"Glass Crown","+1 weapon damage","While at full HP"],
	[199,"Greedy Coin","+2 coins per kill","Shop prices rise by 25%"],
	[130,"Swift Boots","20% faster movement","While running"],
	[164,"Iron Mallet","Strip 1 extra guard","Heavy weapon hits"],
	[281,"Wolf Claw","+2 weapon damage","At or below 25% HP"],
	[282,"Sky Feather","+1 weapon damage","While airborne"],
	[168,"Hunter Lens","+1 weapon damage","Against elites and bosses"],
	[132,"Ring of Ruin","+3 damage","Fully charged strikes"],
	[169,"Night Lantern","Start with 25 extra energy","Each combat room"],
	[184,"War Horn","+2 weapon damage","First 3s of each fight"],
	[179,"Silver Lyre","Gain 12 energy","Whenever a reaction fires"],
	[288,"Ember Orb","Gain 10 energy","On each kill"],
	[218,"Star Scroll","+2 damage","Active skill K"],
	[144,"Crimson Flask","Restore 10 HP","After every 5 kills"],
	[135,"Prayer Beads","Stay invincible 0.5s longer","After taking damage"],
	[177,"Moon Mirror","Survive a lethal hit at 1 HP","Once per run"],
	[171,"Last Candle","Refund 20 energy","After casting ultimate U"],
	[183,"Tea Tin","+15 energy","On a successful parry"],
	[136,"Phoenix Feather","Revive and burst for 8","Once per night"],
	[8,"Thunder Heart","Chain 4 shock damage","Parry / up to 3 foes"],
	[4,"Frozen Crown","35% chance to freeze","Critical hit / 2.5s lock"],
	[219,"Blood Pact","+40% direct damage","Lose 30 maximum HP"],
	[346,"Twin Eclipse","+3 dark phase damage","With Shadow and Holy"],
	[66,"Hot Coal","+1 Ember damage","Direct hits"],
	[347,"Ice Chisel","+3 vs frozen targets","Before shatter"],
	[270,"Copper Coil","+4 energy per Storm hit","Direct hits"],
	[126,"Gale Ribbon","Cut dash lock by 0.2s","On Wind hits"],
	[87,"Shade Needle","+2 Shadow damage","Target below half HP"],
	[345,"Sun Seal","Gain 1 shield","First Holy hit per room"],
	[1,"Venom Fang","+1 poison tick damage","At least 2 stacks"],
	[190,"Tidal Shell","Cut K cooldown by 0.3s","On Tide hits"],
	[202,"Tax Collector","+2 weapon damage","Lose 2 coins per kill"],
	[215,"Forbidden Ink","+4 K damage","K cooldown +1s"],
	[57,"Brass Bell","+1 coin per kill","All foes"],
	[276,"Glass Shard","+2 damage on crit","Weapon hits"],
	[203,"Velvet Purse","Shop costs 20% less","Rounded up"],
	[172,"Short Fuse","+5 ultimate damage","All elements"],
	[178,"Echo Chime","K repeats at half power","After 0.36 seconds"],
	[176,"Dawn Clock","U resets K and dash","All elements"],
	[180,"Dark Horizon","K hits the entire room","K cooldown +2s"],
	[182,"Blood Wick","U costs 70 energy","Lose 15 maximum HP"]
]
var owned=[]
var offers=[]
var rng=RandomNumberGenerator.new()
var echo_rng=RandomNumberGenerator.new()
var mirror_used=false
var kills=0
var horn_end=0.0
var opening=-1.0
var echoes=[]

var debt=0
func ult_cost():return 70 if WICK in owned else 100
func skill_time():return 4.0+int(INK in owned)+2*int(HORIZON in owned)
var growth=0
var penalty=0
func max_hp():return clampi(100+growth-penalty-15*(int(WICK in owned)+int(BLOOD in owned)+debt+2*int(PACT in owned)),15,200)
func cost(price):return ceili(price*(1.25 if GREED in owned else 1.0)*(0.8 if PURSE in owned else 1.0))
func income(base):return base+2*int(GREED in owned)+int(BELL in owned)-2*int(TAX in owned)

func eligible(id):
	return id not in owned and (id!=TEA or tea_open) and (id not in [PACT,BLOOD,WICK] or max_hp()>=(45 if id==PACT else 30))

func roll(minimum=0):
	offers.clear()
	var pool=[]
	for id in ITEMS.size():
		if eligible(id) and RANK[id]>=minimum:pool.append(id)
	for i in mini(3,pool.size()):
		var weights=PackedFloat32Array()
		for id in pool:weights.append([10,6,3,1][RANK[id]])
		offers.append(pool.pop_at(rng.rand_weighted(weights)))

func take(g,index):
	if index<0 or index>=offers.size() or owned.size()>=LIMIT:return false
	var id=offers[index]
	if not eligible(id):return false
	offers.clear()
	owned.append(id)
	if RANK[id]>=2:g.accent("legend","win",-12)
	g.hp=mini(g.hp,max_hp())
	g.play("swap")
	return true

func enter(g,kind):
	opening=-1
	sun_ready=true
	echoes.clear()
	horn_end=g.time+3
	if kind not in ["shop","event","vault","treasure"] and LANTERN in owned:g.cards.gain(40 if g.bonds.on(g,g.bonds.RIPPLE) else 25)

func weapon(g,charged):
	var extra=2*int(TAX in owned)+int(BLOOD in owned)+int(GLASS in owned and g.hp==max_hp())
	if FANG in owned and g.hp*4<=max_hp():extra+=2
	if FEATHER in owned and not g.hero.is_on_floor():extra+=1
	if RING in owned and charged:extra+=3
	if HORN in owned and g.time<horn_end:extra+=2
	return extra

func kill(g):
	if SPARK in owned:g.cards.gain(15 if g.bonds.on(g,g.bonds.KINDLE) else 10)
	if FLASK in owned:
		kills+=1
		if kills%(4 if g.bonds.on(g,g.bonds.HARVEST) else 5)==0 and g.hp<max_hp():
			g.hp=mini(max_hp(),g.hp+10)
			g.effect("healing-wave",g.hero.position,1,2)

func echo(g,m,damage):
	if TWIN not in owned or damage<=0 or echo_rng.randf()>=0.25:return
	echoes.append({"at":g.time+0.22,"target":m.a.get_instance_id(),"power":maxi(1,roundi(damage*0.4))})

func direct(g,m,el,power,crit,slot):
	if crit and SHARD in owned:power+=2
	if crit and m.hp*2<m.maxhp and g.bonds.on(g,g.bonds.AMBUSH):power+=2
	if crit and g.hp==max_hp() and g.bonds.on(g,g.bonds.REPRISAL):power+=2
	if crit and FROZEN in owned and g.time>=freeze_ready and spark_rng.randf()<0.35:
		g.reactions.control.apply(g,m,"freeze",0.32)
		freeze_ready=g.time+2.5
	if slot==2 and INK in owned:power+=4
	if slot==3 and FUSE in owned:power+=5
	if ICE in owned and m.get("cc","")=="freeze":power+=3
	if el==0 and COAL in owned:power+=1
	if el==2 and COIL in owned:g.cards.gain(4)
	if el==3 and GALE in owned:g.lock=maxf(0,g.lock-0.2)
	if el==4 and SHADE in owned and m.hp*2<m.maxhp:power+=2
	if el==5 and SUN in owned and sun_ready:
		sun_ready=false
		g.cards.shields=mini(2,g.cards.shields+1)
	if el==7 and SHELL in owned:g.skill_cd=maxf(0,g.skill_cd-0.3)
	if PACT in owned:
		fraction+=power*0.4
		var extra=floori(fraction+0.00001)
		power+=extra
		fraction-=extra
	return power

func burst(g,el):
	var count=0
	var origin=g.hero.position-Vector2(0,30)
	var targets=g.mobs.duplicate()
	targets.sort_custom(func(a,b):return origin.distance_squared_to(a.a.position)<origin.distance_squared_to(b.a.position))
	for m in targets:
		if m not in g.mobs or m.hp<=0 or origin.distance_to(m.a.position)>205:continue
		if g.vfx.magic.enabled:g.vfx.magic.contact(g,2,el,m.a.position)
		else:g.effect("lightning-explosion" if el==2 else "fire-nova",m.a.position)
		g.harm(m,4 if el==2 else 8,0,false,false,false,{"element":el,"dot":true,"relic":true})
		count+=1
		if g.ended or (el==2 and count>=3):break

func near(g):
	return g.hero.position.distance_to(CHEST)<70

func open(g):
	if opening>=0 or not near(g):return
	opening=0
	g.accent("treasure","swap",-11)
	g.hero.velocity=Vector2.ZERO
	if g.vfx.foes.enabled:g.vfx.foes.emit(g.vfx.foes.TREASURE,CHEST-Vector2(0,58),158,0.65)
	else:g.effect("holy-nova",CHEST-Vector2(0,32),1.1,1.4)

func tick(g,dt):
	if opening>=0 and g.book.node().kind=="treasure":
		opening+=dt
		if opening>=0.65 and not g.book.cleared:
			g.book.cleared=true
			g.book.relic_due=true
			g.book.gain(20)
			if g.book.pending==0:g.book.finish_room()
			return
	for hit in echoes.duplicate():
		if g.time<hit.at:continue
		echoes.erase(hit)
		for m in g.mobs:
			if m.a.get_instance_id()!=hit.target:continue
			if hit.has("element"):g.effect(g.cards.CLIPS[2][hit.element],m.a.position,1.0,2)
			else:g.effect("shadow-claw",m.a.position,0.85,2)
			g.harm(m,hit.power,0,false,false,false,{"reaction_guard":0,"echo":true,"element":hit.get("element",-1)})
			break
		if g.ended or g.book.panel!="":return

func icon(canvas,id,p,size):
	var tile=ITEMS[id][0] if id>=0 else 187
	var src=Vector2(tile%16,int(tile/16))*32
	canvas.draw_texture_rect_region(SHEET,Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size),Rect2(src,Vector2(32,32)))

func chest(g):
	var t=clampf(opening*3,0,1)
	var p=CHEST-Vector2(0,28)
	var burst=preload("res://scripts/night_art.gd").asset("reward")
	if burst and opening>=0 and opening<0.65:g.draw_texture_rect_region(burst,Rect2(p-Vector2.ONE*96,Vector2.ONE*192),Rect2(int(opening*21)*128,0,128,128))
	if g.vfx.foes.enabled and opening<0:g.vfx.foes.frame(g,g.vfx.foes.GOLD,p-Vector2(0,21),Vector2.ONE*107,pingpong(g.time,1.0),0.85)
	for i in 4:g.draw_circle(p,74-i*13,Color(1,0.67,0.14,0.045+t*0.04))
	g.draw_set_transform(p,0,Vector2(1,1+0.08*sin(g.time*4)*(1-t)))
	g.draw_texture_rect_region(SHEET,Rect2(-32,-4,64,36),Rect2(352,366,32,18))
	g.draw_set_transform(p+Vector2(-32,-4),-t*0.92)
	g.draw_texture_rect_region(SHEET,Rect2(0,-28,64,28),Rect2(352,352,32,14))
	g.draw_set_transform(Vector2.ZERO)
	for i in 13:
		var a=fposmod(g.time*0.6+i*0.31,1)
		var pos=p+Vector2(sin(i*3.4+a)*34,18-a*(68+45*t))
		g.draw_circle(pos,1+i%2,Color(1,0.86,0.45,sin(a*PI)))
	if opening<0:g.world_text(p-Vector2(43,49),"E   OPEN" if near(g) else "TREASURE",12,Color("ffd58a"))
