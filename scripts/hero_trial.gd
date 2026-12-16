extends RefCounted

# Male Hero by Ozzbit Games. Optional local artwork for non-commercial study.
const PATH="res://art/local_trial/male_hero.png"
var texture:Texture2D
var active=false

func _init():
	if ResourceLoader.exists(PATH):
		texture=load(PATH)
		active=texture!=null

func configure(sprite,original):
	sprite.frame=0
	sprite.texture=texture if active else original
	sprite.hframes=10 if active else 15
	sprite.vframes=8 if active else 10
	sprite.scale=Vector2.ONE*(2 if active else 1)
	sprite.frame=10 if active else 0

func select(g,use_trial):
	active=use_trial and texture!=null
	configure(g.actor,g.looks[g.style])
	g.actor.material=g.lighting.surface if active else g.skin
	g.actor.position.y=-32 if active else -36
	configure(g.stage.little,g.looks[g.style])
	g.lighting.trail.clear()

func pose(g,row,step):
	var clock=g.time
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
	# Face and hand, relative to the center of the 128 px cell.
	var i=frame%10
	match int(frame/10):
		3:return Vector4([9,7,7,9,8,8,7,7,8,8][i],-11,6,2)
		4:return Vector4([4,-1,0,1,1,1][i],[-9,-21,-21,-20,-17,-17][i],4,0)
		5:return Vector4(1,-14,5,0)
		6:return Vector4([11,11,8][i],[-7,-7,-6][i],12,5)
		7:return Vector4([8,4,2,2][i],[-7,-10,-13,-13][i],8,4)
	return Vector4(2,-13,4,1)
