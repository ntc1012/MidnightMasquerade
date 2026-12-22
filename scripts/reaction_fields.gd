extends RefCounted

var active=[]

func floor_span(g,at):
	var gap=g.Routes.GAP
	var left=0.0
	var right=float(g.WIDTH)
	var y=288.0
	for ledge in g.layout.ledges:
		var start=ledge[0]*32
		var end=start+ledge[2]*32
		var top=ledge[1]*32
		if at.x>=start and at.x<end and top>=at.y+18 and top<y:
			left=start
			right=end
			y=top
	if y==288:
		if at.x<gap.position.x:right=gap.position.x
		elif at.x>=gap.end.x:left=gap.end.x
		else:return Vector3(at.x,at.x,y)
	return Vector3(maxf(left,at.x-160),minf(right,at.x+160),y)

func spawn(g,id,at,primary=null):
	var r=g.reactions
	var duration={r.FIREWHIRL:1.0,r.BLIZZARD:3.0,r.STEP:0.5,r.MIASMA:3.0,r.STEAM:2.0,r.GLACIER:2.0,r.WHIRLPOOL:0.5,r.BOG:4.0,
		r.PHOENIX:3.0,r.BLESSED:3.0,r.ABYSS:1.5}
	var f={"id":id,"at":at,"start":at,"face":g.face,"age":0.0,"life":duration[id],
		"radius":r.RADIUS[id],"seen":{},"scale":r.reduction(g),"veil":false}
	if id==r.ABYSS:f.stored=0
	if id==r.GLACIER:f.floor=floor_span(g,at)
	if id==r.STEP:
		f.sprite=g.actor.texture
		f.src=Rect2(Vector2(g.actor.frame%g.actor.hframes,int(g.actor.frame/g.actor.hframes))*g.actor.get_rect().size,g.actor.get_rect().size)
		f.transform=g.actor.global_transform
	active.append(f)
	if primary==null:return Vector3i.ZERO
	var bonus=visit(g,f,primary,0.0,true)
	# Resolve vortex control before another victim of the same cast can
	# claim its control slot with the card's single-target pull.
	if id in [r.ABYSS,r.WHIRLPOOL,r.FIREWHIRL]:
		for m in g.mobs.duplicate():
			if is_same(primary,m) or not contains(g,f,m):continue
			var hit=visit(g,f,m,0.0)
			if hit.x>0 or hit.y>0:g.harm(m,hit.x,0,false,false,false,{"reaction_guard":hit.y})
	return bonus

func contains(g,f,m):
	var p=m.a.position
	if f.id==g.reactions.GLACIER:
		return absf(p.y+32-f.floor.z)<=24 and absf(p.x-f.at.x)<=400*f.age and p.x>=f.floor.x and p.x<=f.floor.y
	return p.distance_squared_to(f.at)<=f.radius*f.radius

# Each field owns a fixed budget of unique enemies, including its trigger.
func visit(g,f,m,dt,primary=false):
	var r=g.reactions
	var key=m.a.get_instance_id()
	var fresh=not f.seen.has(key)
	var bonus=Vector3i.ZERO
	if fresh:
		if f.seen.size()>=r.LIMIT:return bonus
		if not primary:
			if m.get("pair_cd",{}).get(f.id,0)>g.time:return bonus
			r.tag(g,m,f.id)
		f.seen[key]={"inside":0.0,"beat":0,"frozen":false}
	var state=f.seen[key]
	state.inside+=dt
	var interval=0.75 if f.id==r.BLESSED else 1.0
	var pulse=floori((state.inside+0.0001)/interval)>state.beat
	if pulse:state.beat+=1
	match f.id:
		r.BLESSED:
			if pulse:bonus.x=1
		r.ABYSS:
			if fresh:bonus.y=r.control.vortex(g,m,f.at.x,false)
			if f.age>=f.life-0.00001:bonus.x=mini(3 if m.boss else 6,ceili(f.stored*0.5))
		r.FIREWHIRL:
			if fresh:
				bonus.x=2
				bonus.y=r.control.vortex(g,m,f.at.x,false)
				r.mark(g,m,0,true)
		r.BLIZZARD:
			m.slow_until=maxf(m.get("slow_until",0),g.time+0.08)
			if not state.frozen and state.inside>=1.4999:
				state.frozen=true
				bonus.y=r.control.apply(g,m,"freeze")
		r.STEP:
			if not fresh:return bonus
			bonus.x=3
			r.mark(g,m,2,true)
		r.MIASMA:
			if pulse:
				bonus.x=1
				r.poison(g,m,true)
		r.STEAM:
			if not m.boss:m.steam_until=g.time+0.08
			if pulse:bonus.x=1
		r.GLACIER:
			if fresh:
				r.mark(g,m,1,true)
				if m.boss:bonus.x=2
				bonus.y=r.control.apply(g,m,"freeze")
				if m.get("cc","")=="freeze":m.shatter=true
		r.WHIRLPOOL:
			if fresh:
				bonus.y=r.control.vortex(g,m,f.at.x,true)
				if m.boss:bonus.x=2
		r.BOG:
			m.slow_until=maxf(m.get("slow_until",0),g.time+0.08)
			if pulse:r.poison(g,m,true)
	if bonus.x>0:bonus.x=r.scaled(bonus.x,f.scale)
	return bonus

func record(g,m,damage):
	for f in active:
		if f.id==g.reactions.ABYSS and f.age<f.life-0.00001 and f.seen.has(m.a.get_instance_id()) and contains(g,f,m):
			f.stored+=damage

func tick(g,dt):
	var r=g.reactions
	for f in active.duplicate():
		var step=minf(dt,f.life-f.age)
		f.age+=step
		var end=f.age>=f.life-0.00001
		if end:active.erase(f)
		if f.id in [r.PHOENIX,r.BLESSED]:
			if not f.veil and f.at.distance_to(g.hero.position-Vector2(0,30))<=f.radius:
				f.veil=r.twilight.heal(g,f.id)
			if f.id==r.PHOENIX:continue
		if f.id==r.ABYSS and end:
			if g.vfx.magic.enabled:g.vfx.magic.emit(g,g.vfx.magic.PULSE+4,f.at,Vector2.ONE*168,0.28)
			else:g.effect("shadow-explosion",f.at,1.5,2)
			g.hit_stop(7)
			r.stats.stop_requested+=7.0/60
			g.shake=maxf(g.shake,3.2)
		if f.id==r.STEP:
			if not end:continue
			if g.vfx.magic.enabled:g.vfx.magic.emit(g,g.vfx.magic.PULSE+2,f.at,Vector2.ONE*132,0.28)
			else:g.effect("lightning-explosion",f.at,1.25,2)
		if f.id in [r.MIASMA,r.FIREWHIRL]:
			f.at.x=f.start.x+f.age*f.face*(50 if f.id==r.MIASMA else 160)
		if f.id==r.STEAM and not f.veil and f.at.distance_to(g.hero.position-Vector2(0,30))<=f.radius:
			f.veil=true
			for m in g.mobs:
				if not m.boss and not contains(g,f,m) and f.seen.size()<r.LIMIT and not f.seen.has(m.a.get_instance_id()):
					if m.get("pair_cd",{}).get(f.id,0)>g.time:continue
					r.tag(g,m,f.id)
					if m.state==1:m.wait+=0.25 if m.mini else 0.5
					else:m.cd=maxf(0,m.cd)+(0.25 if m.mini else 0.5)
					f.seen[m.a.get_instance_id()]={"inside":0.0,"beat":0,"frozen":false}
		for m in g.mobs.duplicate():
			if not contains(g,f,m):
				var key=m.a.get_instance_id()
				if f.id==r.BLIZZARD and f.seen.has(key):f.seen[key].inside=0
				continue
			var hit=visit(g,f,m,step)
			if hit.x>0 or hit.y>0:
				g.harm(m,hit.x,0,false,false,false,{"reaction_guard":hit.y})
				if g.ended or g.book.panel!="":
					return

func draw(g):
	var r=g.reactions
	for f in active:
		var pair=r.PAIRS[f.id]
		var a=Color(g.cards.COLORS[pair[0]])
		var b=Color(g.cards.COLORS[pair[1]])
		var t=f.age
		var radius=f.radius
		if g.vfx.magic.enabled:g.vfx.magic.field(g,f)
		if f.id==r.GLACIER:
			var x=maxf(f.floor.x,f.at.x-t*400)
			var end=minf(f.floor.y,f.at.x+t*400)
			var y=f.floor.z-4
			g.draw_rect(Rect2(x,y,end-x,5),a)
			for i in range(int(x),int(end)-8,13):
				g.draw_colored_polygon(PackedVector2Array([Vector2(i,y),Vector2(i+5,y-10-5*sin(i)),Vector2(i+9,y)]),b.lerp(a,0.6))
			continue
		if f.id==r.STEP:
			g.draw_set_transform_matrix(f.transform)
			g.draw_texture_rect_region(f.sprite,Rect2(-f.src.size/2,Vector2(f.src.size.x*f.face,f.src.size.y)),f.src,Color(a,0.68))
			g.draw_set_transform(Vector2.ZERO)
			g.draw_arc(f.at,radius,-PI/2,-PI/2+TAU*t/f.life,36,b,2)
			continue
		if f.id==r.ABYSS:
			# Spirals tighten as the stored damage approaches the blast cap.
			var core=8+minf(12,f.stored)
			g.draw_circle(f.at,radius,Color(a,0.16))
			g.draw_circle(f.at,core,Color("180c2c"))
			g.draw_arc(f.at,core,0,TAU,32,b,2)
			for arm in 3:
				var trail=PackedVector2Array()
				for i in 25:
					var k=i/24.0
					trail.append(f.at+Vector2.RIGHT.rotated(arm*TAU/3+t*6-k*4)*lerpf(core,radius,k))
				g.draw_polyline(trail,Color(a if arm else b,0.72),2)
			g.draw_arc(f.at,radius,-PI/2,TAU*(1-t/f.life)-PI/2,48,b,2)
			continue
		if f.id in [r.BLESSED,r.PHOENIX]:
			var pulse=fposmod(t,0.75)/0.75
			g.draw_circle(f.at,radius,Color(b,0.1))
			g.draw_arc(f.at,radius,0,TAU,40,Color(a,0.8),2)
			g.draw_arc(f.at,radius*pulse,0,TAU,36,Color(b,1-pulse),2)
			if not f.veil:
				for i in 5:
					var phase=fposmod(i*0.4+t,1)
					var p=f.at+Vector2((i-2)*radius*0.34,radius*(0.6-phase*1.2))
					var c=Color("fff0a9",sin(phase*PI))
					g.draw_line(p-Vector2(4,0),p+Vector2(4,0),c,2)
					g.draw_line(p-Vector2(0,4),p+Vector2(0,4),c,2)
			continue
		if f.id==r.BOG:
			for j in 3:
				g.draw_set_transform(f.at+Vector2(0,24-j*4),0,Vector2(1,0.23))
				g.draw_circle(Vector2.ZERO,radius-4*j,Color(a,0.22))
				g.draw_arc(Vector2.ZERO,radius-4*j,t*2+j,PI+t*2+j,32,b,2)
			g.draw_set_transform(Vector2.ZERO)
		if f.id in [r.MIASMA,r.STEAM]:
			for j in 6:
				var p=Vector2(cos(t*2+j)*radius*0.5,sin(t+j*2)*radius*0.36)
				var fog=Color("d5f2ff") if f.id==r.STEAM else b
				g.draw_circle(f.at+p,radius*0.46,Color(fog,0.14))
		g.draw_circle(f.at,radius,Color(b,0.13))
		g.draw_arc(f.at,radius,t*3,PI+t*3,28,Color(a,0.75),2)
		g.draw_arc(f.at,radius,PI+t*3,TAU+t*3,28,Color(b,0.75),2)
		for i in 14:
			var phase=i*2.4+t*4
			var p=Vector2.RIGHT.rotated(phase)*radius*(0.25+i*0.05)
			if f.id in [r.FIREWHIRL,r.WHIRLPOOL]:
				g.draw_arc(f.at,radius*(i+1)/15.0,phase,phase+1.4,9,Color(a if i%2 else b,0.65),2)
			else:
				p.y=radius*(1-2*fposmod(i*0.29+t*(0.6 if f.id==r.BLIZZARD else -0.4),1))
				if p.length()<radius:g.draw_circle(f.at+p,1.5 if f.id==r.BLIZZARD else 4,Color(a if i%2 else b,0.65))
