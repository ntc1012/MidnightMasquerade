extends RefCounted

const ZOOM=0.8
const HALF=Vector2(400,225)
const STREET=156.0
var aim=0.0
var pulse=0.0
var intro=0.0
var ratio=1.0
var reduced=false
const DRIFT=[0.02,0.08,0.20,0.45]
func toggle(g):
	reduced=not reduced
	g.get_tree().set_meta("steady_camera",reduced)
	g.message("STEADY CAMERA" if reduced else "DYNAMIC CAMERA")
	g.cam.offset=Vector2.ZERO
	pulse=0.0
	intro=0.0

var height=STREET

func reset(g,room=false):
	aim=0.0
	reduced=g.get_tree().get_meta("steady_camera",false)
	pulse=0
	ratio=1
	intro=1.0 if g.book.node().kind in ["mini","boss"] and not reduced else 0.0
	height=STREET
	g.cam.offset=Vector2.ZERO
	g.cam.zoom=Vector2.ONE*g.render_scale*(1.0 if room else ZOOM)
	g.stroll=0.0 if room else clampf(g.hero.position.x-HALF.x,0,g.WIDTH-2*HALF.x)
	g.cam.position=Vector2(320,180) if room else Vector2(HALF.x+g.stroll,height)
	for layer in g.layers:
		layer.scale=Vector2.ONE if room else Vector2(1.28,1.4)
		if layer.texture and layer.texture.get_height()==756:layer.scale=Vector2(0.66,0.69)
		layer.position=Vector2.ZERO
	if not room:parallax(g)
	g.cam.reset_smoothing()
	g.cam.force_update_scroll()

func follow(g,dt):
	if g.book.stop:return
	var pos=g.hero.position
	pulse=maxf(0,pulse-dt*0.22)
	intro=maxf(0,intro-dt)
	var crowd=g.mobs.size()>=3 and g.WIDTH>900
	var zoom_goal=1.0 if reduced else 1.0+pulse+intro*0.052-(0.038 if crowd else 0.0)
	ratio=lerpf(ratio,zoom_goal,1.0-exp(-dt*16))
	g.cam.zoom=Vector2.ONE*g.render_scale*ZOOM*ratio
	var half=HALF.x/ratio
	var ahead=g.face*48+clampf(g.hero.velocity.x*0.21,-46,46)
	if g.gear==3 and (g.combat.holding or g.swing>0):ahead=g.face*128
	aim=lerpf(aim,ahead,1.0-exp(-dt*5.0))
	var target=clampf(pos.x+aim-half,0,maxf(0,g.WIDTH-2*half))
	g.stroll=lerpf(g.stroll,target,1.0-exp(-dt*9.5))
	# Ignore a normal single jump. Settle onto a new floor on landing.
	# On the upper route show more of the descent below the player.
	var desired=STREET+(pos.y-g.FLOOR_Y)*0.7
	if not g.hero.is_on_floor():
		var anchor=clampf(pos.y-desired,38.0,132.0)
		desired=clampf(height,pos.y-anchor-48.0,pos.y-anchor+62.0)
	desired=clampf(desired,-690,STREET)
	height=lerpf(height,desired,1.0-exp(-dt*8.0))
	# Keep the head and landing area out of the HUD during fast descents.
	height=clampf(height,pos.y-177.0,pos.y+36.0)
	height=minf(height,STREET)
	g.cam.position=Vector2(round(g.stroll+half),round(height))
	parallax(g)

func parallax(g):
	var corner=g.cam.position-HALF
	for i in 4:
		var drift=(STREET-g.cam.position.y)*[0.025,0.06,0.10,0.14][i]
		g.layers[i].position=Vector2(round(corner.x*(1-DRIFT[i])-24),round(corner.y-43+drift))
