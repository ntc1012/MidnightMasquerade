extends RefCounted

const SPAN={"freeze":0.45,"stun":0.35,"lift":0.35,"pull":0.15}

# The return value is guard damage to add to the triggering hit.
func apply(g,m,kind,seconds=0.0,distance=0.0):
	if m.boss or (m.mini and kind=="pull"):
		m.resist_until=g.time+0.55
		g.reactions.stats.resisted+=1
		if m.get("resist_guard",0.0)>g.time or m.immune>0:return 0
		m.resist_guard=g.time+3.0
		return 1
	if m.get("cc","")!="" or m.get("cc_ready",0.0)>g.time:
		m.resist_until=g.time+0.55
		g.reactions.stats.resisted+=1
		return 0
	var span=(seconds if seconds>0 else SPAN[kind])*(0.5 if m.mini else 1.0)
	m.cc=kind
	m.cc_end=g.time+span
	m.cc_span=span
	m.cc_origin=m.a.position
	var dx=g.hero.position.x-m.a.position.x
	m.pull_to=m.a.position.x+signf(dx)*minf(distance,maxf(0,absf(dx)-34))
	m.state=3
	m.wait=0
	g.reactions.stats.controls+=1
	return 0

func finish(g,m):
	if m.get("cc","")=="":return
	if m.cc=="lift":m.a.position.y=m.cc_origin.y
	if m.cc=="pull":m.a.position.x=m.pull_to
	m.cc=""
	m.cc_ready=g.time+2.5
	m.exposed=g.time+2.0
	m.a.modulate=m.tint

func step(g,m,dt):
	if m.get("cc","")=="":return false
	if g.time+0.00001>=m.cc_end:
		finish(g,m)
		return false
	var t=clampf(1-(m.cc_end-g.time)/m.cc_span,0,1)
	match m.cc:
		"pull":m.a.position.x=lerpf(m.cc_origin.x,m.pull_to,1-pow(1-t,3))
		"lift":m.a.position.y=m.cc_origin.y-38*sin(t*PI)
		"freeze":m.a.modulate=Color("81deff")
	g.reactions.stats.control_seconds+=dt
	m.wait=maxf(0,m.wait-dt)
	return true

func speed(g,m):
	if m.boss:return 1.0
	if m.get("slow_until",0.0)>g.time or g.reactions.live(g,m,1):
		return 0.825 if m.mini else 0.65
	return 1.0
