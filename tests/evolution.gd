extends SceneTree

func _initialize():run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var g=current_scene
	var a=g.cards
	var rng=RandomNumberGenerator.new()
	var seen={}
	for seed_id in 1000:
		rng.seed=seed_id
		a.slots=[-1,-1,-1,-1]
		for pick in 6:
			var options=a.deal(rng)
			assert(options.size()==3)
			var fields=[]
			var elements=[]
			var paired=[]
			for choice in options:
				var slot=choice[0]
				var el=choice[1]
				assert(slot not in fields and el not in elements and a.slots[slot]!=el)
				fields.append(slot)
				elements.append(el)
				seen[slot*8+el]=true
				if not a.links(choice).is_empty():paired=choice
			if -1 in a.slots:assert(a.slots[options[0][0]]==-1)
			if pick==1:assert(not paired.is_empty())
			a.equip(paired if pick==1 else options[rng.randi_range(0,2)])
			if pick==1:assert(a.evolved(paired[0]))
	assert(seen.size()==32)
	print("PASS all 32 cards, guaranteed second pick evolution across 1000 seeds")
	g.book.handle(KEY_1)
	a.slots=[5,5,7,7]
	a.room_start()
	assert(a.shields==2 and a.evolved(0) and a.evolved(2))
	g.inv=0
	var hp=g.hp
	g.damage()
	assert(a.shields==1 and g.hp==hp)
	a.equip([0,6])
	assert(not a.evolved(1) and a.shields==0 and a.evolved(3))
	a.equip([1,6])
	a.equip([2,6])
	a.equip([3,6])
	assert(a.evolved(3) and a.deal(rng).size()==3)
	print("PASS two pairs, guard consumption, downgrade and full set")
	var target=g.mobs[0]
	target.a.position=g.hero.position
	target.hp=1
	var guard=target.guard
	var purse=g.book.purse
	g.reactions.direct(g,target,0)
	assert(target.venom==2)
	a.perfect(g)
	assert(target.venom==4)
	g.reactions.tick(g,0.25)
	assert(target.hp==1)
	g.reactions.tick(g,0.25)
	g.reactions.tick(g,0.5)
	assert(target.guard==guard and g.kills==1 and g.book.purse==purse+3 and g.book.xp==10)
	print("PASS poison refresh, bypass guard and single reward")
	quit()
