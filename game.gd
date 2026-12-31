extends "res://stage.gd"
const Combat=preload("res://player/combat.gd")
var fight=Combat.new()
var office=preload("res://office.gd").new()
var tower=preload("res://tower.gd").new()
var lab=false
var feed=preload("res://feedback.gd").new()

func _ready():
	super()
	get_tree().auto_accept_quit=false
	feed.setup(self)
	capture=OS.get_cmdline_user_args().has("proof")
	demo=false
	m.x=155
	office.populate([0,1,2])

func _unhandled_key_input(e):
	if not e.pressed or e.echo:return
	if e.keycode==KEY_ESCAPE:
		shutdown()
		return
	if e.keycode==KEY_F1:
		lab=not lab
		transform=Transform2D.IDENTITY
		reset()
		fight=Combat.new()
		return
	if lab:
		super(e)
		return
	match e.keycode:
		KEY_M:
			feed.muted=not feed.muted
			feed.rain.volume_db=-80 if feed.muted else -14
		KEY_F2:feed.shake=not feed.shake
		KEY_F3:feed.flash=not feed.flash
		KEY_R:get_tree().reload_current_scene()
		KEY_ESCAPE:get_tree().quit()
		KEY_SPACE:paused=not paused
		KEY_J:
			if not paused:fight.strike(m)
		KEY_W:
			if not paused:fight.jump(m)
		KEY_SHIFT,KEY_K:
			if not paused:m.action(6 if e.keycode==KEY_SHIFT else 7)

func tick():
	if lab:
		super()
		return
	var axis=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	if not fight.update(m,1.0/240,axis):return
	if fight.hp>0:office.update(m,fight,1.0/240)
	feed.tick(self,1.0/240)

func _draw():
	if lab:
		super()
		return
	tower.paint(self,office.time,m.x-320)
	draw_set_transform(Vector2(m.x,FLOOR_Y+2),0,Vector2(m.facing,-.48))
	actor()
	draw_set_transform(Vector2.ZERO)
	rect(self,-60,262,780,57,"8099aaad")
	for i in 6:rect(self,m.x-44,266+i*4,88,1,"c0d3dc82")
	office.paint(self,feed.flash)
	draw_set_transform(Vector2(m.x,FLOOR_Y-fight.height(m)),0,Vector2(m.facing,1))
	actor()
	if feed.light>0 and feed.flash:
		draw_line(m.pose.hip,m.pose.neck,Color.WHITE,7)
		draw_circle(m.pose.head,4,Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	feed.draw(self)
	draw_set_transform_matrix(transform.affine_inverse())
	hud()

func hud():
	rect(self,0,0,640,42,"122431")
	label(18,17,"PHONG     %d / 100"%fight.hp,12,Color.WHITE)
	rect(self,18,24,200,6,"405266")
	rect(self,18,24,(fight.hp+fight.rally)*2,6,"d89248")
	rect(self,18,24,fight.hp*2,6,"e5f4f5")
	if fight.notice_time>0:label(255,28,fight.notice,12,Color.WHITE)
	label(472,25,"17:59     F1  Phòng thử",12,Color.WHITE)
	if paused:label(265,140,"TẠM DỪNG",18)

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:shutdown()

func shutdown():
	set_process(false)
	set_process_unhandled_key_input(false)
	silence()
	await get_tree().create_timer(.16).timeout
	get_tree().quit()

func _exit_tree():
	silence()

func silence():
	if feed.rain:feed.rain.stop()
	for player in feed.players:player.stop()
