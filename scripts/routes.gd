extends RefCounted
# One authored piece is 20 columns of 32 px. Row 9 is the shared street.
# ledges [left, row, length], foes [kind, column], shard [column, row].
const PARTS={
	"moulds":[[[2,7,4],[6,5,5],[13,7,5]],[[0,8],[1,15]],[8,5]],
	"press":[[[1,6,5],[8,7,4],[12,5,6]],[[2,7],[0,14]],[14,5]],
	"forge":[[[3,7,4],[8,5,4],[14,7,4]],[[1,6],[2,13]],[15,7]],
	"arch":[[[5,7,4],[10,5,4],[15,7,3]],[[0,10],[1,16]],[6,7]],
	"arcade":[[[3,6,6],[10,7,3],[14,5,4]],[[0,9],[2,16]],[16,5]],
	"bell":[[[2,7,4],[7,5,5],[14,6,4]],[[1,8],[0,15]],[9,5]],
	"stairs":[[[2,7,4],[6,6,3],[10,5,4],[15,4,4]],[[0,6],[1,14]],[12,5]],
	"bridge":[[[1,6,7],[10,6,7]],[[1,5],[1,13]],[14,6]],
	"eaves":[[[2,5,5],[9,7,3],[13,5,6]],[[1,6],[2,15]],[4,5]],
	"kiln":[[[4,7,4],[12,7,4]],[[2,6],[2,15]],[13,7]],
	"canal":[[[1,7,5],[8,5,4],[13,7,5]],[[2,7],[0,15]],[10,5]],
	"gallery":[[[4,6,12]],[[0,5],[0,14]],[9,6]],
	"crossing":[[[2,6,4],[7,7,4],[13,6,7]],[[0,6],[1,11]],[8,7]],
	"lanes":[[[1,5,4],[6,7,4],[12,6,8]],[[2,5],[0,11]],[7,7]],
	"court":[[[2,7,4],[7,5,6],[15,7,4]],[[2,5],[1,10],[0,16]],[10,5]],
	"shrine":[[[1,6,6],[9,7,3],[14,6,5]],[[0,6],[1,10],[2,16]],[16,6]]
}
const ZONES={
	"market":{"tier":1,"title":"Ghost Market","next":["roofs","canal"],"slots":[["arch","arcade"],["bell","stairs","gallery"],["crossing","lanes"]]},
	"roofs":{"tier":2,"title":"Bell Roofs","next":["court"],"slots":[["stairs","bell"],["bridge","eaves"],["crossing","lanes"]]},
	"canal":{"tier":2,"title":"Ash Canal","next":["court"],"slots":[["canal","kiln"],["gallery","arcade"],["lanes","crossing"]]},
	"court":{"tier":3,"title":"Mirror Court","next":["foundry"],"slots":[["eaves","kiln"],["canal","bridge","stairs"],["court","shrine"]]},
	"foundry":{"tier":4,"title":"Mask Foundry","next":[],"slots":[["moulds","arch"],["press","kiln"],["forge","lanes"]]}
}
const GAP=Rect2i(576,288,96,160)
const BRIDGE=Rect2i(1184,288,160,16)

static func make(run_id:int,zone:String):
	var rng=RandomNumberGenerator.new()
	rng.seed=run_id*101+ZONES.keys().find(zone)
	var world={"ids":[],"ledges":[],"foes":[],"shards":[],"ascent":[]}
	for slot in ZONES[zone].slots:
		var base=20*world.ids.size()
		var key=slot[rng.randi_range(0,slot.size()-1)]
		var data=PARTS[key]
		world.ids.append(key)
		for g in data[0]:world.ledges.append([base+g[0],g[1],g[2]])
		for f in data[1]:
			var x=(base+f[1])*32+16
			if x>=GAP.position.x and x<GAP.end.x:x=GAP.end.x+32
			world.foes.append([f[0],x])
		world.shards.append(Vector2((base+data[2][0])*32+16,data[2][1]*32-24))
	# Ascend from the highest middle ledge in two-tile steps. The extra
	# platforms overlap horizontally so even the slowest mask can climb.
	var anchor=world.ledges.filter(func(p):return p[0]>=20 and p[0]<40)
	anchor.sort_custom(func(a,b):return a[1]<b[1])
	var top=anchor[0]
	var center=top[0]+int(top[2]/2)
	var side=1 if center<30 else -1
	for row in range(top[1]-2,-1,-2):
		world.ascent.append([center-2,row,4])
		world.shards[1]=Vector2(center*32,row*32-24)
		center+=side*3
	world.ledges.append_array(world.ascent)
	# Continue over the lower route towards the next section.
	var peak=world.ascent.back()
	world.ledges.append([peak[0]+(6 if side>0 else -7),peak[1]+2,5])
	# A low bypass across the gap, reachable from either bank.
	var bypass=[17,6,5]
	for ledge in world.ledges.duplicate():
		if ledge[1]==6 and ledge[0]<=22 and ledge[0]+ledge[2]>=17:
			var right=maxi(bypass[0]+bypass[2],ledge[0]+ledge[2])
			bypass[0]=mini(bypass[0],ledge[0])
			bypass[2]=right-bypass[0]
			world.ledges.erase(ledge)
	world.ledges.append(bypass)
	return world
