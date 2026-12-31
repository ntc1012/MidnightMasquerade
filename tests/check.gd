extends SceneTree
const Model=preload("res://player/motion.gd")
var failures=[]
var depth=-100.0
var stretch=0.0
var samples=0

func check(ok,msg):
	if not ok and msg not in failures:failures.append(msg)

func inspect(m):
	samples+=1
	var p=m.pose
	depth=maxf(depth,p.tip.y)
	var length=p.tip.distance_to(p.hand)
	if m.attack==4:
		check(length>7 and length<30.01,"projected blade")
	else:check(is_equal_approx(length,30.0),"blade length")
	for leg in p.legs:
		stretch=maxf(stretch,leg[1].distance_to(leg[2])-13.6)
		check(leg[2].y<=-1.99,"floor contact")
	check(absf(p.hand.distance_to(p.elbow)-8)<.01,"wrist")

func _init():
	var m=Model.new()
	m.step(0,0)
	check(absf(m.pose.head.y+4+40)<1,"48px height")
	var a=Model.sample(Model.DOWN,Model.LINK)
	var b=Model.sample(Model.UP,0)
	for i in range(1,a.size()):check(is_equal_approx(a[i],b[i]),"combo continuity")
	for direction in [-1,1]:
		m=Model.new()
		for i in 260:
			m.step(.005,direction)
			inspect(m)
		check(m.facing==direction and absf(m.x-320-direction*148.2)<.1,"run")
		for i in 40:
			m.step(.005,0)
			inspect(m)
	for stamp in [-1,20,90,170,236,260,300]:
		m=Model.new()
		m.step(0,0)
		m.strike()
		var hits=[]
		for i in 900:
			if i==stamp:m.strike()
			m.step(.001,-1 if i<200 else 0)
			if i<200:check(m.facing==1,"locked direction")
			if m.active() and m.attack not in hits:hits.append(m.attack)
			inspect(m)
		check(hits==([1,2] if stamp>=60 else [1]),"buffer at %d"%stamp)
		check(m.attack==0 and m.trail.is_empty(),"recovery")
	for i in 60:
		m=Model.new()
		for j in 30+i:m.step(.005,1)
		m.strike()
		for j in 80:
			m.step(.005,0)
			inspect(m)
	for id in range(1,4):
		var from=Model.sample(Model.CLIPS[id],Model.LINKS[id])
		var to=Model.CLIPS[id+1][0]
		for col in range(1,from.size()):
			check(is_equal_approx(from[col],to[col]),"link %d"%id)
	for direction in [-1,1]:
		for late in [false,true]:
			m=Model.new()
			m.step(0,0)
			m.facing=direction
			m.strike()
			var order=[]
			for step in 2000:
				if m.attack in [1,2,3] and m.elapsed==Model.LINKS[m.attack]+(35 if late else -88):
					m.strike()
				m.step(.001,0)
				inspect(m)
				if m.active() and m.attack not in order:order.append(m.attack)
			check(order==[1,2,3,4] and m.attack==0,"four strikes")
			check(absf(m.x-320-42*direction)<.01,"lunge")
	for id in range(5,10):
		m=Model.new()
		m.step(0,0)
		m.action(id)
		var apex=0.0
		for i in 950:
			m.step(.001,0)
			apex=maxf(apex,m.lift)
			inspect(m)
			if m.pose.tip.y>0.1:check(false,"floor %d"%id)
		check(m.attack==(9 if id==9 else 0),"action end %d"%id)
		if id==5:check(apex>=37 and m.lift==0,"jump")
		if id==6:check(m.x==376,"dodge")
	m=Model.new()
	m.strike()
	m.step(.13,0)
	m.action(6)
	check(m.attack==1,"cannot cancel active")
	m.step(.06,0)
	m.action(6)
	check(m.attack==6,"cancel recovery")
	check(depth<.1,"blade below floor")
	check(stretch<.1,"leg reach")
	print(samples," samples | max tip Y ",depth," | max stretch ",stretch," | failures ",failures)
	quit(0 if failures.is_empty() else 1)
