extends Node2D
const DATA = preload("res://scripts/fxdata.gd")
const Places=preload("res://scripts/places.gd")
var WIDTH=800
const FLOOR_Y=288
const COYOTE_TIME=0.12
const JUMP_BUFFER=0.13
var hero=CharacterBody2D.new()
var cam=Camera2D.new()
var framing=preload("res://scripts/framing.gd").new()
var actor=Sprite2D.new()
var layers=[]
var mobs=[]
var enemies=preload("res://scripts/enemies.gd").new()
var champions=preload("res://scripts/champions.gd").new()
var bonds=preload("res://scripts/bonds.gd").new()
var mastery=preload("res://scripts/mastery.gd").new()
var report=preload("res://scripts/run_report.gd").new()
var ascent=preload("res://scripts/ascent.gd").new()
var stall=preload("res://scripts/stall.gd").new()
var arena=preload("res://scripts/arena.gd").new()
var bolts=[]
var clips=[]
var fx_ids={}
var training=preload("res://scripts/training.gd").new()
var archive=preload("res://scripts/archive.gd").new()
var secrets=preload("res://scripts/secrets.gd").new()
var legend=preload("res://scripts/legend.gd").new()
var forge=preload("res://scripts/forge.gd").new()
var loot=preload("res://scripts/loot.gd").new()
var sounds={}
var hud=Control.new()
var time=0.0
var vfx=preload("res://scripts/eteru.gd").new()
var relics=preload("res://scripts/relics.gd").new()
var finale=preload("res://scripts/finale.gd").new()
var life=preload("res://scripts/vitality.gd").new()
var hp=100
var kills=0
var technique=preload("res://scripts/technique.gd").new()
var visual=preload("res://scripts/hero_visual.gd").new()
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
const Routes=preload("res://scripts/routes.gd")
var book=preload("res://scripts/ledger.gd").new()
var tokens=[]
var run_id=0
var zone="market"
var layout={}
var walkway
var gear=0
func family():return gear
var combo=0
var chain=0.0
var queued=0.0
var duration=0.31
var shake=0.0
var perfect=false
var empowered=false
var skill_cd=0.0
var notice=""
var notice_t=0.0
var stage=preload("res://scripts/performance.gd").new()
var reactions=preload("res://scripts/reactions.gd").new()
var cards=preload("res://scripts/cards.gd").new()
var stroll=0.0
var combat=preload("res://scripts/combat.gd").new()
var emo=preload("res://scripts/emotion.gd").new()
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
	get_window().title="Midnight Masquerade - Nightfall "+ProjectSettings.get_setting("application/config/version")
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
	for s in ["swing","impact","jump","land","dash","warn","hurt","fall","swap","win","step","bolt"]:
		sounds[s]=load("res://sound/"+s+".wav")
	loot.setup(self)
	cards.load_assets(self)
	for cue in ["charge","parry","slam","break"]:
		var path="res://art/local_trial/combat/"+cue+".wav"
		if ResourceLoader.exists(path):sounds[cue]=load(path)
	technique.setup(self)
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
		fx_ids[info[0]]=clips.size()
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
	visual.configure(actor)
	actor.z_index=3
	cam.position=Vector2(320,180)
	cam.position_smoothing_enabled=false
	add_child(cam)
	run_id=get_tree().get_meta("night_seed",randi_range(10000,99999))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed=") and not get_tree().has_meta("night_seed"):run_id=clampi(arg.substr(5).to_int(),1,99999)
	add_child(book)
	stage.initialize(self)
	vfx.setup(self)
	add_child(lighting)
	lighting.setup(self)
	actor.material=lighting.hero_material
	book.start(self)
	stall.start(self)
	ascent.start(self)
	stage.scenery("market")
	stage.song("looking-glass")
	hero.visible=false
	cam.position=Vector2(320,180)
	var ui=CanvasLayer.new()
	ui.scale=Vector2.ONE*render_scale
	add_child(ui)
	ui.add_child(hud)
	hud.draw.connect(draw_hud)
	for i in 68:dust.append(Vector2(randf()*640,randf()*340))
	archive.start(self)
	training.start(self)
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
	for x in layout.columns:
		if x*32>=Routes.GAP.position.x and x*32<Routes.GAP.end.x:continue
		for y in range(9,12):
			map.set_cell(Vector2i(x,y),0,Vector2i(x%4 if y==9 else 4+x%2,0))
	for group in layout.ledges:
		for i in group[2]:map.set_cell(Vector2i(group[0]+i,group[1]),0,Vector2i(6+i%2,0))
	Places.attach(map,zone,layout.ledges,WIDTH)

func spawn_enemy(kind,x,mini=false):
	var a=Sprite2D.new()
	a.material=lighting.foe_material
	a.z_index=2
	a.position=Vector2(x,202 if kind==1 and zone!="foundry" else 256)
	add_child(a)
	var elite=not mini and ((ascent.rank>=3 and book.node().kind in ["coin","xp"] and mobs.size()<2) or book.node().kind=="elite" or mobs.size()==3 or (book.node().kind=="hunt" and mobs.size()==1 and book.depth>0))
	var points=[8,7,9][kind]+2*(Routes.ZONES[zone].tier-1)+int(elite)*8
	if ascent.rank>=2:points+=2
	if elite:
		a.scale=Vector2(1.25,1.25)
		a.modulate=Color("ffbc87")
		a.position.y-=8
	mobs.append({"a":a,"kind":kind,"elite":elite,"boss":false,"cap":4 if elite else 2,"guard":4 if elite else 2,"immune":0.0,"hp":points,"maxhp":points,"state":0,"wait":0.0,"cd":0.4,"dir":-1,"home":x})
	enemies.setup(self,mobs.back(),mini)
	champions.recruit(self,mobs.back())
	enemies.Invaders.recruit(self,mobs.back())
	if ascent.rank>=7:
		mobs.back().cap+=1
		mobs.back().guard+=1
	vfx.foes.emit(vfx.foes.ELITE if mobs.back().elite else vfx.foes.ENTRY,a.position,95,0.45)

func play(s,db=-9,pitch=1.0):
	if muted or stage.sfx==0 or DisplayServer.get_name()=="headless":return
	var sound=AudioStreamPlayer.new()
	sound.stream=sounds[s]
	sound.volume_db=db+linear_to_db(stage.sfx/4.0)
	sound.pitch_scale=pitch
	add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()

func accent(cue,fallback,db,pitch=1.0):
	play(cue if cue in sounds else fallback,db,pitch)

func effect(id,at,zoom=1.0,rate=1.0):
	var sprite=fx(fx_ids[id],at,1,rate)
	sprite.scale=Vector2.ONE*zoom
	# Draw the magic above enemy sprites, behind the player and hit feedback.
	sprite.z_index=2
	sprite.self_modulate=Color(1,1,1,0.88)
	return sprite

func fx(k,at,dir=1,rate=1.0):
	var a=AnimatedSprite2D.new()
	a.sprite_frames=clips[k]
	a.position=at
	a.centered=false
	a.offset=-Vector2(DATA.CLIPS[k][1][0],DATA.CLIPS[k][1][1])
	a.scale.x=dir
	if k>=DATA.WEAPON_START and k<DATA.WEAPON_START+8:
		a.scale*=[0.9,1.15,0.9,1.7,1.9,1.65,1.45,1.3][k-DATA.WEAPON_START]
	elif k>=DATA.ULTIMATE_START and k<DATA.WEAPON_START:a.scale*=1.65
	a.set_meta("rate",rate)
	a.speed_scale=rate if book.panel=="" else 0.0
	a.z_index=5
	if (k>=DATA.ULTIMATE_START and k<DATA.WEAPON_START+8) or k==3:a.self_modulate=Color(2.2,2.2,2.2)
	add_child(a)
	a.animation_finished.connect(a.queue_free)
	a.play("default")
	return a

func _input(e):
	if not e is InputEventKey or e.echo:return
	var k=e.physical_keycode
	if not e.pressed:
		if k==KEY_L:
			if emo.full and emo.banner>0:combat.cancel()
			else:combat.release(self)
		return
	if training.active and training.key(self,k):return
	if k==KEY_F7:
		framing.toggle(self)
		return
	if k==KEY_F6:
		vfx.set_quality(self,vfx.quality-1)
		return
	if k==KEY_F4:
		vfx.toggle(self)
		return
	if k in [KEY_M,KEY_F2,KEY_F3]:
		if k==KEY_M:
			muted=not muted
			AudioServer.set_bus_mute(0,muted)
		stage.adjust(k)
		return
	if finale.active():
		if k in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]:finale.finish(self)
		return
	if book.panel=="legend":
		legend.key(self,k)
		return
	if k==KEY_Y and book.panel in ["weapon","route","","hub","level"] and (not ended or book.panel=="hub"):
		legend.back=book.panel
		book.panel="legend"
		return
	if book.panel=="hub":
		stall.hub.key(self,k)
		hud.queue_redraw()
		return
	if k==KEY_U and (book.panel in ["weapon","stall"] or (ended and stall.settled and (hp>0 or combat.death>=1))):
		book.panel="hub"
		stall.hub.page=""
		return
	if ended and stall.settled and (hp>0 or combat.death>=1):
		if k==KEY_TAB:report.visible=not report.visible
		if report.visible and k in [KEY_A,KEY_D]:report.by_source=not report.by_source
		if not report.visible and k in [KEY_1,KEY_2,KEY_3]:stall.buy(self,k-KEY_1)
		if k in [KEY_A,KEY_D]:stall.read(k)
		if k==KEY_ENTER:k=KEY_N
		if k not in [KEY_N,KEY_R]:
			hud.queue_redraw()
			return
	if emo.full and emo.banner>0:
		if k in [KEY_ENTER,KEY_SPACE]:emo.banner=0
		return
	if book.handle(k):
		if combat.holding:combat.cancel()
		hud.queue_redraw()
		return
	if k in [KEY_R,KEY_N]:
		if k==KEY_N:get_tree().set_meta("daily","")
		get_tree().set_meta("night_seed",run_id if k==KEY_R else randi_range(10000,99999))
		get_tree().reload_current_scene()
		return
	if ended:return
	match k:
		KEY_SPACE:
			if combat.holding:combat.cancel()
			if not combat.diving:buffer=JUMP_BUFFER
		KEY_SHIFT:
			if lock<=0 and hurt<=0:
				combat.cancel()
				dash=0.15
				if legend.active==3:forge.area(self,hero.position+Vector2(face*70,0),null,7,4,160)
				if 2 in forge.slots:forge.area(self,hero.position,null,4,4)
				reactions.twilight.dash_start(self)
				perfect=false
				lock=0.46*((0.55 if cards.evolved(1) else 0.72) if cards.slots[1]==1 else 1.0)*(1.6 if emo.active==1 else 1.0)
				swing=0
				queued=0
				play("dash")
				if hero.is_on_floor():effect("skid-dust",hero.position,1.3,1.9).scale.x*=face
				if cards.slots[1]==1:
					if not vfx.magic.passive(self,1,hero.position-Vector2(0,26)):effect("frost-armor",hero.position,1.25,2.5)
				elif vfx.enabled:vfx.emit(self,vfx.DASH,hero.position-Vector2(0,30),0.19,Vector2(128,70),stage.weapon_color(),face)
				else:fx(0,hero.position-Vector2(0,26),-face)
		KEY_F:combat.brace(self)
		KEY_L:combat.start_charge(self)
		KEY_U:cards.cast(self,true)
		KEY_DOWN:combat.dive(self)
		KEY_J:
			if Input.is_physical_key_pressed(KEY_S) and not hero.is_on_floor():
				combat.dive(self)
				return
			if combat.holding or combat.diving:return
			queued=0.18
			try_attack()
		KEY_K:cards.cast(self,false)

func try_attack():
	if combat.guarding() or swing>0 or hurt>0 or dash>0 or queued<=0 or combat.diving or combat.holding:return
	combo=(combo+1)%3 if chain>0 else 0
	combat.charged=false
	combat.aerial=not hero.is_on_floor() and hero.position.y<287
	if combat.aerial:
		if combat.air_hits>=3 and combat.reply<=0:
			chain=0
			queued=0
			return
		combo=combat.air_hits
		combat.air_hits+=1
		hero.velocity.y=minf(hero.velocity.y,-80 if combo<2 else 0)
	combat.counter=combat.reply>0
	if combat.counter:
		combat.reply=0
		combo=2
		duration=combat.RIPOSTE_TIME[family()]
	else:duration=book.passage.speed*[0.25,0.29,0.4][combo]*book.SPEED[family()]*(0.72 if emo.active==1 else 1.0)
	technique.begin(self)
	if 1 in forge.slots and hp*2<relics.max_hp():duration*=0.82
	if stall.swift:duration*=0.82
	if mastery.branch==mastery.FLURRY:duration*=0.8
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

func damage(fall=false,incoming=0.0,cause="battle",amount=10):
	if ended or training.active:return
	if dash>0 and not fall:
		if not perfect and dash>=0.045:
			perfect=true
			report.dodges+=1
			if bonds.grace and bonds.on(self,bonds.GRACE):
				bonds.grace=false
				cards.shields=mini(2,cards.shields+1)
			cards.gain(15)
			if relics.HOURGLASS in relics.owned:skill_cd=maxf(0,skill_cd-2)
			cards.perfect(self)
			lock=0.0
			empowered=true
			inv=0.28
			if vfx.enabled:vfx.emit(self,vfx.PARRY,hero.position-Vector2(0,32),0.24,Vector2.ONE*112,Color.WHITE,face)
			else:effect("perfect-parry-flash",hero.position-Vector2(0,30),1.25,1.75)
			accent("parry","swap",-13)
			message("PERFECT DODGE")
			emo.event(self,1)
		return
	if inv>0 and not fall:return
	if not fall and combat.deflect(self,incoming):return
	if not fall and (cards.shields>0 or not reactions.twilight.wards.is_empty()):
		if not reactions.twilight.absorb(self):cards.shields-=1
		inv=0.55
		if cards.slots[1]!=5 or not vfx.magic.passive(self,5,hero.position-Vector2(0,30)):
			effect("aegis-ward",hero.position-Vector2(0,30),1.5,1.6)
		play("swap")
		message("WARD")
		return
	if book.passage.trial:
		book.passage.trial=false
		book.passage.cursed=true
	arena.paths.unhurt=false
	enemies.blood(self)
	technique.stacks=0
	if cause.begins_with("Madam"):amount=28
	if cause=="Sacrifice":amount=20
	if cause=="Volatile elite":amount=16
	life.wound(self,amount*(2 if not fall and emo.active==0 else 1),not fall and cause!="hazard")
	var revive=hp==0 and relics.PHOENIX in relics.owned and not relics.phoenix_used
	if revive:
		relics.phoenix_used=true
		hp=mini(25,relics.max_hp())
		message("PHOENIX FEATHER")
	if hp==0 and relics.MIRROR in relics.owned and not relics.mirror_used:
		hp=1
		relics.mirror_used=true
		effect("aegis-ward",hero.position-Vector2(0,30),1.5,1.6)
		message("MOON MIRROR")
	if not fall and hp>0:emo.event(self,0)
	if hp>0 and not fall:hit_stop(3)
	inv=1.05
	if cards.slots[1]==4 and not fall:
		inv=2.0 if cards.evolved(1) else 1.5
		if not vfx.magic.passive(self,4,hero.position-Vector2(0,25)):effect("shadow-step",hero.position-Vector2(0,25),1.1,1.65)
	if relics.PEARL in relics.owned:inv+=0.5
	hurt=0.17
	flash=0.19
	shake=4
	combat.cancel()
	queued=0
	swing=0
	chain=0
	play("hurt")
	fx(3,hero.position-Vector2(0,30),1,2)
	if revive:relics.burst(self,0)
	if hp<=0:
		ended=true
		emo.banner=0
		report.detail="Fell into the gap" if fall else (arena.NAMES.get(zone,"Arena hazard") if cause=="hazard" else cause)
		stall.finish(self,"fall" if fall else ("attack" if incoming!=0 else cause))

func strike():
	var origin=hero.position-Vector2(0,32)
	var w=family()
	var critical=empowered or combat.charged or combat.counter
	var power=maxi(1,book.ATK[w][combo]-int(stall.swift and combo==2)*2)+int(empowered)+(2 if emo.active==0 else 0)
	if technique.follow and w==0:
		power+=2
		technique.flash(self,"thrust",origin+Vector2(44*face,0),100)
	if technique.perfect and w==3:
		power+=2
		critical=true
	empowered=false
	power=maxi(1,power+book.bonus-int(book.passage.cursed)+relics.weapon(self,combat.charged))
	if combat.charged:power+=book.ATK[w][0]+3
	if book.encore>0:
		book.encore=0
		power+=2
		message("ONE MORE!")
	var reach=book.REACH[w] + (15 if combo==2 else 0)
	if combat.counter:
		if mastery.branch==mastery.RIPOSTE:power+=4
		if w==0:reach+=32
		if w==2:lock=0
		if w==4:power+=2
	if w!=3:arena.touch(self,cards.slots[0],origin+Vector2(face*reach/2,0),reach/2)
	play("ring%d"%w,-13 if critical else -18)
	if w==3:
		combat.shoot(self,origin,power,critical)
		return
	var sweep=w==1 and (combo==2 or combat.charged)
	var anchor=reach*0.48
	if sweep:
		combat.shock=0.28
		combat.impact_at=hero.position
		effect("hammer-smash",hero.position+Vector2(face*54,0),1.35,1.85).scale.x*=face
	# Adventurer already carries the slash through the contact frames.
	if vfx.enabled:vfx.swing(self,reach)
	elif w==4:
		effect("clash-sparks",origin+Vector2(face*anchor,0),1.0,2.2)
	elif not visual.adventurer:
		var slash=fx(DATA.WEAPON_START+w,origin+Vector2(face*anchor,0),face,2.8 if w==0 else 2.1)
		if combo==1:slash.scale.y*=-1
		if cards.slots[0]>=0:slash.self_modulate=stage.weapon_color()*1.4
	var swing_hits={}
	var twin_hit={}
	var credit={}
	var connected=false
	for m in mobs.duplicate():
		if m not in mobs:continue
		var diff=m.a.position-origin
		if diff.x*face < (-reach if sweep else -18) or diff.x*face>reach or abs(diff.y)>(76 if sweep else 50):continue
		connected=true
		var knock=(signf(diff.x) if sweep else face)*(27 if combo==2 else 7)
		if w==2:
			knock=0
			if combo==2 or combat.charged:
				harm(m,1,0,false,false,true,{"attack":twin_hit,"credit":credit})
				if not m in mobs:continue
		if w==4:
			knock=face*55 if combo==2 or combat.charged else 0
		var extra=2 if w==4 and m.guard<=0 else 0
		if w==4 and knock!=0 and not m.mini and not m.boss and (m.a.position.x+knock<=25 or m.a.position.x+knock>=WIDTH-25):
			extra+=3
			technique.flash(self,"ring",m.a.position,118)
			message("WALL IMPACT")
		harm(m,power+extra,knock,combo==2 or w==1 or combat.charged,critical,true,{"attack":swing_hits,"credit":credit,"charged":combat.charged,"cleave":combat.counter and w==1})
	if connected and not ended and book.panel=="":technique.contact(self)
	if sweep and mastery.branch==mastery.QUAKE and not ended:mastery.wave(self)

func harm(m,power,push,heavy,critical=false,melee=false,source={}):
	var slot=source.get("slot",-1)
	var reaction_guard=source.get("reaction_guard",-1)
	var dot=source.get("dot",false)
	if not (m in mobs):return
	if m.get("barrier",false) and power>0 and not dot:
		m.barrier=false
		technique.flash(self,"bubble",m.a.position,86)
		accent("parry","swap",-16)
		return
	if melee:
		if not hero.is_on_floor() and bonds.on(self,bonds.TAILWIND):lock=maxf(0,lock-0.1)
		var extra=mastery.impact(self,m)
		if extra>0 and mastery.branch==mastery.KEEN:critical=true
		power+=extra+cards.contact(self,m)
		if relics.LENS in relics.owned and (m.elite or m.boss):power+=1
		if cards.slots[0]==7:push=0
	var element=source.get("element",cards.slots[0] if melee else (cards.slots[slot] if slot>=0 else -1))
	if melee or slot>=0:power=relics.direct(self,m,element,power,critical,slot)
	if melee and heavy and relics.IRON in relics.owned:power+=1
	if melee and combo==2 and relics.PYRE in relics.owned:power+=4
	if melee and power>0:power=forge.strike(self,m,power,critical,source)+legend.strike(self,m,source,heavy)
	var breach=melee and not dot and m.state==1 and m.get("cc_ready",0)<=time
	if melee and not dot and power>0:
		life.repay(self,source.get("credit",source.get("attack",{})),source.get("counter",combat.counter))
	var guard_damage=2 if heavy else 1
	if heavy and melee and 10 in forge.slots:guard_damage+=2
	if breach:
		guard_damage+=1 if m.boss or m.mini else 2
		technique.flash(self,"spark",m.a.position,76)
		accent("break","impact",-14)
	if source.get("charged",false) and bonds.on(self,bonds.TEMPER):guard_damage+=1
	if melee and mastery.branch==mastery.SUNDER:guard_damage+=2
	if source.get("cleave",false):guard_damage+=2
	if heavy and melee and relics.HAMMER in relics.owned:guard_damage+=1
	var reaction_push=reaction_guard>=0
	var breakdown={}
	if melee or slot>=0:
		var bonus=reactions.direct(self,m,0 if melee else slot,source.get("attack"),power,breakdown)
		power+=bonus.x
		breakdown.total=power
		guard_damage+=bonus.y
		if bonus.z!=0:
			push=bonus.z
			reaction_push=true
	if reaction_guard>=0:
		guard_damage=reaction_guard
		if not source.get("echo",false) and not source.has("poison_kill"):relics.echo(self,m,power)
	var contact_point=m.a.position
	var cracked=false
	if not dot and guard_damage>0 and m.immune<=0:
		m.guard-=guard_damage
		if m.guard<=0:
			cracked=true
			m.guard=0
			m.immune=2.1
			if bonds.on(self,bonds.RIME):m.slow_until=maxf(m.get("slow_until",0),time+1.4)
			book.encore=1.35
			message("BREAK")
			emo.event(self,2)
	if power>0 and m.boss and not cracked and m.state!=3:
		power=maxi(1,int(power*0.55))
	if power==0 and not cracked:return
	var before=m.hp
	m.hp=maxi(0,m.hp-power)
	if not dot and m.hp>0:vfx.foes.emit(vfx.foes.ARMOR if cracked else vfx.foes.HIT,contact_point,62 if cracked else 36,0.14)
	if m.boss and ((before>80 and m.hp<=80) or (before>40 and m.hp<=40)):
		m.hp=80 if before>80 else 40
		m.guard=m.cap
		m.immune=1.3
		m.state=1
		m.wait=0.92
		m.wind=m.wait
		vfx.foes.emit(vfx.foes.ROAR if m.hp==80 else vfx.foes.RAGE,m.a.position,186,0.68)
		m.target=hero.position.x
		m.beat=2
		m.reprise=false
		cracked=false
		message("ACT II" if m.hp==80 else "ACT III")
		play("warn")
	if melee:forge.drain(self,before-m.hp)
	report.hit(before-m.hp,element,report.category(source,melee),breakdown)
	reactions.fields.record(self,m,before-m.hp)
	if dot or (reaction_guard>=0 and not cracked):
		if push!=0 and not m.boss:m.a.position.x=clampf(m.a.position.x+push,25,WIDTH-25)
		combat.register_hit(contact_point,before-m.hp,false,m.hp<=0,face)
		if m.hp<=0:defeat(m,source.get("poison_kill",false) or source.get("burn_kill",false),source)
		return
	var armored=m.state==1 and (m.elite or m.mini or m.boss)
	var interrupt=not armored and not m.boss and not m.mini and m.get("cc","")=="" and m.get("cc_ready",0)<=time
	if interrupt or (cracked and (not m.boss or m.state!=1) and (not m.mini or m.state!=1 or m.pattern in ["rush","axe","hook"])):
		var stagger=m.wait if m.state==3 else 0.0
		m.state=3
		m.wait=maxf(stagger,0.25 if breach and not m.elite else (0.78 if m.boss else 0.35) if cracked else (0.23 if heavy else 0.12))
	if not m.boss and (not m.mini or reaction_push) and m.get("cc","")!="pull":
		m.a.position.x=clampf(m.a.position.x+push,25,WIDTH-25)
	if cracked:
		if vfx.enabled:vfx.emit(self,vfx.BREAK,contact_point,0.24,Vector2.ONE*124)
		else:effect("guard-crush-shatter",contact_point,1.25,1.65)
	if critical:
		if vfx.enabled:vfx.emit(self,vfx.CRIT,contact_point,0.16,Vector2.ONE*98)
		else:effect("crit-hit",contact_point,1.1,2.1)
	elif heavy and not cracked:effect("clash-sparks",contact_point,1.2,1.9)
	elif not cracked:
		var spark=fx(3,contact_point,face,2.5)
		spark.self_modulate=Color(1.2,1.1,1.0,0.82)
		spark.z_index=2
	if not m.has("base_light"):m["base_light"]=m.a.self_modulate
	m["hit_flash"]=0.065
	m.a.self_modulate=m.base_light*(1.18 if framing.reduced else 2.0)
	if heavy or critical or cracked:lighting.flare(contact_point,stage.weapon_color(),cracked)
	if cracked and melee:
		cards.gain(10)
		if cards.slots[0]==5:cards.gain(24 if cards.evolved(0) else 12)
	combat.register_hit(m.a.position,before-maxi(0,m.hp),critical,m.hp<=0,source.get("direction",face))
	var force=clampf(power*0.005+(0.032 if heavy else 0.012)+(0.018 if critical else 0.0),0.017,0.09)
	hit_stop(7 if m.hp<=0 and m.mini else 6 if m.hp<=0 else 5 if cracked or critical else 4 if heavy else 2)
	shake=maxf(shake,force*66)
	if melee:
		technique.recoil=-source.get("direction",face)*(4.0 if heavy else 2.0)
		m.a.rotation=0.1*face if not m.boss else 0.0
		if cracked or m.hp<=0:technique.flash(self,"spark",contact_point,110)
	combat.impact(self,melee,heavy,critical,cracked)
	if m.hp<=0:defeat(m,reaction_guard<0 or source.get("poison_kill",false),source)

func defeat(m,allow_event=true,source={}):
	if training.active:
		m.hp=m.maxhp
		return
	if m not in mobs:return
	if ascent.awaken(self,m):return
	if m.get("thrall",false):
		vfx.foes.emit(vfx.foes.SOUL,m.a.position,90)
		m.a.queue_free()
		mobs.erase(m)
		return
	if m.has("champion"):
		champions.echo_time=0
		champions.curse_end=0
		if m.champion==0:book.bonus+=1
		elif m.champion==1:cards.reserve+=2
		else:book.purse+=15
		for add in mobs.duplicate():
			if add.get("thrall",false):defeat(add,false)
	if m.get("trait",-1)==4:enemies.blasts.append([m.a.position,0.78])
	if allow_event:reactions.on_kill(self,m,source)
	if vfx.foes.enabled:vfx.foes.death(m)
	else:fx(4,m.a.position,1,1.7)
	play("fall")
	if m.boss:finale.begin(self,m)
	else:m.a.queue_free()
	mobs.erase(m)
	kills+=1
	if legend.active==6:
		for other in mobs:
			if other.a.position.distance_to(m.a.position)<165:reactions.poison(self,other,false,2)
	if (m.boss or m.mini) and relics.phoenix_used:relics.advance(self,relics.PHOENIX,1)
	forge.kill(self,m,source)
	book.defeat(m)
	if arena.paths.trial=="survive":return
	if m.boss and "metrics" in OS.get_cmdline_user_args():print("ROOM boss ",JSON.stringify(reactions.stats))
	if not m.boss:message("+%d XP    +%d COINS"%[20 if m.mini else 10,relics.income(5 if m.mini else 3)])

func enter(id):
	loot.drops.clear()
	forge.queue.clear()
	if finale.active():finale.finish(self)
	life.orange=0
	if "metrics" in OS.get_cmdline_user_args() and not reactions.stats.is_empty():
		print("ROOM ",zone," ",JSON.stringify(reactions.stats))
	reset_timing()
	cards.flare=0
	cards.room_start()
	if book.node().kind not in ["shop","event","vault","treasure","smith","altar","rest"]:
		cards.gain(maxi(0,cards.shields+cards.reserve-2)*20)
		cards.shields=mini(2,cards.shields+cards.reserve)
		cards.reserve=0
	reactions.reset()
	combat.reset()
	mastery.reset()
	technique.clear()
	enemies.blasts.clear()
	champions.reset(self)
	bonds.grace=true
	actor.position.x=0
	vfx.reset()
	visual.cast_time=0
	for m in mobs:m.a.queue_free()
	mobs.clear()
	for node in get_children():
		if node is AnimatedSprite2D:node.queue_free()
	zone=id
	var room=book.node()
	layout=Routes.room(room.part)
	arena.setup(self,room)
	if room.kind=="vault":layout.ledges=[[4,7,3],[9,5,5],[15,7,3]]
	WIDTH=Routes.extend(layout,room,book.depth,run_id)
	secrets.enter(self)
	if is_instance_valid(walkway):
		walkway.name="Previous"
		walkway.queue_free()
	build_tiles()
	hero.visible=true
	tokens=layout.shards.duplicate() if room.kind=="hunt" else []
	tokens.append_array(layout.get("loot",[]))
	if room.kind=="xp" and WIDTH>2400:tokens.append_array(layout.shards)
	if room.kind=="vault":
		tokens=layout.shards.duplicate()
	elif room.kind=="boss":spawn_madam()
	elif not book.stop and room.kind!="treasure":
		for spawn in layout.foes:
			var pos=spawn[1]
			if room.kind=="mini" and pos>=440:pos-=116
			spawn_enemy(posmod(spawn[0]+(run_id%3 if book.depth>0 else 0),3),pos)
		if ascent.rank>=1 and room.kind in ["coin","xp","hunt","elite"]:spawn_enemy(run_id%3,575)
		if room.kind=="mini":spawn_enemy(0,735,true)
	hurt=0
	landed=0
	empowered=false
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
	reactions.twilight.sync(self)
	relics.enter(self,room.kind)
	stage.room_song(zone,room.kind)
	framing.reset(self)
	lighting.rebuild()
	message("COLLECT ALL THREE SEALS" if room.kind=="vault" else Routes.ZONES[zone].title.to_upper())
	queue_redraw()

func spawn_madam():
	var a=preload("res://scripts/madam.gd").new()
	a.position=Vector2(480,232)
	a.z_index=3
	add_child(a)
	mobs.append({"a":a,"kind":0,"hp":120,"maxhp":120,"boss":true,"mini":false,"elite":false,"guard":6,"cap":6,"immune":0.0,"state":0,"wait":0.0,"target":400,"beat":0,"cd":1.1,"home":480,"dir":-1})

	vfx.foes.emit(vfx.foes.ARRIVAL,a.position,160,0.65)

func update_boss(m,dt):
	var a=m.a
	var phase=1 if m.hp>80 else (2 if m.hp>40 else 3)
	if phase>1 and fposmod(time-champions.started,4.0)>3.2 and champions.stage_lane(self,m).has_point(hero.position-Vector2(0,4)):
		damage(false,0,"Madam / Burning stalls")
	a.phase=phase
	a.stunned=m.state==3
	a.casting=m.state==1
	a.summoning=phase>=2 and a.casting and m.beat%4==0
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
			m.reprise=(phase==3 or ascent.rank>=5) and m.beat%4==0
			m.wait=[0.88,0.72,0.56][phase-1]
			if m.reprise:m.wait=0.94
			a.summoning=phase>=2 and m.beat%4==0
			m.wind=m.wait
			play("warn",-9)
	elif m.wait<=0:
		if phase==2 and m.beat%4==0 and not m.get("reprise",false):
			for side in [-1,1]:
				var source=Vector2(clampf(m.target+side*164,24,WIDTH-24),132)
				bolts.append([source,(Vector2(m.target,260)-source).normalized()*195,2.6])
			play("bolt")
		elif m.get("reprise",false):
			for side in [-1,1]:
				bolts.append([Vector2(m.target+side*190,260),Vector2(-side*228,0),2.2])
				if m.get("true_form",false):bolts.append([Vector2(m.target+side*270,194),Vector2(-side*228,0),2.5])
			play("bolt")
		elif m.beat%2:
			for shift in ([0] if phase==1 else [-86,0,86]):
				var x=m.target+shift
				if vfx.foes.enabled:vfx.foes.emit(vfx.foes.PILLAR,Vector2(x,248),95)
				else:fx(7,Vector2(x,280),1,2.0)
				if absf(hero.position.x-x)<30 and hero.position.y>216:damage(false,0,"Madam / Pillar")
			play("impact")
		else:
			vfx.foes.emit(vfx.foes.VOLLEY,a.position,107)
			var aim=(hero.position-Vector2(0,26)-a.position).normalized()
			for j in range(-phase,phase+1):
				bolts.append([a.position,aim.rotated(0.34*j)*(188 if ascent.rank>=9 else 154),3.5])
			play("bolt")
		m.state=0
		m.cd=[0.9,0.65,0.42][phase-1]

# Draw world labels at native HUD resolution even when the camera zooms.
func world_text(pos,value,size,tone):
	draw_set_transform(pos.round(),0,Vector2.ONE*render_scale/cam.zoom)
	draw_string(ThemeDB.fallback_font,Vector2.ZERO,value,0,-1,size,tone)
	draw_set_transform(Vector2.ZERO)

func draw_guard(m,labels):
	var pos=m.a.position
	var at=pos-Vector2(0,62 if not m.boss else 99)
	var col=Color("ffc169")
	if m.boss:
		if m.state==1 and m.get("reprise",false):
			champions.reprise(self,m)
			if m.has("true_form"):draw_line(Vector2(m.target-270,194),Vector2(m.target+270,194),Color("ff908599"),3)
		if m.state==1 and m.beat%4==0 and m.hp<=80 and not m.get("reprise",false):
			for side in [-1,1]:
				var source=Vector2(clampf(m.target+side*164,24,WIDTH-24),132)
				draw_circle(source,13,Color("d28dff88"))
				draw_dashed_line(source,Vector2(m.target,260),Color("b0efff"),2,5)
		if m.state==1 and m.beat%2==1:
			for shift in ([0] if m.hp>80 else [-86,0,86]):
				draw_rect(Rect2(m.target+shift-30,210,60,78),Color("ff345f66"))
				draw_rect(Rect2(m.target+shift-30,285,60,3),Color("ffe46e"))
		draw_rect(Rect2(at.x-68,at.y-30,136,22),Color("100e20e7"))
		world_text(at-Vector2(61,14),"ACT %d    %03d / %d"%[4 if m.has("true_form") else (1 if m.hp>80 else (2 if m.hp>40 else 3)),m.hp,m.maxhp],11,Color("fff0cd"))
	else:enemies.mark(self,m,labels)
	draw_rect(Rect2(at.x-16,at.y,32,5),Color("1e1128"))
	draw_rect(Rect2(at.x-15,at.y+1,30.0*m.guard/m.cap,3),col)


func update_mobs(dt):
	champions.tick(self)
	enemies.tick_blasts(self,dt)
	if ended:return
	# A broken Frost Aegis can remove the attacker and nearby enemies.
	for m in mobs.duplicate():
		if m not in mobs:continue
		if m.get("hit_flash",0.0)>0:
			m.a.rotation=move_toward(m.a.rotation,0,dt*2.4)
			m.hit_flash=maxf(0,m.hit_flash-dt)
			m.a.self_modulate=m.base_light*(1.0+m.hit_flash/0.065)
		if m.immune>0:
			m.immune-=dt
			if m.immune<=0:m.guard=m.cap
		if reactions.control.step(self,m,dt):continue
		if training.active:
			m.a.position=Vector2(280,258)
			continue
		var speed=dt if m.state==3 else dt*reactions.control.speed(self,m)
		if m.state==0 and not m.boss and not m.mini and absf(m.a.position.x-hero.position.x)>510:continue
		if m.boss:
			update_boss(m,speed)
			continue
		enemies.tick(self,m,speed)
	for bolt in bolts.duplicate():
		var old=bolt[0].x
		bolt[0]+=bolt[1]*dt
		arena.reflect(self,bolt,old)
		bolt[2]-=dt
		if bolt.size()>3 and bolt[3]:
			if bolt[2]<=0:bolts.erase(bolt)
			else:
				for target in mobs:
					if bolt[0].distance_to(target.a.position)<28:
						bolts.erase(bolt)
						harm(target,4,0,true)
						break
		elif bolt[0].distance_to(hero.position-Vector2(0,28))<19:
			damage(false,-bolt[1].x,"Reflected shot" if bolt.size()==4 else "Projectile",bolt[4] if bolt.size()>4 else (23 if book.node().kind=="boss" else 10))
			bolts.erase(bolt)
		elif bolt[2]<=0:bolts.erase(bolt)

func _physics_process(dt):
	loot.step(self,dt)
	if finale.active():
		finale.step(self,dt)
		return
	if book.panel=="hub":stall.hub.step(dt)
	if book.panel=="":stall.hub.tales.intro=maxf(0,stall.hub.tales.intro-dt)
	if vfx.foes.enabled and not vfx.foes.live.is_empty() and (ended or book.panel in ["level","route","relic"] or (book.panel=="" and frozen<=0 and not (emo.banner>0 and emo.full))):
		vfx.foes.tick(dt)
		queue_redraw()
	if emo.banner>0:
		emo.banner=maxf(0,emo.banner-dt)
		hud.queue_redraw()
		if emo.full:return
	if book.panel!="":
		hud.queue_redraw()
		return
	if frozen>0 and not ended:
		reactions.stats.frozen_seconds+=minf(dt,frozen)
		frozen=maxf(0.0,frozen-dt)
		if frozen<0.000001:frozen=0.0
		return
	book.encore=maxf(0,book.encore-dt)
	if ended:
		flash=0
		if hp<=0:
			combat.death=minf(1,combat.death+dt*2)
			if visual.render(self,-1,0):
				actor.rotation=0
				actor.scale=Vector2.ONE*visual.zoom
				actor.position=Vector2(0,-visual.foot*visual.zoom)
				actor.modulate.a=1
				hud.queue_redraw()
				return
			if visual.adventurer:
				visual.restore(actor)
				actor.frame=62+mini(6,int(7*combat.death))
				actor.rotation=0
				actor.scale=Vector2.ONE*visual.zoom
				actor.position.y=-visual.foot*visual.zoom
				hud.queue_redraw()
				return
			actor.frame=40 if visual.texture else 0
			actor.rotation=-face*1.48*combat.death
			actor.position.y=-visual.foot*visual.zoom+24*combat.death
			actor.modulate.a=1-0.7*combat.death
		else:actor.modulate.a=1
		hud.queue_redraw()
		return
	time+=dt
	if not mobs.is_empty() and (not training.active or training.started):report.seconds+=dt
	visual.cast_time=maxf(0,visual.cast_time-dt)
	technique.tick(self,dt)
	combat.tick(self,dt)
	forge.step(self)
	if ended or book.panel!="":return
	vfx.tick(self)
	emo.tick(self,dt)
	cards.flare=maxf(0,cards.flare-dt)
	mastery.tick(self)
	if ended or book.panel!="":return
	combat.advance_arrows(self,dt)
	if ended or book.panel!="":return
	relics.tick(self,dt)
	if ended or book.panel!="":return
	reactions.tick(self,dt)
	if ended or book.panel!="":return
	shake=move_toward(shake,0,dt*29)
	cam.offset=Vector2.ZERO if framing.reduced else Vector2(round(sin(time*126)*shake+technique.recoil),round(cos(time*193)*shake))
	var axis=int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))+demo_axis
	var dashing=dash>0
	for key in ["chain","queued","skill_cd","notice_t","dash","lock","hurt","inv","swing","landed","flash"]:set(key,maxf(0,get(key)-dt))
	if dashing and dash<=0:reactions.twilight.dash_end(self)
	if emo.active==2:skill_cd=maxf(0,skill_cd-dt)
	try_attack()
	if hero.is_on_floor():
		air=2
		cards.wind_jump=false
		grace=COYOTE_TIME
	elif grace<=0 and not cards.wind_jump:air=mini(1,air)
	if Input.is_physical_key_pressed(KEY_S) and buffer>0 and hero.is_on_floor() and hero.position.y<280:
		hero.position.y+=13
		hero.velocity.y=100
		grace=0.0
		air=1
		buffer=0
	if combat.diving:hero.velocity=Vector2(0,660)
	elif dash>0:hero.velocity=Vector2(510*face,0)
	else:
		if axis and swing<=0 and not combat.guarding():face=signi(axis)
		var speed=216.0 if relics.BOOTS in relics.owned else 180.0
		if cards.slots[1]==2:speed*=1.30 if cards.evolved(1) else 1.18
		if emo.active==2:speed*=0.78
		hero.velocity.x=move_toward(clampf(hero.velocity.x,-speed,speed),axis*(0 if combat.guarding() else (45 if combat.holding else (85 if swing>0 else speed))),1700*dt)
		var gravity=450 if combat.aerial and swing>0 and hero.velocity.y>=-80 else 830
		hero.velocity.y=minf(475,hero.velocity.y+gravity*dt)
		if buffer>0 and air==0 and reactions.twilight.can_jump(self):
			reactions.twilight.wing=true
			hero.velocity.y=-228
			if cards.slots[1]==3:hero.velocity.y*=1.22 if cards.evolved(1) else 1.12
			if vfx.magic.enabled:vfx.magic.reaction(self,reactions.SKY,hero.position)
			else:effect("angel-feathers",hero.position,1.2,2.0)
			play("jump",-15)
			buffer=0
		elif buffer>0 and air>0:
			hero.velocity.y=(-313 if air==2 else -285)
			if cards.slots[1]==3:
				hero.velocity.y*=1.22 if cards.evolved(1) else 1.12
				if not vfx.magic.passive(self,3,hero.position):effect("angel-feathers",hero.position,0.9,2.0)
			if air==1:fx(1,hero.position)
			play("jump",-15)
			cards.wind_jump=false
			air-=1
			grace=0
			buffer=0
	buffer=maxf(0,buffer-dt)
	if not hero.is_on_floor():grace=maxf(0,grace-dt)
	var falling=hero.velocity.y>110
	hero.move_and_slide()
	if cards.slots[1]==2 and absf(hero.velocity.x)>80 and time>=cards.next_trail:
		if not vfx.magic.passive(self,2,hero.position-Vector2(0,12)):
			var trail=effect("volt-step-trail",hero.position-Vector2(0,10),0.8,2.6)
			trail.scale.x*=face
		cards.next_trail=time+0.14
	if hero.position.y>FLOOR_Y+52:
		var gap=Routes.GAP
		var shore=gap.position.x-36 if hero.position.x<gap.get_center().x else gap.end.x+36
		hero.position=Vector2(shore,FLOOR_Y)
		hero.velocity=Vector2.ZERO
		dash=0
		air=2
		buffer=0
		reactions.twilight.wing=false
		reactions.twilight.gale=false
		damage(true)
		if ended:return
	if hero.is_on_floor():
		combat.land(self)
		reactions.twilight.land(self)
	hero.position.x=clampf(hero.position.x,20,WIDTH-20)
	if hero.is_on_floor() and falling:
		landed=0.13
		if combat.shock<=0:
			effect("landing-dust",hero.position,1.0,2.2)
			play("land")
	for token in tokens.duplicate():
		if (hero.position-Vector2(0,29)).distance_to(token)<31:
			play("swap")
			if vfx.foes.enabled:vfx.foes.emit(vfx.foes.PICKUP,token,85)
			else:fx(6,token,1,2.0)
			var summit=token.y<0 and book.node().kind=="xp"
			book.purse+=18 if summit else 2
			hp=mini(relics.max_hp(),hp+(15 if summit else 5))
			tokens.erase(token)
			if book.node().kind=="vault" and tokens.is_empty():
				book.cleared=true
				book.relic_due=true
				book.gain(28)
				if book.pending==0:book.finish_room()
				return
	if swing<=0:combat.counter=false
	if swing>0 and swing<=duration*(1-combat.TIMING[family()]) and not hit:
		hit=true
		strike()
	if not training.active and not ended and book.panel=="":arena.tick(self,dt)
	if not ended and book.panel=="":update_mobs(dt)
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
	elif combat.guarding():
		row=5
		frame=3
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
	visual.render(self,row,frame)
	actor.flip_h=face<0
	combat.pose(self)
	if visual.fighter.active:actor.rotation=0
	actor.scale*=visual.zoom
	actor.position.y=-visual.foot*actor.scale.y
	actor.modulate.a=0.48 if inv>0 and int(time*16)%2 else 1.0
	framing.follow(self,dt)
	queue_redraw()
	hud.queue_redraw()

func weather():
	var area=0 if book.stop else Routes.ZONES.keys().find(zone)
	var height=[178,87,235,155,244][area]
	var speed=[0.75,1.7,0.42,0.64,1.25][area]
	var layer=vfx.weather
	for i in range(floori(stroll/190)-1,ceili((stroll+800)/190)+1):
		var phase=time*speed+i*0.73
		var at=Vector2(i*190+sin(phase)*25,height+sin(phase*0.7)*22)
		if vfx.quality==2:layer.frame(self,area+5,at-Vector2(0,48),Vector2(295,146),pingpong(phase*0.48,1.0),0.10 if area==0 else 0.19)
		layer.frame(self,area,at,Vector2(217,165),pingpong(phase,1.0),0.42)
	if area==1:
		for i in (46 if vfx.quality==2 else 18):
			var y=fposmod(time*(265+i%4*32)+i*97,475)
			var p=cam.position+Vector2(fposmod(i*139-y*0.41-stroll,850)-425,y-240)
			draw_line(p,p+Vector2(-5,12),Color("acf2ff50"))

func _draw():
	if book.panel=="weapon":return
	if vfx.quality>0 and vfx.weather.enabled:weather()
	elif vfx.quality>0:Places.atmosphere(self,"market" if book.stop else zone,time,stroll)
	if zone=="foundry":
		for j in 11:
			draw_texture_rect_region(preload("res://art/props_foundry.png"),Rect2(90+173*j,95 if j%3==0 else 224,64,64),Rect2((j%3)*64,0,64,64),Color("c4d8e8ba"))
		for j in (0 if vfx.weather.enabled or vfx.quality==0 else 25):
			var pt=Vector2(14+j*78,258-fposmod(time*20+j*31,160))
			draw_texture_rect_region(preload("res://fx/env_foundry_fx.png"),Rect2(pt,Vector2(32,32)),Rect2(((int(time*8)+j)%6)*32,0,32,32))
	Places.Night.residents(self)
	champions.hazards(self)
	loot.draw(self)
	if book.node().kind=="treasure" and not champions.secret:
		relics.chest(self)
		if relics.near(self) and relics.opening<0:world_text(relics.CHEST-Vector2(72,108),"X   Challenge the shadow",11,Color("edafff"))
	if empowered:draw_arc(hero.position-Vector2(0,33),34+sin(time*5)*3,0,TAU,32,Color("91ffff"),2)
	for t in tokens:
		var at=t+Vector2(0,round(3*sin(time*3+t.x)))
		if vfx.foes.enabled:vfx.foes.frame(self,vfx.foes.PICKUP,at,Vector2.ONE*53,pingpong(time+t.x,1.0),0.62)
		if zone=="foundry":
			draw_texture_rect_region(preload("res://art/props_foundry.png"),Rect2(at-Vector2(20,20),Vector2(40,40)),Rect2(192,0,64,64))
			continue
		draw_circle(at,11,Color("55ffed24"))
		draw_colored_polygon(PackedVector2Array([at+Vector2(0,-8),at+Vector2(5,-1),at+Vector2(0,8),at+Vector2(-5,1)]),Color("78feda"))
		draw_line(at+Vector2(0,-5),at+Vector2(0,5),Color("22415a"),2)
	if vfx.magic.enabled:
		vfx.magic.draw(self)
		reactions.draw(self)
	arena.draw(self)
	secrets.draw(self)
	enemies.warnings(self)
	vfx.foes.draw(self)
	for b in bolts:
		draw_circle(b[0],8,Color("ffe475") if b.size()>3 and b[3] else (Color("75fff4") if b[1].x!=0 else Color("ff314b")))
		draw_circle(b[0],6,Color("9b2252"))
		draw_circle(b[0],4,Color("fff6c0"))
	var labels=[]
	var ordered=mobs.duplicate()
	ordered.sort_custom(func(a,b):return int(a.elite)>int(b.elite))
	for m in ordered:
		if training.active:training.dummy(self,m)
		draw_guard(m,labels)
		var at_head=m.a.position-Vector2(0,138 if m.boss else 95)
		var count=0
		for el in m.get("marks",{}):
			if el!=6 and reactions.live(self,m,el):
				var dot=at_head+Vector2(-16+count*8,0)
				draw_circle(dot,4,Color("160f25"))
				draw_circle(dot,3,Color(cards.COLORS[el]))
				count+=1
		if m.get("resist_until",0)>time:world_text(at_head+Vector2(17,3),"RESIST",9,Color("f6c272"))
		elif m.get("exposed",0)>time:world_text(at_head+Vector2(17,3),"+1",10,Color("ffeaa6"))
		if m.get("venom",0)>0:world_text(m.a.position+Vector2(20,-48),"• %d"%m.venom,11,Color("bbff67"))
		var at=m.a.position
		if m.boss:continue
		if m.hp<m.maxhp:
			draw_rect(Rect2(at.x-14,at.y-53,28,3),Color("1b1026"))
			draw_rect(Rect2(at.x-14,at.y-53,28.0*m.hp/m.maxhp,2),Color("ff595b"))

	vfx.draw_ghosts(self)
	if not vfx.magic.enabled:reactions.draw(self)

func label_at(x,y,txt,size=10,col=Color("fff0cd")):
	hud.draw_string(ThemeDB.fallback_font,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func rect(x,y,w,h,color):
	hud.draw_rect(Rect2(x,y,w,h),Color(color))

func draw_hud():
	stage.overlay()
