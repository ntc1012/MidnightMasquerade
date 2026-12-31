extends RefCounted

const INK=Color("101925")
const BACK=Color("394e60")
const EDGE=Color("8298a6")
const CLOTH=Color("223748")
var canvas:Node2D

func poly(points,color):
	canvas.draw_colored_polygon(PackedVector2Array(points),color)

func tapered(a,b,r,s,col):
	var n=(b-a).normalized().orthogonal()
	poly([a+n*r,b+n*s,b-n*s,a-n*r],col)
	canvas.draw_circle(a,r,col)
	canvas.draw_circle(b,s,col)

func leg(points,col):
	var knee=points[1]
	var foot=points[2]
	tapered(points[0],knee,2.8,1.8,col)
	tapered(knee,foot,1.9,1.25,col)
	var toe=foot+Vector2(4,clampf((-foot.y-2)*.22,0,2.5))
	tapered(foot+Vector2(0,.42),toe,1.5,.96,col)

func arm(start,elbow,hand,col):
	tapered(start,elbow,2.6,1.65,col)
	tapered(elbow,hand,1.7,1.1,col)
	canvas.draw_circle(hand,1.72,col)

func draw_body(node,m):
	canvas=node
	var p=m.pose
	var h=p.hip
	var n=p.neck
	var spin=m.attack==4 and m.elapsed>=107 and m.elapsed<257
	var pull=Vector2.ZERO
	if not m.lag.is_empty():
		var last=m.lag[0]
		pull=(last[0]-n+Vector2((last[1]-m.x)*m.facing,m.lift-last[2])).limit_length(9)
	var flap=sin(m.clock*8)*1.45
	var twist=0.0
	if m.attack==4:
		twist=smoothstep(89,178,m.elapsed)*(1-smoothstep(238,347,m.elapsed))
		flap+=sin(m.elapsed*.022)*twist*4
	var air=clampf(absf(pull.x)*.13+(.45 if m.running else 0.0),0,1)
	var tails=h+Vector2(-9-9*air,12-9*air+flap)+pull*.6
	if m.attack==9:tails.y=minf(tails.y,-1)
	tapered(h+Vector2(0,-2),tails,4.3,.4,CLOTH)
	leg(p.legs[1],BACK)
	arm(p.shoulder,p.other,p.free,BACK)
	leg(p.legs[0],INK)
	var axis=(n-h).normalized()
	var side=axis.orthogonal()
	var chest=p.shoulder
	poly([h+side*3.7,h-side*3.7,chest-side*5.1,n,chest+side*5.1],INK)
	tapered(h-axis,h+axis*5,3.6,3.5,INK)
	var hem=tails+Vector2(4+twist*16,1.6)
	tapered(h,hem,3.8,.6,INK)
	canvas.draw_line(h-side*3,h+side*3,CLOTH,1)
	# Two scarf ends inherit the neck's pose from roughly two frames ago.
	var scarf=n+Vector2(-11-4*air,3+flap-3*air)+pull*.62
	scarf.x+=twist*19
	var end=scarf+Vector2(-9+twist*17,3+sin(m.clock*7-1)*2-5*air)+pull*.4
	if m.attack==9:
		scarf.y=minf(scarf.y,-2)
		end.y=minf(end.y,-2)
	tapered(n,scarf,2.1,1.55,CLOTH)
	tapered(scarf,end,1.55,.25,CLOTH)
	tapered(scarf,scarf+Vector2(-6,6-air*3),1,.2,BACK)
	var c=p.head
	if m.attack==9:c=n+Vector2(4,-3)
	var face=-1 if spin else 1
	canvas.draw_circle(c,3.85,INK)
	var hair=[]
	for v in [Vector2(-3,3),Vector2(-5,-2),Vector2(-3,-1),Vector2(-5,-4),Vector2(-1,-3.6),Vector2(2,-4.5),Vector2(4,-2),Vector2(3,-1),Vector2(4.4,1),Vector2(3.2,1),Vector2(2.6,3.7),Vector2(0,3.4)]:
		hair.append(c+Vector2(v.x*face,v.y))
	poly(hair,INK)
	tapered(n-Vector2(2,0),n+Vector2(2,0),2,1.5,CLOTH)
	if not spin and m.attack!=9:
		canvas.draw_line(c+Vector2(1,-.3),c+Vector2(3.6,-.6),Color("dae9ef"),.82)
	arm(chest,p.elbow,p.hand,INK)
	canvas.draw_line(p.hand.lerp(p.elbow,.32),p.hand.lerp(p.elbow,.4),EDGE,2.7)
