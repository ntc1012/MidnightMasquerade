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
	"market":{"tier":1,"title":"Ghost Market","pool":["arch","arcade","gallery","crossing"]},
	"roofs":{"tier":2,"title":"Bell Roofs","pool":["bell","stairs","bridge","eaves"]},
	"canal":{"tier":2,"title":"Ash Canal","pool":["kiln","canal","lanes"]},
	"court":{"tier":3,"title":"Mirror Court","pool":["court","shrine","gallery"]},
	"foundry":{"tier":4,"title":"The Foundry","pool":["moulds","press","forge"]}}
const GAP=Rect2i(576,288,96,160)
const STOPS=[["market"],["market","roofs"],["roofs","canal"],["roofs","canal"],["canal","court"],["court","foundry"],["court","foundry"],["foundry","court"],["market","court"],["canal","foundry"],["roofs","market"],["market"]]

# Each node stores indices into the next layer. The middle of a fork can
# lead to a different pair of exits depending on the approach.
static func graph(seed_id):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_id
	var layers=[]
	for i in STOPS.size():
		var layer=[]
		var kinds=["coin","xp","hunt"]
		if i in [1,6]:kinds[2]="elite"
		if i==4:kinds[2]="treasure"
		if i in [2,5]:kinds[2]="shop"
		if i in [3,7]:kinds=["mini","mini"]
		if i==0:kinds=["hunt"]
		if i>=8:kinds=[["smith","curse"],["arena","mimic"],["rest","altar"],["boss"]][i-8]
		var offset=rng.randi_range(0,STOPS[i].size()-1)
		for j in kinds.size():
			var z=STOPS[i][(j+offset)%STOPS[i].size()]
			var pool=ZONES[z].pool
			if i>0:
				var fresh=pool.filter(func(id):return not layers.back().any(func(prev):return prev.part==id))
				if not fresh.is_empty():pool=fresh
			var part=pool[rng.randi_range(0,pool.size()-1)]
			var reward=kinds[j]
			if reward=="mini":reward="coin" if j==0 else "xp"
			layer.append({"act":1+int(i/4),"zone":z,"part":part,"kind":kinds[j],"reward":reward,"next":[]})
		layers.append(layer)
	for i in layers.size()-1:
		for j in layers[i].size():
			var links=layers[i][j].next
			for k in layers[i+1].size():links.append(k)
			if links.size()==3 and i>0 and j==1:links.remove_at(rng.randi_range(0,1))
	# Separate stream keeps room geometry stable for existing seeds.
	var event_rng=RandomNumberGenerator.new()
	event_rng.seed=seed_id*191
	var pool=[0,1,2,3,4,5]
	for depth in [2,4,6]:
		var room=layers[depth][0]
		room.kind="event"
		room.reward="event"
		room.event=pool.pop_at(event_rng.randi_range(0,pool.size()-1))
		for previous in layers[depth-1]:
			if 0 not in previous.next:previous.next.push_front(0)
	layers[3][1].rival="puppet"
	layers[7][1].rival="bringer"
	layers[1][0].trial="flawless"
	layers[5][0].trial="survive"
	return layers

static func room(part):
	var data=PARTS[part]
	var world={"ids":[part],"ledges":[],"foes":[],"shards":[]}
	for block in data[0]:world.ledges.append([block[0]+2,block[1],block[2]])
	for f in data[1]:
		var x=(2+f[1])*32+16
		if x>=GAP.position.x and x<GAP.end.x:x=GAP.end.x+32
		world.foes.append([f[0],x])
	world.shards.append(Vector2((2+data[2][0])*32+16,data[2][1]*32-24))
	return world

# Entry geometry and its hazard stay together. Suffixes always have a
# continuous low road and a handcrafted high route, so no key is mandatory.
static func extend(world,room,depth,seed_id):
	var kind=room.kind
	var count=0
	if depth>0 and not room.has("trial"):
		match kind:
			"coin":count=1
			"xp":count=3 if depth==6 else 1
			"elite":count=2
			"hunt","vault":count=3
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_id*211+depth*17+PARTS.keys().find(room.part)
	for i in count:
		var pool=PARTS.keys().filter(func(id):return id not in world.ids)
		var part=pool[rng.randi_range(0,pool.size()-1)]
		world.ids.append(part)
		var base=25+i*20
		for block in PARTS[part][0]:
			world.ledges.append([base+block[0],block[1],block[2]])
		if i+1<count:world.ledges.append([base+18,5,3])
	var columns=25+count*20
	if kind in ["mini","boss"]:columns=33
	if kind in ["arena","curse"]:columns=40
	if count>0:
		for i in range(1,world.foes.size()):
			world.foes[i][1]=roundi(320+(columns*32-512)*float(i)/(world.foes.size()-1))
	if count==3:
		var high=columns-10 if kind=="vault" else 45
		for j in 15:
			world.ledges.append([high+(3 if j%2 else -2),7-2*j,4])
		world.shards=[Vector2(high*32,-21*32-24)]
		if kind=="vault":
			world.shards.push_front(Vector2((high+5)*32,-7*32-24))
			world.shards.push_front(Vector2(174,194))
	if count>0 and kind!="vault":
		for j in count:
			world.get_or_add("loot",[]).append(Vector2((25+j*20+9)*32,261))
	world.columns=columns
	return columns*32
