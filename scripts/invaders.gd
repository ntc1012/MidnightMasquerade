extends RefCounted
const Art=preload("res://scripts/night_art.gd")
# Keep the stock profile name for art fallback on installations without the local packs.
const PROFILES={
	"nightborne":["NightBorne","feint",180,92,0.54,"Parry the feint. Jump its return sweep."],
	"hunter":["Aislynn","twin",316,65,0.75,"Sidestep the paired shots and watch for a piercer."],
	"stone":["Golem","slam",122,38,0.92,"Slam breaks props and drops the bridge."],
	"puppet":["Undead Executioner","summon",300,60,0.91,"Kill the thrall before the axe lands."],
	"bringer":["Bringer of Death","hex",340,76,0.82,"Dodge the hex. Parry the scythe dash."]}
const SEQUENCES={
	"nightborne":["feint","hook","sprint"],"hunter":["twin","ray","twin","fan"],
	"stone":["slam","hammer"],"puppet":["summon","axe","fan"],"bringer":["hex","rush","hook","ray"]}
static func recruit(g,m):
	var room=g.book.node()
	var id=""
	if m.mini and room.has("rival"):id=room.rival
	elif room.kind=="elite" and g.mobs.size()==1:id="nightborne" if g.book.depth==1 else "hunter"
	elif room.kind=="arena" and g.mobs.size()==1:id=["hunter","nightborne","stone"][g.book.passage.wave-1]
	if id=="":return
	m.invader=id
	m.erase("skin")
	m.erase("pose")
	m.title=PROFILES[id][0]
	var fallback=m.profile[0]
	m.profile=PROFILES[id].duplicate()
	m.profile[0]=fallback
	m.ground_y=240 if m.mini else 256
	m.a.position.y=m.ground_y
	if id=="stone":
		m.cap+=3
		m.guard=m.cap
		m.hp+=10
	if id=="bringer":m.hp=88
	m.maxhp=m.hp
	m.a.self_modulate=Color(1.5,1.48,1.45)
	m.tint=Color.WHITE
	m.a.modulate=m.tint
	g.enemies.Cast.animate(m,g.time)

static func action(m):
	var moves=SEQUENCES[m.invader]
	if m.invader=="bringer" and m.hp*2<=m.maxhp:moves=["rush","hex","fan","rush","bell"]
	return moves[m.beat%moves.size()]

static func break_ground(g,m):
	var paths=g.arena.paths
	if is_instance_valid(paths.platform) and paths.collapse<0:paths.collapse=0
	g.arena.props.touch(g,0,m.zones[0].get_center(),130)
	g.shake=maxf(g.shake,4.0)

static func animate(m,t):
	var id=m.invader
	var a=m.a
	var tick=int(t*8)
	var attack=m.state in [1,2]
	var wind=clampf(1-m.wait/maxf(0.01,m.get("wind",1)),0,1) if m.state==1 else 1.0
	var size=Vector2(32,32)
	var foot=16
	var pivot=0
	var zoom=2.0
	var left=false
	var frame=0
	match id:
		"nightborne":
			size=Vector2(80,80)
			foot=24
			frame=46+int(wind*10) if attack else (69+tick%5 if m.state==3 else 23+tick%6)
		"hunter":
			frame=int(wind*10) if attack else 0
			zoom=2.8
		"stone":
			if attack:
				id="stone_attack"
				frame=int(wind*8)
			else:
				if m.state==0:id="stone_run"
				frame=tick%6
			zoom=2.45
		"bringer":
			size=Vector2(140,93)
			pivot=35
			foot=45
			left=true
			zoom=1.85
			frame=16+int(wind*9) if attack else 8+tick%8
		"puppet":
			size=Vector2(100,100)
			foot=33
			zoom=1.6
			if attack:
				var casting=m.pattern=="summon"
				id="puppet_cast" if casting else "puppet_hit"
				frame=int(wind*(4 if casting else 14))
			else:frame=tick%4
	var tex=Art.asset(id)
	if not tex:return false
	if a.texture!=tex:
		a.frame=0
		a.region_enabled=false
		a.texture=tex
		a.hframes=int(tex.get_width()/size.x)
		a.vframes=int(tex.get_height()/size.y)
		a.scale=Vector2.ONE*zoom
	a.flip_h=(m.dir>0)==left
	a.offset=Vector2(pivot if a.flip_h else -pivot,(288-m.ground_y)/zoom-foot)
	a.frame=frame
	return true
