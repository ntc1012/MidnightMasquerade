extends RefCounted
const Art=preload("res://scripts/night_art.gd")
const LAYOUTS={
	"market":[[[2,6,4],[7,4,4],[12,7,5],[19,5,3]],[[3,7,5],[9,6,3],[13,4,4],[20,7,3]]],
	"roofs":[[[2,6,4],[7,4,3],[11,6,3],[16,3,4],[21,6,3]],[[3,5,4],[8,7,3],[11,4,5],[16,6,3],[20,4,4]]],
	"canal":[[[3,7,3],[7,5,4],[13,5,4],[18,7,4]],[[2,6,5],[9,4,3],[14,7,3],[19,5,4]]],
	"court":[[[3,7,5],[8,4,4],[13,6,4],[19,4,4]],[[2,5,3],[6,7,4],[13,7,4],[18,5,5]]],
	"foundry":[[[2,7,4],[7,5,5],[14,4,4],[19,7,4]],[[3,5,4],[8,7,3],[12,5,4],[18,6,5]]]}
var platform
var clock=0.0
var collapse=-1.0
var moving=false
var trial=""
var unhurt=true
var door=false
var stock=[]
var wave=0

func reset(room):
	if is_instance_valid(platform):platform.queue_free()
	platform=null
	trial=room.get("trial","")
	unhurt=true
	door=false
	wave=0
	clock=0
	collapse=-1
	stock.clear()

func build(g,form):
	if form==0:return
	g.layout.ledges=LAYOUTS[g.zone][form-1].duplicate(true)
	moving=form==1
	platform=AnimatableBody2D.new()
	platform.position=Vector2(624,258)
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=Vector2(78,9)
	shape.one_way_collision=true
	shape.position.y=4.5
	platform.add_child(shape)
	g.add_child(platform)

func step(g,dt):
	clock+=dt
	if is_instance_valid(platform):
		if moving:platform.position.x=624+sin(clock*1.8)*53
		elif collapse<0:
			if absf(g.hero.position.x-624)<46 and absf(g.hero.position.y-258)<3 and g.hero.is_on_floor():collapse=0
		else:
			collapse+=dt
			if collapse>=2.4:collapse=-1
			platform.get_child(0).set_deferred("disabled",collapse>=0.58)
	if trial!="survive" or g.book.cleared:return
	if clock>=10:
		for m in g.mobs:m.a.queue_free()
		g.mobs.clear()
		g.bolts.clear()
		g.book.cleared=true
		g.book.purse+=12
		g.book.gain(10*g.layout.foes.size())
		if g.book.pending==0:g.book.finish_room()
		return
	if clock>0.9+wave*1.1:
		if wave%2==1 and g.mobs.size()<2:g.spawn_enemy(wave%3,110 if g.hero.position.x>400 else 524)
		var side=1 if wave%2==0 else -1
		g.bolts.append([Vector2(400-385*side,266 if wave%3 else 207),Vector2(side*202,0),4.0])
		wave+=1

func draw(g):
	if not is_instance_valid(platform) or collapse>=0.58:return
	var pos=platform.position.round()-Vector2(39,0)
	var tone=Color("74f4ff" if moving else ("ff483d" if collapse>=0 else "ffb266"))
	g.draw_rect(Rect2(pos,Vector2(78,11)),Color("33243e"))
	g.draw_rect(Rect2(pos,Vector2(78,2)),tone)
	for i in 6:
		var start=pos+Vector2(i*12+3,9)
		g.draw_line(start,start+Vector2(7,-5),tone,2)
	if collapse>=0:g.draw_rect(Rect2(pos-Vector2(0,4),Vector2(78*(1-collapse/0.58),2)),tone)

func buy(g,k):
	if k in [KEY_ENTER,KEY_ESCAPE,KEY_G]:
		g.book.panel="route"
		return
	var i=k-KEY_1
	if i<0 or i>2 or i in stock:return
	var cost=[6,9,14][i]
	if g.book.purse<cost:return
	g.book.purse-=cost
	stock.append(i)
	match i:
		0:g.cards.reserve+=1
		1:g.cards.gain(100)
		2:g.book.magic+=2
	g.play("swap")

func shop(ui,g):
	ui.backdrop("Gipsy's hidden stall","BEHIND THE POT   /   %d COINS"%g.book.purse)
	var tex=Art.asset("trader")
	if tex:g.hud.draw_texture_rect_region(tex,Rect2(62,72,160,160),Rect2(int(Time.get_ticks_msec()/150)%10*80,0,80,80))
	else:g.relics.icon(g.hud,-1,Vector2(143,172),90)
	for i in 3:
		var y=103+i*53
		g.rect(248,y,336,43,"241c37")
		ui.text(262,y+27,"%d   %s"%[i+1,["+1 ward","Fill ultimate","+2 spell power"][i]],13)
		ui.text(478,y+27,"SOLD" if i in stock else "%d coins"%[6,9,14][i],12,ui.GOLD)
	ui.center(0,317,640,"1 / 2 / 3   Buy once     ·     Enter   Return to the passages",12,ui.JADE)
