extends Node2D
var ui=preload("res://scripts/night_ui.gd").new()
var steel=[]
# Columns are base, Ember, Frost, Storm, Wind, Shadow, Holy, Venom and Tide.
const SKINS=[
	[7,0,1,9,18,11,22,2,5],
	[7,3,9,17,14,11,4,2,20],
	[12,28,20,22,6,13,10,19,5]]
var game
const TRACKS={"looking-glass":-13,"lampwalk":-13,"last-bid":-11,"deep-drums":-9,"thin-ocarina":-12,"full-ensemble":-12}
const ZONE_MUSIC={"market":"full-ensemble","roofs":"lampwalk","canal":"thin-ocarina","court":"looking-glass","foundry":"deep-drums"}
const ROOM_MUSIC={"event":"thin-ocarina","boss":"last-bid","mini":"deep-drums","elite":"deep-drums","shop":"full-ensemble","treasure":"thin-ocarina"}
var track=""
var players=[]
var mix=[]
var active=-1
var duck=1.0
var bgm=4
var sfx=4
var audio_hint=0.0
var vfx_hint=0.0

func setup_music():
	if not players.is_empty():return
	for i in 2:
		var player=AudioStreamPlayer.new()
		add_child(player)
		players.append(player)
		mix.append(0.0)
	if track!="":
		var title=track
		track=""
		song(title)

func room_song(zone,kind):
	if kind=="boss":duel("sovereign","last-bid")
	elif kind=="mini":duel("tyrant" if game.book.depth==3 else "veil","deep-drums")
	elif kind=="elite":duel("duel","deep-drums")
	else:song(ROOM_MUSIC.get(kind,ZONE_MUSIC[zone]))

func song(title,custom=null):
	if title==track and (active<0 or is_same(players[active].get_meta("custom",false),custom if custom else false)):return
	track=title
	if players.is_empty():return
	var next=1 if active==0 else 0
	var player=players[next]
	if not player.playing or player.get_meta("title","")!=title or not is_same(player.get_meta("custom",false),custom if custom else false):
		player.stop()
		player.set_meta("custom",custom)
		player.stream=custom if custom else load("res://sound/"+title+".ogg")
		player.set_meta("title",title)
		player.volume_db=-80
		player.pitch_scale=1.0
		mix[next]=0.0
		player.play()
	active=next

func adjust(key):
	if key==KEY_F2:bgm=(bgm+4)%5
	if key==KEY_F3:sfx=(sfx+4)%5
	game.get_tree().set_meta("night_mix",[bgm,sfx,game.muted])
	audio_hint=1.6
	game.hud.queue_redraw()

func blend(dt):
	if vfx_hint>0:
		vfx_hint=maxf(0,vfx_hint-dt)
		game.hud.queue_redraw()
	if audio_hint>0:
		audio_hint=maxf(0,audio_hint-dt)
		game.hud.queue_redraw()
	if players.is_empty():return
	duck=move_toward(duck,0.45 if game.book.panel in ["level","relic","journal","bag","bonds","event","mastery","map","guide"] else 1.0,dt*2.5)
	var phase=0
	if track=="last-bid" and not game.mobs.is_empty() and game.mobs[0].boss:
		phase=2 if game.mobs[0].hp<=40 else (1 if game.mobs[0].hp<=80 else 0)
	for i in players.size():
		var player=players[i]
		if not player.playing:continue
		mix[i]=move_toward(mix[i],1.0 if i==active else 0.0,dt/0.8)
		if mix[i]<=0 and i!=active:
			player.stop()
			continue
		var title=player.get_meta("title")
		var level=TRACKS[title]+(phase if title=="last-bid" else 0)
		player.volume_db=maxf(-80,level+linear_to_db(maxf(0.00001,sqrt(mix[i])*duck*bgm/4.0)))
		player.pitch_scale=move_toward(player.pitch_scale,1.0+(phase*0.035 if title=="last-bid" else 0.0),dt*0.1)

var glow=PointLight2D.new()
var spot=PointLight2D.new()
var splash=0.0

func initialize(g):
	game=g
	for i in 3:
		var path="res://art/local_trial/combat/steel%d.png"%i
		steel.append(load(path) if ResourceLoader.exists(path) else null)
	z_index=6
	g.add_child(self)
	var prefs=g.get_tree().get_meta("night_mix",[4,4,false])
	bgm=prefs[0]
	sfx=prefs[1]
	g.muted=prefs[2]
	AudioServer.set_bus_mute(0,g.muted)
	if DisplayServer.get_name()!="headless":setup_music()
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

func scenery(zone):
	for i in 4:
		var name=["dusk","spires","district","stalls"][i] if zone=="market" else zone+str(i)
		game.layers[i].texture=load("res://art/"+name+".png")
		if i in [1,2]:
			game.layers[i].get_child(0).visible=zone=="market"
			if zone=="market":game.layers[i].texture=null
		if zone=="market" and i==3:game.layers[i].texture=null
		var layer=game.layers[i]
		if zone=="court" and i<2:
			var cathedral=preload("res://scripts/night_art.gd").asset("abbey%d"%i)
			if cathedral:layer.texture=cathedral
		layer.texture_repeat=CanvasItem.TEXTURE_REPEAT_MIRROR
		layer.region_enabled=layer.texture!=null
		if layer.texture:layer.region_rect=Rect2(0,0,maxf(2400,layer.texture.get_width()),layer.texture.get_height())
		if zone=="court" and i>=2 and preload("res://scripts/night_art.gd").asset("abbey1"):layer.self_modulate.a=0.32
		else:layer.self_modulate.a=1.0
		var grade={"market":"a0aacd","roofs":"a3bad4","canal":"987d92","court":"8186b7","foundry":"a99088"}
		game.layers[i].modulate=Color(grade[zone]).lerp(Color.WHITE,0.075*i)

func _process(dt):
	blend(dt)
	if game.book.panel!="" or game.ended or (game.emo.full and game.emo.banner>0):return
	splash=maxf(0,splash-dt)
	glow.position=game.hero.position-Vector2(0,35)
	glow.color=Color(game.emo.tone())
	glow.energy=0.33+0.05*sin(game.time*4)+splash*2
	spot.position=game.cards.source if game.cards.flare>0 else game.cam.position+Vector2(100*sin(game.time*1.5),-36)
	spot.color=game.cards.light_color if game.cards.flare>0 else Color("ffab81")
	spot.energy=0.4+minf(1.6,game.cards.flare*3)
	queue_redraw()

func _draw():
	if game.book.panel=="weapon":return
	for m in game.mobs:
		if m.has("champion"):game.champions.draw(self,m,game.time)
	game.combat.draw(self,game)
	if game.ended and game.hp<=0:return
	game.emo.costume(self,game)
	if game.visual.fighter.active:return
	var a=game.actor
	var w=game.family()
	if game.visual.adventurer and w<3:
		if game.cards.evolved(0) and game.visual.blades.MAIN.has(a.frame):
			var grip=game.visual.blades.MAIN[a.frame]
			var wrist=Vector2((grip[0]-25)*game.face,grip[1]-18.5)
			var pos=game.hero.position+a.transform*wrist
			for side in [-1,1]:
				draw_circle(pos+Vector2.RIGHT.rotated(game.time*5)*side*6,1.5,weapon_color())
		return
	if not game.visual.action and game.visual.baked(a.frame):return
	var anchors=game.visual.anchors(a.frame)
	var palm=game.hero.position+a.transform*Vector2(anchors.z*game.face,anchors.w)
	var active=game.swing>0
	var p=clampf(1.0-game.swing/game.duration,0,1)
	var angle=0.64+0.04*sin(game.time*5)
	if game.combat.guarding():angle=-1.18
	elif game.combat.diving:angle=1.52
	elif game.combat.holding:angle=-2.15+0.05*sin(game.time*26)
	elif active:angle=game.combat.angle(w,p,game.combo)
	elif game.dash>0:angle=2.96
	elif not game.hero.is_on_floor():angle=-1.8
	var color=weapon_color()
	var rank=game.cards.evolved(0)
	var el=game.cards.slots[0]
	var mirror=Vector2(game.face,1)
	var stroke=sin(PI*minf(1,p/(2*game.combat.TIMING[w]))) if active else 0.0
	if not game.visual.adventurer and w<4:
		var shoulder=game.hero.position+a.transform*Vector2(2*game.face,-4)
		if w==3:
			palm=shoulder+Vector2(19*game.face,1 if active or game.combat.holding else 8)
		else:palm+=Vector2(9*game.face,-6)*stroke
		arm(shoulder,palm)
		if w==2:
			var rear=game.hero.position+a.transform*Vector2(-4*game.face,-3)
			var other=rear+Vector2((-4+stroke*13)*game.face,14)
			arm(rear,other)
			var grip=Transform2D(0,mirror,0,other)
			emblem(self,w,Vector2.ZERO,2.7-stroke*2.3,0.78,el,color,grip)
			glove(other)
	var base=Transform2D(0,mirror,0,palm)
	draw_set_transform_matrix(base)
	if w==3 and game.visual.action:
		if el>=0:draw_circle(Vector2.ZERO,3 if rank else 2,Color(color,0.68))
	elif w==3 and game.visual.adventurer and game.visual.bow:
		# Carry the same bow over the shoulder while moving.
		var back=game.hero.position+a.transform*Vector2(-6*game.face,-2)
		draw_set_transform(back,0.44*game.face,Vector2(-game.face*2,2))
		draw_texture_rect_region(game.visual.bow,Rect2(-4,-8,6,16),Rect2(30,10,6,16))
		draw_set_transform_matrix(base)
	elif w==4:
		if not game.visual.action and not game.visual.adventurer:emblem(self,w,Vector2.ZERO,0,0.45,el,color,base)
		if el>=0 or active:draw_arc(Vector2.ZERO,9 if rank else 6,0,TAU,12,color,2)
	else:
		var size=[1.12,1.55,0.85,0.74,1.0][w]
		emblem(self,w,Vector2.ZERO,0 if w==3 else angle,size,el,color,base)
		if not game.visual.adventurer:
			glove(palm)
			draw_set_transform_matrix(base)
		if active and w<3:
			draw_arc(Vector2.ZERO,34*size,angle-1.0,angle,18,Color(color,0.65),4 if rank else 2)
	if rank:
		for i in 4:
			var phase=game.time*3+i*PI/2
			draw_rect(Rect2(Vector2(cos(phase)*14,sin(phase)*8),Vector2(3,3)),color)
	draw_set_transform(Vector2.ZERO)

func arm(shoulder,hand):
	var elbow=(shoulder+hand)*0.5+Vector2(-3*game.face,4)
	for i in 2:
		draw_polyline(PackedVector2Array([shoulder,elbow,hand]),Color("221729" if i==0 else "8a6570"),8 if i==0 else 5)

func glove(hand):
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(hand.round()-Vector2(4,4),Vector2(8,8)),Color("20192c"))
	draw_rect(Rect2(hand.round()-Vector2(3,3),Vector2(6,5)),Color("b99587"))

func has_steel():
	return game.gear<3 and steel[game.gear]!=null

func weapon_color():
	var el=game.cards.slots[0]
	return Color(game.cards.COLORS[el]) if el>=0 else Color(game.emo.tone())

# A shared local coordinate system keeps the grip fixed as a blade rotates.
func emblem(c,w,at,angle,size,el,color,base=Transform2D.IDENTITY):
	var local=base*Transform2D(angle,Vector2.ONE*size,0,at)
	c.draw_set_transform_matrix(local)
	if w<3:
		for i in (2 if w==2 and c!=self else 1):
			var grip=local*Transform2D(-0.92*i,Vector2(-6*i,-7*i))
			if steel[w]:
				c.draw_set_transform_matrix(grip*Transform2D(3*PI/4,Vector2.ZERO))
				var id=SKINS[w][el+1]
				c.draw_texture_rect_region(steel[w],Rect2(-26,-26,32,32),Rect2(id%6*32,int(id/6)*32,32,32))
			else:
				c.draw_set_transform_matrix(grip)
				c.draw_line(Vector2(-7,0),Vector2(5,0),Color("ae6b46"),4)
				c.draw_line(Vector2(4,-7),Vector2(4,7),Color("ffd481"),3)
				c.draw_colored_polygon(PackedVector2Array([Vector2(6,-3),Vector2(29,-3),Vector2(37,0),Vector2(29,3),Vector2(6,3)]),color)
				c.draw_line(Vector2(6,-1),Vector2(31,-1),Color.WHITE,1)
			c.draw_set_transform_matrix(grip)
			if el>=0:c.draw_line(Vector2(6,0),Vector2(32,0),Color(color,0.42),2)
	elif w==3:
		c.draw_arc(Vector2(-24,0),30,-1.12,1.12,12,Color("d99658"),4)
		var draw_back=1.0
		if c==self:
			draw_back=game.combat.charge/game.combat.CHARGE_TIME if game.combat.holding else 0.0
			if game.swing>0 and not game.hit:draw_back=1.0 if game.combat.charged else (1-game.swing/game.duration)/game.combat.TIMING[3]
		var string_x=-11-18*draw_back
		for side in [-1,1]:
			c.draw_line(Vector2(-11,side*27),Vector2(string_x,0),Color.WHITE,1)
			c.draw_line(Vector2(19,0),Vector2(12,5*side),color,3)
		c.draw_line(Vector2(string_x,0),Vector2(18,0),color,2)
	else:
		c.draw_rect(Rect2(-16,-11,29,25),Color("944b41"))
		c.draw_rect(Rect2(-15,3,26,8),color)
		for i in 4:
			c.draw_rect(Rect2(-16+i*8,-15+abs(i-1)*2,7,15),color)
			c.draw_rect(Rect2(-15+i*8,-14+abs(i-1)*2,5,3),Color.WHITE)
		c.draw_rect(Rect2(-20,-3,11,10),color)
	c.draw_set_transform_matrix(base)

func overlay():
	ui.overlay(game)
	if vfx_hint>0 and game.combat.reply<=0:
		game.rect(182,278,276,22,"130e23f7")
		ui.center(182,293,276,"F4   "+("Eteru" if game.vfx.enabled else "Classic")+"      /      F6   "+game.vfx.LEVELS[game.vfx.quality],11,ui.JADE)
	if audio_hint>0:
		game.rect(176,302,288,22,"130e23f7")
		ui.center(176,317,288,("Muted   /   " if game.muted else "")+"F2  Music %d%%     F3  Effects %d%%"%[bgm*25,sfx*25],11,ui.GOLD)

func _exit_tree():
	for player in players:
		player.stop()
		player.stream=null

func duel(key,title):
	var path=preload("res://scripts/night_art.gd").ROOT+key+".ogg"
	if not ResourceLoader.exists(path):
		song(title)
		return
	var stream=load(path)
	stream.loop=true
	song(title,stream)
