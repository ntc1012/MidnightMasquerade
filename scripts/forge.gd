extends RefCounted
const NAMES=["Vampiric","Berserker","Phantom","Thunderborn","Executioner","Volatile","Frostbite","Echo","Bloodlust","Duelist","Juggernaut","Predator","Momentum","Soulbound","Overcharge","Venomous","Reaper","Celestial","Gambler","Glass Edge"]
const INFO=["Heal 3 per 40 damage","Faster under half HP","Dash leaves a striking echo","Lightning every fifth hit","Finish weak common foes","Kills explode once","Slow on hit","Repeat half a finisher","Kills extend Rally","Counter +5","Heavy guard +2","First strike +3","Moving strike +2","Kill +6 energy","Charged +4","Crit applies poison","Kill refunds 1s on skill","Ultimate grants a shield","25% +6, otherwise -1","+3 damage, -15 max HP"]
var slots=[-1,-1]
var locked=[false,false]
var rng=RandomNumberGenerator.new()
var hits=0
var blood=0
var queue=[]
var back="route"
var flash=0
var note=""

func roll(g,i):
	var cost=0 if slots==[-1,-1] else (12 if slots[i]<0 else 8)
	if locked[i] or g.book.purse<cost:
		note="Slot locked" if locked[i] else "Need %d coins"%cost
		return
	g.book.purse-=cost
	var id=rng.randi_range(0,19)
	while id in slots:id=rng.randi_range(0,19)
	slots[i]=id
	sync(g)
	flash=Time.get_ticks_msec()
	note=NAMES[id]
	g.accent("legend","swap",-15)

func sync(g):
	g.relics.penalty=15 if 19 in slots else 0
	g.hp=mini(g.hp,g.relics.max_hp())

func key(g,k):
	if k in [KEY_ESCAPE,KEY_F]:g.book.panel=back
	elif k in [KEY_1,KEY_2]:roll(g,k-KEY_1)
	elif k in [KEY_Q,KEY_W]:
		var i=int(k==KEY_W)
		if slots[i]>=0:locked[i]=not locked[i]

func draw(ui,g):
	ui.backdrop("Night forge","%d COINS    /    FIRST FREE    /    SECOND 12    /    REROLL 8"%g.book.purse)
	for i in 2:
		var x=55+i*270
		var id=slots[i]
		ui.center(x,140,260,str(i+1)+"   "+(NAMES[id] if id>=0 else "Empty"),16,"ffd184")
		if id>=0:ui.center(x,172,260,INFO[id],12)
		ui.center(x,208,260,["Q","W"][i]+("   Locked" if locked[i] else "   Lock"),12,"83ebd6")
	var tex=preload("res://scripts/night_art.gd").asset("temper")
	var frame=int((Time.get_ticks_msec()-flash)/55)
	if tex and frame<7:g.hud.draw_texture_rect_region(tex,Rect2(272,204,96,96),Rect2(128*frame,0,128,128))
	ui.center(0,273,640,note,12,"ffd184")
	ui.center(0,319,640,"1 / 2   Temper slot       Q / W   Toggle lock       Esc   Return")

func schedule(g,m,power,el,delay=0.12):
	if queue.size()<24:queue.append([g.time+delay,m,power,el])

func area(g,point,exclude,power,el,radius=130):
	var left=3
	for m in g.mobs:
		if m==exclude or m.a.position.distance_to(point)>radius:continue
		schedule(g,m,power,el)
		left-=1
		if left==0:break

func step(g):
	for row in queue.duplicate():
		if row[0]>g.time:continue
		queue.erase(row)
		var m=row[1]
		if m not in g.mobs:continue
		g.effect(g.cards.CLIPS[2][row[3]],m.a.position,0.7,1.5)
		g.harm(m,row[2],0,false,false,false,{"dot":true,"affix":true,"element":row[3]})
		if g.ended or g.book.panel!="":return

func strike(g,m,power,crit,source):
	hits+=1
	if 3 in slots and hits%5==0:schedule(g,m,6,2)
	if 4 in slots and not m.boss and not m.mini and m.hp*100<=15*m.maxhp:power=maxi(power,m.hp)
	if 6 in slots and not m.boss:m.slow_until=maxf(m.get("slow_until",0),g.time+0.65)
	if 7 in slots and g.combo==2:schedule(g,m,ceili(power*0.5),4,0.22)
	if 9 in slots and source.get("counter",g.combat.counter):power+=5
	if 11 in slots and m.hp==m.maxhp:power+=3
	if 12 in slots and absf(g.hero.velocity.x)>90:power+=2
	if 14 in slots and source.get("charged",false):power+=4
	if 15 in slots and crit:g.reactions.poison(g,m)
	if 18 in slots:power+=6 if rng.randf()<0.25 else -1
	if 19 in slots:power+=3
	return maxi(0,power)

func drain(g,damage):
	if 0 not in slots:return
	blood+=damage
	g.hp=mini(g.relics.max_hp(),g.hp+3*int(blood/40))
	blood%=40

func kill(g,m,source):
	if 5 in slots and not source.get("affix",false):area(g,m.a.position,m,4,0)
	if 8 in slots and g.life.available(g)>0:g.life.until=minf(g.time+2.5,g.life.until+0.6)
	if 13 in slots:g.cards.gain(6)
	if 16 in slots:g.skill_cd=maxf(0,g.skill_cd-1)
