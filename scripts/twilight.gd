extends RefCounted

# Room-local state. Shadows keep a frame snapshot, never a defeated mob's node.
var wards=[]
var created=0
var ward_ready=0.0
var healed=0
var blooms=0
var eclipse_at=-1.0
var light=false
var light_heal=0.0
var brew_ready=0.0
var hits=0
var wing=false
var gale=false
var shades=[]

func center(g):return g.hero.position-Vector2(0,30)

func heal(g,id):
	if healed>=3 or g.hp>=g.relics.max_hp():return false
	if id==g.reactions.PHOENIX:
		if blooms>=2:return false
		blooms+=1
	healed+=1
	g.hp=mini(g.relics.max_hp(),g.hp+10)
	g.effect("healing-wave",center(g),1,2)
	return true

func grant(g,id):
	if g.time<ward_ready or wards.size()+g.cards.shields>=2:return
	if created>=(4 if g.book.node().kind=="boss" else 2):return
	created+=1
	ward_ready=g.time+5
	wards.append(id)
	g.effect("aegis-ward",center(g),1,2)

func sync(g):
	var r=g.reactions
	for id in wards.duplicate():
		if not r.unlocked(g,id):wards.erase(id)
	while not wards.is_empty() and wards.size()+g.cards.shields>2:wards.pop_back()
	if r.unlocked(g,r.AEGIS) and r.AEGIS not in wards and g.time>=r.ready[r.AEGIS]:
		grant(g,r.AEGIS)
	if not r.unlocked(g,r.ECLIPSE):
		eclipse_at=-1
		light=false
	elif eclipse_at<0:eclipse_at=g.time+6
	elif g.time+0.00001>=eclipse_at:
		eclipse_at+=6
		light=not light
		r.begin(g,r.ECLIPSE,center(g),[5 if light else 4])
		if light:
			grant(g,r.ECLIPSE)
			if g.time+0.00001>=light_heal and heal(g,r.ECLIPSE):light_heal=g.time+12
	if not r.unlocked(g,r.JUDGMENT):hits=0

func absorb(g):
	if wards.is_empty():return false
	var id=wards.pop_front()
	if id==g.reactions.AEGIS:wave(g,id,2)
	return true

func wave(g,id,power):
	var r=g.reactions
	r.begin(g,id,center(g),r.PAIRS[id])
	var count=0
	for m in g.mobs.duplicate():
		if m.a.position.distance_to(center(g))>r.RADIUS[id] or m.get("pair_cd",{}).get(id,0)>g.time:continue
		r.tag(g,m,id)
		var guard=r.control.apply(g,m,"freeze") if id==r.AEGIS else 0
		strike(g,m,power,guard)
		count+=1
		if count>=r.LIMIT:break

func can_jump(g):
	return not wing and not g.layout.get("no_extra_jump",false) and g.reactions.unlocked(g,g.reactions.SKY)

func land(g):
	if not wing:return
	wing=false
	var r=g.reactions
	if can_jump(g) and g.time>=r.ready[r.SKY]:wave(g,r.SKY,3)

func dash_start(g):
	var r=g.reactions
	gale=r.unlocked(g,r.GALE) and g.time>=r.ready[r.GALE]
	if gale and (not r.unlocked(g,r.STEP) or r.ready[r.STEP]>g.time or r.last[r.GALE]<r.last[r.STEP]):return
	gale=not r.event(g,r.STEP,center(g)) and gale

func dash_end(g):
	if not gale:return
	gale=false
	var r=g.reactions
	if r.event(g,r.GALE,center(g)):
		var shade=snapshot(g.actor,center(g),0.6)
		shade.power=ceili((g.book.ATK[g.family()][g.combo]+g.book.bonus)*0.5)
		shade.delay=0.08

func snapshot(sprite,at,life):
	var size=sprite.get_rect().size
	var offset=Vector2(sprite.frame%sprite.hframes,int(sprite.frame/sprite.hframes))*size
	var shift=sprite.offset*sprite.global_scale.abs()
	if sprite.get_parent() is CharacterBody2D:shift.y+=sprite.position.y+30
	var shade={"shift":shift,"texture":sprite.texture,"src":Rect2(offset,size),"size":size*sprite.global_scale.abs(),
		"at":at,"life":life,"delay":0.0,"face":-1 if sprite.flip_h else 1,"power":1}
	shades.append(shade)
	return shade

func raise_shade(g,m):
	var r=g.reactions
	var count=0
	for s in shades:
		if s.has("plague"):count+=1
	if count>=2 or not r.event(g,r.PLAGUE,m.a.position):return false
	var shade=snapshot(m.a,m.a.position,6)
	shade.plague=true
	shade.delay=0.8
	return true

func contact(g,m,slot,power):
	var r=g.reactions
	var extra=int(slot==0 and eclipse_at>=0 and not light)
	if extra>0 and g.relics.ECLIPSE in g.relics.owned:extra+=3
	if m.get("echo_until",0)>g.time:
		m.erase("echo_until")
		var shade=snapshot(g.actor,m.a.position-Vector2(32*g.face,0),0.4)
		shade.target=m.a.get_instance_id()
		shade.delay=0.2
		shade.face=g.face
		shade.power=ceili((power+extra)*0.5)
	if r.unlocked(g,r.JUDGMENT) and hits<5:
		hits+=1
	return extra

func judge(g):
	var r=g.reactions
	var target=null
	for m in g.mobs:
		if m.get("pair_cd",{}).get(r.JUDGMENT,0)>g.time:continue
		if target==null or (m.mini and not target.mini) or (m.mini==target.mini and m.maxhp>target.maxhp):target=m
	if target==null:return
	hits=0
	r.begin(g,r.JUDGMENT,target.a.position,[5])
	r.tag(g,target,r.JUDGMENT)
	r.mark(g,target,5,true)
	strike(g,target,5,2)

func activate(g,m,id,scale):
	var r=g.reactions
	var bonus=Vector3i.ZERO
	match id:
		r.BLACKFLAME:
			var rate=0.01 if m.boss else (0.03 if m.mini else 0.05)
			m.black_power=1+mini(1 if m.boss else 2,ceili(m.maxhp*rate))
			m.black_next=g.time+0.8
			m.black_end=g.time+3
		r.DEATHFROST:bonus.x=r.scaled(3,scale) if m.mini else m.hp
		r.SHADOW_BOLT:m.echo_until=g.time+3
		r.ALCHEMY:
			g.cards.gain(mini(15,m.venom*5))
			if m.venom>=3 and not m.boss and g.time>=brew_ready and heal(g,id):brew_ready=g.time+8
			r.clear_poison(m)
	return bonus

func strike(g,m,power,guard=0):
	var r=g.reactions
	g.harm(m,r.scaled(power,r.reduction(g)),0,false,false,false,{"reaction_guard":guard})

func step_shade(g,s,dt):
	s.life-=dt
	s.delay-=dt
	if s.life<=0:
		shades.erase(s)
		return
	if s.power==0:return
	var target=null
	var reach=200 if s.has("plague") else 100
	for m in g.mobs:
		if s.has("target"):
			if m.a.get_instance_id()==s.target:target=m
			continue
		var distance=s.at.distance_to(m.a.position)
		if distance<=reach:
			target=m
			reach=distance
	if target==null:return
	s.face=1 if target.a.position.x>s.at.x else -1
	if s.has("plague"):
		s.at=s.at.move_toward(target.a.position-Vector2(s.face*23,0),dt*140)
		if reach>34:return
	elif not s.has("target"):
		s.at=s.at.move_toward(target.a.position-Vector2(s.face*14,0),dt*360)
	if s.delay>0.00001:return
	g.effect("shadow-claw",target.a.position,0.85,2)
	strike(g,target,s.power)
	if s.has("plague"):s.delay=0.8
	else:s.power=0

func tick(g,dt):
	sync(g)
	if hits==5 and g.time>=g.reactions.global_ready:judge(g)
	if g.ended or g.book.panel!="":return
	for s in shades.duplicate():
		step_shade(g,s,dt)
		if g.ended or g.book.panel!="":return
	for m in g.mobs.duplicate():
		if not m.has("black_next"):continue
		if g.time>=m.black_end:m.erase("black_next")
		elif g.time+0.00001>=m.black_next:
			m.black_next+=0.8
			if g.vfx.magic.enabled:g.vfx.magic.reaction(g,g.reactions.BLACKFLAME,m.a.position,true)
			else:g.effect("soul-harvest",m.a.position,0.7,2)
			strike(g,m,m.black_power)
			if g.ended or g.book.panel!="":return

func draw(g):
	if eclipse_at>=0:
		var tint=Color(g.cards.COLORS[5 if light else 4])
		g.draw_arc(center(g),31,-PI/2,-PI/2+TAU*clampf((eclipse_at-g.time)/6,0,1),40,tint,2)
	for s in shades:
		var tint=Color("a073ffbc") if not s.has("plague") else Color("88ffb6b0")
		tint.a*=minf(1,s.life*6)
		if s.texture==null:continue
		g.draw_circle(s.at,21,Color(tint,0.14))
		g.draw_arc(s.at,22,g.time*5,g.time*5+PI,18,tint,2)
		g.draw_texture_rect_region(s.texture,Rect2(s.at+s.shift-s.size/2,Vector2(s.size.x*s.face,s.size.y)),s.src,tint)
