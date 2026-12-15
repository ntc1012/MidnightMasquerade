extends Node2D

# Pose coordinates are relative to the soles, facing right.
const INK = Color("0c0b19")
const NAVY = Color("242239")
const SLATE = Color("464966")
const LILAC = Color("8586a3")
const BONE = Color("fff1da")
const RED = Color("ff3047")
const WINE = Color("ac142f")

var clock := 0.0
var phase := 0.0
var run := 0.0
var air := 0.0
var rush := 0.0
var land := 0.0
var falling := 0.0
var second := false
var grounded := true

func step(dt:float, vel:Vector2, floor_now:bool, facing:int, dash:bool, jumps:int):
	clock += dt
	scale.x = facing
	if floor_now and not grounded: land = 1.0
	grounded = floor_now
	land = move_toward(land,0,dt*5.4)
	rush = move_toward(rush,float(dash),dt*(32 if dash else 10))
	air = move_toward(air,float(not grounded),dt*12)
	if not grounded and not dash:
		falling = smoothstep(-390,410,vel.y)
		second = jumps == 0
	run = move_toward(run,minf(absf(vel.x)/535,1),dt*9)
	if grounded and not dash: phase = fposmod(phase+dt*absf(vel.x)/222,1)
	queue_redraw()

func poly(c:Color, a:Array):
	draw_colored_polygon(PackedVector2Array(a),c)

func line(c:Color, w:float, a:Array):
	draw_polyline(PackedVector2Array(a),c,w,true)

func frame(at:Vector2,angle:float=0):
	draw_set_transform(at,angle)

func shoe(at:Vector2,angle:float,near:bool):
	frame(at,angle)
	var white = BONE if near else LILAC
	poly(INK,[Vector2(-14,-8),Vector2(7,-10),Vector2(16,-3),Vector2(25,2),Vector2(26,10),Vector2(17,13),Vector2(-15,13)])
	poly(white,[Vector2(-12,-6),Vector2(4,-8),Vector2(12,0),Vector2(23,4),Vector2(23,8),Vector2(-12,8)])
	poly(SLATE,[Vector2(-12,-3),Vector2(0,2),Vector2(12,-1),Vector2(4,6),Vector2(-12,5)])
	line(white,3,[Vector2(-13,10),Vector2(13,10),Vector2(23,8)])
	line(RED if near else WINE,3,[Vector2(-12,2),Vector2(-5,2)])

func leg(hip:Vector2,near:bool):
	var side := -1 if near else 1
	var t := fposmod(phase+(0.0 if near else 0.5),1)
	# Stance travels backwards at ground speed. Recovery arcs above the floor.
	var u := clampf((t-0.34)/0.66,0,1)
	var foot := Vector2(38-222*t,-12) if t<0.34 else Vector2(-38+76*smoothstep(0,1,u)-24*sin(TAU*u),-12-44*sin(PI*u))
	var ankle := Vector2(20*side,-12).lerp(foot,run)
	var lead := near != second
	var target := Vector2(29,-64).lerp(Vector2(22,-17),falling) if lead else Vector2(-39,-26).lerp(Vector2(-34,-47),falling)
	ankle = ankle.lerp(target,air).lerp(Vector2(-65,-19) if near else Vector2(34,-16),rush)
	ankle.y = minf(ankle.y, -12.0-10*air*(1-rush))
	var vec := ankle-hip
	var knee := hip+vec*0.5+vec.normalized().orthogonal()*sqrt(maxf(0,43*43-vec.length_squared()*0.25))
	var cloth := NAVY if near else Color("171626")
	for bone in [[hip,knee],[knee,ankle]]:
		var d:Vector2 = bone[1]-bone[0]
		frame(bone[0],d.angle()-PI/2)
		var h := d.length()
		poly(INK,[Vector2(-17,-6),Vector2(15,-7),Vector2(17,h-10),Vector2(12,h+5),Vector2(-14,h+4),Vector2(-18,h-10)])
		poly(cloth,[Vector2(-14,-4),Vector2(12,-5),Vector2(14,h-10),Vector2(10,h+2),Vector2(-11,h+2),Vector2(-15,h-9)])
		poly(SLATE if near else NAVY,[Vector2(-14,-2),Vector2(-8,1),Vector2(-11,h-13),Vector2(3,h-8),Vector2(-14,h-8)])
		if near and bone[0]==hip:
			poly(SLATE,[Vector2(-12,11),Vector2(6,11),Vector2(6,26),Vector2(-9,29)])
			line(LILAC,1.5,[Vector2(-11,14),Vector2(6,14)])
	shoe(ankle,lerpf(sin(u*PI)*0.95*run,0.35 if lead else 0.85,air)*(1-rush),near)

func arm(shoulder:Vector2,near:bool,b:float):
	var sign_side := 1 if near else -1
	var wave := -cos(TAU*phase)*sign_side
	var upper := lerpf(0.37*sign_side+b*0.15,0.31-wave*1.05,run)
	var lower := lerpf(-0.19+b*0.19,-1.12-wave*0.95,run)
	upper = lerpf(upper,1.25 if near else -0.67,air)
	lower = lerpf(lower,0.35+falling if near else -2.19+falling,air)
	upper = lerpf(upper,1.77 if near else -0.67,rush)
	lower = lerpf(lower,1.34 if near else -2.4,rush)
	var cloth := SLATE if near else NAVY
	frame(shoulder,upper)
	draw_circle(Vector2.ZERO,16,INK)
	poly(INK,[Vector2(-16,-3),Vector2(15,-5),Vector2(17,32),Vector2(7,42),Vector2(-17,37)])
	poly(cloth,[Vector2(-13,-2),Vector2(-7,-12),Vector2(6,-12),Vector2(12,-5),Vector2(14,31),Vector2(-14,35)])
	if near:
		line(LILAC,2,[Vector2(-12,17),Vector2(-12,-3),Vector2(-6,-10),Vector2(1,-10)])
		poly(INK,[Vector2(-9,4),Vector2(7,4),Vector2(7,20),Vector2(-9,20)])
		line(BONE,2,[Vector2(-6,15),Vector2(-3,8),Vector2(0,15),Vector2(4,8)])
	var elbow := shoulder+Vector2(0,32).rotated(upper)
	frame(elbow,lower)
	poly(INK,[Vector2(-15,-5),Vector2(12,-8),Vector2(16,16),Vector2(10,29),Vector2(7,40),Vector2(-3,44),Vector2(-9,37),Vector2(-10,28),Vector2(-16,18)])
	poly(cloth,[Vector2(-12,-4),Vector2(9,-5),Vector2(13,15),Vector2(7,24),Vector2(-9,23),Vector2(-13,15)])
	poly(NAVY,[Vector2(-12,0),Vector2(5,9),Vector2(-7,9),Vector2(7,21),Vector2(-9,21)])
	line(RED if near else WINE,4,[Vector2(-9,26),Vector2(9,26)])
	line(LILAC,2,[Vector2(5,32),Vector2(4,38),Vector2(0,40)])

func _draw():
	var b := sin(clock*2.55)
	var wind := sin(clock*4.3)
	var speed := maxf(run,rush)
	var squat := sin(land*PI)
	var hip := Vector2(-2+b*2*(1-speed),-89+b*2.4*(1-speed)+5*run*cos((phase-0.17)*TAU*2)*(1-air)+14*squat+28*rush)
	var tilt := 0.06+0.035*b+0.31*run+0.17*squat+0.68*rush
	var shoulder := hip+Vector2(0,-49-b*2.8).rotated(tilt)
	var neck := shoulder+Vector2(5,-7).rotated(tilt)
	frame(Vector2.ZERO)
	if rush>0:
		for i in 4:
			var y := -94+i*17
			poly(Color(1,0.08,0.2,rush*0.68),[Vector2(-210+i*29,y),Vector2(9,y-7),Vector2(-5,y+3)])
	leg(hip+Vector2(5,0),false)
	arm(shoulder+Vector2(11,2),false,-b)
	frame(hip,tilt*(1-rush))
	var tail := Vector2(-43-41*speed+wind*5,38-25*speed+6*b)
	poly(INK,[Vector2(-25,-35),Vector2(12,-29),Vector2(-14,29),tail,Vector2(-29,6)])
	poly(WINE,[Vector2(-24,-17),Vector2(-11,8),tail+Vector2(5,-4),Vector2(-27,4)])
	leg(hip-Vector2(6,0),true)
	frame(hip,tilt)
	poly(INK,[Vector2(-29,-39),Vector2(-19,-58),Vector2(18,-60),Vector2(30,-36),Vector2(25,12),Vector2(-34,12)])
	poly(NAVY,[Vector2(-25,-39),Vector2(-17,-54),Vector2(16,-53),Vector2(26,-32),Vector2(21,5),Vector2(-28,7)])
	poly(SLATE,[Vector2(-25,-36),Vector2(-20,-48),Vector2(13,-51),Vector2(-4,-22),Vector2(-17,-2),Vector2(-28,2)])
	poly(INK,[Vector2(13,-48),Vector2(21,-48),Vector2(24,6),Vector2(10,7)])
	line(BONE,2,[Vector2(13,-49),Vector2(8,-6),Vector2(11,6)])
	line(LILAC,2,[Vector2(-28,5),Vector2(18,4)])
	line(RED,4,[Vector2(-9,6),Vector2(-12-speed*9,29+wind*3)])
	frame(neck)
	for i in 2:
		var tip := Vector2(-57-65*speed-i*20,22+i*12-30*speed+25*rush+wind*8)
		var mid := Vector2(-39-19*speed,9+i*10+5*b+8*rush)
		poly(RED if i==1 else WINE,[Vector2(-8,0),mid-Vector2(0,6),tip,mid+Vector2(0,5),Vector2(-3,12)])
	poly(INK,[Vector2(-36,-12),Vector2(6,-16),Vector2(21,-2),Vector2(11,18),Vector2(-30,9)])
	poly(RED,[Vector2(-32,-8),Vector2(10,-8),Vector2(16,4),Vector2(10,13),Vector2(-15,5)])
	poly(WINE,[Vector2(-30,-4),Vector2(15,7),Vector2(8,15),Vector2(-23,8)])
	arm(shoulder+Vector2(-10,1),true,b)
	frame(neck+Vector2(4,-16),tilt*0.28+sin(clock*2.55-0.8)*0.049)
	# Black hair, ivory mask and a broken red line across the cheek.
	poly(INK,[Vector2(-15,21),Vector2(-24,19),Vector2(-20,11),Vector2(-30,14),Vector2(-23,1),Vector2(-32,3),Vector2(-22,-9),Vector2(-28,-11),Vector2(-13,-16),Vector2(-19,-23),Vector2(-4,-20),Vector2(4,-27),Vector2(6,-21),Vector2(20,-24),Vector2(16,-17),Vector2(29,-14),Vector2(23,-8),Vector2(27,0),Vector2(23,11),Vector2(14,23),Vector2(0,20)])
	poly(SLATE,[Vector2(-24,-10),Vector2(-9,-16),Vector2(-12,-20),Vector2(5,-16),Vector2(-11,-12),Vector2(-19,-3),Vector2(-15,-9)])
	poly(NAVY,[Vector2(-25,9),Vector2(-14,-5),Vector2(-17,7),Vector2(-7,3),Vector2(-17,16),Vector2(-16,10)])
	poly(BONE,[Vector2(-7,-5),Vector2(21,-11),Vector2(24,4),Vector2(14,20),Vector2(4,16),Vector2(-5,6)])
	poly(Color("d6bdc0"),[Vector2(-6,-2),Vector2(5,6),Vector2(14,19),Vector2(3,15),Vector2(-5,5)])
	poly(INK,[Vector2(-12,-10),Vector2(18,-15),Vector2(6,-4),Vector2(7,-10),Vector2(-3,1),Vector2(-3,-5),Vector2(-10,9)])
	poly(INK,[Vector2(4,0),Vector2(20,-4),Vector2(15,2),Vector2(10,3)])
	line(RED,2.6,[Vector2(1,5),Vector2(8,8),Vector2(8,13)])
	line(RED,2,[Vector2(20,4),Vector2(16,10)])


