extends RefCounted

# Male Hero by Ozzbit Games. Optional local artwork for non-commercial study.
const PATH="res://art/local_trial/male_hero.png"
const SOLDIER_IDLE=preload("res://art/cast/soldier0.png")
const SOLDIER_RUN=preload("res://art/cast/soldier1.png")
var texture:Texture2D
var zoom=2.0
var foot=16.0

func _init():
	if ResourceLoader.exists(PATH):texture=load(PATH)
	if not texture:
		zoom=3.5
		foot=10.0

func configure(sprite):
	sprite.texture=texture if texture else SOLDIER_IDLE
	sprite.hframes=10 if texture else 8
	sprite.vframes=8 if texture else 1
	sprite.scale=Vector2.ONE*zoom
	sprite.frame=10 if texture else 0
	sprite.position.y=-foot*zoom

func soldier(sprite,moving,cycle):
	var sheet=SOLDIER_RUN if moving else SOLDIER_IDLE
	if sprite.texture!=sheet:
		sprite.frame=0
		sprite.texture=sheet
		sprite.hframes=int(sheet.get_width()/100)
	return int(cycle*sprite.hframes)%sprite.hframes

func walk(sprite,moving,stride,clock):
	if not texture:return soldier(sprite,moving,stride if moving else clock)
	return 20+int(stride*10)%10 if moving else 10+int(clock*8)%10

func pose(g,row,step):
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
			if g.family()!=0:return 30+int(step*9/14)
			if step<5:return 40
			return [60,61,61,62,70,70,71,71,72,73][step-5]
		6,7:return 40
	return 10+int(clock*8)%10

func anchors(frame):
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
