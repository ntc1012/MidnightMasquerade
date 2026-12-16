extends Node2D
var ui=preload("res://scripts/night_ui.gd").new()
const weapons=preload("res://art/weapons_8.png")
var game
var music=AudioStreamPlayer.new()
var track=""
var glow=PointLight2D.new()
var spot=PointLight2D.new()
var splash=0.0

func initialize(g):
	game=g
	z_index=6
	g.add_child(self)
	add_child(music)
	music.finished.connect(func():music.play())
	var grad=Gradient.new()
	grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0.28),Color.TRANSPARENT])
	grad.offsets=PackedFloat32Array([0.0,0.53,1.0])
	var tex=GradientTexture2D.new()
	tex.gradient=grad
	tex.width=224
	tex.height=224
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(0.5,0.5)
	tex.fill_to=Vector2(1,0.5)
	for light in [glow,spot]:
		add_child(light)
		light.texture=tex
		light.range_z_min=-10
		light.range_z_max=5
		light.height=25
	spot.color=Color("ff7951")
	spot.texture_scale=1.8

func song(name):
	if name==track or DisplayServer.get_name()=="headless":return
	track=name
	music.stream=load("res://sound/"+name+".ogg")
	music.volume_db=-11 if name=="last-bid" else -13
	music.play()

func scenery(zone):
	for i in 4:
		var name=["dusk","spires","district","stalls"][i] if zone=="market" else zone+str(i)
		game.layers[i].texture=load("res://art/"+name+".png")
		if i in [1,2]:
			game.layers[i].get_child(0).visible=zone=="market"
			if zone=="market":game.layers[i].texture=null
		if zone=="market" and i==3:game.layers[i].texture=null
		game.layers[i].modulate=Color("c1c4e4") if zone=="market" else Color.WHITE
	song("lampwalk")

func _process(dt):
	if game.book.panel!="" or game.ended or (game.emo.full and game.emo.banner>0):return
	splash=maxf(0,splash-dt)
	glow.position=game.hero.position-Vector2(0,35)
	glow.color=Color(game.emo.tone())
	glow.energy=0.33+0.05*sin(game.time*4)+splash*2
	spot.position=Vector2(game.cam.position.x+100*sin(game.time*1.5),120)
	queue_redraw()

func _draw():
	if game.book.panel=="weapon":return
	game.combat.draw(self,game)
	if game.ended and game.hp<=0:return
	game.emo.costume(self,game)
	var a=game.actor
	var origin=game.hero.position
	var sign_x=game.face
	var anchors=game.visual.anchors(a.frame)
	var palm=origin+a.transform*Vector2(anchors.z*sign_x,anchors.w)
	var tone=Color(game.emo.tone())
	if game.visual.baked(a.frame):return
	var p=clampf(1.0-game.swing/game.duration,0,1)
	var w=game.family()
	var long=w in [3,4,5,7]
	var angle=-0.83 if long else 0.7
	if game.combat.diving:angle=1.52
	elif game.combat.holding:angle=-2.15+0.05*sin(game.time*26)
	elif game.swing>0:
		angle=game.combat.angle(w,p,game.combo)
	elif game.dash>0:angle=2.96
	elif not game.hero.is_on_floor():angle=-1.8 if long else 0.85
	else:angle+=0.055*sin(game.time*5)
	var v=Vector2(cos(angle)*sign_x,sin(angle))
	var n=v.orthogonal()
	var length=[39,55,26,51,62,73,46,56][w]
	var active=game.swing>0 and p>0.16 and p<0.62
	if active:
		if game.combat.charged:tone=Color("ffce69")
		if w in [3,5]:length+=int((32 if w==3 else 55)*sin(PI*clampf((p-0.16)/0.46,0,1)))
		if w==6:draw_arc(origin-Vector2(0,32),74,0,TAU,32,Color(tone,0.5),2)
		if w==2:
			draw_arc(palm-Vector2(sign_x*13,0),32,-1.6 if sign_x>0 else 1.6,1.5 if sign_x>0 else 4.7,16,tone,2)
	var span=[24,36,15,31,39,36,33,27][w] if not active else [22,36,18,28,35,35,29,31][w]
	var end=palm+v*length
	draw_set_transform(palm,angle*sign_x,Vector2(sign_x*length/float(span),1.0))
	draw_texture_rect_region(weapons,Rect2(-13,-16,64,32),Rect2(w*64,32 if active else 0,64,32))
	if w==2:draw_texture_rect_region(weapons,Rect2(-19,-9,64,32),Rect2(128,0,64,32))
	draw_set_transform(Vector2.ZERO)
	if active and w==7:
		var target=origin+Vector2(202*sign_x,-32)
		draw_line(end,target,Color(tone,0.64),3)
		draw_circle(target,4,tone)
	if active:
		var trail=Color(tone,0.55)
		if long:draw_line(end-v*38+n*5,end+n*5,trail,2)
		else:
			var center=angle if sign_x==1 else PI-angle
			draw_arc(palm,length-3,center-1.15*sign_x,center,18,trail,3)

func overlay():ui.overlay(game)

func _exit_tree():
	music.stop()
	music.stream=null
