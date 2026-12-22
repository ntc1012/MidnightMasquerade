extends RefCounted

# Logical rows follow the four card slots, cast flashes, evolved pulses and
# the reaction enum. Each sheet fits within a 4096 px texture limit.
const SHEETS=["cards","casts","pairs"]
const ROWS=[32,16,28]
const CELL=96
const FRAMES=10
const ATTACK=0
const PASSIVE=8
const SKILL=16
const ULTIMATE=24
const CAST=32
const PULSE=40
const PAIR=48
const LIMIT=20
var budget=LIMIT
var sheets=[]
var live=[]
var enabled=false

func setup():
	for i in SHEETS.size():
		var path="res://fx/eteru_"+SHEETS[i]+".png"
		if not ResourceLoader.exists(path):return
		var tex=load(path)
		if not tex is Texture2D or tex.get_size()!=Vector2(CELL*FRAMES,CELL*ROWS[i]):return
		sheets.append(tex)

func switch(on):
	enabled=on and sheets.size()==SHEETS.size()
	live.clear()

func frame(canvas,row,at,size,t,opacity=1.0,dir=1):
	var page=2 if row>=PAIR else (1 if row>=CAST else 0)
	var local=row-[0,CAST,PAIR][page]
	var src=Rect2(clampi(int(t*FRAMES),0,FRAMES-1)*CELL,local*CELL,CELL,CELL)
	var rect=Rect2((at-size/2).round(),Vector2(dir*size.x,size.y))
	canvas.draw_texture_rect_region(sheets[page],rect,src,Color(1,1,1,opacity))

func emit(g,row,at,size,span,opacity=1.0,dir=1):
	if live.size()>=budget:
		var index=live.find_custom(func(c):return c.row<PAIR)
		if index<0 and row<PAIR:return
		live.remove_at(maxi(0,index))
	live.append({"row":row,"at":at,"size":size,"start":g.time,"span":span,"opacity":opacity,"dir":dir})

func tick(clock):
	for i in range(live.size()-1,-1,-1):
		if clock-live[i].start>=live[i].span:live.remove_at(i)

func draw(g):
	for clip in live:
		var t=(g.time-clip.start)/clip.span
		var pos=clip.at
		if absf(pos.x-g.cam.position.x)>560:continue
		if clip.row-PAIR in [g.reactions.FIREWHIRL,g.reactions.MIASMA]:
			for zone in g.reactions.fields.active:
				if zone.id==clip.row-PAIR:pos.x=zone.at.x
		var density=0.65 if live.size()>6 and clip.row<PAIR else 1.0
		frame(g,clip.row,pos,clip.size,t,density*clip.opacity*(1-smoothstep(0.66,1.0,t)),clip.dir)

func passive(g,el,at):
	if not enabled:return false
	var size=Vector2.ONE*84
	if el==2:size=Vector2(60,34)
	if el==3:size=Vector2(96,54)
	emit(g,PASSIVE+el,at,size,0.16 if el==2 else 0.34,0.86,g.face)
	return true

func cast(g,el,ultimate,boosted):
	var center=g.hero.position-Vector2(0,32)
	emit(g,CAST+el,center+Vector2(g.face*25,0),Vector2.ONE*72,0.23,0.9,g.face)
	if ultimate or boosted:
		var extent=174 if ultimate else 106
		emit(g,PULSE+el,center,Vector2.ONE*extent,0.48 if ultimate else 0.32,0.74)

func contact(g,slot,el,at,boosted=false):
	var row=slot*8+el
	if slot==0:
		emit(g,row,at,Vector2.ONE*(72 if boosted else 58),0.17,0.95,g.face)
		return
	var ult=slot==3
	var extent=166 if ult else (121 if boosted else 102)
	var size=Vector2.ONE*extent
	if el in [0,2,5] or (not ult and el in [1,4,7]):
		if ult and el==5:size.x*=0.67
		size.y*=1.24
		at.y-=size.y*0.42-26
	elif ult and el in [6,7]:
		size.x*=1.2
		at.y-=8
	var opacity=0.60 if ult and el in [3,5,6,7] else 0.88
	emit(g,row,at,size,0.62 if ult else 0.36,opacity,g.face)

func reaction(g,id,at,secondary=false):
	var r=g.reactions
	var size=Vector2.ONE*(68 if secondary else 116)
	if id==r.JUDGMENT:
		size=Vector2(130,176)
		at.y-=46
	elif id in [r.SKY,r.PHOENIX,r.ECLIPSE]:at.y-=16
	elif id in [r.NUMB,r.AEGIS]:size*=1.2
	elif id==r.FIREWHIRL:
		size=Vector2(80,128)
		at.y-=17
	emit(g,PAIR+id,at,size,0.22 if secondary else 0.41,0.95,g.face)

# Reuse the field's actual position and lifetime. Keep its gameplay perimeter
# and countdown independent from the animation, including on moving vortices.
func field(g,f):
	var r=g.reactions
	if f.id in [r.STEP,r.GLACIER]:return
	var t=f.age/f.life
	var size=Vector2.ONE*f.radius*2
	var at=f.at
	if f.id in [r.MIASMA,r.BOG]:at.y+=15
	if f.id==r.FIREWHIRL:
		size.y*=1.6
		at.y-=17
	var phase=pingpong(f.age*1.6,1.0)
	if f.id==r.WHIRLPOOL:phase=t
	var opacity=0.75*smoothstep(0.25,0.40,f.age)*(1-smoothstep(0.85,1.0,t))
	if f.id==r.PHOENIX and f.veil:opacity*=0.25
	frame(g,PAIR+f.id,at,size,phase,opacity,f.face)
