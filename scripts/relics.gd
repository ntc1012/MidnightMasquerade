extends RefCounted

const SHEET=preload("res://art/relics.png")
const LIMIT=4
const CHEST=Vector2(286,288)
enum { BLOOD, HOURGLASS, TWIN, GLASS, GREED, BOOTS, HAMMER, FANG, FEATHER, LENS, RING, LANTERN, HORN, LYRE, SPARK, SCROLL, FLASK, PEARL, MIRROR, CANDLE }
# Atlas cell, title, effect, condition or cost.
const TEA=20
var ITEMS=[
	[16,"Blood Contract","+1 weapon damage","Lose 1 maximum HP"],
	[175,"Broken Hourglass","Cut K cooldown by 2s","On a perfect dodge"],
	[206,"Twin Core","25% to echo 40% damage","Reaction hits only"],
	[133,"Glass Crown","+1 weapon damage","While at full HP"],
	[199,"Greedy Coin","+2 coins per kill","Shop prices rise by 25%"],
	[130,"Swift Boots","20% faster movement","While running"],
	[164,"Iron Mallet","Strip 1 extra guard","Heavy weapon hits"],
	[281,"Wolf Claw","+2 weapon damage","While at 2 HP or less"],
	[282,"Sky Feather","+1 weapon damage","While airborne"],
	[168,"Hunter Lens","+1 weapon damage","Against elites and bosses"],
	[132,"Ring of Ruin","+3 damage","Fully charged strikes"],
	[169,"Night Lantern","Start with 25 extra energy","Each combat room"],
	[184,"War Horn","+2 weapon damage","First 3s of each fight"],
	[179,"Silver Lyre","Gain 12 energy","Whenever a reaction fires"],
	[288,"Ember Orb","Gain 10 energy","On each kill"],
	[218,"Star Scroll","+2 damage","Active skill K"],
	[144,"Crimson Flask","Restore 1 HP","After every 5 kills"],
	[135,"Prayer Beads","Stay invincible 0.5s longer","After taking damage"],
	[177,"Moon Mirror","Survive a lethal hit at 1 HP","Once per run"],
	[171,"Last Candle","Refund 20 energy","After casting ultimate U"]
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
func max_hp():return (5 if BLOOD in owned else 6)-debt
func cost(price):return ceili(price*1.25) if GREED in owned else price
func income(base):return base+2 if GREED in owned else base

func roll():
	offers.clear()
	var pool=[]
	for id in ITEMS.size():
		if id not in owned:pool.append(id)
	for i in 3:offers.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))

func take(g,index):
	if index<0 or index>=offers.size() or owned.size()>=LIMIT:return false
	var id=offers[index]
	offers.clear()
	owned.append(id)
	g.hp=mini(g.hp,max_hp())
	g.play("swap")
	return true

func enter(g,kind):
	opening=-1
	echoes.clear()
	horn_end=g.time+3
	if kind not in ["shop","treasure"] and LANTERN in owned:g.cards.gain(25)

func weapon(g,charged):
	var extra=int(BLOOD in owned)+int(GLASS in owned and g.hp==max_hp())
	if FANG in owned and g.hp<=2:extra+=2
	if FEATHER in owned and not g.hero.is_on_floor():extra+=1
	if RING in owned and charged:extra+=3
	if HORN in owned and g.time<horn_end:extra+=2
	return extra

func kill(g):
	if SPARK in owned:g.cards.gain(10)
	if FLASK in owned:
		kills+=1
		if kills%5==0 and g.hp<max_hp():
			g.hp+=1
			g.effect("healing-wave",g.hero.position,1,2)

func echo(g,m,damage):
	if TWIN not in owned or damage<=0 or echo_rng.randf()>=0.25:return
	echoes.append({"at":g.time+0.22,"target":m.a.get_instance_id(),"power":maxi(1,roundi(damage*0.4))})

func near(g):
	return g.hero.position.distance_to(CHEST)<70

func open(g):
	if opening>=0 or not near(g):return
	opening=0
	g.play("swap")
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
			g.effect("shadow-claw",m.a.position,0.85,2)
			g.harm(m,hit.power,0,false,false,false,{"reaction_guard":0,"echo":true})
			break
		if g.ended or g.book.panel!="":return

func icon(canvas,id,p,size):
	var tile=ITEMS[id][0] if id>=0 else 187
	var src=Vector2(tile%16,int(tile/16))*32
	canvas.draw_texture_rect_region(SHEET,Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size),Rect2(src,Vector2(32,32)))

func chest(g):
	var t=clampf(opening*3,0,1)
	var p=CHEST-Vector2(0,28)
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
