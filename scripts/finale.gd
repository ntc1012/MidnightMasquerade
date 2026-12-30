extends RefCounted
# The kill and payout are committed immediately. Only presentation time slows.
const FREEZE=0.15
const SLOW=0.30
const DURATION=1.05
var actor
var elapsed=0.0
var origin=Vector2.ZERO
var focus=Vector2.ZERO

func active():
	return is_instance_valid(actor)

func begin(g,m):
	actor=m.a
	actor.self_modulate=Color.WHITE
	actor.modulate=Color.WHITE
	actor.casting=false
	actor.stunned=false
	elapsed=0.0
	origin=g.cam.position
	focus=actor.position.lerp(g.hero.position-Vector2(0,36),0.36)
	focus.x=clampf(focus.x,375,g.WIDTH-375)
	focus.y=clampf(focus.y,110,174)
	g.cam.offset=Vector2.ZERO
	g.bolts.clear()
	g.frozen=FREEZE
	for child in g.get_children():
		if child is AnimatedSprite2D:child.speed_scale=0

func finish(g):
	if active():actor.queue_free()
	actor=null
	g.cam.zoom=Vector2.ONE*g.render_scale*g.framing.ZOOM
	g.cam.offset=Vector2.ZERO
	g.framing.ratio=1.0
	g.frozen=0
	g.hud.queue_redraw()

func step(g,dt):
	elapsed+=dt
	if elapsed>=DURATION:
		finish(g)
		return
	g.frozen=maxf(0,FREEZE-elapsed)
	if elapsed<FREEZE:return
	var speed=0.24 if elapsed<FREEZE+SLOW else 1.0
	var t=(elapsed-FREEZE)/(DURATION-FREEZE)
	actor.dissolve=clampf((elapsed-FREEZE-SLOW*0.76)/0.64,0,1)
	actor.queue_redraw()
	g.time+=dt*speed
	for child in g.get_children():
		if child is AnimatedSprite2D:child.speed_scale=child.get_meta("rate",1.0)*speed
	g.vfx.foes.tick(dt*speed)
	g.vfx.tick(g)
	if not g.framing.reduced:
		g.framing.ratio=1+0.075*sin(t*PI)
		g.cam.zoom=Vector2.ONE*g.render_scale*g.framing.ZOOM*g.framing.ratio
		g.cam.position=origin.lerp(focus,smoothstep(0,0.8,t)).round()
		g.framing.parallax(g)
	g.queue_redraw()
	g.hud.queue_redraw()
