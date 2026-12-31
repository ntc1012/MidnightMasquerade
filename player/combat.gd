extends RefCounted
var hp=100
var emotion=preload("res://feelings.gd").new()
var rally=0
var window=0.0
var guard=0.0
var counter=0.0
var stop=0.0
var hits=0
var parries=0
var perfect=0
var breaks=0
var recovered=0
var kills=0
var notice=""
var notice_time=0.0
var grace=.1
var drop=0.0
var last_ground=0.0
var serial=-1
var targets=[]
var events=[]
var pending=0.0

func announce(msg):
	notice=msg
	notice_time=.5

func strike(m):
	if hp<=0:return
	if counter>0:
		m.begin(11)
		counter=0
	elif m.attack in [6,7,8]:pending=.18
	else:m.strike()

func jump(m):
	if grace>0 and m.attack==0:
		m.begin(5)
		grace=0
		events.append("jump")

func update(m,dt,axis):
	if stop>0:
		stop-=dt
		return false
	window=maxf(0,window-dt)
	if window<=0:rally=0
	counter=maxf(0,counter-dt)
	guard=maxf(0,guard-dt)
	notice_time-=dt
	m.tired=hp<30
	var old=m.attack
	emotion.advance(dt)
	m.pace=.74 if emotion.kind==2 else 1.0
	m.step(dt,axis)
	if pending>0:
		pending-=dt
		if m.attack==0:
			strike(m)
			pending=0
	# Shallow raised slab, with a short grace period after leaving either edge.
	var ground=10.0 if m.x>=272 and m.x<=362 else 0.0
	if ground<last_ground and m.lift==0:drop=last_ground-ground
	last_ground=ground
	if drop>0 or m.lift>0 or m.attack in [5,10]:
		grace=maxf(0,grace-dt)
	else:grace=.1
	drop=maxf(0,drop-dt*80)
	if old in [5,10] and m.attack==0:events.append("land")
	if serial!=m.serial:
		serial=m.serial
		targets.clear()
		if m.attack in [1,2,3,4,10,11]:events.append("swing")
		if m.attack==6:events.append("dash")
	return true

func height(m):
	return m.lift+last_ground+drop

func incoming(m,damage):
	if guard>0 or hp<=0:return "miss"
	if m.attack==6 and m.elapsed<=120+50*emotion.perks.count(2):
		if m.elapsed<=55:
			emotion.event(2,self)
			guard=.12
		return "miss"
	if m.attack==7 and m.elapsed<=(185 if emotion.kind==2 else 120):
		parries+=1
		counter=.6
		guard=.22
		if m.elapsed<=55:
			perfect+=1
			emotion.event(2,self)
			stop=.095
			announce("PHẢN ĐÒN HOÀN HẢO")
			events.append("perfect")
		else:
			stop=.045
			announce("PHẢN ĐÒN")
			events.append("parry")
		return "reflect"
	damage=maxi(1,damage-4*emotion.perks.count(4))*(2 if emotion.kind==1 else 1)
	hp=maxi(0,hp-damage)
	emotion.event(1,self)
	rally=mini(100-hp,rally+roundi(damage*.6))
	window=2.0
	guard=.65
	counter=0
	stop=.045
	m.begin(9 if hp==0 else 8)
	events.append("hurt")
	return "hurt"

func connect_hit(m,key,charging=false):
	if not m.active() or key in targets:return 0
	targets.append(key)
	hits+=1
	var heavy=m.attack in [4,11]
	stop=.095 if heavy else .045
	var heal=mini(rally,(8 if heavy else 4)+4*emotion.perks.count(3))
	hp+=heal
	rally-=heal
	recovered+=heal
	events.append("impact")
	if charging:
		breaks+=1
		announce("PHÁ THẾ")
	return roundi((5*emotion.perks.count(1)+{1:18,2:19,3:24,4:42,10:24,11:48}[m.attack])*(1.5 if emotion.kind==1 else 1.0))

func touches(m,x,top,bottom,width):
	if not m.active():return false
	var origin=Vector2(m.x,-height(m))
	var flip=Vector2(m.facing,1)
	var a=origin+m.pose.hand*flip
	var b=origin+m.pose.tip*flip
	for i in 17:
		var pt=a.lerp(b,i/16.0)
		if absf(pt.x-x)<=width and pt.y>=top and pt.y<=bottom:return true
	return false
