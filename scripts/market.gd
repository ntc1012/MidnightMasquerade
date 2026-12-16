extends Node2D
const DATA = preload("res://scripts/fxdata.gd")
const Places=preload("res://scripts/places.gd")
const WIDTH=1920
const FLOOR_Y=288
const COYOTE_TIME=0.12
const JUMP_BUFFER=0.13
var hero=CharacterBody2D.new()
var cam=Camera2D.new()
var framing=preload("res://scripts/framing.gd").new()
var looks=[]
var actor=Sprite2D.new()
var layers=[]
var mobs=[]
var enemies=preload("res://scripts/enemies.gd").new()
var bolts=[]
var clips=[]
var sounds={}
var hud=Control.new()
var time=0.0
var hp=6
var kills=0
var style=1
var trial=preload("res://scripts/hero_trial.gd").new()
var face=1
var air=2
var dash=0.0
var lock=0.0
var inv=0.0
var swing=0.0
var hit=false
var hurt=0.0
var landed=0.0
var grace=0.0
var buffer=0.0
var stride=0.0
var frozen=0.0
var ended=false
var muted=false
var demo_axis=0
var dust=[]
var flash=0.0
var score=0
const Routes=preload("res://scripts/routes.gd")
var book=preload("res://scripts/ledger.gd").new()
var tokens=[]
var run_id=0
var zone="market"
var route=""
var layout={}
var walkway
var map_open=false
var gear=0
var practice=false
var cut=0.0
func family():return book.item()[0]
var combo=0
var chain=0.0
var queued=0.0
var duration=0.31
var shake=0.0
var perfect=false
var empowered=false
var mask=0
var mask_cd=0.0
var skill_cd=0.0
var identity=100
var mode=0.0
var broken=0.0
var notice=""
var notice_t=0.0
var stage=preload("res://scripts/performance.gd").new()
var pair=[0,1]
var leech=false
var stroll=0.0
var combat=preload("res://scripts/combat.gd").new()
var arts=preload("res://scripts/mask_art.gd").new()
var emo=preload("res://scripts/emotion.gd").new()
var skin=ShaderMaterial.new()
var lighting=preload("res://scripts/lighting.gd").new()
var render_scale=1.0

func _exit_tree():
	for node in get_children():
		if node is AudioStreamPlayer:
			node.stop()
			node.stream=null

func _ready():
	if "hd" in OS.get_cmdline_user_args():
		render_scale=1.5
		get_window().content_scale_size=Vector2i(960,540)
	# Keep the original application name for existing user:// saves.
	get_window().title="Midnight Masquerade - Night Lights "+ProjectSettings.get_setting("application/config/version")
	AudioServer.set_bus_mute(0,false)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for n in ["dusk","spires","district","stalls"]:
		var bg=Sprite2D.new()
		bg.texture=load("res://art/"+n+".png")
		bg.centered=false
		bg.z_index=-9+layers.size()
		add_child(bg)
		layers.append(bg)
		if layers.size() in [2,3]:
			var gallery=preload("res://scripts/boulevard.gd").new()
			gallery.deep=layers.size()==2
			bg.add_child(gallery)
	for i in 3: looks.append(load("res://art/lam%d.png"%i))
	for s in ["swing","impact","jump","land","dash","warn","hurt","fall","swap","win","step","bolt"]:
		sounds[s]=load("res://sound/"+s+".wav")
	for key in emo.RX:
		var path="res://art/local_trial/emotion/rx%d.wav"%key
		if ResourceLoader.exists(path):sounds[key]=load(path)
	for w in 8:sounds["ring%d"%w]=combat.resonance(w)
	for info in DATA.CLIPS:
		var clip=SpriteFrames.new()
		var tex=load("res://fx/"+info[0]+".png")
		var size=Vector2i(info[4][0],info[4][1])
		var cols=int(tex.get_width()/size.x)
		clip.set_animation_loop("default",false)
		clip.set_animation_speed("default",1000.0/info[3])
		for f in info[2]:
			var a=AtlasTexture.new()
			a.atlas=tex
			a.region=Rect2i(Vector2i(f%cols,int(f/cols))*size,size)
			clip.add_frame("default",a)
		clips.append(clip)

	hero.position=Vector2(110,288)
	hero.floor_snap_length=3
	add_child(hero)
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=Vector2(16,56)
	shape.position.y=-28
	hero.add_child(shape)
	hero.add_child(actor)
	actor.texture=looks[style]
	actor.hframes=15
	actor.vframes=10
	skin.shader=preload("res://scripts/cloth.gdshader")
	actor.material=skin
	actor.position.y=-36
	actor.z_index=3
	cam.position=Vector2(320,180)
	cam.position_smoothing_enabled=false
	add_child(cam)
	run_id=get_tree().get_meta("night_seed",randi_range(10000,99999))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed=") and not get_tree().has_meta("night_seed"):run_id=clampi(arg.substr(5).to_int(),1,99999)
	if get_tree().has_meta("retry_forge"):run_id=get_tree().get_meta("retry_forge")
	add_child(book)
	stage.initialize(self)
	add_child(lighting)
	lighting.setup(self)
	trial.select(self,trial.active)
	book.start(self)
	if book.bank>=8:book.add(book.roll(1))
	enter("market")
	if get_tree().has_meta("retry_forge"):
		get_tree().remove_meta("retry_forge")
		book.panel=""
		stage.begin()
		stage.handle(KEY_F)
	elif book.panel=="":
		if DisplayServer.get_name()=="headless" and not "hub" in OS.get_cmdline_user_args():book.checkpoint()
		else:stage.begin()
	var ui=CanvasLayer.new()
	ui.scale=Vector2.ONE*render_scale
	add_child(ui)
	ui.add_child(hud)
	hud.draw.connect(draw_hud)
	for i in 68:dust.append(Vector2(randf()*640,randf()*340))
	hud.queue_redraw()

func build_tiles():
	var map=TileMapLayer.new()
	walkway=map
	map.name="MarketWalkway"
	var ts=TileSet.new()
	ts.tile_size=Vector2i(32,32)
	ts.add_physics_layer()
	var source=TileSetAtlasSource.new()
	source.texture=load("res://art/tiles_foundry.png" if zone=="foundry" else "res://art/tiles.png")
	source.texture_region_size=ts.tile_size
	ts.add_source(source,0)
	for i in 8:
		var loc=Vector2i(i,0)
		source.create_tile(loc)
		var td=source.get_tile_data(loc,0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0,0,PackedVector2Array([Vector2(-16,-16),Vector2(16,-16),Vector2(16,-6),Vector2(-16,-6)]))
		td.set_collision_polygon_one_way(0,0,true)
	map.tile_set=ts
	map.z_index=1
	add_child(map)
	for x in 60:
		if x*32>=Routes.GAP.position.x and x*32<Routes.GAP.end.x:continue
		var bridge=x*32>=Routes.BRIDGE.position.x and x*32<Routes.BRIDGE.end.x
		if bridge:
			map.set_cell(Vector2i(x,9),0,Vector2i(6+x%2,0))
			continue
		for y in range(9,12):
			map.set_cell(Vector2i(x,y),0,Vector2i(x%4 if y==9 else 4+x%2,0))
	for group in layout.ledges:
		for i in group[2]:map.set_cell(Vector2i(group[0]+i,group[1]),0,Vector2i(6+i%2,0))
	Places.attach(map,zone,layout.ledges)

func spawn_enemy(kind,x,mini=false):
	var a=Sprite2D.new()
	a.material=lighting.surface
	a.z_index=2
	a.position=Vector2(x,202 if kind==1 and zone!="foundry" else 256)
	add_child(a)
	var elite=mobs.size()==3
	var points=[5,4,6][kind]+Routes.ZONES[zone].tier-1+int(elite)*6
	if elite:
		a.scale=Vector2(1.25,1.25)
		a.modulate=Color("ffbc87")
		a.position.y-=8
	mobs.append({"a":a,"kind":kind,"elite":elite,"boss":false,"weak":(kind+int(elite)+2*(Routes.ZONES[zone].tier-1))%5,"cap":4 if elite else 2,"guard":4 if elite else 2,"immune":0.0,"hp":points,"maxhp":points,"state":0,"wait":0.0,"cd":0.4,"dir":-1,"home":x})
	enemies.setup(self,mobs.back(),mini)

func play(s,db=-9,pitch=1.0):
	if muted or DisplayServer.get_name()=="headless":return
	var sound=AudioStreamPlayer.new()
	sound.stream=sounds[s]
	sound.volume_db=db
	sound.pitch_scale=pitch
	add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()

func fx(k,at,dir=1,rate=1.0):
	var a=AnimatedSprite2D.new()
	a.sprite_frames=clips[k]
	a.position=at
	a.centered=false
	a.offset=-Vector2(DATA.CLIPS[k][1][0],DATA.CLIPS[k][1][1])
	a.scale.x=dir
	if k>=DATA.WEAPON_START:
		a.scale*=[0.9,1.15,0.9,1.7,1.9,1.65,1.45,1.3][k-DATA.WEAPON_START]
	elif k>=DATA.ULTIMATE_START:a.scale*=1.65
	a.speed_scale=rate
	a.z_index=5
	if k>=DATA.ULTIMATE_START or k==3:a.self_modulate=Color(2.2,2.2,2.2)
	add_child(a)
	a.animation_finished.connect(a.queue_free)
	a.play("default")

func _input(e):
	if not e is InputEventKey or e.echo:return
	if not e.pressed:
		if e.physical_keycode==KEY_L:combat.release(self)
		return
	if book.panel=="" and stage.handle(e.physical_keycode):return
	if combat.diving and e.physical_keycode in [KEY_I,KEY_B]:return
	if book.handle(e.physical_keycode):
		if combat.holding:combat.cancel()
		hud.queue_redraw()
		return
	match e.physical_keycode:
		KEY_R,KEY_N:
			if practice:
				if e.physical_keycode==KEY_R:get_tree().set_meta("retry_forge",run_id)
				if get_tree().has_meta("night_seed"):get_tree().remove_meta("night_seed")
				get_tree().reload_current_scene()
				return
			get_tree().set_meta("night_seed",run_id if e.physical_keycode==KEY_R else randi_range(10000,99999))
			get_tree().reload_current_scene()
			return
		KEY_M:
			muted=not muted
			AudioServer.set_bus_mute(0,muted)
		KEY_TAB:
			if combat.holding:combat.cancel()
			map_open=not map_open
			hud.queue_redraw()
			return
	if ended or map_open:return
	if book.stop and e.physical_keycode not in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_SHIFT,KEY_SPACE]:return
	match e.physical_keycode:
		KEY_1,KEY_2,KEY_3:
			style=e.physical_keycode-KEY_1
			trial.select(self,false)
		KEY_4:
			if trial.texture:trial.select(self,true)
			play("swap")
		KEY_SPACE:
			if combat.holding:combat.cancel()
			if not combat.diving:buffer=JUMP_BUFFER
		KEY_SHIFT:
			if lock<=0 and hurt<=0:
				combat.cancel()
				dash=0.15
				perfect=false
				lock=([0.52,0.33,0.46,0.46,0.46,0.46][mask])*(0.65 if 1 in book.owned else 1.0)*emo.dash_mult(self)
				swing=0
				queued=0
				play("dash")
				emo.charge(self,"dash")
				fx(0,hero.position-Vector2(0,26),-face)
		KEY_L:combat.start_charge(self)
		KEY_U:arts.unleash(self)
		KEY_DOWN:combat.dive(self)
		KEY_J:
			if Input.is_physical_key_pressed(KEY_S) and not hero.is_on_floor():
				combat.dive(self)
				return
			if combat.holding or combat.diving:return
			queued=0.18
			try_attack()
		KEY_X:
			if swing<=0 and not combat.holding and not combat.diving:
				gear=1-gear
				chain=0
				play("swap")
		KEY_Q:
			if mask_cd<=0 and broken<=0 and mode<=0:
				var old_mask=mask
				arts.shift(self,mask)
				mask=pair[1] if mask==pair[0] else pair[0]
				mask_cd=0.65
				emo.on_swap(self,old_mask)
				play("swap")
				fx(6,hero.position-Vector2(0,29),1,2)
				match mask:
					0:empowered=true
					1:lock=0.0
					2:inv=maxf(inv,0.32)
					3:air=mini(2,air+1)
					4:leech=true
					5:identity=mini(100,identity+5)
				stage.splash=0.32
		KEY_K:
			if not combat.holding and not combat.diving:cast()
		KEY_E:use_gate()

func try_attack():
	if swing>0 or hurt>0 or dash>0 or queued<=0 or combat.diving or combat.holding:return
	combo=(combo+1)%3 if chain>0 else 0
	combat.charged=false
	combat.aerial=not hero.is_on_floor() and hero.position.y<287
	if combat.aerial:
		if combat.air_hits>=3:
			chain=0
			queued=0
			return
		combo=combat.air_hits
		combat.air_hits+=1
		hero.velocity.y=minf(hero.velocity.y,-80 if combo<2 else 0)
	duration=[0.25,0.29,0.4][combo]*book.SPEED[family()]*(0.78 if mode>0 else 1.0)
	swing=duration
	chain=duration+0.4
	queued=0.0
	hit=false
	play("swing",-9,combat.PITCH[family()]*(1+0.05*combo))

func message(txt):
	notice=txt
	notice_t=0.78

func hit_stop(ticks):
	# Durations expressed in 60 Hz frames. A sweep takes the strongest impact.
	frozen=maxf(frozen,ticks/60.0)

func reset_timing():
	frozen=0.0
	grace=0.0
	buffer=0.0
	air=2

func damage(fall=false):
	if ended:return
	if dash>0 and not fall:
		if not perfect and dash>=0.045:
			perfect=true
			arts.gain(15)
			if 5 in book.owned:hp=mini(6,hp+1)
			if broken<=0 and mode<=0:identity=mini(100,identity+15)
			lock=0.0
			empowered=true
			inv=0.28
			fx(6,hero.position-Vector2(0,30),1,1.6)
			play("swap")
			message("PERFECT DODGE")
			emo.charge(self,"dodge")
		return
	if inv>0 and not fall:return
	hp=maxi(0,hp-(2 if not fall and mode>0 and mask!=2 else 1))
	if not fall:emo.on_hurt(self)
	if hp>0 and not fall:hit_stop(3)
	inv=1.05
	hurt=0.17
	flash=0.19
	shake=4
	combat.cancel()
	queued=0
	swing=0
	chain=0
	play("hurt")
	fx(3,hero.position-Vector2(0,30),1,2)
	if hp<=0:
		ended=true
		book.finish()

func strike():
	var origin=hero.position-Vector2(0,32)
	var w=family()
	var critical=empowered or combat.charged
	var power=book.ATK[w][combo]+int(empowered)+int(mode>0)
	empowered=false
	power+=book.item()[1]
	if combat.charged:power+=book.ATK[w][0]+3
	if combo==2 and mask==0:power+=1
	if combo==2 and mask==3:power=maxi(1,power-1)
	if combo==2 and 4 in book.owned:power+=2
	if book.encore>0:
		book.encore=0
		cut=0.32
		power+=2+(3 if 2 in book.owned else 0)
		message("ONE MORE!")
	var reach=(-9 if mask==1 else 0)+book.REACH[w] + (15 if combo==2 else 0)
	play("ring%d"%w,-13 if critical else -18)
	if w in [3,5,7]:play("bolt",-16,combat.PITCH[w])
	var anchor=reach*0.48 if w in [0,1,2] else (0.0 if w==6 else 10.0)
	fx(DATA.WEAPON_START+w,origin+Vector2(face*anchor,0),face,2.8)
	for m in mobs.duplicate():
		var diff=m.a.position-origin
		if diff.x*face < (-reach if w==6 else -18) or diff.x*face>reach or abs(diff.y)>(82 if w in [4,6,7] else 50):continue
		var bonus=2 if (w==3 and absf(diff.x)>75) or (w==2 and combo==2) else 0
		if combo==2:
			bonus+=book.modval(0)
			hp=mini(6,hp+book.modval(1))
		var knock=face*(27 if combo==2 else 7)
		if w==5:knock=-face*minf(52,maxf(absf(diff.x)-38,0))
		if w==7:fx(7,m.a.position,face,2.4)
		if mask==4 and (leech or combo==2):
			hp=mini(6,hp+1)
			leech=false
		harm(m,power+bonus,knock,combo==2 or w==1 or combat.charged,-1,critical,true)
		if broken>0:identity=mini(100,identity+5)
	if combo==2:message("III   /   FINISH")

func harm(m,power,push,heavy,element=-1,critical=false,melee=false,echo=false):
	if not (m in mobs):return
	var weak=element==m.weak
	var el=element
	if melee and emo.cur(self)<5:el=mask
	var shred=0
	if not echo:
		power+=emo.target_bonus(self,m,heavy,melee)
		power+=emo.touch(self,m,el)
		shred=emo.shred
		if melee and el>=0 and el==m.weak:shred+=1
		if melee:emo.charge(self,"hit")
	if element>=0:power+=book.modval(2)
	if element>=0 and 6 in book.owned:power+=1
	if weak:power+=1
	var cracked=false
	if m.immune<=0:
		m.guard-=(m.cap if weak else (2 if heavy else 1))+shred
		if m.guard<=0:
			cracked=true
			m.guard=0
			m.immune=2.1
			book.encore=1.35
			if 0 in book.owned:hp=mini(6,hp+2)
			message("BREAK")
			fx(6,m.a.position,1,2)
			emo.on_break(self,m)
	if m.boss and not cracked and m.state!=3:
		power=maxi(1,int(power*0.55))
	var before=m.hp
	m.hp-=power
	if m.boss and ((before>80 and m.hp<=80) or (before>40 and m.hp<=40)):
		m.hp=80 if before>80 else 40
		m.weak=(m.weak+1)%5
		m.guard=m.cap
		m.immune=1.3
		m.state=1
		m.wait=0.92
		m.target=hero.position.x
		m.beat=2
		cracked=false
		message("ACT II" if m.hp==80 else "ACT III")
		play("warn")
	if (not m.boss and not m.mini) or cracked:
		var stagger=m.wait if m.state==3 else 0.0
		m.state=3
		m.wait=maxf(stagger,0.78 if cracked else (0.41 if heavy else 0.16))
	if not m.boss and not m.mini:m.a.position.x=clampf(m.a.position.x+push,25,WIDTH-25)
	fx(3,m.a.position,face,2.5)
	if not echo:arts.on_hit(self,cracked)
	combat.register_hit(m.a.position,before-maxi(0,m.hp),critical,m.hp<=0,face)
	var force=clampf(power*0.005+(0.032 if heavy else 0.012)+(0.018 if critical else 0.0),0.017,0.09)
	if not echo:hit_stop(6 if m.hp<=0 else 5 if cracked or critical else 4 if heavy else 2)
	shake=maxf(shake,force*66)
	if not echo:play("impact",-8,combat.PITCH[family()] if element<0 else 1.0)
	if m.hp<=0:
		fx(4,m.a.position,1,1.7)
		play("fall")
		m.a.queue_free()
		mobs.erase(m)
		kills+=1
		emo.on_kill(self,m)
		book.reward(m)
		if kills%4==0:hp=mini(6,hp+1)
	if mobs.is_empty():
		bolts.clear()
		play("win",-6)
		shake=0
		cam.offset=Vector2.ZERO
		if m.boss:
			ended=true
			book.finish()
		else:book.memory()

func cast():
	if broken>0 or skill_cd>0 or hurt>0 or mobs.is_empty():return
	var recovery=0.8 if arts.ranks[mask]>0 else 1.0
	var origin=hero.position-Vector2(0,30)
	stage.splash=0.48
	if mask==5:
		identity=mini(100,identity+20)
		inv=maxf(inv,0.4)
		skill_cd=2.6*recovery
		fx(6,origin,face,1.8)
		play("swap")
		return
	if mask==4 and hp<2:
		message("NYX NEEDS 2 HP")
		return
	var active=mode>0
	skill_cd=(0.52 if active else 1.65)*recovery
	if not active:
		identity=maxi(0,identity-maxi(5,(20 if 3 in book.owned else 25)-emo.discount(self)))
		if identity==0:
			mode=11.0 if 8 in book.owned else 8.0
			arts.shift(self,5)
			active=true
			skill_cd=0.52*recovery
			fx(10,origin,1,1.6)
			message("MASQUERADE")
	if mask==0:
		var target=origin+Vector2(108*face,0)
		var best=201
		for m in mobs:
			var d=m.a.position-origin
			if d.x*face>=-8 and d.length()<best:
				best=d.length()
				target=m.a.position
		fx(7,target,face,2)
		play("fall")
		for m in mobs.duplicate():
			if m.a.position.distance_to(target)<(125 if active else 78):
				harm(m,6 if active else 3,face*14,true,0)
	elif mask==1:
		play("bolt")
		fx(8,origin,face,2.1)
		inv=0.3
		hero.position.x=clampf(hero.position.x+face*113,20,WIDTH-20)
		for m in mobs.duplicate():
			var d=m.a.position-origin
			if d.x*face>=-20 and d.x*face<=155 and absf(d.y)<87:
				harm(m,5 if active else 3,face*9,true,1)

	elif mask==2:
		play("swap")
		fx(6,origin,1,1.25)
		for m in mobs.duplicate():
			if origin.distance_to(m.a.position)<(198 if active else 137):
				harm(m,4 if active else 2,0,true,2)
				if m in mobs and not m.boss:
					m.state=3
					m.wait=1.35
					m.ice=1.35
	elif mask==3:
		play("dash")
		hero.velocity.y=-344
		air=maxi(air,1)
		fx(9,origin,face,2)
		bolts.clear()
		for m in mobs.duplicate():
			if origin.distance_to(m.a.position)<146:
				harm(m,5 if active else 2,signf(m.a.position.x-origin.x)*84,true,3)
	elif mask==4:
		hp-=1
		play("fall")
		fx(10,origin,1,1.45)
		var count=0
		for m in mobs.duplicate():
			if origin.distance_to(m.a.position)<154:
				harm(m,5 if active else 3,0,true,4)
				count+=1
		hp=mini(6,hp+mini(3,count*2))

func enter(id):
	reset_timing()
	arts.flare=0
	arts.transition=0
	combat.reset()
	emo.clear_fx()
	zone=id
	layout=Routes.make(run_id,zone)
	if is_instance_valid(walkway):
		walkway.name="Previous"
		walkway.queue_free()
	build_tiles()
	tokens=layout.shards.duplicate()
	for spawn in layout.foes:spawn_enemy(spawn[0],spawn[1])
	spawn_enemy(0,1824,true)
	hero.position=Vector2(78,288)
	hero.velocity=Vector2.ZERO
	face=1
	shake=0
	swing=0
	dash=0
	queued=0
	chain=0
	lock=0
	inv=0.5
	bolts.clear()
	var tint={"market":"ffffff","roofs":"c0caff","canal":"ffa47f","court":"ce94f9","foundry":"ffffff"}[zone]
	for layer in layers:
		layer.position.x=0
		layer.modulate=Color(tint)
	stage.scenery(zone)
	framing.reset(self)
	lighting.rebuild()
	message(Routes.ZONES[zone].title.to_upper())
	queue_redraw()

func use_gate():
	if not mobs.is_empty() or zone=="foundry" or hero.position.x<1780:return
	if zone=="market":
		if not hero.is_on_floor():return
		if hero.position.y<=205:
			route="roofs"
			identity=100
			mode=0
			broken=0
			skill_cd=0
		else:
			route="canal"
			hp=6
		book.refuge(route)
	else:book.refuge("foundry" if zone=="court" else "court")


func spawn_maker():
	stage.song("last-bid")
	var a=Sprite2D.new()
	a.texture=preload("res://art/boss_maskmaker.png")
	a.material=lighting.surface
	a.hframes=8
	a.vframes=4
	a.position=Vector2(1700,238)
	a.z_index=3
	add_child(a)
	mobs.append({"a":a,"kind":0,"hp":120,"maxhp":120,"boss":true,"elite":false,"weak":0,"guard":6,"cap":6,"immune":0.0,"state":0,"wait":0.0,"target":1600,"beat":0,"cd":1.1,"home":1700,"dir":-1})
	message("THE MASKMAKER")

func update_boss(m,dt):
	var a=m.a
	var phase=1 if m.hp>80 else (2 if m.hp>40 else 3)
	a.frame=(3 if m.state==3 or (m.state==1 and m.wait<0.2) else phase-1)*8+int(time*10)%8
	a.modulate=Color("ffad83") if m.state==1 else Color.WHITE
	m.wait-=dt
	m.cd-=dt
	a.position.y=232+sin(time*2)*8
	var delta_x=hero.position.x-a.position.x
	if m.state==3:
		if m.wait<=0:
			m.state=0
			m.cd=0.5
		return
	if m.state==0:
		if absf(delta_x)>104:a.position.x+=sign(delta_x)*54*dt
		if m.cd<=0 and absf(delta_x)<338:
			m.state=1
			m.beat+=1
			m.target=hero.position.x
			m.wait=[0.88,0.72,0.56][phase-1]
			play("warn",-9)
	elif m.wait<=0:
		if m.beat%2:
			for shift in ([0] if phase==1 else [-86,0,86]):
				var x=m.target+shift
				fx(7,Vector2(x,280),1,2.0)
				if absf(hero.position.x-x)<30 and hero.position.y>216:damage()
			play("impact")
		else:
			var aim=(hero.position-Vector2(0,26)-a.position).normalized()
			for j in range(-phase,phase+1):
				bolts.append([a.position,aim.rotated(0.34*j)*154,3.5])
			play("bolt")
		m.state=0
		m.cd=[0.9,0.65,0.42][phase-1]
		m.weak=(m.weak+1)%5

# Draw world labels at native HUD resolution even when the camera zooms.
func world_text(pos,value,size,tone):
	draw_set_transform(pos.round(),0,Vector2.ONE*render_scale/cam.zoom)
	draw_string(ThemeDB.fallback_font,Vector2.ZERO,value,0,-1,size,tone)
	draw_set_transform(Vector2.ZERO)

func draw_guard(m):
	var pos=m.a.position
	var at=pos-Vector2(0,62 if not m.boss else 99)
	var col=Color(stage.TONES[m.weak])
	if m.boss:
		if m.state==1 and m.beat%2==1:
			for shift in ([0] if m.hp>80 else [-86,0,86]):
				draw_rect(Rect2(m.target+shift-30,210,60,78),Color("ff345f66"))
				draw_rect(Rect2(m.target+shift-30,285,60,3),Color("ffe46e"))
		draw_rect(Rect2(at.x-68,at.y-30,136,22),Color("100e20e7"))
		world_text(at-Vector2(61,14),"ACT %d    %03d / 120"%[1 if m.hp>80 else (2 if m.hp>40 else 3),m.hp],11,Color("fff0cd"))
	else:enemies.mark(self,m)
	draw_rect(Rect2(at.x-16,at.y,32,5),Color("1e1128"))
	draw_rect(Rect2(at.x-15,at.y+1,30.0*m.guard/m.cap,3),col)
	world_text(at+Vector2(-29,6),stage.MARK[m.weak],10,col)


func update_mobs(dt):
	for m in mobs:
		if m.immune>0:
			m.immune-=dt
			if m.immune<=0:m.guard=m.cap
		if m.boss:
			update_boss(m,dt)
			continue
		enemies.tick(self,m,dt)
	for bolt in bolts.duplicate():
		bolt[0]+=bolt[1]*dt
		bolt[2]-=dt
		if bolt[0].distance_to(hero.position-Vector2(0,28))<19:
			damage()
			bolts.erase(bolt)
		elif bolt[2]<=0:bolts.erase(bolt)

func _physics_process(dt):
	if map_open or book.panel!="" or stage.hub or stage.chooser:
		hud.queue_redraw()
		return
	if frozen>0 and not ended:
		frozen=maxf(0.0,frozen-dt)
		if frozen<0.000001:frozen=0.0
		return
	cut=maxf(0,cut-dt)
	book.loot_t=maxf(0,book.loot_t-dt)
	book.encore=maxf(0,book.encore-dt)
	if ended:
		flash=0
		if hp<=0:
			combat.death=minf(1,combat.death+dt*2)
			actor.frame=40 if trial.active else 90+int(14*combat.death)
			actor.rotation=-face*1.48*combat.death
			actor.position.y=(-32 if trial.active else -36)+24*combat.death
			actor.modulate.a=1-0.7*combat.death
		else:actor.modulate.a=1
		hud.queue_redraw()
		return
	time+=dt
	combat.tick(self,dt)
	emo.tick(self,dt)
	arts.flare=maxf(0,arts.flare-dt)
	arts.transition=maxf(0,arts.transition-dt)
	if mode>0:
		mode=maxf(0,mode-dt)
		if mode<=0:
			broken=3.0
			message("MASK SHATTERED")
	elif broken>0:
		broken=maxf(0,broken-dt)
		if broken<=0:identity=mini(100,identity+65)
	shake=move_toward(shake,0,dt*29)
	cam.offset=Vector2(round(sin(time*126)*shake),round(cos(time*193)*shake))
	skin.set_shader_parameter("hue",Color(stage.TONES[mask]))
	skin.set_shader_parameter("rage",mode>0)
	skin.set_shader_parameter("blank",broken>0)
	var axis=int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))+demo_axis
	for key in ["chain","queued","mask_cd","skill_cd","notice_t","dash","lock","hurt","inv","swing","landed","flash"]:set(key,maxf(0,get(key)-dt))
	try_attack()
	if hero.is_on_floor():
		air=2
		grace=COYOTE_TIME
	elif grace<=0:air=mini(1,air)
	if Input.is_physical_key_pressed(KEY_S) and buffer>0 and hero.is_on_floor() and hero.position.y<280:
		hero.position.y+=13
		hero.velocity.y=100
		grace=0.0
		air=1
		buffer=0
	if combat.diving:hero.velocity=Vector2(0,660)
	elif dash>0:hero.velocity=Vector2(510*face,0)
	else:
		if axis and swing<=0:face=signi(axis)
		hero.velocity.x=move_toward(clampf(hero.velocity.x,-180,180),axis*(45 if combat.holding else (85 if swing>0 else (158 if mask==2 else 180)*emo.speed_mult(self))),1700*dt)
		var gravity=450 if combat.aerial and swing>0 and hero.velocity.y>=-80 else 830
		hero.velocity.y=minf(475,hero.velocity.y+gravity*dt)
		if buffer>0 and air>0:
			hero.velocity.y=(-313 if air==2 else -285)*(1.12 if mask==3 else 1.0)*emo.jump_mult(self)
			if air==1:fx(1,hero.position)
			play("jump",-15)
			air-=1
			grace=0
			buffer=0
	buffer=maxf(0,buffer-dt)
	if not hero.is_on_floor():grace=maxf(0,grace-dt)
	var falling=hero.velocity.y>110
	hero.move_and_slide()
	if hero.position.y>FLOOR_Y+52:
		var gap=Routes.GAP
		var shore=gap.position.x-36 if hero.position.x<gap.get_center().x else gap.end.x+36
		hero.position=Vector2(shore,FLOOR_Y)
		hero.velocity=Vector2.ZERO
		dash=0
		air=2
		buffer=0
		damage(true)
		if ended:return
	if hero.is_on_floor():combat.land(self)
	hero.position.x=clampf(hero.position.x,1300 if mobs.size()==1 and mobs[0].boss else 20,620 if book.stop else WIDTH-20)
	if hero.is_on_floor() and falling:
		landed=0.13
		fx(2,hero.position)
		play("land")
	for token in tokens.duplicate():
		if (hero.position-Vector2(0,29)).distance_to(token)<31:
			play("swap")
			fx(6,token,1,2.0)
			score+=1
			hp=mini(6,hp+1)
			tokens.erase(token)
	if swing>0 and swing<=duration*(1-combat.TIMING[family()]) and not hit:
		hit=true
		strike()
	if not ended and book.panel=="":update_mobs(dt)
	if zone=="foundry" and mobs.is_empty() and not ended and book.panel=="" and not book.stop:
		boss_arrive()
	var row=0
	var frame=int(time*6.2)%15
	if hurt>0:
		row=6
		frame=int(14*(1-hurt/0.17))
	elif dash>0:
		row=4
		frame=int(14*(1-dash/0.15))
	elif combat.diving:
		row=9
		frame=6
	elif combat.holding:
		row=9
		frame=int(3*combat.charge/combat.CHARGE_TIME)
	elif swing>0:
		row=9 if combat.charged else [5,8,9][combo]
		var phase=1-swing/duration
		var contact=combat.TIMING[family()]
		frame=int(5*phase/contact if phase<contact else 5+10*(phase-contact)/(1-contact))
	elif not hero.is_on_floor():
		row=3 if air==0 else 2
		frame=clampi(int((hero.velocity.y+313)/44),0,14)
	elif landed>0:
		row=7
		frame=int((1-landed/0.13)*14)
	elif axis:
		row=1
		var old=int(stride*2)
		stride+=absf(hero.velocity.x)*dt/74
		if int(stride*2)>old:play("step",-20)
		frame=int(stride*15)%15
	frame=clampi(frame,0,14)
	actor.frame=trial.pose(self,row,frame) if trial.active else row*15+frame
	actor.flip_h=face<0
	combat.pose(self)
	if trial.active:
		actor.scale*=2
		actor.position.y=-16*actor.scale.y
	actor.modulate.a=0.48 if inv>0 and int(time*16)%2 else 1.0
	framing.follow(self,dt)
	queue_redraw()
	hud.queue_redraw()

func _draw():
	if stage.hub:return
	Places.atmosphere(self,"market" if book.stop else zone,time,stroll)
	if zone=="foundry":
		for j in 11:
			draw_texture_rect_region(preload("res://art/props_foundry.png"),Rect2(90+173*j,95 if j%3==0 else 224,64,64),Rect2((j%3)*64,0,64,64),Color("c4d8e8ba"))
		for j in 25:
			var pt=Vector2(14+j*78,258-fposmod(time*20+j*31,160))
			draw_texture_rect_region(preload("res://fx/env_foundry_fx.png"),Rect2(pt,Vector2(32,32)),Rect2(((int(time*8)+j)%6)*32,0,32,32))
	if not book.stop and mobs.is_empty() and zone!="foundry":
		for y in ([192,288] if zone=="market" else [288]):
			var hue=Color("7efdd7") if y==192 else Color("ffbf73")
			draw_rect(Rect2(1816,y-62,49,62),Color("120c26ee"))
			draw_rect(Rect2(1816,y-62,49,62),hue,false,2)
			draw_line(Vector2(1807,y-64),Vector2(1874,y-64),hue,4)
			draw_arc(Vector2(1840,y-32),11+2*sin(time*4),0,TAU,16,hue,2)
	if mode>0 or empowered:
		draw_arc(hero.position-Vector2(0,33),34+sin(time*5)*3,0,TAU,32,Color("ff4e8e") if mode>0 else Color("91ffff"),2)
	for t in tokens:
		var at=t+Vector2(0,round(3*sin(time*3+t.x)))
		if zone=="foundry":
			draw_texture_rect_region(preload("res://art/props_foundry.png"),Rect2(at-Vector2(20,20),Vector2(40,40)),Rect2(192,0,64,64))
			continue
		draw_circle(at,11,Color("55ffed24"))
		draw_colored_polygon(PackedVector2Array([at+Vector2(0,-8),at+Vector2(5,-1),at+Vector2(0,8),at+Vector2(-5,1)]),Color("78feda"))
		draw_line(at+Vector2(0,-5),at+Vector2(0,5),Color("22415a"),2)
	for b in bolts:
		draw_circle(b[0],7,Color("ff314b"))
		draw_circle(b[0],4,Color("fff6c0"))
	for m in mobs:
		draw_guard(m)
		var at=m.a.position
		if m.boss:continue
		if m.hp<m.maxhp or m.state==1:
			draw_rect(Rect2(at.x-14,at.y-53,28,3),Color("1b1026"))
			draw_rect(Rect2(at.x-14,at.y-53,28.0*m.hp/m.maxhp,2),Color("ff595b"))

func label_at(x,y,txt,size=10,col=Color("fff0cd")):
	hud.draw_string(ThemeDB.fallback_font,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func rect(x,y,w,h,color):
	hud.draw_rect(Rect2(x,y,w,h),Color(color))

func draw_hud():
	if stage.hub or stage.chooser:
		stage.overlay()
		return
	var cream=Color("fff0cd")
	var mint=Color("77efdb")
	var coral=Color("ff7954")
	var info=Routes.ZONES[zone]
	for q in dust:
		var xy=Vector2(fposmod(q.x-time*11+sin(q.y+time)*4,640),fposmod(q.y-time*13,322))
		hud.draw_rect(Rect2(xy,Vector2(1,2)),Color(1,0.66,0.3,0.45+0.4*sin(time*3+q.x)))
	if flash>0:rect(0,0,640,360,Color(1,0.1,0.15,flash))
	stage.paint_status()
	if not ended and not book.stop:
		rect(9,54,146,20,"100c20ef")
		rect(13,69,136,3,"49384e")
		rect(13,69,136*arts.energy/100.0,3,"ffcc65")
		label_at(14,65,"U   "+("READY" if arts.energy==100 else str(arts.energy))+"     P   Masks  +%d"%arts.points,9,mint)
		emo.paint(self)
		if arts.flare>0:
			rect(181,83,286,23,"100c20ec")
			label_at(193,99,arts.title,12,Color("ffcd76"))
	if mobs.size()==1 and mobs[0].boss:
		var boss=mobs[0]
		rect(222,0,196,37,"110e21ed")
		label_at(232,15,"THE MASKMAKER   /   ACT %d"%[1 if boss.hp>80 else (2 if boss.hp>40 else 3)],11,cream)
		rect(231,22,177,6,"49273c")
		rect(231,22,boss.hp*177.0/120,6,"ff5f62")
		for tick in [290,349]:rect(tick,21,2,8,"fae7bd")
	elif notice_t>0:
		rect(238,10,164,22,"110d21df")
		label_at(251,25,notice,11)
	if not ended and not mobs.is_empty():
		var nearest=mobs[0].a.position
		for m in mobs:
			if absf(m.a.position.x-hero.position.x)<absf(nearest.x-hero.position.x):nearest=m.a.position
		var sx=(nearest.x-cam.position.x)*cam.zoom.x/render_scale+320
		var sy=(nearest.y-cam.position.y)*cam.zoom.y/render_scale+180
		if sx<0 or sx>640:label_at(12 if sx<0 else 571,151,"< FOE" if sx<0 else "FOE >",12,cream)
		elif sy>324:label_at(clampf(sx-22,10,570),314,"FOE ↓",11,cream)
	elif not ended and not book.stop:
		rect(181,60,278,23,"100d21ef")
		label_at(192,76,"GATES OPEN     /     MOVE RIGHT   >   E",12,mint)
		if cam.position.x>1440:
			var gate=minf(592,(1840-cam.position.x)*cam.zoom.x/render_scale+320)
			if zone=="market":
				label_at(gate-97,180+(119-cam.position.y)*cam.zoom.y/render_scale,"E   ROOFS   /   + ID",11,mint)
			label_at(gate-100,180+(219-cam.position.y)*cam.zoom.y/render_scale,"E   CANAL   /   + HP" if zone=="market" else ("E   MASK FOUNDRY" if zone=="court" else "E   MIRROR COURT"),11,cream)
	rect(0,324,640,36,"100d21f7")
	label_at(10,339,"A D   Move     Space ×2   Jump     Shift   Dodge     J   Combo    L   Charge    S + J   Slam    K   Skill     Q   Mask     X   Gear     Tab   Map",9)
	var controls="I   Bag    T   Foes    E   Interact     V   Masks at rest     1-3   Look     M   Audio     R   Retry     N   New"
	if trial.texture:controls=controls.replace("1-3","1-4")
	if book.stop or practice:controls="B   Workshop     I   Bag    T   Foes    E   Interact     V   Masks at rest     M   Audio     R   Retry     N   New"
	label_at(10,353,controls,9,mint)
	label_at(541,353,"# %05d"%run_id,10,cream)
	if map_open:
		rect(0,0,640,360,"100d21f8")
		label_at(42,41,"NIGHTMAZE     /     ROUTE   %05d"%run_id,16)
		label_at(458,41,"TAB    RESUME",11,mint)
		var nodes={"market":Vector2(86,158),"roofs":Vector2(240,108),"canal":Vector2(240,209),"court":Vector2(395,158),"foundry":Vector2(550,158)}
		for id in nodes:
			for dest in Routes.ZONES[id].next:
				hud.draw_line(nodes[id],nodes[dest],mint if route in [id,dest] else Color("574669"),2)
		for id in nodes:
			var pos=nodes[id]
			rect(pos.x-70,pos.y-24,140,48,"be304a" if zone==id else "322747")
			label_at(pos.x-59,pos.y-3,Routes.ZONES[id].title,12)
			label_at(pos.x-59,pos.y+14,{"market":"START","roofs":"RESTORE ID","canal":"RESTORE HP","court":"GALLERY","foundry":"FINAL ROOM"}[id],9,cream)
		label_at(43,277,"LAYOUT    /    "+"   +   ".join(layout.ids).to_upper(),11,mint)
		label_at(43,302,"E at gate > Quiet Arcade. F Fox   R Raijin   O Oni   Z Zephyr   N Nyx. Break > J for One More.",10)
		label_at(43,321,"K spends ID. At zero, gain power then lose skills for 3s. Dodge on contact to refill.",10)
	if ended and (hp>0 or combat.death>=1):
		rect(0,0,640,360,"100c20e6")
		if practice:label_at(215,120,"REHEARSAL   /   NO SAVE",14,mint)
		label_at(197,165,"NIGHT CLEARED" if hp>0 else "THE MASK FELL",25)
		label_at(201,201,"%02d FOES    /    %02d SHARDS    /    #%05d"%[kills,score,run_id],11,mint)
		label_at(204,238,"R   RETRY       N   RETURN" if practice else "R   RETRY       N   NEW SEED",14,coral)
	book.paint()




func boss_arrive():
	hero.position=Vector2(1390,288)
	hero.velocity=Vector2.ZERO
	book.encore=0
	hero.position.x=1390
	framing.reset(self)
	face=1
	hp=mini(6,hp+2)
	spawn_maker()
