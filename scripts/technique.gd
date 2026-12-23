extends RefCounted
const Art=preload("res://scripts/night_art.gd")
const HINTS=["Parry > J > J","3 hits = quake","Chain to haste","Release on gold","Punch into wall"]
var stacks=0
var expires=0.0
var follow=false
var perfect=false
var over=0.0
var recoil=0.0
var flashes=[]

func clear():
	stacks=0
	expires=0
	follow=false
	perfect=false
	over=0
	recoil=0
	flashes.clear()

func setup(g):
	for cue in ["parry","break","crit","blade","light","heavy","punch"]:
		var path=Art.ROOT+cue+".wav"
		if ResourceLoader.exists(path):g.sounds[cue]=load(path)

func flash(g,key,at,size):
	if g.vfx.quality==0 or not Art.asset(key):return
	if flashes.size()>=8:flashes.pop_front()
	flashes.append([key,at,size,g.time,g.face])

func tick(g,dt):
	if g.time>=expires:stacks=0
	recoil=move_toward(recoil,0,dt*48)
	if g.combat.holding and g.combat.charge>=g.combat.CHARGE_TIME:over+=dt
	while not flashes.is_empty() and g.time-flashes[0][3]>=0.22:flashes.pop_front()

func release_window(g):
	return g.gear==3 and g.combat.charge>=0.60 and over<=0.09

func begin(g):
	perfect=false
	follow=false
	if g.gear==0:
		if g.combat.counter:
			stacks=1
			expires=g.time+0.74
		elif stacks>0 and g.time<expires:
			stacks=0
			follow=true
			g.duration*=0.66
	elif g.gear==2 and g.time<expires:g.duration*=1.0-stacks*0.045

func contact(g):
	if g.gear==2:
		stacks=mini(4,stacks+1)
		expires=g.time+1.3
	if g.gear==1:
		stacks=(stacks+1)%3
		expires=g.time+2.2
		if stacks==0:
			flash(g,"ring",g.hero.position-Vector2(0,12),154)
			g.message("MOMENTUM")
			for m in g.mobs.duplicate():
				if m.a.position.distance_to(g.hero.position)<143:
					g.harm(m,2,0,true,false,false,{"reaction_guard":2,"weapon":true})
					if g.ended or g.book.panel!="":break

func draw(c,g):
	if stacks>0 and g.time<expires:
		for i in stacks:c.draw_rect(Rect2(g.hero.position+Vector2(i*7-10,-79),Vector2(5,3)),Color("ffce6e"))
	if g.combat.holding and release_window(g):
		c.draw_arc(g.hero.position-Vector2(0,32),40,0,TAU,32,Color("ffe18a"),2)
	for f in flashes:
		var tex=Art.asset(f[0])
		var t=clampf((g.time-f[3])/0.22,0,0.999)
		var frame=int(t*tex.get_width()/64)
		c.draw_texture_rect_region(tex,Rect2(f[1]-Vector2.ONE*f[2]/2,Vector2(f[4],1)*f[2]),Rect2(frame*64,0,64,64))
