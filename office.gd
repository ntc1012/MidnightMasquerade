extends RefCounted
const TITLES=["Người Gật Đầu","Máy Nhắc Việc","Kẻ Giữ Cửa"]
var boss=preload("res://manager.gd").new()
var crowd=[]
var paper=[]
var uid=0
var time=0.0

func populate(kinds):
	boss=preload("res://manager.gd").new()
	crowd.clear()
	paper.clear()
	for i in kinds.size():
		var k=kinds[i]
		uid+=1
		var health=[65,52,98,300][k]
		crowd.append({"slow":0.0,"id":uid,"k":k,"x":float([424,542,306][i]),"dir":-1,"hp":health,"maxhp":health,"state":"spawn","t":.6+i*.3,"flash":0.0,"shield":k==2,"spent":false})

func change(a,state,t):
	a.state=state
	a.t=t
	a.spent=false

func floor_at(x):
	return 10 if x>=272 and x<=362 else 0

func damage(a,value,f,stun):
	a.hp-=value
	a.flash=.14
	if a.hp<=0:
		change(a,"dead",.48)
		f.kills+=1
	elif stun and a.k!=3:change(a,"stun",.55)

func update(m,f,dt):
	time+=dt
	f.emotion.update_spells(dt,f,self)
	for a in crowd.duplicate():
		var step=dt*(.5 if a.slow>0 else 1.0)
		a.slow=maxf(0,a.slow-dt)
		a.t-=step
		a.flash=maxf(0,a.flash-dt)
		if a.state=="dead":
			if a.t<=0:crowd.erase(a)
			continue
		if a.state=="spawn" and a.t>0:continue
		var d=m.x-a.x
		var front=d*a.dir>=0
		var base=-floor_at(a.x)
		if f.touches(m,a.x,base-50,base,14):
			if a.shield and front and m.attack!=4:
				if not a.id in f.targets:
					f.targets.append(a.id)
					f.announce("ĐỠ ĐÒN")
					f.events.append("parry")
			else:
				var breach=a.state=="wind" and a.k!=3
				var value=f.connect_hit(m,a.id,breach)
				if value>0:
					if a.shield and m.attack==4:
						a.shield=false
						f.announce("VỠ KHIÊN")
						breach=true
					damage(a,value,f,breach)
					if a.hp<=0:continue
		if a.k==3:
			boss.update(a,m,f,step,self)
			continue
		if a.t<=0:
			match a.state:
				"wind":
					change(a,"strike",[.32,.38,.28][a.k])
				"strike":
					change(a,"rest",[1.02,.95,1.18][a.k])
				_:change(a,"walk",.22)
		match a.state:
			"walk":
				a.dir=1 if d>0 else -1
				if absf(d)<[115,365,78][a.k]:
					change(a,"wind",[.62,.72,.86][a.k])
					f.events.append("printer" if a.k==1 else "warn")
				else:a.x+=step*a.dir*[52,38,42][a.k]
			"strike":
				if a.k==1:
					if not a.spent or (a.t<.17 and a.spent==1):
						a.spent=2 if a.t<.17 else 1
						paper.append({"x":a.x,"y":base-26,"v":a.dir*175.0,"back":false})
						f.events.append("bolt")
				else:
					a.x=clampf(a.x+step*a.dir*(440 if a.k==0 else 245),40,600)
					if absf(m.x-a.x)<(22 if a.k==0 else 29) and not a.spent and f.height(m)<base*-1+32:
						a.spent=true
						var result=f.incoming(m,16 if a.k==0 else 22)
						if result=="reflect":change(a,"stun",.78)
						if result=="hurt" and a.k==2:
							m.x=clampf(m.x+a.dir*35,64,576)
							m.action_x=m.x
	for shot in paper.duplicate():
		shot.x+=shot.v*dt
		if shot.x<0 or shot.x>640:
			paper.erase(shot)
		elif shot.back:
			for enemy in crowd:
				if enemy.hp>0 and enemy.state!="spawn" and absf(enemy.x-shot.x)<16:
					damage(enemy,54,f,true)
					f.events.append("impact")
					paper.erase(shot)
					break
		elif absf(shot.x-m.x)<10 and f.height(m)<-shot.y:
			if f.incoming(m,12)=="reflect":
				shot.back=true
				shot.v*=-1.6
			else:paper.erase(shot)

func paint(c,flash=true):
	boss.floor_fx(c)
	for a in crowd:
		var size=clampf(1-a.t/.6,.04,1) if a.state=="spawn" else (maxf(.02,a.t/.48) if a.state=="dead" else 1.0)
		var y=262-floor_at(a.x)
		var x=a.x+sin(time*130)*2 if a.flash>0 else a.x
		var ink=Color.WHITE if flash and a.flash>0 else Color("2b3847")
		var pale=Color("cedce2")
		var wind=a.state=="wind"
		var rush=a.state=="strike"
		if a.slow>0:c.rect(c,x-16,y-2,32,2,"329ade")
		if a.k==3:
			c.draw_set_transform(Vector2(x,y),0,Vector2(a.dir,size))
			boss.draw(c,a)
			c.draw_set_transform(Vector2.ZERO)
			continue
		if wind:
			c.draw_circle(Vector2(x,y-63),7,ink)
			c.label(x-2,y-59,"!",12,pale)
		if a.hp>0 and a.state!="spawn":
			c.rect(c,x-13,y-54,26,2,"8495a4")
			c.rect(c,x-13,y-54,26*a.hp/float(a.maxhp),2,ink)
		c.draw_set_transform(Vector2(x,y),0,Vector2(a.dir,size))
		var step=sin(time*16)*5 if a.state=="walk" else 0
		var lean=10 if rush else (-6 if wind else (6 if a.state in ["rest","stun"] else 0))
		if a.k!=1:
			for side in [-1,1]:
				c.draw_line(Vector2(0,-20),Vector2(side*(7+step),-1),ink,5)
				c.draw_line(Vector2(side*(7+step)-2,-2),Vector2(side*(7+step)+5,-2),ink,3)
			c.draw_line(Vector2(0,-18),Vector2(lean,-36),ink,14 if a.k==0 else 21)
			c.draw_line(Vector2(lean,-36),Vector2(lean+6,-20),pale,2)
		match a.k:
			0:
				var head=Vector2(lean+5+4*sin(time*5),-42+4*sin(time*5))
				if rush:head=Vector2(21,-32)
				if wind:head=Vector2(-9,-47)
				c.draw_line(Vector2(lean,-33),head,ink,6)
				c.draw_circle(head,7,ink)
				c.draw_line(head+Vector2(1,1),head+Vector2(6,2),pale,1)
				c.draw_line(Vector2(lean,-33),Vector2(lean-9,-16),ink,4)
			1:
				var h=-29+sin(time*4)*3
				c.rect(c,-14,h-9,28,19,ink)
				c.rect(c,-10,h-23,19,14,ink)
				c.rect(c,-7,h-20,13,8,pale)
				c.rect(c,1,h-18,5,1,ink)
				c.rect(c,-9,h,24,3,pale)
				for i in 3:c.rect(c,-10+i*7,h+9,3,6+sin(i+time*7)*3,ink)
				if wind or rush:c.rect(c,10,h,10,5,"ffffff")
			2:
				c.rect(c,lean-6,-49,13,14,ink)
				c.rect(c,lean,-44,7,1,pale)
				if a.shield:
					var door=18 if rush else (6 if wind else 12)
					c.rect(c,door,-49,16,49,ink)
					c.rect(c,door+3,-46,10,11,pale)
					c.draw_circle(Vector2(door+11,-21),1.7,pale)
		c.draw_set_transform(Vector2.ZERO)
	for shot in paper:
		c.draw_set_transform(Vector2(shot.x,262+shot.y),time*9)
		c.rect(c,-6,-4,12,8,"152537")
		c.rect(c,-5,-3,10,6,"ffffff")
		c.rect(c,-3,-1,6,1,"526779")
		c.draw_set_transform(Vector2.ZERO)
