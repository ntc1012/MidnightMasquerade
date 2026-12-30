extends RefCounted

const RETURN=[5,10,2,3,3]
var orange=0
var until=0.0

func available(g):
	var decay=clampf(until+1.0-g.time,0,1)
	return maxi(0,mini(g.relics.max_hp()-g.hp,floori(orange*decay)))

func wound(g,amount,eligible):
	g.hp=maxi(0,g.hp-amount)
	orange=mini(int(g.relics.max_hp()/4),roundi(0.6*amount)) if eligible and g.hp>0 else 0
	until=g.time+2

func repay(g,token,counter):
	if token.has("paid"):return
	token.paid=true
	var credit=available(g)
	if credit<=0:return
	var heal=credit if counter or g.legend.active==9 else mini(credit,RETURN[g.gear])
	g.hp+=heal
	g.archive.rallied+=heal
	g.relics.advance(g,g.relics.BLOOD,heal)
	# Keep the original deadline when hitting during decay.
	orange=maxi(0,orange-ceili(heal/maxf(0.001,clampf(until+1-g.time,0,1))))
	g.technique.flash(g,"ring",g.hero.position-Vector2(0,24),48)

func strength(m):
	if m.boss:return 25
	if m.mini:return 21
	return 16 if m.elite else 10

func meal(g):
	return roundi(g.relics.max_hp()*(0.2 if g.ascent.rank>=4 else 0.3))

func bar(g,x,y,width,height):
	var cap=g.relics.max_hp()
	var red=roundi(float(width)*g.hp/cap)
	var potential=roundi(float(width)*(g.hp+available(g))/cap)
	g.rect(x,y,width,height,"462131")
	g.rect(x,y,potential,height,"ff943c")
	g.rect(x,y,red,height,"d92a49")
	g.rect(x,y,red,2,"ff997c")
	g.rect(x,y+height-2,red,2,"8d153b")
