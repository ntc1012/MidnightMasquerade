extends RefCounted

const Art=preload("res://scripts/night_art.gd")
const DESK=preload("res://art/paper/desk.png")
const PAGE=preload("res://art/paper/page.png")
const RIBBON=preload("res://art/paper/ribbon.png")
const SEAL=preload("res://art/paper/seal.png")
const SLIP=preload("res://art/paper/slip.png")
const CARD=preload("res://art/paper/card.png")
const INK="332332"
const MUTED="674d48"
const RED="862b3d"
const TEAL="105458"
const IVORY="fff1ce"
const RULE="b69873"
const RARITY=["524557",TEAL,"904310"]

static func image_at(b,tex,x,y,w,h,tint="ffffff"):
	b.g.hud.draw_texture_rect(tex,Rect2(x,y,w,h),false,Color(tint))

static func text(b,x,y,value,size=11,color=INK,width=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
	b.g.hud.draw_string(Art.font(size),Vector2(x,y),value,align,width,size,Color(color))

static func page(b,title,context,status):
	image_at(b,DESK,0,0,640,360,"765575")
	image_at(b,PAGE,-18,-18,676,354)
	image_at(b,RIBBON,20,1,244,68,"9d3454")
	text(b,48,38,title,15,IVORY,188,HORIZONTAL_ALIGNMENT_CENTER)
	text(b,266,42,context,11,MUTED)
	text(b,422,42,status,12,TEAL,169,HORIZONTAL_ALIGNMENT_RIGHT)
	b.box(43,55,554,1,RULE)

static func keys(b,actions):
	var font=Art.font(11)
	var widths=[]
	var total=0
	for action in actions:
		var cap=ceili(font.get_string_size(action[0],0,-1,11).x)+14
		widths.append(cap)
		total+=cap+6+ceili(font.get_string_size(action[1],0,-1,11).x)+18
	var x=roundi((658-total)*0.5)
	for i in actions.size():
		var w=widths[i]
		b.box(x,329,w,19,"e7cea1")
		text(b,x,343,actions[i][0],11,INK,w,HORIZONTAL_ALIGNMENT_CENTER)
		text(b,x+w+6,343,actions[i][1],11,IVORY)
		x+=w+24+ceili(font.get_string_size(actions[i][1],0,-1,11).x)
