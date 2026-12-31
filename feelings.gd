extends RefCounted
const RED=Color("c32b43")
const BLUE=Color("197fd1")
const CARDS=[
 ["Cặp lồng","Hồi 40 máu","ngay khi chọn."],
 ["Thép tôi","Mỗi nhát kiếm","+5 sát thương."],
 ["Vé tháng","Né bất tử lâu","hơn 50 ms."],
 ["Băng gạc","Đánh trả hồi thêm","4 máu mỗi nhát."],
 ["Ô che mưa","Giảm 4 sát thương","mỗi lần trúng đòn."],
 ["Mực đỏ","Phép gây thêm","20 sát thương."]]
const OFFERS=[[1,2,0],[3,4,5],[0,1,5]]
var kind=0
var left=0.0
var charges=0
var times=[0.0,0.0,0.0]
var spells=[]
var cooldown=0.0
var perks=[]
var casts=0
var wakes=0

func tint():
	return RED if kind==1 else BLUE

func event(id,f):
	if kind or f.hp<=0:return
	if times[id]<=0:
		times[id]=8
		return
	kind=id
	wakes+=1
	charges=2
	left=9
	times=[0.0,0.0,0.0]
	f.announce("GIẬN" if id==1 else "BUỒN")
	f.events.append("parry" if id==1 else "speaker")

func advance(dt):
	for i in [1,2]:times[i]=maxf(0,times[i]-dt)
	cooldown=maxf(0,cooldown-dt)
	left=maxf(0,left-dt)
	if left==0:
		kind=0
		charges=0

func cast(m,f,o):
	if not kind or not charges or cooldown>0 or f.hp<=0:return
	var x=m.x
	if kind==2:
		var distance=INF
		for a in o.crowd:
			if a.hp>0 and absf(a.x-m.x)<distance:
				distance=absf(a.x-m.x)
				x=a.x
		if distance==INF:return
	charges-=1
	casts+=1
	cooldown=.42
	spells.append({"x":x,"dir":m.facing,"t":0.0,"id":kind,"struck":[]})
	f.events.append("dash" if kind==1 else "bolt")

func update_spells(dt,f,o):
	for s in spells.duplicate():
		s.t+=dt
		if s.id==1:s.x+=s.dir*dt*502
		for a in o.crowd:
			if a.hp<=0 or a.state=="spawn" or a.id in s.struck:continue
			if absf(a.x-s.x)>(23 if s.id==1 else 43):continue
			if s.id==2 and s.t<.12:continue
			s.struck.append(a.id)
			if s.id==1:a.shield=false
			else:a.slow=2.4
			o.damage(a,(46 if s.id==1 else 32)+20*perks.count(5),f,true)
			f.events.append("impact")
		if s.t>(1.3 if s.id==1 else .65):spells.erase(s)

func draw(c):
	for s in spells:
		var p=Vector2(s.x,261)
		if s.id==1:
			var angle=0 if s.dir>0 else PI
			for i in 4:c.draw_arc(p+Vector2(-s.dir*i*4,-30),32,angle-1.12,angle+1.12,20,Color(RED,1-i*.21),5-i)
		else:
			var height=sin(PI*s.t/.65)
			c.draw_arc(p,42,PI,TAU,18,Color(BLUE,.4),2)
			for i in range(-2,3):
				var b=p+Vector2(i*16,0)
				var tip=b+Vector2(i*4,-height*(61-abs(i)*10))
				c.draw_colored_polygon([b-Vector2(9,0),tip,b+Vector2(9,0)],BLUE)
				c.draw_line(b,tip,Color.WHITE,1)

func overlay(c,m):
	if kind:
		var p=m.pose
		var color=tint()
		c.draw_polyline([p.neck,p.shoulder+Vector2(-2,2),p.hip+Vector2(2,-4),p.hip],color,1.8)
		c.draw_line(p.hand,p.tip,color,1.6)
		var pt=p.neck
		for link in m.links:
			var dest=(link[0]-Vector2(m.x,-m.lift))*Vector2(m.facing,1)
			c.draw_line(pt,dest,color,2.8)
			pt=dest
		if m.trail.size()>1:
			var points=[]
			for v in m.trail:points.append(v[0]+Vector2((v[3]-m.x)*m.facing,0))
			c.draw_polyline(points,color,3)

func hud(c):
	var col=tint() if kind else Color("638296")
	c.rect(c,18,34,200,4,"384953")
	c.rect(c,18,34,200*left/9,4,col)
	if not kind:
		if times[1]>0 or times[2]>0:
			c.label(236,26,"Nhịp đập / /" if times[1]>0 else "Tiếng mưa • •",12,c.GREY)
		return
	c.label(232,25,("GIẬN" if kind==1 else "BUỒN")+"   %.1f   E × %d"%[left,charges],13,c.WHITE)
	for side in [0,640]:
		var d=1 if side==0 else -1
		if kind==1:
			c.draw_polyline([Vector2(side,38),Vector2(side+d*14,64),Vector2(side+d*5,69),Vector2(side+d*9,86),Vector2(side,113)],col,4)
		else:
			for i in 3:
				var pt=Vector2(side+d*(4+i*5),60+14*sin(left*3+i))
				c.draw_line(Vector2(pt.x,38),pt,col,2)
				c.draw_circle(pt,2.7,col)
