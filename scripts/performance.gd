extends Node2D
const S=preload("res://scripts/sockets.gd")
const NAMES=["Fox","Raijin","Oni","Zephyr","Nyx","Blank"]
const MARK=["F","R","O","Z","N","B"]
const TONES=["ff493b","ffe066","5bdfd8","53eeb3","d658ef","ffedc4"]
const SKILL=["Cinder • ignite a crowd","Flash • cross a line","Winter • freeze nearby foes","Gale • rise and repel","Tithe • drain nearby life","Focus • restore 20 ID"]
const TRAIT=["Combo III +1   /   slower dash reset","Fast dash reset   /   shorter strikes","Softens hits in Rage   /   slower steps","Higher jumps   /   lighter blows","Healing strikes   /   1 HP per cast","Safe recovery   /   no elemental hit"]
const SWAP=["Prime your next hit","Reset dash","Briefly ignore damage","Restore an air jump","Prepare a leech hit","Recover 5 ID"]
const ui=preload("res://art/ui_persona_hud.png")
const icons=preload("res://art/icons_gdd.png")
const weapons=preload("res://art/weapons_8.png")
const cast_art=preload("res://art/portraits_sheet.png")
const ribbon=preload("res://art/onemore_cutin.png")
func icon(canvas,pos,row,id,size):
	var idx=[0,2,1,3,4,5][id] if row==0 else id
	canvas.draw_texture_rect_region(icons,Rect2(pos,Vector2.ONE*size),Rect2(idx*24,row*24,24,24))
var game
var music=AudioStreamPlayer.new()
var track=""
var glow=PointLight2D.new()
var spot=PointLight2D.new()
var hub=false
var talk=""
var x=232.0
var stride=0.0
var heading=1
var chooser=false
var draft=[]
var bg=preload("res://art/mirror.png")
var people=preload("res://art/keepers.png")
var little=Sprite2D.new()
var pulse=0.0
var splash=0.0
var last_heading=1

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
	little.texture=g.looks[0]
	little.hframes=15
	little.vframes=10
	little.visible=false
	add_child(little)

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

func begin():
	hub=true
	game.framing.reset(game,true)
	little.visible=true
	song("looking-glass")
	game.hud.queue_redraw()

func leave():
	hub=false
	game.framing.reset(game)
	talk=""
	little.visible=false
	game.notice_t=0
	if not game.practice:game.book.checkpoint()
	song("lampwalk")
	game.hud.queue_redraw()
	queue_redraw()

func _process(dt):
	if not game:return
	pulse+=dt
	splash=maxf(0,splash-dt)
	if hub:
		var step=int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
		if chooser or talk!="":step=0
		if step:heading=step
		stride+=dt*abs(step)*2.2
		x=clampf(x+step*dt*163,35,605)
		little.flip_h=heading<0
		little.frame=15+int(stride*15)%15 if step else int(pulse*6)%15
		if game.trial.active:
			little.position.y=256
			little.frame=20+int(stride*10)%10 if step else 10+int(pulse*8)%10
		little.position=Vector2(round(x),252)
		game.hud.queue_redraw()
	glow.position=Vector2(x,250) if hub else game.hero.position-Vector2(0,35)
	glow.color=Color(TONES[game.mask])
	glow.energy=0.33+0.05*sin(pulse*4)+splash*2+0.28*int(game.mode>0)
	spot.position=Vector2(315,172) if hub else Vector2(game.cam.position.x+100*sin(pulse*0.4),120)
	spot.energy=0.16+0.05*sin(pulse*1.5)
	queue_redraw()

func handle(k):
	if chooser:
		if k==KEY_ESCAPE or k==KEY_V:chooser=false
		elif k>=KEY_1 and k<=KEY_6:
			var id=k-KEY_1
			if not id in draft:draft.append(id)
			if draft.size()==2:
				game.pair=draft.duplicate()
				game.mask=draft[0]
				chooser=false
				game.play("swap")
		game.hud.queue_redraw()
		return true
	if (hub or game.book.stop) and k==KEY_V and talk=="" and not game.map_open:
		draft=[]
		chooser=true
		game.hud.queue_redraw()
		return true
	if not hub:return false
	if k in [KEY_1,KEY_2,KEY_3,KEY_4] and talk=="" and game.trial.texture:
		if k!=KEY_4:game.style=k-KEY_1
		game.trial.select(game,k==KEY_4)
		return true
	if k==KEY_M:return false
	if talk!="":
		if k in [KEY_E,KEY_ENTER,KEY_ESCAPE]:talk=""
	elif k==KEY_F:
		game.practice=true
		game.arts.energy=100
		for m in game.mobs:m.a.queue_free()
		game.mobs.clear()
		game.enter("foundry")
		leave()
		game.message("REHEARSAL   /   NO SAVE")
	elif k==KEY_ENTER or (k==KEY_E and absf(x-315)<65):leave()
	elif k==KEY_E and absf(x-84)<56:talk="ba"
	elif k==KEY_E and absf(x-544)<56:talk="do"
	return true

func glyph(c:CanvasItem,at:Vector2,id:int,size:float,flip=1):
	c.draw_set_transform(at,0,Vector2(size*flip,size))
	var ink=Color("160e24")
	var tone=Color(TONES[id])
	var bone=Color("fff0d6") if id!=4 else Color("432052")
	for s in [-1,1]:
		var a=Vector2(s*5,-4)
		var b=Vector2(s*[8,11,5,14,8,5][id],[-12,-8,-14,-4,3,-5][id])
		if id<5:
			c.draw_colored_polygon(PackedVector2Array([a,Vector2(s*2,-5),b,Vector2(s*6,0)]),tone)
			c.draw_line(a,b,bone,1)
		if id==1 or id==3:c.draw_line(Vector2(s*5,0),Vector2(s*10,-1),tone,2)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-7,-5),Vector2(0,-7),Vector2(7,-5),Vector2(5,3),Vector2(0,8),Vector2(-5,3)]),ink)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-6,-4),Vector2(0,-6),Vector2(6,-4),Vector2(4,3),Vector2(0,7),Vector2(-4,3)]),bone)
	for s in [-1,1]:
		c.draw_line(Vector2(s,0),Vector2(5*s,-2),ink if id!=4 else tone,1.6)
		if id!=5:c.draw_line(Vector2(4*s,1),Vector2(2*s,4),tone,1.4)
	c.draw_line(Vector2(0,-5),Vector2(0,-2),tone,1.3)
	c.draw_set_transform(Vector2.ZERO)

func _draw():
	if not game:return
	if hub:
		draw_texture(bg,Vector2.ZERO)
		for i in 2:
			draw_texture_rect_region(people,Rect2(52+460*i,212+round(sin(pulse*2+i)),64,80),Rect2(64*i,0,64,80))
		draw_arc(Vector2(315,168),59+sin(pulse*2)*3,0,TAU,56,Color("8dfaf393"),1)
		for i in 39:
			draw_circle(Vector2(35+(i*71)%576,275-fposmod(i*14+pulse*10,226)),0.9,Color("ffd4a2a8"))
		return
	game.combat.draw(self,game)
	game.arts.draw(self,game)
	game.emo.draw(self,game)
	if game.ended and game.hp<=0:return
	var a=game.actor
	var data=S.DATA[a.frame]
	var sign_x=game.face
	var origin=game.hero.position
	var head=origin+a.transform*Vector2((data[2]+3.4)*sign_x,data[3]+37.7)
	var palm=origin+a.transform*Vector2(data[0]*sign_x,data[1]+36)
	if game.trial.active:
		var anchors=game.trial.anchors(a.frame)
		head=origin+a.transform*Vector2(anchors.x*sign_x,anchors.y)
		palm=origin+a.transform*Vector2(anchors.z*sign_x,anchors.w)
	var id=5 if game.broken>0 else game.mask
	var tone=Color(TONES[id])
	if game.mode>0:
		for j in [-1,1]:
			var side=Vector2(j*19,-3)
			draw_polyline(PackedVector2Array([head+side,head+Vector2(j*24,-15),head+Vector2(j*10,-9)]),tone,2)
	if game.style!=0 or not game.book.stop:glyph(self,head,id,0.73,sign_x)
	if game.book.stop:return
	if game.trial.active and a.frame>=60:return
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

func label(x0,y0,s,size=10,col="ffebcf"):game.label_at(x0,y0,s,size,Color(col))
func box(x0,y0,w,h,c):game.rect(x0,y0,w,h,c)

func overlay():
	if chooser:
		box(0,0,640,360,"100d20fa")
		label(28,38,"THE SIX FACES",20)
		label(247,36,"1–6    Pick "+("a primary mask" if draft.is_empty() else "a second mask")+"      /      Esc    Cancel",11,"ffc5a0")
		for i in 6:
			var xx=20+(i%3)*201
			var yy=55+int(i/3)*138
			box(xx,yy,194,131,"55233b" if i in draft else "231c36")
			box(xx,yy,194,2,TONES[i])
			icon(game.hud,Vector2(xx+134,yy+10),0,i,48)
			label(xx+11,yy+27,str(i+1)+"    "+NAMES[i].to_upper(),14,TONES[i])
			label(xx+11,yy+44,game.emo.NAMES[i]+"   /   "+["Fire","Lightning","Ice","Wind","Shadow","None"][i],9,"ffd9a8")
			label(xx+11,yy+61,SKILL[i],10)
			var lines=TRAIT[i].split("   /   ")
			label(xx+11,yy+77,lines[0],10,"93decf")
			label(xx+11,yy+94,lines[1],10,"fea29a")
			if draft.size()==1 and draft[0]!=i:
				var duo=game.arts.DUOS[game.arts.link(draft[0],i)]
				box(xx+4,yy+81,186,47,"141022")
				label(xx+11,yy+98,duo[0],11,"ffcd76")
				label(xx+11,yy+116,duo[1],9)
			else:label(xx+11,yy+116,"Swap    "+SWAP[i],9,"cfc1e4")
		label(23,345,"Q   Swap     K   Skill     U   Ultimate     P   Mask upgrades     /     Choose two different masks.",10)
		return
	if not hub:return
	box(0,0,640,49,"110e20e9")
	label(19,19,"MIDNIGHT    /    MASQUERADE",10,"ff9879")
	label(19,40,"The Mirror Room",17)
	label(347,29,"V    MASKS",11,"7af0dc")
	for j in 2:
		var id=game.pair[j]
		icon(game.hud,Vector2(437+j*90,13),0,id,29)
		label(469+j*90,32,NAMES[id],11,TONES[id])
	for j in 3:
		var px=[84,315,544][j]
		var near=absf(x-px)<(65 if j==1 else 56)
		box(px-47,177 if j!=1 else 69,94,21,"ab2546" if near else "130f24e0")
		label(px-40,192 if j!=1 else 84,("E    " if near else "")+["Auntie Ba","Cross over","Master Do"][j],11)
	if talk!="":
		game.hud.draw_texture_rect_region(cast_art,Rect2(6,85,112,140),Rect2(128*(3 if talk=="ba" else 2),0,128,160))
		box(58,220,524,92,"130f23fa")
		box(58,220,4,92,"f64361")
		label(78,242,"AUNTIE BA" if talk=="ba" else "MASTER DO",12,"ffba77")
		label(78,266,("I kept %d shards safe. Bring me three to start each night with coins."%game.book.bank) if talk=="ba" else "A mask gives you power. A second one gives you a way back.",12)
		label(78,288,"Eight shards unlock a rare item.      E   Close" if talk=="ba" else "V to choose a pair. Match the letter above a foe, then use K.      E   Close",10,"8de4dd")
	box(0,323,640,37,"0d0a19f5")
	if game.trial.texture:
		box(173,293,294,22,"100d21ed")
		label(184,308,"1-3   Lam      4   Male Hero   /   Ozzbit Games",11,"ffce94")
	label(20,346,"A D   Walk     E   Talk     V   Masks     Enter   Start run     F   Foundry practice     M   Audio",11)

func paint_status():
	var id=5 if game.broken>0 else game.mask
	var other=game.pair[1] if game.pair[0]==game.mask else game.pair[0]
	var h=game.hud
	var c=TONES[id]
	h.draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(226,0),Vector2(204,55),Vector2(0,55)]),Color("0f0c20f4"))
	label(10,15,"0%d   /   %s"%[game.Routes.ZONES[game.zone].tier,game.Routes.ZONES[game.zone].title.to_upper()],11)
	label(170,15,"%02d LEFT"%game.mobs.size(),10,"ffad84")
	h.draw_texture_rect_region(ui,Rect2(6,18,146,26),Rect2(0,0,180,54))
	for j in 6:
		var xx=13+j*23
		h.draw_colored_polygon(PackedVector2Array([Vector2(xx,21),Vector2(xx+21,21),Vector2(xx+18,29),Vector2(xx-3,29)]),Color("ff3d5b" if j<game.hp else "53213b"))
	box(10,34,136,4,"523348")
	box(10,34,136*(game.mode/11.0 if game.mode>0 and 8 in game.book.owned else (game.mode/8.0 if game.mode>0 else game.identity/100.0)),4,c)
	box(10,44,136*clampf(1-game.lock/0.52,0,1),2,"ffdc95")
	label(153,38,"ID %d"%game.identity if game.mode<=0 else "%.1fs"%game.mode,10,c)
	h.draw_colored_polygon(PackedVector2Array([Vector2(423,0),Vector2(640,0),Vector2(640,45),Vector2(438,45)]),Color("100c20f5"))
	h.draw_texture_rect_region(ui,Rect2(431,0,46,44),Rect2(185,0,64,62))
	icon(h,Vector2(442,10),0,id,24)
	label(479,16,NAMES[id].to_upper()+"   /   "+game.book.NAMES[game.family()].to_upper(),11,c)
	label(479,34,("K   %.1f"%game.skill_cd if game.skill_cd>0 else ("K   LOCKED" if game.broken>0 else "K   READY")),10)
	label(554,34,"Q   "+NAMES[other],10,TONES[other])
	if game.cut>0 and game.book.panel=="" and not game.ended and not game.map_open:
		var alpha=clampf(game.cut*9,0,1)
		h.draw_texture_rect(ribbon,Rect2(-40*(1-alpha),61,640,76),false,Color(1,1,1,alpha))
	label(17,315,"◆   %02d"%game.score,10,"8ff9d9")

func _exit_tree():
	music.stop()
	music.stream=null
