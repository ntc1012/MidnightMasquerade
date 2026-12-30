extends RefCounted
const Art=preload("res://scripts/night_art.gd")
const NAMES=["knight_Idle","fire","wind","leaf","earth"]
const SIZE=[Vector2(120,80),Vector2(288,128)]
const FOOT=[40,63,63,63,57]
const ZOOM=[1.6,1.4,1.65,1.4,1.8]
const IDLE=[10,8,8,12,6]
# Row, first frame, damage frame, last frame. The longer strips include earlier swings.
const STRIKES=[
	[["AttackNoMovement",0,2,3],["Attack2NoMovement",0,3,5],["AttackComboNoMovement",4,7,9],["AttackNoMovement",0,2,3]],
	[[7,0,4,10],[8,7,12,18],[9,17,22,27],[5,0,3,7]],
	[[6,0,1,7],[7,5,8,15],[8,12,17,25],[4,0,2,6]],
	[[10,0,5,9],[11,0,8,14],[12,0,8,11],[7,0,6,9]],
	[[5,0,2,5],[6,4,7,11],[7,10,16,22],[4,0,3,6]]]
# Run, rise, fall, dodge, guard, hurt, death, cast
const CLIPS=[
	[["Run",10],["Jump",3],["Fall",3],["Roll",12],["Crouch",1],["Hit",1],["DeathNoMovement",10],["Attack2NoMovement",6]],
	[[1,8],[2,3],[3,3],[6,8],[11,10],[12,6],[13,13],[10,18]],
	[[1,8],[2,3],[3,3],[5,6],[10,8],[11,6],[12,19],[9,28]],
	[[1,10],[3,3],[5,3],[8,8],[14,19],[15,6],[16,19],[13,17]],
	[[1,8],[2,3],[3,3],[10,6],[11,13],[12,6],[13,17],[8,25]]]
var active=false

static func sheet(w,row):
	return Art.asset("knight_"+str(row) if w==0 and row is String else NAMES[w])

static func sven(clip,index):
	return Art.asset("HeroKnight_%s_%d"%[clip,index])

static func preview(canvas,w,pos):
	if w==0:
		var knight=sven("Idle",int(Time.get_ticks_msec()/120)%8)
		if knight:
			canvas.draw_texture_rect(knight,Rect2(pos-Vector2(60,36),Vector2(120,66)),false)
			return true
	var tex=sheet(w,0)
	if not tex:return false
	var size=SIZE[int(w!=0)]
	var frame=int(Time.get_ticks_msec()/115)%IDLE[w]
	var origin=pos+Vector2(0,26-FOOT[w]*1.25)
	canvas.draw_texture_rect_region(tex,Rect2((origin-size*0.625).round(),size*1.25),Rect2(Vector2(frame*size.x,0),size))
	return true

func knight_pose(g,row,step):
	var clip="Idle"
	var index=int(g.time*8)%8
	if row==-1:
		clip="DeathNoBlood"
		index=mini(9,int(g.combat.death*10))
	elif row in [6,4]:
		clip="Hurt" if row==6 else "Roll"
		index=int(step*(3 if row==6 else 9)/15)
	elif g.combat.guarding():
		clip="Block"
		index=3
	elif row in [5,8,9] or g.visual.cast_time>0:
		var part=2 if g.combat.charged or g.combat.holding or g.combat.diving else clampi(g.combo,0,2)
		clip="Attack"+str(part+1)
		index=int(step*2/5) if step<5 else 2+int((step-5)*(6 if part==2 else 4)/10)
	elif row==1:
		clip="Run"
		index=int(g.stride*10)%10
	elif row in [2,3]:
		var rising=g.hero.velocity.y<0
		clip="Jump" if rising else "Fall"
		index=mini(2 if rising else 3,int(absf(g.hero.velocity.y)/120))
	var tex=sven(clip,index)
	if not tex:return false
	g.actor.frame=0
	g.actor.hframes=1
	g.actor.vframes=1
	g.actor.texture=tex
	g.actor.modulate=Color.WHITE
	g.visual.foot=25.5
	g.visual.zoom=1.6
	active=true
	return true

func pose(g,row,step):
	if g.gear==0 and knight_pose(g,row,step):return true
	var w=g.gear
	var strip=0
	var index=int(g.time*8)%IDLE[w]
	var clip=-1
	var phase=step/15.0
	if row==-1:
		clip=6
		phase=g.combat.death
	elif row==6:clip=5
	elif row==4:clip=3
	elif g.combat.guarding():
		clip=4
		phase=0.45
	elif row in [5,8,9]:
		var part=3 if g.combat.aerial or g.combat.diving else (2 if g.combat.charged or g.combat.holding else g.combo)
		var seq=STRIKES[w][part]
		strip=seq[0]
		if step<5:index=seq[1]+int((seq[2]-seq[1])*step/5.0)
		else:index=seq[2]+int((seq[3]-seq[2]+1)*(step-5)/10.0)
	elif g.visual.cast_time>0:
		clip=7
		phase=1-g.visual.cast_time/0.32
	elif row==1:
		clip=0
		phase=fposmod(g.stride,1)
	elif row in [2,3]:
		clip=1 if g.hero.velocity.y<0 else 2
		phase=absf(g.hero.velocity.y)/320.0
	if clip>=0:
		var seq=CLIPS[w][clip]
		strip=seq[0]
		index=clampi(int(phase*seq[1]),0,seq[1]-1)
	if w==2 and clip==7:index+=int(index>=7)+int(index>=25)
	var tex=sheet(w,strip)
	if not tex:return false
	var a=g.actor
	if a.texture!=tex:
		a.frame=0
		a.texture=tex
		var size=SIZE[int(w!=0)]
		a.hframes=int(tex.get_width()/size.x)
		a.vframes=int(tex.get_height()/size.y)
	a.frame=index+(0 if w==0 else strip*a.hframes)
	g.visual.zoom=ZOOM[w]
	g.visual.foot=FOOT[w]
	a.modulate=Color(1.4,1.4,1.4) if w==0 else Color.WHITE
	active=true
	return true
