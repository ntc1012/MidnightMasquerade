extends RefCounted
var sounds={}
var players=[]
var next=0
var rain
var hush=0.0
var kick=0.0
var center=320.0
var factor=1.0
var particles=[]
var stride=0
var second=0
var shake=true
var flash=true
var muted=false
var light=0.0
var rng=RandomNumberGenerator.new()

# Original, nonmusical PCM effects. No disk imports or external samples.
func sound(id,duration):
	var wav=AudioStreamWAV.new()
	wav.mix_rate=22050
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	var count=int(wav.mix_rate*duration)
	data.resize(count*2)
	var low=0.0
	var wind=0.0
	for i in count:
		var t=i/22050.0
		var u=t/duration
		var n=rng.randf_range(-1,1)
		low=lerpf(low,n,.26)
		wind=lerpf(wind,low,.009)
		var sample=0.0
		match id:
			"rain":sample=.16*low+wind*(.75+.4*sin(TAU*u))+.04*n
			"swing","dash","jump":sample=(low*1.3+sin(t*(1950-940*u))*.12)*sin(PI*u)
			"impact","hurt","land":sample=(.55*sin((950-570*u)*t)+low+.27*n)*exp(-6*u)
			"step":sample=(low+.32*sin(t*1150)+n*.11)*exp(-9*u)+low*.3*sin(u*PI)
			"perfect","parry":sample=(.32*sin(t*7511)+.21*sin(t*12043)+.2*sin(t*18597)+n*.12)*exp(-5*u)
			"printer":sample=(sin(t*(3710+u*440))*.35+n*.24)*maxf(0,sin(t*86))
			"bolt":sample=(n-low)*.4*sin(PI*u)
			"tick":sample=(sin(19120*t)*.2+n*.2)*exp(-8*u)
			"speaker":sample=(sin(t*2720)*.2+low*.7)*sin(PI*u)*(.6+.4*sin(55*t))
			_:sample=(sin(t*(3300+1200*u))*.28+low*.24)*sin(PI*u)
		data.encode_s16(i*2,int(clampf(sample,-1,1)*28000))
	wav.data=data
	if id=="rain":
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wav.loop_end=count
	return wav

func setup(node):
	var lengths={"rain":3.0,"swing":.18,"dash":.23,"jump":.12,"land":.13,"impact":.17,"hurt":.24,"step":.11,"perfect":.52,"parry":.32,"printer":.42,"warn":.26,"bolt":.12,"tick":.07,"speaker":.7}
	for id in lengths:sounds[id]=sound(id,lengths[id])
	for i in 10:
		var p=AudioStreamPlayer.new()
		node.add_child(p)
		players.append(p)
	rain=AudioStreamPlayer.new()
	node.add_child(rain)
	rain.stream=sounds.rain
	rain.volume_db=-14
	rain.play()

func play(id,pitch=1.0):
	if muted or (hush>0 and id!="perfect"):return
	var p=players[next]
	next=(next+1)%players.size()
	p.stream=sounds[id]
	p.pitch_scale=pitch
	p.volume_db=-16 if id in ["step","tick","speaker"] else -8
	p.play()

func tick(c,dt):
	var m=c.m
	var f=c.fight
	hush-=dt
	light-=dt
	rain.pitch_scale=.78 if f.emotion.kind==2 else (1.15 if f.emotion.kind==1 else 1.0)
	rain.volume_db=-80 if muted or hush>0 else -14
	var target=1.065 if c.office.crowd.size()<3 else 1.0
	factor=lerpf(factor,target,dt*3)
	var d=m.x-center
	if absf(d)>42:center+=sign(d)*(absf(d)-42)*dt*5
	var aim=clampf((center-320)*.17+m.facing*9,-19,19)*(factor-1)/.065
	if absf(kick)>.05:kick*=.92
	else:kick=0
	c.scale=Vector2.ONE*factor
	c.position=(Vector2(320,180)*(1-factor)+Vector2(-aim+(kick if shake else 0),0)).round()
	if int(c.office.time)!=second:
		second=int(c.office.time)
		play("speaker" if second%16==12 else "tick")
	if m.running and int(m.beat*2)!=stride:
		stride=int(m.beat*2)
		play("step")
	for event in f.events:
		if event=="perfect":
			hush=.18
			for player in players:player.stop()
		play(event,{1:1.16,2:1.36,3:.91,4:.68,10:1.09,11:1.56}.get(m.attack,1.0) if event=="swing" else 1.0)
		if event in ["impact","hurt","perfect","land","dash","parry"]:
			var dir=-m.facing if event=="hurt" else m.facing
			kick=dir*(4 if event=="perfect" or m.attack==4 else 2)
			if event=="hurt":light=.12
			var origin=Vector2(m.x,261-f.height(m))
			if event=="impact":origin+=m.pose.tip*Vector2(m.facing,1)
			elif event not in ["land","dash"]:origin.y-=24
			for i in 12:
				particles.append([origin,Vector2(rng.randf_range(-63,100)*dir,rng.randf_range(-115,0)),rng.randf_range(.1,.37)])
	f.events.clear()
	for i in range(particles.size()-1,-1,-1):
		var a=particles[i]
		a[0]+=a[1]*dt
		a[1].y+=380*dt
		a[2]-=dt
		if a[2]<=0:particles.remove_at(i)

func draw(c):
	for a in particles:
		c.draw_line(a[0],a[0]+a[1]*.048,Color("ffffff",minf(1,a[2]*5)),1.6)
