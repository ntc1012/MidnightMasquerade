extends RefCounted

const NAMES=["Fury","Elation","Resolve"]
const TONES=["ff654b","58edda","c09aff"]
const HINTS=["A second wound stirs the embers.","Slip through another strike.","One more guard is about to crack."]
const SIGNS=["Blood warms the silk.","A close call feels like flight.","Broken shields echo in the dark."]
const TRIGGERS=["Take two hits in 8 seconds","Perfect dodge twice in 8 seconds","Break two guards in 8 seconds"]
const DEAL=["+2 melee damage   /   Take double damage","Faster attacks   /   Slower dash recovery","Half skill cooldown   /   Move 22% slower"]
var active=-1
var remaining=0.0
var windows=[0.0,0.0,0.0]
var known=[]
var banner=0.0
var full=false
var path=""

func start():
	var dir=OS.get_environment("MM_TEST_DIR")
	if dir=="":dir="user://" if DisplayServer.get_name()!="headless" and not "test" in OS.get_cmdline_user_args() else "user://test_journal"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	path=dir.path_join("discoveries14.save")
	if FileAccess.file_exists(path):
		var file=FileAccess.open(path,FileAccess.READ)
		if file:
			var data=file.get_var(false)
			if data is Array:known=data

func event(g,id):
	if active>=0 or g.ended:return
	if windows[id]<=0:
		windows[id]=8.0
		return
	active=id
	remaining=9.0
	windows.fill(0.0)
	full=id not in known
	banner=1.35 if full else 0.85
	if full and not g.training.active:
		known.append(id)
		var file=FileAccess.open(path,FileAccess.WRITE)
		if file:file.store_var(known)
		else:push_warning("Could not save discoveries")
	g.play("swap",-8,0.85+id*0.18)
	g.actor.self_modulate=Color(TONES[id]).lightened(0.28)

func tick(g,dt):
	for i in 3:windows[i]=maxf(0,windows[i]-dt)
	if active<0:return
	remaining-=dt
	if remaining<=0:
		active=-1
		g.actor.self_modulate=Color.WHITE

func tone():
	return TONES[active] if active>=0 else "ffd18a"

func costume(c,g):
	if active<0:return
	var tint=Color(tone())
	var p=g.hero.position-Vector2(0,43)
	var d=g.face
	var wave=sin(g.time*8.0)*4
	c.draw_line(p+Vector2(-10,0),p+Vector2(10,0),tint,5)
	match active:
		0:
			for j in 2:
				var end=p+Vector2(-d*(42+j*11),wave+9*j)
				c.draw_colored_polygon(PackedVector2Array([p,p+Vector2(-19*d,-7),end,p+Vector2(-13*d,6)]),tint.darkened(0.2*j))
		1:
			for side in [-1,1]:
				for j in 3:
					c.draw_line(p+Vector2(side*11,6+j*4),p+Vector2(side*(29-j*4),wave-13+j*9),tint,3)
		2:
			for side in [-1,1]:
				var start=p+Vector2(side*13,0)
				c.draw_colored_polygon(PackedVector2Array([start+Vector2(-7,0),start+Vector2(side*8,-12),start+Vector2(7,0),start+Vector2(0,14)]),tint)
