extends SceneTree
const Routes=preload("res://scripts/routes.gd")
func _initialize():run.call_deferred()
func run():
	var minimum=1000
	var maximum=0
	for seed_id in 1000:
		var graph=Routes.graph(seed_id)
		for d in range(10,-1,-1):
			for node in graph[d]:
				var xp=0
				if node.kind=="treasure":xp=20
				elif node.kind=="mimic":xp=10
				elif node.kind=="arena":xp=60
				elif node.kind not in ["shop","rest","altar","smith","curse"]:
					xp=10*Routes.PARTS[node.part][1].size()
					if node.kind=="mini":xp+=20
					if node.reward=="xp":xp+=8
				var low=999
				var high=0
				for i in node.next:
					low=mini(low,graph[d+1][i].get("low",0))
					high=maxi(high,graph[d+1][i].get("high",0))
				node.low=xp+low
				node.high=xp+high+(50 if node.kind=="curse" else 0)
		minimum=mini(minimum,graph[0][0].low)
		maximum=maxi(maximum,graph[0][0].high)
	assert(minimum>=150 and maximum<450)
	print("PASS 1000 seeds, all paths award 4-8 levels before boss, XP range ",minimum," to ",maximum)
	quit()
