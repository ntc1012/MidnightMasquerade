extends RefCounted
var phase=1
var sequence=0
var cracks=[]
var fallen=[]
var target=0.0
var pattern=0
var timer=0.0
var transitions=0

func update(a,m,f,dt,o):
	var next=3 if a.hp<=100 else (2 if a.hp<=200 else 1)
	if next>phase:
		phase=next
		transitions+=1
		o.change(a,"reveal",.96)
		f.announce("NỤ CƯỜI NỨT" if phase==2 else "ĐỦ RỒI!")
		f.events.append("hurt")
		timer=.7
	if phase==3:
		timer-=dt
		if timer<=0:
			timer=2.1
			cracks.append([m.x,.96])
			f.events.append("warn")
		for q in cracks.duplicate():
			q[1]-=dt
			if q[1]<=0:
				if absf(m.x-q[0])<32 and m.lift<12:f.incoming(m,14)
				fallen.append(q[0])
				cracks.erase(q)
				f.events.append("land")
	if a.t<=0:
		match a.state:
			"wind":o.change(a,"strike",.38)
			"strike":o.change(a,"rest",.82 if phase==1 else .47)
			_:o.change(a,"walk",.1)
	var dist=m.x-a.x
	if a.state=="walk":
		a.dir=1 if dist>0 else -1
		if absf(dist)<128 or phase>1:
			pattern=0 if phase==1 else [1,2,0,2][sequence%4]
			sequence+=1
			target=m.x
			o.change(a,"wind",[0,.85,.61,.46][phase])
			f.events.append("printer" if pattern==1 else "warn")
		else:a.x+=a.dir*70*dt
	elif a.state=="strike":
		if pattern==1:
			if not a.spent:
				for j in 3:o.paper.append({"x":a.x-a.dir*j*24,"y":-24,"v":a.dir*210,"back":false})
				a.spent=true
				f.events.append("bolt")
		else:
			if pattern==2:a.x=clampf(a.x+a.dir*515*dt,48,592)
			var close=absf(m.x-a.x)<(34 if pattern==2 else 135)
			if close and not a.spent and m.lift<28 and (pattern==2 or dist*a.dir>=-8):
				a.spent=true
				if f.incoming(m,18)=="reflect":o.change(a,"rest",1.0)

func floor_fx(c):
	for x in fallen:
		c.draw_colored_polygon([Vector2(x-30,264),Vector2(x-9,288),Vector2(x+4,282),Vector2(x+12,296),Vector2(x+30,264)],Color("192839"))
	for q in cracks:
		c.rect(c,q[0]-32,258,64,4,"a72439")
		c.rect(c,q[0]-32,50+204*pow(1-q[1],3),64,8,"354254")
		c.label(q[0]-2,220,"!",16,Color("ad223c"))

func draw(c,a):
	var dark=Color("182435")
	var paper=Color("f9f2df")
	var red=Color("aa243c")
	var wind=a.state=="wind"
	var swing=a.state=="strike"
	var lean=12 if swing else (-6 if wind else 0)
	for side in [-1,1]:
		c.draw_line(Vector2(0,-31),Vector2(14*side,-1),dark,8)
		c.rect(c,14*side-4,-5,13,5,dark)
	c.draw_colored_polygon([Vector2(-13,-26),Vector2(-23+lean,-62),Vector2(22+lean,-62),Vector2(12,-26)],dark)
	c.draw_colored_polygon([Vector2(lean-10,-61),Vector2(lean+10,-61),Vector2(2,-36)],paper)
	c.draw_line(Vector2(lean,-61),Vector2(-2,-33),red if phase>1 else dark,5)
	var head=Vector2(lean,-74+sin(a.t*6)*2)
	c.draw_circle(head,17,dark)
	c.draw_circle(head+Vector2(2,2),14,paper)
	for eye in [-1,1]:c.draw_line(head+Vector2(eye*6,-2),head+Vector2(eye*6+4,-2),dark,2)
	if phase==3:c.draw_circle(head+Vector2(2,7),6,red)
	else:c.draw_arc(head+Vector2(2,0),10,.24,2.9,21,dark,2)
	if phase>=2:c.draw_polyline([head+Vector2(-5,-10),head+Vector2(0,2),head+Vector2(-4,4),head+Vector2(1,16)],red,2)
	c.draw_line(Vector2(lean-17,-57),Vector2(-23,-28),dark,9)
	var hand=Vector2(46,-36) if swing else (Vector2(20,-88) if wind else Vector2(27,-35))
	c.draw_line(Vector2(lean+17,-58),hand,dark,9)
	c.draw_circle(hand,6,paper)
	if wind:
		c.draw_line(Vector2(0,-1),Vector2([135,250,190][pattern],-1),red,2)
		c.draw_circle(Vector2(1,-102),8,red)
		c.draw_line(Vector2(1,-107),Vector2(1,-101),paper,2)
		c.draw_circle(Vector2(1,-98),1,paper)
	if swing and pattern==0:
		c.draw_line(hand,Vector2(130,-21),dark,7)
		c.rect(c,117,-34,20,31,red)
