extends RefCounted
# Pose columns: ms, hip xy, lean, sword wrist xy from shoulder, blade angle,
# free wrist xy, rear ankle xy, lead ankle xy. Floor at zero, up is negative.
const REST=[0,0,-26,6,9,12,118,11,6,-9,-2,9,-2]
const LOW=[240,5,-22,27,11,8,121,-11,9,-9,-2,16,-2]
const DOWN=[
 REST,
 [46,-3,-24,-11,1,-8,5,13,4,-9,-2,10,-4],
 [82,-2,-23,-18,-6,-11,-65,15,1,-9,-2,13,-6],
 [105,2,-22,2,4,-14,-31,12,6,-9,-2,16,-2],
 [131,6,-22,29,15,-4,66,-6,13,-9,-2,16,-2],
 [154,7,-21,38,15,5,111,-13,6,-9,-2,16,-2],
 [188,7,-21,37,12,8,122,-13,8,-9,-2,16,-2],
 LOW,
 [318,2,-24,16,9,10,122,-3,13,-9,-2,12,-6],
 [396,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const UP=[
 [0,5,-22,27,11,8,121,-11,9,-9,-2,16,-2],
 [54,2,-19,32,5,8,121,-7,12,-9,-2,16,-2],
 [84,6,-21,22,13,7,116,-11,9,-9,-2,16,-2],
 [111,7,-22,12,15,-1,74,-13,6,-9,-2,16,-2],
 [139,7,-24,-7,12,-10,14,-9,11,-8,-3,16,-2],
 [175,6,-26,-17,4,-14,-40,-6,13,-5,-5,16,-2],
 [235,5,-26,-13,4,-11,-51,4,12,-5,-3,16,-2],
 [319,3,-24,6,13,-3,28,9,8,-8,-2,16,-2],
 [378,1,-25,12,13,7,97,12,5,-9,-2,12,-6],
 [459,0,-26,6,9,12,118,11,6,-9,-2,9,-2]]
const CLIPS=[[],DOWN,UP]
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

func strike():
	if attack==0:
		entry=values.duplicate()
		attack=1
		elapsed=0
		running=false
		buffer=0
		trail.clear()
	elif attack==1 and elapsed>=LINK and elapsed<=310:
		late_start=values.duplicate()
		attack=2
		elapsed=0
		buffer=0
		trail.clear()
	else:buffer=BUFFER

func step(dt,axis):
	clock+=dt
	var ms=dt*1000.0
	if attack:
		elapsed+=ms
		if attack==1 and buffer>0 and elapsed>=LINK and elapsed-ms<=LINK:
			attack=2
			elapsed-=LINK
			late_start.clear()
			buffer=0
			trail.clear()
		elif elapsed>=CLIPS[attack][-1][0]:
			var repeat_attack=buffer>0
			attack=0
			elapsed=0
			trail.clear()
			values=REST.duplicate()
			blend=1
			if repeat_attack:strike()
	buffer=maxf(0,buffer-ms)
	if attack:
		values=sample(CLIPS[attack],elapsed)
		if attack==2 and not late_start.is_empty() and elapsed<54:
			values=mix_pose(late_start,values,elapsed/54.0)
		if attack==1 and elapsed<46:
			values=mix_pose(entry,values,elapsed/46.0)
	else:
		var move=axis!=0
		if move!=running:
			entry=values.duplicate()
			blend=0
			running=move
		if move:
			facing=axis
			x=clampf(x+axis*SPEED*dt,56,584)
			beat=fposmod(beat+SPEED*dt/STRIDE,1.0)
		blend=minf(1,blend+dt*11)
		values=locomotion()
		if blend<1:values=mix_pose(entry,values,smoothstep(0,1,blend))
	solve(values)

func solve(v):
	var h=Vector2(v[1],v[2])
	var neck=h+Vector2.UP.rotated(deg_to_rad(v[3]))*14
	var shoulder=neck.lerp(h,.21)
	var hand=shoulder+Vector2(v[4],v[5]).limit_length(15.98)
	var free=shoulder+Vector2(v[7],v[8]).limit_length(15.98)
	var blade=Vector2.UP.rotated(deg_to_rad(v[6]))
	var tip=hand+blade*30
	pose={"hip":h,"neck":neck,"head":neck+Vector2(1,-4.2),"shoulder":shoulder,
		"hand":hand,"elbow":joint(shoulder,hand,8,1),"free":free,"other":joint(shoulder,free,8,1),
		"tip":tip,"blade":blade,"legs":[]}
	for i in 2:
		var foot=Vector2(v[9+i*2],v[10+i*2])
		var socket=h+Vector2(i*3-1.5,0)
		pose.legs.append([socket,joint(socket,foot,13.6,-1),foot])
	if active():
		trail.append([tip,hand,clock])
	while not trail.is_empty() and clock-trail[0][2]>0.075:trail.pop_front()

func active():
	return (attack==1 and elapsed>=102 and elapsed<=160) or (attack==2 and elapsed>=83 and elapsed<=145)
