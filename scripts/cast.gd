extends RefCounted

const LOOSE_FRAMES=["Hawker","Lantern","Porter"]
const FLYING=["Kite","Prism","Cinder","Lantern"]
# First frame and count for movement, wind-up, strike and stagger.
const APPRENTICE_ROWS=[[10,10],[0,4],[50,3],[30,3]]
# Scale, faces left in source, frame width, foot (or flying center), animation strips.
const CAST={
	"Apprentice":[1.65,false,75,48,[preload("res://art/cast/space-marine-lite.png")]],
	"Running Mask":[0.88,false,80,64,[preload("res://art/cast/bipedal-unit.png")]],
	"Piston":[1.12,false,96,80,[preload("res://art/cast/mech-unit.png")]],
	"Hawker":[1.5,true,44,52,[
		preload("res://art/cast/skeleton-clothed-1.png"),
		preload("res://art/cast/skeleton-clothed-2.png"),
		preload("res://art/cast/skeleton-clothed-3.png"),
		preload("res://art/cast/skeleton-clothed-4.png"),
		preload("res://art/cast/skeleton-clothed-5.png"),
		preload("res://art/cast/skeleton-clothed-6.png"),
		preload("res://art/cast/skeleton-clothed-7.png"),
		preload("res://art/cast/skeleton-clothed-8.png")]],
	"Lantern":[1,false,37,33,[
		preload("res://art/cast/ghost-halo-1.png"),
		preload("res://art/cast/ghost-halo-2.png"),
		preload("res://art/cast/ghost-halo-3.png"),
		preload("res://art/cast/ghost-halo-4.png")]],
	"Porter":[1.45,true,96,53,[
		preload("res://art/cast/hell-gato-1.png"),
		preload("res://art/cast/hell-gato-2.png"),
		preload("res://art/cast/hell-gato-3.png"),
		preload("res://art/cast/hell-gato-4.png")]],
	"Toll Collector":[1.45,false,144,80,[
		preload("res://art/cast/ogre0.png"),
		preload("res://art/cast/ogre1.png"),
		preload("res://art/cast/ogre2.png")]],
	"Bell Monk":[2,false,32,48,[
		preload("res://art/cast/death0.png")]],
	"Kite":[1.5,true,48,24,[
		preload("res://art/cast/crow0.png")]],
	"Ringer":[1.4,true,64,63,[
		preload("res://art/cast/ghost0.png"),
		preload("res://art/cast/ghost1.png"),
		preload("res://art/cast/ghost2.png")]],
	"Choirmaster":[0.66,true,160,127,[
		preload("res://art/cast/demon0.png"),
		preload("res://art/cast/demon1.png")]],
	"Ferryman":[3,false,100,57,[
		preload("res://art/cast/orc0.png"),
		preload("res://art/cast/orc1.png"),
		preload("res://art/cast/orc2.png"),
		preload("res://art/cast/orc3.png")]],
	"Cinder":[0.65,true,96,60,[
		preload("res://art/cast/skull0.png")]],
	"Boiler":[3.5,false,100,57,[
		preload("res://art/cast/blood0.png"),
		preload("res://art/cast/blood1.png"),
		preload("res://art/cast/blood2.png"),
		preload("res://art/cast/blood3.png")]],
	"Ash Warden":[1.55,true,80,160,[
		preload("res://art/cast/beast0.png"),
		preload("res://art/cast/beast1.png")]],
	"Mirror Dancer":[1.23,false,96,76,[
		preload("res://art/cast/wolf0.png"),
		preload("res://art/cast/wolf1.png"),
		preload("res://art/cast/wolf2.png")]],
	"Prism":[2,false,48,24,[
		preload("res://art/cast/eye0.png")]],
	"Glass Knight":[2.8,false,100,60,[
		preload("res://art/cast/soldier0.png"),
		preload("res://art/cast/soldier1.png"),
		preload("res://art/cast/soldier2.png"),
		preload("res://art/cast/soldier3.png")]],
	"Glass Regent":[2.3,false,128,96,[
		preload("res://art/cast/knight0.png"),
		preload("res://art/cast/knight1.png"),
		preload("res://art/cast/knight2.png"),
		preload("res://art/cast/knight3.png")]],
	"Foreman":[4.5,false,100,59,[
		preload("res://art/cast/imp0.png"),
		preload("res://art/cast/imp1.png"),
		preload("res://art/cast/imp2.png"),
		preload("res://art/cast/imp3.png")]]
}

const LOCAL="res://art/local_trial/emotion/"
const SKINS={
	"Hawker":["skeleton",1.25,150,101],
	"Lantern":["eye",1.55,150,75],
	"Porter":["goblin",1.7,150,99],
	"Kite":["bat",1.2,87,44],
	"Boiler":["mushroom",1.9,150,98],
	"Glass Regent":["necromancer",2.0,160,115]
}
const NECRO_ROWS=[[17,8],[34,13],[68,17],[85,5]]
static var skins={}

static func costume(name):
	if name not in SKINS:return CAST[name]
	if name not in skins:
		var data=SKINS[name]
		var strips=[]
		var single=name=="Glass Regent"
		for i in (1 if single else 4):
			var path=LOCAL+data[0]+("" if single else str(i))+".png"
			if not ResourceLoader.exists(path):
				skins[name]=CAST[name]
				return CAST[name]
			strips.append(load(path))
		skins[name]=[data[1],single,data[2],data[3],strips]
	return skins[name]

static func minotaur(m,clock):
	var tex=preload("res://scripts/night_art.gd").asset("minotaur")
	if not tex:return false
	var a=m.a
	if not a.texture is AtlasTexture or a.texture.atlas!=tex:
		var atlas=AtlasTexture.new()
		atlas.atlas=tex
		atlas.region=Rect2(0,0,864,960)
		a.texture=atlas
		a.hframes=9
		a.vframes=10
		a.scale=Vector2.ONE*2.25
		a.offset.y=(288-m.ground_y)/2.25-16
	a.flip_h=m.dir<0
	var row=5 if m.pattern=="axe" else 3
	var frame=int(clock*8)%5
	if m.state==1:frame=row*9+clampi(int(2*(1-m.wait/m.wind)),0,1)
	elif m.state==2:
		if m.pattern=="rush":frame=9+int(clock*18)%8
		else:frame=row*9+2+clampi(int((0.2-m.wait)*20),0,3)
	elif m.state==3:frame=8*9+int(clock*7)%3
	a.frame=frame
	return true

static func animate(m,clock):
	if m.has("invader") and preload("res://scripts/invaders.gd").animate(m,clock):return
	if m.has("mimic"):
		var sheet=preload("res://scripts/night_art.gd").asset("chest_attack" if m.state>0 else "chest_crawl")
		if sheet:
			var side=sheet.get_height()
			m.a.frame=0
			m.a.hframes=1
			m.a.vframes=1
			m.a.offset=Vector2.ZERO
			m.a.scale=Vector2.ONE
			m.a.texture=sheet
			m.a.region_enabled=true
			m.a.region_rect=Rect2(int(clock*9)%int(sheet.get_width()/side)*side,0,side,side)
			m.a.flip_h=m.dir>0
			return
	if m.get("champion",-1)==2 and spectrox(m,clock):return
	if m.has("skin") and creature(m,clock):return
	if m.get("champion",-1)==0 and minotaur(m,clock):return
	var a=m.a
	var name=m.profile[0]
	var spec=costume(name)
	var strips=spec[4]
	var local_skin=not is_same(spec,CAST[name])
	var necro=local_skin and name=="Glass Regent"
	var loose=name in LOOSE_FRAMES and not local_skin
	if m.get("pose",-1)!=m.state:
		m.pose=m.state
		m.started=clock
		var index=0 if loose else m.state
		if strips.size()==2:index=int(m.state==2)
		if index>=strips.size():index=0
		a.texture=strips[index]
		var wide=name=="Choirmaster" and index==1
		var width=192 if wide else spec[2]
		var foot=171 if wide else spec[3]
		a.hframes=int(a.texture.get_width()/width)
		a.vframes=7 if name=="Apprentice" or necro else 1
		var zoom=spec[0]*(1.25 if m.elite and not m.mini else 1.0)
		a.scale=Vector2.ONE*zoom
		var baseline=0 if name in FLYING else 288-m.ground_y
		a.offset.y=a.texture.get_height()*0.5/a.vframes-foot+baseline/zoom
	a.flip_h=(m.dir<0)!=spec[1]
	if loose:
		var fps=14 if m.state==2 else 8
		a.texture=strips[int(clock*fps)%strips.size()]
		return
	var elapsed=clock-m.started
	if necro:
		var frames=NECRO_ROWS[m.state]
		var step=int(elapsed*10)%frames[1]
		if m.state==1:step=mini(int(elapsed*18),frames[1]-1)
		if m.state==2:step=clampi(int((0.2-m.wait)*85),0,frames[1]-1)
		a.frame=frames[0]+step
		return
	if name=="Apprentice":
		var row=APPRENTICE_ROWS[m.state]
		var step=int(elapsed*10)%row[1]
		if m.state==0:step=(step+1)%row[1]
		if m.state==2:step=clampi(int((0.2-m.wait)*15),0,2)
		a.frame=row[0]+step
		return
	if name in ["Running Mask","Piston"]:
		var fps=[10,3,20,0][m.state]
		a.frame=int(elapsed*fps)%a.hframes
		return
	if m.state==2 and strips.size()>1:
		var duration=m.travel if m.pattern in ["rush","feint","sprint","jab"] else 0.2
		a.frame=clampi(int((1.0-m.wait/duration)*a.hframes),0,a.hframes-1)
	else:
		a.frame=int(elapsed*10)%a.hframes

static func portrait(canvas,name,y,center_x):
	var spec=costume(name)
	var tex=spec[4][0]
	var side=(108.0 if name=="Choirmaster" else 96.0)/spec[0]
	var center=Vector2(spec[2]*0.5,spec[3])
	if name not in FLYING:
		center.y-=side*0.46
	# Keep the sample inside the first frame, including short strips.
	var src=Rect2(center-Vector2.ONE*side/2,Vector2.ONE*side)
	var height=48 if name=="Apprentice" else tex.get_height()
	var crop=src.intersection(Rect2(0,0,spec[2],height))
	var top=Vector2(center_x-21,y+4)+(crop.position-src.position)*42/side
	canvas.draw_texture_rect_region(tex,Rect2(top,crop.size*42/side),crop)

static func creature(m,clock):
	var tex=preload("res://scripts/night_art.gd").asset(m.skin)
	if not tex:return false
	var crab=m.skin=="crab"
	var a=m.a
	if a.texture!=tex:
		a.texture=tex
		a.hframes=11 if crab else 13
		a.vframes=3
		a.scale=Vector2.ONE*(1.7 if crab else 1.35)
		a.offset.y=(288-m.ground_y)/a.scale.y-(15 if crab else 24)
	a.flip_h=m.dir>0 and not crab
	var cycle=int(clock*8)
	var idle=cycle%(4 if crab else 6)
	if m.state==1:idle=int(clampf(1-m.wait/m.wind,0,1)*3)+(11 if crab else 13)
	elif m.state==2:idle=22+mini(4,int((0.2-m.wait)*24)) if crab else 15
	elif m.state==3:idle=11 if crab else 26
	a.frame=idle
	return true

static func spectrox(m,clock):
	var tex=preload("res://scripts/night_art.gd").asset("spectrox")
	if not tex:return false
	var a=m.a
	if a.texture!=tex:
		a.texture=tex
		a.hframes=8
		a.vframes=6
		a.scale=Vector2.ONE*0.26
		a.offset.y=(288-m.ground_y)/0.26-210
	a.flip_h=m.dir<0
	a.frame=int(clock*11)%8
	if m.state==1:a.frame=40+clampi(int((1-m.wait/m.wind)*6),0,5)
	elif m.state==2:a.frame=24+int(clock*22)%7
	elif m.state==3:a.frame=8+int(clock*10)%5
	return true
