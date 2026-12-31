extends RefCounted
# Pose columns: ms, hip xy, lean, sword wrist xy from shoulder, blade angle,
# free wrist xy, rear ankle xy, lead ankle xy. Floor at zero, up is negative.
const REST=[0,0,-26,6,9,12,118,11,6,-9,-2,9,-2]
const LOW=[240,5,-22,27,11,8,121,-11,9,-9,-2,16,-2]
const DOWN=[
 REST,
 [46,-3,-24,-11,1,-8,5,13,4,-9,-2,10,-4],
 [82,-2,-23,-18,-6,-11,-65,15,1,-9,-2,13,-6],
 [105,3,-22,5,3,-14,-35,12,6,-9,-2,16,-2],
 [131,6,-22,29,15,-4,66,-6,13,-9,-2,16,-2],
 [154,7,-21,38,15,5,111,-13,6,-9,-2,16,-2],
 [188,7,-21,37,12,8,122,-13,8,-9,-2,16,-2],
 LOW,
 [318,2,-24,16,9,10,122,-3,13,-9,-2,12,-6],
 [396,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const UP=[
 [0,5,-22,27,11,8,121,-11,9,-9,-2,16,-2],
 [54,2,-19,32,5,8,121,-7,12,-9,-2,16,-2],
 [84,6,-21,19,12,7,118,-11,9,-9,-2,16,-2],
 [111,7,-22,12,15,-1,74,-13,6,-9,-2,16,-2],
 [139,7,-24,-7,12,-10,14,-9,11,-8,-3,16,-2],
 [175,6,-26,-17,4,-14,-40,-6,13,-5,-5,16,-2],
 [235,5,-26,-13,4,-11,-51,4,12,-5,-3,16,-2],
 [319,3,-24,6,13,-3,28,9,8,-8,-2,16,-2],
 [378,1,-25,12,13,7,97,12,5,-9,-2,12,-6],
 [459,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const THRUST=[
 [0,5,-26,-13,4,-11,-51,4,12,-5,-3,16,-2],
 [67,-3,-22,-9,2,6,60,14,1,-11,-2,13,-5],
 [108,-4,-20,9,-5,8,84,15,-2,-11,-2,12,-7],
 [145,4,-19,35,11,2,87,-6,11,-16,-5,17,-4],
 [185,6,-18,46,16,0,90,-15,0,-16,-4,19,-2],
 [238,6,-18,42,15,1,92,-14,5,-16,-2,19,-2],
 [288,4,-21,28,12,5,97,-11,8,-12,-5,19,-2],
 [370,1,-24,13,10,9,113,1,13,-9,-2,14,-7],
 [464,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const SPIN=[
 [0,4,-21,28,12,5,97,-11,8,-12,-5,19,-2],
 [85,0,-19,20,4,9,80,14,-2,-11,-2,16,-5],
 [151,-4,-21,-16,-12,5,-91,8,9,-11,-2,8,-9],
 [199,-3,-22,-23,-15,-2,-104,9,7,-11,-2,13,-5],
 [234,2,-22,7,-9,2,-53,12,6,-11,-2,17,-2],
 [267,5,-21,27,10,1,36,-8,11,-11,-2,17,-2],
 [292,7,-19,42,16,0,89,-15,2,-11,-2,17,-2],
 [335,7,-17,52,14,6,115,-15,3,-11,-2,17,-2],
 [414,6,-18,43,11,7,117,-12,8,-11,-2,17,-2],
 [540,1,-23,21,8,10,115,1,14,-9,-2,13,-7],
 [666,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const JUMP=[REST,
 [75,-2,-18,32,10,9,110,-9,11,-9,-2,9,-2],
 [154,0,-27,12,10,-7,42,-11,8,-9,-3,9,-11],
 [317,0,-23,24,14,-3,69,-13,6,-14,-9,13,-14],
 [500,0,-24,15,11,7,99,-12,10,-12,-6,11,-3],
 [566,2,-16,40,12,4,110,-11,8,-10,-2,12,-2],
 [705,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const DODGE=[REST,
 [55,-4,-17,26,8,5,97,13,0,-11,-2,9,-4],
 [125,3,-12,68,13,-3,80,-15,2,-18,-5,17,-2],
 [200,5,-15,53,14,1,98,-14,4,-15,-2,17,-2],
 [275,2,-20,27,11,7,108,-8,12,-11,-4,14,-6],
 [365,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const PARRY=[REST,
 [63,-3,-22,-7,11,7,14,7,8,-10,-2,11,-2],
 [117,3,-22,11,15,-2,-17,-9,10,-10,-2,14,-2],
 [196,3,-22,9,14,-2,-12,-8,10,-10,-2,14,-2],
 [329,1,-24,8,11,6,66,9,9,-9,-2,12,-5],
 [414,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const HURT=[REST,
 [72,-5,-22,-34,11,9,103,-11,7,-13,-3,9,-2],
 [155,-4,-20,-18,12,8,116,-9,10,-13,-2,9,-2],
 [332,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const FALL=[REST,HURT[1],
 [208,-4,-17,16,12,7,111,8,10,-14,-2,8,-2],
 [390,-4,-11,46,13,5,111,5,13,-16,-2,6,-2],
 [572,-4,-5,83,14,4,92,8,5,-22,-2,-12,-3],
 [810,-4,-4,90,14,3,90,9,3,-25,-2,-17,-2]]
const AIR=[REST,[48,-2,-22,-15,3,-10,-42,12,2,-12,-7,11,-10],
 [106,2,-21,28,14,-2,68,-12,7,-14,-8,12,-5],
 [154,4,-20,37,13,5,117,-13,4,-13,-5,13,-2],
 [278,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const RIPOSTE=[REST,[32,-2,-22,8,6,1,54,10,7,-11,-2,11,-4],
 [74,6,-20,33,16,0,85,-14,4,-13,-2,18,-2],
 [114,7,-19,40,15,3,103,-14,5,-13,-2,18,-2],
 [310,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
var tired=false
var pace=1.0
var air_time=0.0
var links=[]
var land=0.0
var brake=0.0
var serial=0
var turn_time=0.0
const CLIPS=[[],DOWN,UP,THRUST,SPIN,JUMP,DODGE,PARRY,HURT,FALL,AIR,RIPOSTE]
const LABELS=["IDLE","01   /   DOWN","02   /   RISE","03   /   THRUST","04   /   SPIN","JUMP","DODGE","PARRY","HURT","FALL","AIR","RIPOSTE"]
const LINKS=[0,240,235,288]
const LATE=[0,310,309,366]
const ACTIVE=[Vector2.ZERO,Vector2(102,160),Vector2(83,145),Vector2(135,217),Vector2(212,335)]
var lift=0.0
var lag=[]
var action_x=0.0
const BUFFER=180.0
const LINK=240.0
const SPEED=114.0
const STRIDE=48.0
var x=320.0
var facing=1
var clock=0.0
var beat=0.0
var attack=0
var elapsed=0.0
var buffer=0.0
var late_start=[]
var trail=[]
var pose={}
var running=false
var entry=[]
var blend=1.0
var values=REST.duplicate()

static func mix_pose(a,b,u):
	var out=[]
	for i in a.size():out.append(lerpf(a[i],b[i],u))
	return out

static func sample(keys,t):
	for i in range(1,keys.size()):
		var a=keys[i-1]
		var b=keys[i]
		if t<=b[0]:return mix_pose(a,b,inverse_lerp(a[0],b[0],t))
	return keys[-1].duplicate()

# Analytic two-link IK adapted from the Vigil IV study. No textures.
static func joint(a,c,length,side):
	var d=(c-a).limit_length(length*2)
	return a+d*.5+Vector2(-d.y,d.x).normalized()*side*sqrt(maxf(0,length*length-d.length_squared()*.25))

static func ankle(phase):
	if phase<0.43:return Vector2(10.32-phase*STRIDE,-2)
	var u=(phase-.43)/.57
	return Vector2(lerpf(-10.32,10.32,smoothstep(.22,1,u))-4*sin(TAU*u),-2-11*sin(PI*u))

func locomotion():
	var row=REST.duplicate()
	if running:
		var a=ankle(beat)
		var c=ankle(fposmod(beat+.5,1.0))
		var swing=cos(beat*TAU)
		row=[0,0,-24+1.7*sin(beat*TAU*2),21+3*sin(beat*TAU*2),
			11-3*swing,8+3*swing,107-9*swing,
			-1+13*swing,9-3*swing,a.x,a.y,c.x,c.y]
	else:
		row[2]+=sin(clock*3.6)*.6
		row[5]+=sin(clock*3.6-.6)*.65
		row[6]+=sin(clock*3.6-.9)*2
	return row

func begin(id):
	serial+=1
	entry=values.duplicate()
	action_x=x
	attack=id
	elapsed=0
	running=false
	buffer=0
	trail.clear()
	late_start.clear()

func strike():
	if attack==5 and lift>6:
		air_time=elapsed
		begin(10)
	elif attack==0:
		begin(1)
	elif attack<4 and elapsed>=LINKS[attack] and elapsed<=LATE[attack]:
		begin(attack+1)
		late_start=entry
	elif attack<=4:
		buffer=BUFFER

func action(id):
	if attack==9:return
	if attack==0 or id>=8 or (id==6 and attack<=4 and elapsed>ACTIVE[attack].y):
		begin(id)

func step(dt,axis):
	clock+=dt
	var ms=dt*1000.0
	if attack:
		elapsed+=ms
		if attack<4 and buffer>0 and elapsed>=LINKS[attack] and elapsed-ms<=LINKS[attack]:
			var extra=elapsed-LINKS[attack]
			begin(attack+1)
			elapsed=extra
		elif attack==10 and elapsed>=278 and air_time+elapsed<532:
			attack=5
			elapsed+=air_time
			trail.clear()
		elif elapsed>=CLIPS[attack][-1][0] and attack!=9:
			var repeat_attack=buffer>0
			attack=0
			elapsed=0
			trail.clear()
			values=REST.duplicate()
			blend=1
			if repeat_attack:strike()
	buffer=maxf(0,buffer-ms)
	lift=0
	if attack:
		var keys=CLIPS[attack]
		values=sample(keys,elapsed)
		if (attack==1 or attack>=5 or not late_start.is_empty()) and elapsed<keys[1][0]:
			values=mix_pose(entry,values,elapsed/keys[1][0])
		if attack==10:
			var u=clampf((air_time+elapsed-84)/448,0,1)
			lift=152*u*(1-u)
			x=clampf(x+axis*dt*SPEED*pace,64,576)
			if u>=1:land=.14
		elif attack==11:
			x=clampf(action_x+facing*26*smoothstep(32,86,elapsed),64,576)
		elif attack==3:
			x=clampf(action_x+facing*42*smoothstep(108,190,elapsed),64,576)
		elif attack==5:
			var u=clampf((elapsed-84)/448.0,0,1)
			lift=4*38*u*(1-u)
			x=clampf(x+axis*dt*SPEED*pace,64,576)
		elif attack==6:
			x=clampf(action_x+facing*56*smoothstep(55,201,elapsed),64,576)
		elif attack==8:
			x=clampf(action_x-facing*9*smoothstep(0,100,elapsed),64,576)
	else:
		var move=axis!=0
		if move and facing!=axis:
			turn_time=.11
			beat=0
		if running and not move:brake=.13
		if move!=running:
			entry=values.duplicate()
			blend=0
			running=move
		if move:
			facing=axis
			x=clampf(x+axis*SPEED*pace*dt,64,576)
			beat=fposmod(beat+SPEED*pace*dt/STRIDE,1.0)
		blend=minf(1,blend+dt*11)
		values=locomotion()
		if blend<1:values=mix_pose(entry,values,smoothstep(0,1,blend))
		if tired and not move:
			values[3]+=14+sin(clock*7)*4
			values[2]+=2
			values[6]-=6
		values[3]+=brake*120-turn_time*140
		values[2]+=land*32+turn_time*20
	land=maxf(0,land-dt)
	brake=maxf(0,brake-dt)
	turn_time=maxf(0,turn_time-dt)
	solve(values)
	scarf(dt)
	lag.append([pose.neck,x,lift,clock])
	while lag.size()>1 and clock-lag[0][3]>.036:lag.pop_front()

func solve(v):
	var h=Vector2(v[1],v[2])
	var neck=h+Vector2.UP.rotated(deg_to_rad(v[3]))*14
	var shoulder=neck.lerp(h,.21)
	var hand=shoulder+Vector2(v[4],v[5]).limit_length(15.98)
	var free=shoulder+Vector2(v[7],v[8]).limit_length(15.98)
	var blade=Vector2.UP.rotated(deg_to_rad(v[6]))
	# Project the final swing onto a shallow ellipse, keeping a 30 px blade in local space.
	var reach=blade*30
	if attack==4:
		var amount=smoothstep(146,199,elapsed)*(1-smoothstep(290,347,elapsed))
		reach.y*=1.0-.76*amount
	var tip=hand+reach
	pose={"hip":h,"neck":neck,"head":neck+Vector2(1,-4.2),"shoulder":shoulder,
		"hand":hand,"elbow":joint(shoulder,hand,8,1),"free":free,"other":joint(shoulder,free,8,1),
		"tip":tip,"blade":reach.normalized(),"legs":[]}
	for i in 2:
		var foot=Vector2(v[9+i*2],v[10+i*2])
		var socket=h+Vector2(i*3-1.5,0)
		pose.legs.append([socket,joint(socket,foot,13.6,-1),foot])
	if active():
		trail.append([tip,hand,clock,x])
	while not trail.is_empty() and clock-trail[0][2]>0.075:trail.pop_front()

# Verlet chain in world space, fixed distance constraints from the collar.
func scarf(dt):
	var anchor=Vector2(x+pose.neck.x*facing,pose.neck.y-lift)
	if links.is_empty():
		for i in 7:
			var q=anchor+Vector2(-i*3*facing,i)
			links.append([q,q])
	links[0][0]=anchor
	for i in range(1,7):
		var pt=links[i]
		var prev=pt[0]
		pt[0]+=(prev-pt[1])*.94+Vector2(-facing*(260+sin(clock*6+i)*70),125+cos(clock*8-i)*95)*dt*dt
		pt[1]=prev
	for i in range(1,7):
		var parent=links[i-1][0]
		links[i][0]=parent+(links[i][0]-parent).normalized()*3.4
		links[i][0].y=minf(-1,links[i][0].y)

func active():
	if attack==10:return elapsed>=85 and elapsed<=157
	if attack==11:return elapsed>=54 and elapsed<=120
	return attack>0 and attack<5 and elapsed>=ACTIVE[attack].x and elapsed<=ACTIVE[attack].y
