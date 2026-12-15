extends RefCounted

const ZOOM=0.8
const HALF=Vector2(400,225)
const STREET=156.0
var aim=0.0
var height=STREET

func reset(g,room=false):
	aim=0.0
	height=STREET
	g.cam.offset=Vector2.ZERO
	g.cam.zoom=Vector2.ONE*g.render_scale*(1.0 if room else ZOOM)
	g.stroll=0.0 if room else clampf(g.hero.position.x-HALF.x,0,g.WIDTH-2*HALF.x)
	g.cam.position=Vector2(320,180) if room else Vector2(HALF.x+g.stroll,height)
	for layer in g.layers:
		layer.scale=Vector2.ONE if room else Vector2(1.28,1.4)
		layer.position=Vector2.ZERO
	if not room:parallax(g)
	g.cam.reset_smoothing()
	g.cam.force_update_scroll()

func follow(g,dt):
	if g.book.stop:return
	var pos=g.hero.position
	aim=lerpf(aim,g.face*72.0,1.0-exp(-dt*5.0))
	var target=clampf(pos.x+aim-HALF.x,0,g.WIDTH-2*HALF.x)
	g.stroll=lerpf(g.stroll,target,1.0-exp(-dt*9.5))
	# Ignore a normal single jump. Settle onto a new floor on landing.
	# On the upper route show more of the descent below the player.
	var desired=STREET+(pos.y-g.FLOOR_Y)*0.7
	if not g.hero.is_on_floor():
		var anchor=clampf(pos.y-desired,38.0,132.0)
		desired=clampf(height,pos.y-anchor-48.0,pos.y-anchor+62.0)
	desired=clampf(desired,-105,STREET)
	height=lerpf(height,desired,1.0-exp(-dt*8.0))
	# Keep the head and landing area out of the HUD during fast descents.
	height=clampf(height,pos.y-177.0,pos.y+36.0)
	height=minf(height,STREET)
	g.cam.position=Vector2(round(g.stroll)+HALF.x,round(height))
	parallax(g)

func parallax(g):
	var corner=g.cam.position-HALF
	for i in 4:
		var drift=(STREET-g.cam.position.y)*[0.025,0.06,0.10,0.14][i]
		g.layers[i].position=Vector2(round(corner.x*(1-[0.08,0.33,0.61,0.91][i])),round(corner.y-43+drift))
