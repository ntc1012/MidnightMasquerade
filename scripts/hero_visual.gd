extends RefCounted

# Male Hero by Ozzbit Games. Optional local artwork for non-commercial study.
const PATH="res://art/local_trial/male_hero.png"
const SOLDIER_IDLE=preload("res://art/cast/soldier0.png")
const SOLDIER_RUN=preload("res://art/cast/soldier1.png")
const ADVENTURER="res://art/local_trial/combat/adventurer.png"
var texture:Texture2D
var zoom=2.0
var foot=16.0
var adventurer=false
var outfits=[]
var selected=0
var cast_time=0.0
var hands:Texture2D
var bow:Texture2D
var action=false
var palm=Vector2.ZERO
var blades=preload("res://scripts/blade_poses.gd").new()

func _init():
	if ResourceLoader.exists(ADVENTURER):
		# The 385px source includes 35px of padding after seven 50px cells.
		var sheet=AtlasTexture.new()
		sheet.atlas=load(ADVENTURER)
		sheet.region=Rect2(0,0,350,592)
		outfits.append(sheet)
		var dir=ADVENTURER.get_base_dir()+"/"
		if ResourceLoader.exists(dir+"hand-combat.png"):
			hands=AtlasTexture.new()
			hands.atlas=load(dir+"hand-combat.png")
			hands.region=Rect2(0,0,350,370)
		if ResourceLoader.exists(dir+"bow.png"):bow=load(dir+"bow.png")
	if ResourceLoader.exists(PATH):outfits.append(load(PATH))

func configure(sprite):
	fighter.active=false
	sprite.modulate=Color.WHITE
	action=false
	texture=outfits[selected] if not outfits.is_empty() else null
	adventurer=texture is AtlasTexture
	zoom=2.0 if texture else 3.5
	foot=17.5 if adventurer else (16.0 if texture else 10.0)
	sprite.frame=0
	sprite.texture=texture if texture else SOLDIER_IDLE
	sprite.hframes=7 if adventurer else (10 if texture else 8)
	sprite.vframes=16 if adventurer else (8 if texture else 1)
	sprite.frame=0 if adventurer or not texture else 10
	sprite.scale=Vector2.ONE*zoom
	sprite.position.y=-foot*zoom

func switch_actor(sprite):
	if outfits.size()<2:return
	selected=(selected+1)%outfits.size()
	configure(sprite)

func credit():
	if selected==0 and fighter.sven("Idle",0):return "Sven   /   Elementals"
	if selected==0 and fighter.sheet(0,0):return "FreeKnight   /   Elementals"
	if adventurer:return "Adventurer   /   rvros"
	return "Male Hero   /   Ozzbit Games" if texture else "Soldier"

func restore(sprite):
	if not action:return
	action=false
	configure(sprite)

func display(g,row,step):
	var s=g.actor
	if adventurer and g.gear<3:
		restore(s)
		s.texture=blades.sheet(g,texture,g.gear)
		s.frame=adventurer_pose(g,row,step)
		if g.combat.guarding():s.frame=[53,48,54][g.gear]
		elif row==0 and cast_time<=0:s.frame=38+int(g.time*6)%4
		return
	if adventurer and not action and s.texture!=texture:s.texture=texture
	var shooting=g.gear==3
	var source=bow if shooting else hands
	var attack=row in [5,8,9] and not g.combat.diving
	var ready=shooting and row in [0,2,3,7] and cast_time<=0
	if not adventurer or not source or not (attack or ready):
		restore(s)
		if adventurer and g.combat.diving:s.frame=20
		elif adventurer and row==7:s.frame=26+mini(2,int(step/5))
		elif adventurer and row==6:s.frame=24
		elif adventurer and attack:s.frame=8+int(step*6/15)
		else:s.frame=pose(g,row,step)
		return
	if not action or s.texture!=source:
		action=true
		s.frame=0
		s.texture=source
		s.hframes=4 if shooting else 7
		s.vframes=4 if shooting else 10
	if shooting:
		# The string is still drawn on 6 / 12. The arrow leaves on 7 / 13.
		if g.combat.guarding():s.frame=4
		elif ready:s.frame=9 if row in [2,3] else 0
		elif g.combat.holding:s.frame=mini(6,1+int(6*g.combat.charge/g.combat.CHARGE_TIME))
		elif g.combat.aerial:s.frame=[9,10,11,12,12,13,13,14,14,14,14,14,14,14,14][step]
		elif g.combat.charged:s.frame=6 if step<5 else (7 if step<8 else 8)
		else:s.frame=[1,3,4,5,6,7,7,8,8,8,8,8,8,8,8][step]
		palm=Vector2(6,5) if ready else Vector2(10,0)
	else:
		var part=2 if g.combat.charged else g.combo
		var sequence=[[0,1,2,3],[4,5,6,7],[15,16,17,18,19,20]][part]
		var index=int(step*0.4) if step<5 else 2+int((step-5)*(sequence.size()-2)/10.0)
		s.frame=sequence[index]
		palm=Vector2([3,6,15,7,3,6,16,7,2,5,12,8,5][s.frame] if s.frame<13 else 6,3 if index!=2 else 1)

func baked(frame):
	if adventurer:return frame in range(42,59) or frame>=96 or frame in range(85,93)
	return texture!=null and frame>=60

func adventurer_pose(g,row,step):
	match row:
		6:return 59+clampi(int((1-g.hurt/0.17)*3),0,2)
		4:
			if not g.hero.is_on_floor():return 18+clampi(int((1-g.dash/0.15)*4),0,3)
			return 24+int(g.dash<0.08)
		5,8,9:
			if g.combat.diving:return 104+int(g.time*15)%2
			if g.combat.holding:return 48+int(g.combat.charge>0.23)
			# Step 5 is the damage event, regardless of attack speed.
			var part=2 if g.combat.charged else g.combo
			var start=[42,47,53][part]
			var contact=[44,50,55][part]
			var end=[46,52,58][part]
			if g.combat.aerial:
				start=[96,100,103][part]
				contact=[97,100,104][part]
				end=[99,102,105][part]
			if not g.combat.aerial and g.combat.charged and step<5:return 49
			if not g.combat.aerial and g.gear==1 and part==0 and step<5:
				return [42,42,43,43,43][step]
			if g.combat.aerial and part==1 and step<5:return 99
			if step<5:return start+int((contact-start)*step/5.0)
			return contact+int((end-contact+1)*(step-5)/10.0)
	if cast_time>0:return 85+clampi(int((0.32-cast_time)*24),0,7)
	match row:
		1:return 8+int(g.stride*6)%6
		2,3:
			if g.hero.velocity.y>=0:return 22+int(g.time*10)%2
			if row==3:return 18+clampi(int((g.hero.velocity.y+285)/72),0,3)
			return 14+clampi(int((g.hero.velocity.y+313)/77),0,3)
		7:
			var step_down=clampi(int((1-g.landed/0.13)*3),0,2)
			return 106+step_down if g.combat.dive_recovery>0 else 26+step_down
	return int(g.time*7)%4

func soldier(sprite,moving,cycle):
	var sheet=SOLDIER_RUN if moving else SOLDIER_IDLE
	if sprite.texture!=sheet:
		sprite.frame=0
		sprite.texture=sheet
		sprite.hframes=int(sheet.get_width()/100)
	return int(cycle*sprite.hframes)%sprite.hframes

func pose(g,row,step):
	if adventurer:return adventurer_pose(g,row,step)
	var clock=g.time
	if not texture:return soldier(g.actor,row!=0,g.stride if row==1 else clock)
	match row:
		1:return 30+int(g.stride*10)%10
		2,3:
			if g.hero.velocity.y>=0:return 50+int(clock*12)%3
			return 40+clampi(int((g.hero.velocity.y+350)/58),0,5)
		4:return 30+int(clock*28)%10
		5,8,9:
			if g.combat.diving:return 51
			if g.combat.holding:return 40
			# The free sheet has one baked sword arc. Other gear uses
			# the game's separate overlay so it never shows two weapons.
			if g.family()!=0 or g.stage.has_steel():return 30+int(step*9/14)
			if step<5:return 40
			return [60,61,61,62,70,70,71,71,72,73][step-5]
		6,7:return 40
	return 10+int(clock*8)%10

func anchors(frame):
	if action:return Vector4(0,-7,palm.x,palm.y)
	if adventurer:
		if frame in [24,25,26,27,28]:return Vector4(4,6,3,10)
		if frame>=8 and frame<=13:return Vector4(4,-6,4,3)
		return Vector4(0,-7,4,4)
	if not texture:return Vector4(1,-5,3,1)
	# Face and hand, relative to the center of the 128 px cell.
	var i=frame%10
	match int(frame/10):
		3:return Vector4([9,7,7,9,8,8,7,7,8,8][i],-11,6,2)
		4:return Vector4([4,-1,0,1,1,1][i],[-9,-21,-21,-20,-17,-17][i],4,0)
		5:return Vector4(1,-14,5,0)
		6:return Vector4([11,11,8][i],[-7,-7,-6][i],12,5)
		7:return Vector4([8,4,2,2][i],[-7,-10,-13,-13][i],8,4)
	return Vector4(2,-13,4,1)

var fighter=preload("res://scripts/weapon_actor.gd").new()

func render(g,row,step):
	if selected==0 and fighter.pose(g,row,step):return true
	if fighter.active:configure(g.actor)
	if row!=-1:display(g,row,step)
	return false
