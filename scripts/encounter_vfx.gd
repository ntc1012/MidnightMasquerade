extends RefCounted

enum { ENTRY, ELITE, ARRIVAL, HIT, ARMOR, FALL, SOUL, FINALE,
	HASTE, IRON, ECHO, CROWN, AREA, LINE, CONE, SUPPORT,
	JAB, RUSH, SHOT, MEND, WARD, ROAR, RAGE, WARNING,
	PILLAR, VOLLEY, FIRE, ICE, SHOCK, POISON, STUN, CURSE,
	GOLD, XP, LEVEL, TREASURE, PICKUP, SHATTER, VEIL, POWER }
const LIMIT=24
var budget=LIMIT
var atlas:Texture2D
var live=[]
var clock=0.0
var enabled=false

func setup(path,rows):
	if ResourceLoader.exists(path):
		var tex=load(path)
		if tex is Texture2D and tex.get_size()==Vector2(960,96*rows):atlas=tex

func reset(on):
	enabled=on and atlas!=null
	live.clear()

func emit(row,at,width,span=0.32):
	if not enabled:return
	if budget==8 and row in [HIT,ENTRY]:return
	if live.size()>=budget:
		var index=live.find_custom(func(c):return c.row in [HIT,FALL,GOLD,XP,ENTRY])
		if index<0 and row in [HIT,FALL,GOLD,XP,ENTRY]:return
		live.remove_at(maxi(0,index))
	live.append({"row":row,"at":at,"width":width,"start":clock,"span":span})

func tick(dt):
	clock+=dt
	for i in range(live.size()-1,-1,-1):
		if clock-live[i].start>=live[i].span:live.remove_at(i)

func death(m):
	var at=m.a.position
	if m.boss:
		emit(FINALE,at,230,0.84)
		emit(SHATTER,at,146,0.52)
		return
	emit(SOUL if m.elite else FALL,at,110 if m.elite else 78,0.4)
	emit(GOLD,at,34,0.46)
	emit(XP,at,29,0.55)

func frame(c,row,at,size,t,alpha=1.0):
	var src=Rect2(clampi(int(t*10),0,9)*96,row*96,96,96)
	c.draw_texture_rect_region(atlas,Rect2((at-size/2).round(),size),src,Color(1,1,1,alpha))

func draw_clips(g):
	for clip in live:
		var t=(clock-clip.start)/clip.span
		var pos=clip.at
		if clip.row in [GOLD,XP]:
			pos=pos.lerp(g.hero.position-Vector2(0,30),t*t)
			pos.y-=sin(PI*t)*(53 if clip.row==XP else 26)
			g.draw_circle(pos,3,Color("ffcf54" if clip.row==GOLD else "71efff"))
		if absf(pos.x-g.cam.position.x)>540:continue
		frame(g,clip.row,pos,Vector2.ONE*clip.width,t,1-smoothstep(0.75,1.0,t))

func draw(g):
	if not enabled:return
	draw_clips(g)
	for m in g.mobs:
		var at=m.a.position
		if absf(at.x-g.cam.position.x)>520 and m.state!=1:continue
		var loop=pingpong(g.time*1.55+m.home,1.0)
		if m.elite:
			var aura=CROWN if m.mini else HASTE+maxi(m.trait,0)%3
			frame(g,aura,at+Vector2(0,15),Vector2(83,57),loop,0.55)
		if m.boss and m.immune>0:frame(g,VEIL,at,Vector2.ONE*118,loop,0.6)
		if m.state==1:
			var t=clampf(1-m.wait/m.get("wind",0.92),0,1)
			if m.boss:
				if m.get("reprise",false):continue
				if m.beat%2:
					for offset in ([0] if m.hp>80 else [-86,0,86]):
						frame(g,WARNING,Vector2(m.target+offset,250),Vector2(60,78),t)
				else:
					frame(g,POWER,at,Vector2.ONE*105,t)
					var aim=(g.hero.position-Vector2(0,26)-at).normalized()
					var phase=1 if m.hp>80 else (2 if m.hp>40 else 3)
					for j in range(-phase,phase+1):
						g.draw_line(at,at+aim.rotated(j*0.34)*(32+62*t),Color(1,0.44,0.25,0.85),2)
			elif m.pattern in ["mend","ward"]:frame(g,SUPPORT,at,Vector2.ONE*74,t)
			elif m.pattern in g.enemies.RUNS:frame(g,LINE,at+Vector2(m.dir*24,8),Vector2(65,32),t)
			elif m.pattern in g.enemies.SHOTS:frame(g,CONE,at+m.aim*19,Vector2.ONE*55,t)
			else:
				for box in m.get("zones",[]):frame(g,AREA,box.get_center(),box.size,t,0.65)
		var cc=m.get("cc","")
		if cc=="freeze":frame(g,ICE,at,Vector2.ONE*83,loop)
		elif cc=="stun":frame(g,STUN,at-Vector2(0,36),Vector2(45,22),loop)
		elif m.get("venom",0)>0:frame(g,POISON,at+Vector2(0,22),Vector2(45,32),loop)
		else:
			for el in [0,2,4]:
				if g.reactions.live(g,m,el):
					frame(g,{0:FIRE,2:SHOCK,4:CURSE}[el],at+Vector2(0,12),Vector2.ONE*47,loop,0.65)
					break
