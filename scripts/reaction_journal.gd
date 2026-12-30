extends RefCounted

const Paper=preload("res://scripts/paper.gd")
const NOTES=[
	["Apply both marks to one foe.","Burst for 3–5 damage. Frozen targets take more.","Nearby enemies take 2 damage."],
	["Apply both marks to one foe.","Blast nearby foes for 3 damage.","Push them back and strip 2 guard."],
	["Apply both marks to one foe.","Shards seek nearby enemies and apply frost.","The source also takes 2–3 damage."],
	["Apply both marks to one foe.","Pull enemies into a moving firestorm.","Burn them as the vortex travels."],
	["Apply both marks to one foe.","Slow enemies in a 3s snowstorm.","Stay inside for 1.5s to freeze."],
	["Dash with both elements equipped.","Leave an electric double behind.","It detonates after 0.5s and charges foes."],
	["Ignite a poisoned foe or poison a burning one.","Spend poison for up to 6 damage.","Spread poison to two nearby foes."],
	["Apply both marks to one foe.","Add a poison stack and slow the target.","Freezing pauses poison decay."],
	["Let poison tick on a charged target.","Stun and amplify poison for 2s.","Poison hits deal 50% more damage."],
	["Kill a foe carrying direct poison.","A drifting cloud lasts 3s.","It damages and poisons foes each second."],
	["Apply both marks to one foe.","Enter the steam to delay distant attacks.","Foes inside take damage each second."],
	["Apply both marks to one foe.","Ice spreads along the platform.","Strike frozen enemies to shatter them."],
	["Apply both marks to one foe.","Lightning jumps between wet enemies.","A completed chain returns to its source."],
	["Apply both marks to one foe.","Pull enemies in, then launch them.","Strike after landing for extra damage."],
	["Apply both marks to one foe.","A swamp slows enemies for 4s.","Add poison each second they stay."],
	["Apply both marks to one foe.","Replace burn with 3s of black flame.","Damage scales with the target’s max HP."],
	["Kill a burning enemy.","Step into the bloom within 3s for 10 HP.","Restore up to 20 HP per room this way."],
	["Hit a shadowed, chilled foe at 15% HP.","Execute a weakened enemy.","Mini-bosses take +3. Bosses resist."],
	["Let an ice ward absorb a hit.","Freeze nearby foes and deal 2 damage.","Regenerates if room charges remain."],
	["Apply both marks to one foe.","Strike again within 3s to summon an echo.","It repeats half the hit after 0.2s."],
	["Land five direct hits.","Smite the strongest foe for 5 damage.","Strip 2 guard. Mini-bosses come first."],
	["Finish a dash with both elements.","A shade attacks the nearest foe once.","It deals half a combo hit."],
	["Use your third jump, then land.","Gain an extra jump at 80% strength.","Landing releases a 3 damage wave."],
	["Keep both elements for a phase change.","Dark adds 1 damage to weapon hits.","Light grants a ward and restores 10 HP."],
	["Let direct poison deal the killing blow.","Raise a fallen enemy for 6s.","Up to two shades fight beside you."],
	["Apply both marks to one foe.","Pull foes in and store damage for 1.5s.","Return half, up to 6 per foe or 3 on bosses."],
	["Combine holy light with poison stacks.","Spend poison for up to 15 energy.","Three stacks also heal 10 HP outside bosses."],
	["Apply both marks to one foe.","Step inside once to regain 10 HP.","The tide hits every 0.75s for 3s."]
]
var practice=false
var path=""
var known=[]
var cursor=0
var opened=false

func start(dir,r):
	path=dir.path_join("reactions.save")
	if not FileAccess.file_exists(path):return
	var file=FileAccess.open(path,FileAccess.READ)
	if not file:return
	var saved=file.get_var(false)
	if saved is Array:
		for id in r.PAIRS.size():
			if r.PAIRS[id] in saved:known.append(id)
	if not known.is_empty():cursor=known.back()

func discover(r,id):
	if id in known:return false
	known.append(id)
	cursor=id
	if practice:return true
	var saved=[]
	for entry in known:saved.append(r.PAIRS[entry])
	var file=FileAccess.open(path,FileAccess.WRITE)
	if file:file.store_var(saved)
	else:push_warning("Could not save reaction discoveries")
	return true

func handle(key):
	if key==KEY_TAB:
		opened=not opened
	elif opened:
		match key:
			KEY_LEFT,KEY_A:cursor=posmod(cursor-1,NOTES.size())
			KEY_RIGHT,KEY_D:cursor=(cursor+1)%NOTES.size()
			KEY_UP,KEY_W:cursor=posmod(cursor-7,NOTES.size())
			KEY_DOWN,KEY_S:cursor=(cursor+7)%NOTES.size()

func draw(ui,g):
	var b=g.book
	var r=g.reactions
	var a=g.cards
	Paper.page(b,"REACTIONS","NIGHT JOURNAL","%d / %d FOUND"%[known.size(),NOTES.size()])
	for id in NOTES.size():
		var x=46+id%7*79
		var y=64+int(id/7)*38
		var found=id in known
		var selected=id==cursor
		var pair=r.PAIRS[id]
		var linked=r.unlocked(g,id)
		if selected:g.rect(x-2,y-2,77,37,Paper.RED)
		g.rect(x,y,73,33,"302038" if found else ("f4dda9" if selected else "d8bd92"))
		for j in 2:
			var p=Vector2(x+18+j*25,y+16)
			if found:ui.icon(p,0,pair[j],18)
			else:
				g.hud.draw_circle(p,8,Color(Paper.INK))
				g.hud.draw_circle(p,6,Color(a.COLORS[pair[j]]))
		if linked:
			g.rect(x+57,y+6,10,21,Paper.TEAL)
			Paper.text(b,x+58,y+20,"+",11,Paper.IVORY)
		elif not found:Paper.text(b,x+58,y+21,"?",12,Paper.MUTED)
		if selected:
			g.rect(x,y+30,73,3,"ffac50")
			g.rect(x,y,73,2,"ffac50")
	var pair=r.PAIRS[cursor]
	var seen=cursor in known
	var notes=NOTES[cursor]
	var combo=a.ELEMENT[pair[0]]+" + "+a.ELEMENT[pair[1]]
	g.rect(45,219,550,1,Paper.RULE)
	g.rect(46,229,72,72,"24182f")
	if seen:
		var span=0.85
		var elapsed=fposmod(Time.get_ticks_msec()*0.001,span)
		if g.vfx.magic.enabled:
			g.vfx.magic.frame(g.hud,g.vfx.magic.PAIR+cursor,Vector2(82,265),Vector2.ONE*70,elapsed/span)
		else:
			var frames=g.clips[g.fx_ids[r.FX[cursor]]]
			span=frames.get_frame_count("default")/frames.get_animation_speed("default")
			elapsed=fposmod(Time.get_ticks_msec()*0.00065,span)
			ui.preview(r.FX[cursor],Vector2(82,265),70,elapsed)
		for j in 2:
			var p=Vector2(82,265)+Vector2.RIGHT.rotated(elapsed/span*TAU+PI*j)*29
			g.hud.draw_circle(p,2,Color(a.COLORS[pair[j]]))
	else:Paper.text(b,46,275,"?",30,Paper.IVORY,72,HORIZONTAL_ALIGNMENT_CENTER)
	Paper.text(b,130,244,r.NAMES[cursor] if seen else "Undiscovered",14,Paper.RED)
	Paper.text(b,130,265,combo,11,Paper.TEAL)
	var status="+ Equipped" if r.unlocked(g,cursor) else "Not equipped"
	if seen and r.COOLDOWN[cursor]>0:status+="   /   %ds"%r.COOLDOWN[cursor]
	Paper.text(b,130,287,status,10,Paper.MUTED)
	if seen:Paper.text(b,130,303,"%d/3   II   %s"%[mini(3,g.report.fires[cursor]),r.rank_note(cursor)],10,Paper.TEAL)
	g.rect(301,230,1,70,Paper.RULE)
	Paper.text(b,314,243,notes[0],11,Paper.TEAL)
	if seen:
		for line in 2:Paper.text(b,314,266+line*18,notes[line+1],11)
	else:
		Paper.text(b,314,268,"Trigger this pair to reveal its effect.",11)
		Paper.text(b,314,287,"Discoveries carry across runs.",10,Paper.MUTED)
	Paper.keys(b,[["Arrows","Select"],["Tab","Emotions"],["I / Esc","Resume"]])
