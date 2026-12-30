extends Node2D

const Night=preload("res://scripts/night_art.gd")
const PALETTE={
	"market":["89568d","ffbd78"],
	"roofs":["72ade9","befaff"],
	"canal":["c15549","ff8a42"],
	"court":["8a54d2","ffabed"],
	"foundry":["4695b6","ffaf56"]
}
var g
var grade=ColorRect.new()
var wave=ColorRect.new()
var copy=BackBufferCopy.new()
var skyline=Node2D.new()
var front=Node2D.new()
var hero_material=ShaderMaterial.new()
var foe_material=ShaderMaterial.new()
var flash_light=PointLight2D.new()
var quality=-1
var last_texture
var flash_until=0.0
var surface=ShaderMaterial.new()
var lamps=[]
var trail=[]
var last_sample=-1.0
var tint=Color.WHITE
var halo=GradientTexture2D.new()

func screen_pass(rect,shader,depth):
	rect.material=ShaderMaterial.new()
	rect.material.shader=shader
	rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	rect.z_index=depth
	rect.size=Vector2(840,490)
	add_child(rect)

func setup(game):
	g=game
	hero_material.shader=preload("res://scripts/character.gdshader")
	foe_material.shader=hero_material.shader
	hero_material.set_shader_parameter("rim",0.48)
	surface.shader=preload("res://scripts/relief.gdshader")
	var world=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_CANVAS
	env.background_canvas_max_layer=0
	env.glow_enabled=true
	env.glow_intensity=0.57
	env.glow_strength=1.05
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_hdr_threshold=0.86
	env.glow_bloom=0.025
	world.environment=env
	add_child(world)
	screen_pass(grade,preload("res://scripts/atmosphere.gdshader"),-4)
	copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
	copy.z_index=7
	add_child(copy)
	screen_pass(wave,preload("res://scripts/shockwave.gdshader"),7)
	copy.visible=false
	wave.visible=false
	skyline.z_index=-5
	add_child(skyline)
	skyline.draw.connect(Night.backdrop.bind(skyline,g))
	front.z_index=8
	add_child(front)
	front.draw.connect(foreground)
	halo.gradient=Gradient.new()
	halo.gradient.offsets=PackedFloat32Array([0,0.23,1])
	halo.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0.38),Color.TRANSPARENT])
	halo.fill=GradientTexture2D.FILL_RADIAL
	halo.fill_from=Vector2(0.5,0.5)
	halo.fill_to=Vector2(1,0.5)
	halo.width=128
	halo.height=128
	flash_light.texture=halo
	flash_light.height=38
	flash_light.range_z_min=-2
	flash_light.range_z_max=4
	flash_light.enabled=false
	add_child(flash_light)
	for i in 7:
		var lamp=PointLight2D.new()
		lamp.texture=halo
		lamp.texture_scale=2.45
		lamp.range_z_min=-3
		lamp.range_z_max=5
		lamp.height=54
		lamp.shadow_enabled=true
		lamp.shadow_color=Color("261c4266")
		add_child(lamp)
		lamps.append(lamp)

func flare(at,tone,wide=false):
	if g.vfx.quality==0:return
	flash_light.position=at
	flash_light.color=tone
	flash_light.texture_scale=2.4 if wide else 1.35
	flash_until=g.time+0.15

func update_materials():
	var tex=g.actor.texture
	if tex!=last_texture:
		last_texture=tex
		var atlas=null
		if tex and tex.resource_path.begins_with(Night.ROOT):
			atlas=Night.asset("normal_"+tex.resource_path.get_file().get_basename())
		if atlas and atlas.get_size()!=tex.get_size():atlas=null
		hero_material.set_shader_parameter("baked",atlas!=null)
		hero_material.set_shader_parameter("normals",atlas)
	hero_material.set_shader_parameter("mirrored",g.actor.flip_h)
	hero_material.set_shader_parameter("trim",Color(g.emo.tone()) if g.emo.active>=0 else Color("ffdeb1"))
	if quality!=g.vfx.quality:
		quality=g.vfx.quality
		for material in [hero_material,foe_material]:material.set_shader_parameter("detailed",quality>0)
		for lamp in lamps:lamp.shadow_enabled=quality>=2
	flash_light.enabled=g.vfx.quality>0 and flash_until>g.time and not g.ended
	if flash_light.enabled:flash_light.energy=(flash_until-g.time)*(3 if g.framing.reduced else 10)

func rebuild():
	flash_until=0
	trail.clear()
	last_sample=-1
	var colors=PALETTE[g.zone]
	tint=Color(colors[1])
	grade.material.set_shader_parameter("mist",Color(colors[0]))
	grade.material.set_shader_parameter("beam",tint)
	grade.material.set_shader_parameter("area",PALETTE.keys().find(g.zone))
	g.walkway.material=surface
	var decor=g.walkway.get_node_or_null("Scenery")
	if decor:decor.material=surface
	for i in lamps.size():
		lamps[i].color=tint
		lamps[i].position=Vector2(153+i*268,82+[0,-14,-18][i%3])
	for block in g.layout.ledges:
		var occluder=LightOccluder2D.new()
		occluder.occluder=OccluderPolygon2D.new()
		var w=block[2]*32
		occluder.occluder.polygon=PackedVector2Array([Vector2.ZERO,Vector2(w,0),Vector2(w,8),Vector2(0,8)])
		occluder.position=Vector2(block[0],block[1])*32
		g.walkway.add_child(occluder)
	refresh()

func _process(_dt):
	refresh()

func refresh():
	visible=g.book.panel!="weapon" and not g.book.stop
	if not visible:return
	update_materials()
	var view=Vector2(800,450)/g.framing.ratio
	var corner=g.cam.position-view*0.5
	grade.size=view+Vector2(40,40)
	wave.size=grade.size
	grade.position=corner-Vector2(20,20)
	grade.material.set_shader_parameter("scroll",g.stroll/1600.0)
	grade.material.set_shader_parameter("clock",g.time)
	grade.material.set_shader_parameter("waterline",0.62+(156-g.cam.position.y)*0.00035)
	for i in lamps.size():
		var lamp=lamps[i]
		var slot=i+7*floori((g.cam.position.x-153-i*268+938)/1876)
		lamp.position=Vector2(153+slot*268,82+[0,-14,-18][i%3]+minf(0,g.cam.position.y-156))
		lamp.visible=absf(lamp.position.x-g.cam.position.x)<[290,410,560][g.vfx.quality]
		var pulse=maxf(0.0,1.0-absf(g.hero.position.x-lamp.position.x)/250.0)*g.stage.splash
		lamp.color=tint.lerp(g.cards.light_color,pulse)
		var weather_glow=0.0
		if g.vfx.weather.enabled:
			var beat=sin(g.time*1.8+i*2.4)
			weather_glow=0.16*beat+0.12*sin(g.time*13+i) if g.zone=="foundry" else 0.12*beat
			if g.zone=="roofs":weather_glow+=0.34*pow(maxf(0,sin(g.time*0.8)),28)
		lamp.energy=weather_glow+1.28+0.12*sin(g.time*4+i*7)+pulse*1.8
	wave.visible=g.cards.flare>0 and g.vfx.quality>0 and not g.framing.reduced
	copy.visible=wave.visible
	if wave.visible:
		wave.position=grade.position
		wave.material.set_shader_parameter("center",(g.cards.source-corner)/view)
		wave.material.set_shader_parameter("progress",1.0-g.cards.flare/g.cards.span)
		wave.material.set_shader_parameter("hue",g.cards.light_color)
	if g.vfx.quality>0 and not g.vfx.enabled and g.dash>0 and g.time-last_sample>0.028:
		last_sample=g.time
		trail.append([g.time,g.actor.global_transform,g.actor.texture,g.actor.frame,g.actor.flip_h,Color(g.emo.tone()),g.actor.hframes,g.actor.vframes])
	while not trail.is_empty() and g.time-trail[0][0]>0.2:trail.pop_front()
	queue_redraw()
	front.queue_redraw()
	skyline.queue_redraw()

func _draw():
	if not g:return
	Night.weather(self,g,false)
	for lamp in lamps:
		if not lamp.visible:continue
		var p=lamp.position
		draw_line(p-Vector2(0,540),p,Color("191328b0"),2)
		draw_texture_rect(halo,Rect2(p-Vector2(68,68),Vector2(136,136)),false,Color(tint,0.25))
		var lantern=Night.asset("lantern")
		if lantern:
			var frame=posmod(int(g.time*12)+int(p.x),38)
			draw_texture_rect_region(lantern,Rect2(p-Vector2(15,23),Vector2(30,42)),Rect2(frame%7*40,int(frame/7)*56,40,56),tint.lerp(Color.WHITE,0.65))
			continue
		draw_rect(Rect2(p-Vector2(7,12),Vector2(14,23)),Color("251930"))
		draw_rect(Rect2(p-Vector2(4,8),Vector2(8,15)),Color(tint*1.3,1))
		draw_rect(Rect2(p-Vector2(1,6),Vector2(2,11)),Color(1.6,1.5,1.2))
		draw_line(p-Vector2(6,1),p+Vector2(6,1),Color("332134"),1)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-8,11),p+Vector2(8,11),p+Vector2(0,18)]),Color("271933"))
		draw_rect(Rect2(p-Vector2(10,13),Vector2(20,3)),Color("100d20"))
	if g.hero.is_on_floor():shadow(g.hero.position,31)
	for m in g.mobs:
		if m.boss or m.a.position.y<230 or m.has("leap"):continue
		shadow(Vector2(m.a.position.x,288),48 if m.mini else 28)
	for echo in trail:
		var cols=echo[6]
		var size=echo[2].get_size()/Vector2(cols,echo[7])
		var cell=Vector2(echo[3]%cols,int(echo[3]/cols))*size
		draw_set_transform_matrix(echo[1])
		draw_texture_rect_region(echo[2],Rect2(-size/2,Vector2(-size.x if echo[4] else size.x,size.y)),Rect2(cell,size),Color(echo[5],0.62*(1-(g.time-echo[0])/0.2)))
	draw_set_transform(Vector2.ZERO)
	for hit in g.combat.bursts:
		if not hit[4] or hit[1]>0.46:continue
		var t=hit[1]/0.46
		for i in 14:
			var pos=hit[0]+Vector2.RIGHT.rotated(i*2.4)*t*(35+i*3)+Vector2(0,48*t*t-38*t)
			draw_rect(Rect2(pos,Vector2.ONE*(4-3*t)),Color(3.2,1.2,0.28,1-t))

func shadow(p,width):
	var nearest=roundf((p.x-153)/268)*268+153
	var cast=clampf((p.x-nearest)*0.24,-26,26)
	draw_texture_rect(halo,Rect2(p+Vector2(cast-width,-4),Vector2(width*2,9)),false,Color(0.035,0.015,0.08,0.68))
	draw_texture_rect(halo,Rect2(p-Vector2(width,6),Vector2(width*2,12)),false,Color(0.04,0.01,0.11,0.95))

func foreground():
	var layered=Night.weather(front,g,true)
	if not layered and g.zone=="market":
		for i in [0,32,72][g.vfx.quality]:
			var fall=fposmod(i*91.0+g.time*(270+i%4*33),480)
			var x=fposmod(i*157.0-fall*0.24-g.stroll*1.16,840)-420
			var p=g.cam.position+Vector2(x,fall-245)
			front.draw_line(p,p+Vector2(-3,12),Color("bbdeff32"),1)
	elif g.zone=="roofs" and not g.vfx.weather.enabled:
		for i in [0,16,32][g.vfx.quality]:
			var x=fposmod(i*137.0+g.time*27-g.stroll*1.2,840)-420
			var y=fposmod(i*73.0+g.time*(23+i%4*6),460)-230
			var p=g.cam.position+Vector2(x+12*sin(i+g.time*1.7),y)
			front.draw_rect(Rect2(p,Vector2.ONE*(2+i%3)),Color("d7f7ff80"))
	# Near silhouettes move faster than the walkway and stay below the action.
	var near=Night.asset("forest4")
	if near and g.vfx.quality>0 and g.zone in ["court","roofs"]:
		var scroll=fposmod(g.stroll*1.2,880)
		for tile in 2:
			var pos=g.cam.position+Vector2(tile*880-440-scroll,-250)
			var opacity=0.1 if absf(pos.x-g.hero.position.x)<140 or absf(pos.x+880-g.hero.position.x)<140 else 0.28
			front.draw_texture_rect(near,Rect2(pos,Vector2(880,495)),false,Color(0.41,0.4,0.66,opacity))
	for i in range(floori(g.stroll*1.2/161)-1,floori(g.stroll*1.2/161)+8):
		var x=i*161-0.20*g.stroll
		var y=316+int(7*sin(i*5))
		var dark=Color("0c091bee")
		front.draw_rect(Rect2(x,y,10,78),dark)
		front.draw_rect(Rect2(x-4,y-5,18,6),dark)
		front.draw_line(Vector2(x-3,y-5),Vector2(x+12,y-5),Color(tint,0.55),1)
		for j in 12:
			var u=j/12.0
			var v=(j+1)/12.0
			front.draw_line(Vector2(x+5+161*u,y+sin(u*PI)*21),Vector2(x+5+161*v,y+sin(v*PI)*21),dark,3)
