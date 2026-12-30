extends RefCounted
const Art=preload("res://scripts/night_art.gd")
var drops=[]
var selection=-1

func setup(g):
	for id in ["pickup","treasure","legend"]:
		var path=Art.ROOT+id+".ogg"
		if ResourceLoader.exists(path):g.sounds[id]=load(path)

# Credit on death so a panel transition cannot lose currency or delay a level.
func reward(g,m):
	var shard=g.kills%5==0
	if shard:g.stall.hub.shards+=1
	g.book.purse+=g.relics.income(15 if m.boss else (5 if m.mini else 3))
	for i in (3 if shard else 2):
		if drops.size()>=36:drops.pop_front()
		drops.append([m.a.position-Vector2(0,20),0.0,i])
	if m.boss:g.stall.hub.shards+=3

func step(g,dt):
	if drops.is_empty():return
	var sounded=false
	for d in drops.duplicate():
		d[1]+=dt
		if d[1]>=0.64:
			drops.erase(d)
			sounded=true
	if sounded:g.accent("pickup","swap",-21,1.2)
	g.queue_redraw()

func draw(g):
	for d in drops:
		var t=d[1]
		var id=d[2]
		var a=minf(t/0.32,1)
		var p=d[0]+Vector2([-22,22,0][id]*a,-sin(a*PI)*(34+8*id))
		p=p.lerp(g.hero.position-Vector2(0,26),smoothstep(0.32,0.64,t))
		var tint=Color(["ffca55","56edfe","ec81ff"][id])
		g.draw_circle(p,14,Color(tint,0.22))
		var tex=Art.asset(["gold","orb","moon"][id])
		if tex:g.draw_texture_rect_region(tex,Rect2(p-Vector2.ONE*11,Vector2.ONE*22),Rect2(16*(int(t*18)%8),0,16,16))
		else:g.draw_circle(p,5,tint)

func choose(b,k,i):
	var g=b.g
	var r=g.relics
	if b.panel=="replace":
		if k==KEY_ESCAPE:b.panel="relic"
		elif i>=0 and i<r.owned.size():
			var old=r.owned.pop_at(i)
			if r.take(g,selection):b.panel="route"
			else:r.owned.insert(i,old)
	elif k==KEY_P:
		for id in r.owned:
			if id in r.polished:continue
			r.polished.append(id)
			r.offers.clear()
			g.accent("legend","swap",-12)
			b.panel="route"
			return
	elif k==KEY_S:
		b.purse+=25
		r.offers.clear()
		b.panel="route"
	elif i>=0 and i<r.offers.size():
		if r.owned.size()>=r.LIMIT:
			selection=i
			b.panel="replace"
		elif r.take(g,i):b.panel="route"

func replace_menu(ui,g):
	var r=g.relics
	ui.backdrop("Replace with "+r.ITEMS[r.offers[selection]][1],"CHOOSE ONE TO DISCARD")
	for i in r.owned.size():
		var x=98+148*i
		var id=r.owned[i]
		r.icon(g.hud,id,Vector2(x,158),56)
		ui.center(x-72,220,144,str(i+1)+"   "+r.ITEMS[id][1],11,r.COLORS[r.RANK[id]])
	ui.center(0,305,640,"Esc   Back to rewards")
