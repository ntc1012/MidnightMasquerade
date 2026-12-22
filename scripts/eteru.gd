extends RefCounted

# Each row has ten 96 px frames. Time is the gameplay clock, so panels and
# hit-stop freeze these effects without freezing UI or audio.
enum { SWORD, HEAVY, CROSS, PUNCH, ARROW, CHARGE, READY, PARRY, BREAK, CRIT, DASH, SLAM }
const PATH="res://fx/eteru_combat.png"
const CELL=96
const FRAMES=10
const LIMIT=24
const LEVELS=["Lite","Medium","Full"]
var quality=2
var budget=LIMIT
var weather=preload("res://scripts/encounter_vfx.gd").new()
var foes=preload("res://scripts/encounter_vfx.gd").new()
var magic=preload("res://scripts/element_vfx.gd").new()
var atlas:Texture2D
var enabled=false
var live=[]
var ghosts=[]
var next_ghost=0.0

func setup(g):
	if ResourceLoader.exists(PATH):
		var texture=load(PATH)
		if texture is Texture2D and texture.get_size()==Vector2(CELL*FRAMES,CELL*12):atlas=texture
	enabled=atlas!=null and g.get_tree().get_meta("eteru_enabled",true)
	weather.setup("res://fx/eteru_weather.png",10)
	weather.reset(enabled)
	foes.setup("res://fx/eteru_foes.png",40)
	foes.reset(enabled)
	magic.setup()
	magic.switch(enabled)
	set_quality(g,g.get_tree().get_meta("night_quality",2))
	g.stage.vfx_hint=0

func reset():
	foes.reset(enabled)
	magic.live.clear()
	live.clear()
	ghosts.clear()
	next_ghost=0

func set_quality(g,index):
	quality=posmod(index,3)
	g.get_tree().set_meta("night_quality",quality)
	budget=[8,16,LIMIT][quality]
	magic.budget=[8,14,magic.LIMIT][quality]
	foes.budget=[8,16,foes.LIMIT][quality]
	for layer in [self,magic,foes]:
		while layer.live.size()>layer.budget:layer.live.pop_front()
	if quality==0:ghosts.clear()
	g.stage.vfx_hint=1.6
	g.queue_redraw()
	g.hud.queue_redraw()

func toggle(g):
	reset()
	enabled=atlas!=null and not enabled
	g.get_tree().set_meta("eteru_enabled",enabled)
	magic.switch(enabled)
	foes.reset(enabled)
	weather.reset(enabled)
	g.stage.vfx_hint=1.4
	g.hud.queue_redraw()
	g.stage.queue_redraw()
	g.queue_redraw()

func emit(g,row,at,span,size,tint=Color.WHITE,dir=1,angle=0.0,follow=false):
	if not enabled:return
	if live.size()>=budget:live.pop_front()
	live.append({"row":row,"at":at-g.hero.position if follow else at,"start":g.time,
		"span":span,"size":size,"tint":tint,"dir":dir,"angle":angle,"follow":follow})

func swing(g,reach):
	var weapon=g.family()
	var row=[SWORD,HEAVY,CROSS,ARROW,PUNCH][weapon]
	if row==ARROW:return
	var tone=g.stage.weapon_color().lerp(Color.WHITE,0.32)
	var side=-1 if g.combo==1 else 1
	var power=g.combat.charged or g.combo==2
	var baked=g.visual.adventurer and row in [SWORD,HEAVY]
	var point=g.hero.position+Vector2(g.face*reach*(0.40 if baked else 0.56),-36)
	var extent=reach*[1.22,1.01,1.48,1.0,1.5][weapon]
	var duration=[0.17,0.25,0.14,0.0,0.13][weapon]
	var angle=-0.84*side if row in [SWORD,HEAVY] else 0.0
	var size=Vector2(extent,extent*0.8*side)
	if row==PUNCH:size.y=extent*0.85
	if g.combat.counter:
		tone=tone.lerp(Color("ffdc78"),0.72)
		if weapon==1:emit(g,HEAVY,Vector2(2*g.hero.position.x-point.x,point.y),duration,size,Color(tone,0.68),-g.face,-angle,true)
	var opacity=0.64 if baked else 0.9
	emit(g,row,point,duration,size,Color(tone,opacity+0.1*int(power)),g.face,angle,true)

func tick(g):
	if not enabled:return
	magic.tick(g.time)
	for i in range(live.size()-1,-1,-1):
		if g.time-live[i].start>=live[i].span:live.remove_at(i)
	while not ghosts.is_empty() and g.time-ghosts.front().start>=0.14:ghosts.pop_front()
	if quality==0 or g.dash<=0 or g.time<next_ghost or not g.actor.texture:return
	next_ghost=g.time+0.045
	var a=g.actor
	var size=a.get_rect().size
	var cell=Vector2(a.frame%a.hframes,int(a.frame/a.hframes))
	ghosts.append({"start":g.time,"tex":a.texture,"src":Rect2(cell*size,size),
		"rect":a.get_rect(),"transform":a.global_transform,"flip":a.flip_h,"color":g.stage.weapon_color()})

func draw_ghosts(g):
	for ghost in ghosts:
		var rect=ghost.rect
		if ghost.flip:rect.size.x*=-1
		g.draw_set_transform_matrix(ghost.transform)
		g.draw_texture_rect_region(ghost.tex,rect,ghost.src,Color(ghost.color,0.45*(1-(g.time-ghost.start)/0.14)))
	if not ghosts.is_empty():g.draw_set_transform(Vector2.ZERO)

func frame(c,row,t,at,size,tint,dir=1,angle=0.0):
	var index=clampi(int(t*FRAMES),0,FRAMES-1)
	var src=Rect2(index*CELL,row*CELL,CELL,CELL)
	c.draw_set_transform(at.round(),angle*dir,Vector2(dir,signf(size.y)))
	var extent=size.abs()
	# Registration offsets in the source cell, measured from its centre.
	var pivot=Vector2.ZERO
	match row:
		SWORD:pivot=Vector2(14,7)
		HEAVY:pivot=Vector2(16,-4)
		CROSS:pivot=Vector2(7,1)
		PARRY:pivot=Vector2(-4,-10)
		CHARGE,READY:pivot=Vector2(0,7)
		ARROW:pivot=Vector2(-23+index*4.8,15)
	c.draw_texture_rect_region(atlas,Rect2(-extent/2-pivot*extent/CELL,extent),src,tint)
	c.draw_set_transform(Vector2.ZERO)

func draw(c,g):
	if not enabled:return
	for clip in live:
		var t=(g.time-clip.start)/clip.span
		var pos=clip.at+g.hero.position if clip.follow else clip.at
		var tint=clip.tint
		tint.a*=1-smoothstep(0.72,1.0,t)
		frame(c,clip.row,t,pos,clip.size,tint,clip.dir,clip.angle)
	if g.combat.holding:
		var ratio=g.combat.charge/g.combat.CHARGE_TIME
		var size=76+12*ratio
		frame(c,CHARGE,ratio,g.hero.position-Vector2(0,33),Vector2.ONE*size,Color(1,1,1,0.68))
	for arrow in g.combat.arrows:
		# Arrow Wake sweeps across its source cell. Counter that motion so
		# the bright end stays just behind the physical projectile.
		var t=0.1+fposmod((g.time-arrow.born)/0.42,0.8)
		var center=arrow.at-Vector2(arrow.dir*23,0)
		frame(c,ARROW,t,center,Vector2(116,42),arrow.tone.lerp(Color.WHITE,0.4),-arrow.dir)
