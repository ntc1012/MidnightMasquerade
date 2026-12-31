extends "res://stage.gd"
const Combat=preload("res://player/combat.gd")
var fight=Combat.new()
var office=preload("res://office.gd").new()
var tower=preload("res://tower.gd").new()
var lab=false
var feed=preload("res://feedback.gd").new()

const WAVES=[[0],[1],[2,1,0],[3]]
const ROOMS=["Người Gật Đầu","Máy Nhắc Việc","Kẻ Giữ Cửa","Trưởng Phòng Mỉm Cười"]
const TIPS=["Né cú húc hoặc chém khi đối thủ lấy đà.","Nhấn K khi tờ giấy sắp chạm người để trả lại.","Đòn thứ tư phá cửa. Hoặc né qua rồi đánh từ sau.","Né cú đóng dấu, phản giấy và nhảy khỏi nền nứt."]
const WHITE=Color("e8f3f6")
const GREY=Color("a6becb")
const GOLD=Color("f4b965")
var mode="menu"
var room=0
var total=0.0
var saved=[]
var test_axis=0
var intro=0.0
var settings_time=0.0

func _ready():
	super()
	get_tree().auto_accept_quit=false
	feed.setup(self)
	capture=OS.get_cmdline_user_args().has("proof")
	demo=false
	m.x=409
	m.links.clear()
	m.step(0,0)
	if capture:enter_room(3)

func station():
	fight=Combat.new()
	total=0
	room=0
	paused=false
	mode="station"
	transform=Transform2D.IDENTITY
	m=Model.new()
	m.x=167
	m.step(0,0)
	office.populate([])
	feed.hush=0
	feed.rain.volume_db=-80 if feed.muted else -14
	feed.play("speaker")

func enter_room(id):
	mode="fight"
	room=id
	intro=1.3
	m=Model.new()
	m.x=138
	m.step(0,0)
	fight.targets.clear()
	fight.serial=-1
	fight.pending=0
	fight.counter=0
	fight.guard=0
	fight.stop=0
	fight.notice_time=0
	fight.last_ground=0
	fight.drop=0
	fight.grace=.1
	fight.window=0
	fight.rally=0
	feed.particles.clear()
	feed.center=320
	office.populate(WAVES[id])
	fight.emotion.spells.clear()

func accept():
	match mode:
		"menu","won","lost":station()
		"station":enter_room(0)
		"clear":choose(0)

func choose(slot):
	if mode!="clear":return
	var card=fight.emotion.OFFERS[room][slot]
	if card==0:fight.hp=mini(100,fight.hp+40)
	else:fight.emotion.perks.append(card)
	enter_room(room+1)

func _unhandled_key_input(e):
	if not e.pressed or e.echo:return
	if e.keycode==KEY_ESCAPE:
		shutdown()
		return
	if e.keycode==KEY_F1:
		lab=not lab
		if lab:
			saved=[m,transform,paused]
			transform=Transform2D.IDENTITY
			reset()
		else:
			m=saved[0]
			transform=saved[1]
			paused=saved[2]
			saved.clear()
			demo=false
			slow=false
			zoom=false
			stick=false
			fx=true
		return
	if lab:
		super(e)
		return
	match e.keycode:
		KEY_M:
			feed.muted=not feed.muted
			feed.rain.volume_db=-80 if feed.muted else -14
			settings_time=2
		KEY_F2:
			feed.shake=not feed.shake
			settings_time=2
		KEY_F3:
			feed.flash=not feed.flash
			settings_time=2
		KEY_1,KEY_2,KEY_3:choose(e.keycode-KEY_1)
		KEY_R:station()
		KEY_ENTER,KEY_KP_ENTER:accept()
		KEY_SPACE:
			if mode=="fight":paused=not paused
	if mode!="fight" or fight.hp<=0:return
	match e.keycode:
		KEY_E:
			if not paused:fight.emotion.cast(m,fight,office)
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
	settings_time-=1.0/240
	if mode!="fight":
		if mode in ["menu","station"]:
			m.step(1.0/240,0)
			office.time+=1.0/240
		return
	total+=1.0/240
	intro-=1.0/240
	var axis=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	if test_axis!=0:axis=test_axis
	if not fight.update(m,1.0/240,axis):return
	if fight.hp>0:office.update(m,fight,1.0/240)
	feed.tick(self,1.0/240)
	if fight.hp<=0 and m.elapsed>=850:mode="lost"
	elif fight.hp>0 and office.crowd.is_empty():
		mode="won" if room==3 else "clear"
		office.paper.clear()
		feed.play("speaker")

func _draw():
	if lab:
		super()
		return
	tower.paint(self,office.time,m.x-320)
	if mode in ["menu","station"]:
		cover()
		options()
		return
	draw_set_transform(Vector2(m.x,FLOOR_Y+2),0,Vector2(m.facing,-.48))
	actor()
	draw_set_transform(Vector2.ZERO)
	rect(self,-60,262,780,57,"8099aaad")
	for i in 6:rect(self,m.x-44,266+i*4,88,1,"c0d3dc82")
	office.paint(self,feed.flash)
	fight.emotion.draw(self)
	draw_set_transform(Vector2(m.x,FLOOR_Y-fight.height(m)),0,Vector2(m.facing,1))
	actor()
	fight.emotion.overlay(self,m)
	if feed.light>0 and feed.flash:
		draw_line(m.pose.hip,m.pose.neck,Color.WHITE,7)
		draw_circle(m.pose.head,4,Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	feed.draw(self)
	draw_set_transform_matrix(transform.affine_inverse())
	hud()
	options()

func hud():
	rect(self,0,0,640,42,"122431")
	label(18,17,"PHONG     %d / 100"%fight.hp,12,Color.WHITE)
	rect(self,18,24,200,6,"405266")
	rect(self,18,24,(fight.hp+fight.rally)*2,6,"d89248")
	rect(self,18,24,fight.hp*2,6,"e5f4f5")
	fight.emotion.hud(self)
	if fight.notice_time>0:
		rect(self,220,61,192,22,"162835dc")
		label(233,77,fight.notice,12,Color.WHITE)
	if room==3 and not office.crowd.is_empty():
		rect(self,418,32,200,4,"485263")
		rect(self,418,32,maxf(0,office.crowd[0].hp)*2.0/3,4,"e1958c")
	label(422,25,"TẦNG 0%d    /    %s      %s"%[room+1,("PHA %d"%office.boss.phase if room==3 else "CÒN %02d"%office.crowd.size()),"18:00" if mode=="won" else "17:59"],11,WHITE)
	if mode=="clear":
		reward()
		return
	if mode=="fight":
		if fight.counter>0:label(270,54,"J   PHẢN KÍCH",11,GOLD)
		rect(self,0,318,640,42,"162835")
		label(18,336,ROOMS[room],12,WHITE)
		var tip=TIPS[room]
		if fight.emotion.kind==1:tip="E   Sóng chém   /   Kiếm mạnh hơn 50%, nhận gấp đôi sát thương."
		if fight.emotion.kind==2:tip="E   Gai nước   /   Dễ phản đòn hơn, di chuyển chậm 26%."
		label(18,352,tip,11,GREY)
		label(498,345,"SPACE   Tạm dừng",11,WHITE)
		if intro>0:
			rect(self,216,152,208,34,"132836e8")
			label(231,174,"0%d     /     "%(room+1)+ROOMS[room],13,WHITE)
		if not paused:return
	rect(self,0,42,640,318,"0c1a28aa")
	rect(self,130,88,380,190,"132632")
	rect(self,130,88,4,190,"edb66b")
	var title={"clear":"Đã qua tầng %02d"%(room+1),"lost":"Lỡ chuyến","won":"Hết giờ làm","fight":"Tạm dừng"}
	label(158,130,title[mode],26,WHITE)
	if paused:
		label(158,163,"A / D   Di chuyển      W   Nhảy      Shift   Né",13,WHITE)
		label(158,185,"J   Chém / Nối đòn      K   Phản đòn",13,WHITE)
		label(158,208,"F1   Phòng thử      F2   Rung      F3   Chớp      M   Âm",11,GREY)
		label(158,248,"SPACE    Tiếp tục          R    Về ga",13,GOLD)
	else:
		label(158,160,"%.1f giây     /     %d hạ gục     /     %d đòn trúng"%[total,fight.kills,fight.hits],13,WHITE)
		label(158,182,"%d phản đòn     /     %d hoàn hảo"%[fight.parries,fight.perfect],13,WHITE)
		label(158,204,"%d phá thế   /   %d máu hồi   /   %d lần dùng phép"%[fight.breaks,fight.recovered,fight.emotion.casts],13,WHITE)
		if mode=="won":label(158,224,"“Hôm nay… tôi muốn về đúng giờ.”",12,WHITE)
		label(158,249,"ENTER    "+("Sang tầng kế tiếp" if mode=="clear" else "Chơi lại từ ga"),14,GOLD)

func options():
	if settings_time>0:
		rect(self,148,48,344,26,"122431")
		label(160,66,"F2  Rung %s     F3  Chớp %s     M  Âm %s"%["bật" if feed.shake else "tắt","bật" if feed.flash else "tắt","tắt" if feed.muted else "bật"],12,WHITE)

func cover():
	if mode=="menu":
		rect(self,0,0,640,360,"13263733")
		rect(self,0,0,282,360,"10222ef5")
		rect(self,28,46,31,3,"efb666")
		label(28,75,"MIDNIGHT   /   MASQUERADE     II",12,GREY)
		label(25,144,"TỊCH THÀNH",36,WHITE)
		label(29,173,"01     Tháp Giờ Hành Chính",14,WHITE)
		label(29,215,"“Để mai nhé, Linh.”",15,GREY)
		rect(self,28,253,195,36,"f0bb72")
		label(42,276,"ENTER     Chuyến tàu cuối",13,INK)
		label(28,331,"F1    Phòng thử       ESC    Thoát",11,GREY)
		draw_set_transform(Vector2(436,279),0,Vector2(2.75,2.75))
		actor()
		draw_set_transform(Vector2.ZERO)
		rect(self,283,278,357,82,"142430")
		label(522,332,"V2    /    0.4.0",11,GREY)
	else:
		rect(self,0,0,640,52,"142534")
		label(24,33,"GA CUỐI    /    TỊCH THÀNH                                      17:59",16,WHITE)
		rect(self,0,146,640,116,"455c6d")
		for i in 9:
			var x=i*79-12
			rect(self,x,152,74,95,"8299a5")
			rect(self,x+6,161,62,41,"dbe9ea")
			rect(self,x+36,160,2,86,"485e6e")
			rect(self,x,215,74,4,"384b59")
		rect(self,0,262,640,98,"142534")
		draw_set_transform(Vector2(166,262),0,Vector2(1.45,1.45))
		actor()
		draw_set_transform(Vector2.ZERO)
		rect(self,209,154,402,87,"112532f7")
		label(225,177,"BÁC THẬN     /     Chuyến tàu cuối",12,GOLD)
		label(225,202,"“Cháu tìm Linh à? Con bé xuống ở Tháp Giờ.",13,WHITE)
		label(225,222,"Lên đi, Phong. Tàu sắp chạy rồi.”",13,WHITE)
		label(24,289,"A / D   Chạy      W   Nhảy      Shift   Né      J   Nối đòn      K   Phản đòn",13,WHITE)
		label(24,312,"J sau khi đỡ để phản kích. E dùng phép khi cảm xúc xuất hiện.",12,GREY)
		label(24,343,"ENTER     Đến Tháp Giờ Hành Chính",15,GOLD)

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

func reward():
	rect(self,0,42,640,318,"0d1c2ee5")
	label(38,90,"HẠ    /    ĐỒ THẤT LẠC",19,GOLD)
	label(38,118,"“Có người bỏ quên ở đây. Cậu mang theo một món nhé.”",14,WHITE)
	for i in 3:
		var x=38+i*192
		var card=fight.emotion.CARDS[fight.emotion.OFFERS[room][i]]
		rect(self,x,148,178,130,"d8e5e9")
		rect(self,x,148,178,5,"d8964c")
		label(x+14,184,"%d    %s"%[i+1,card[0]],15,INK)
		label(x+14,222,card[1],13,INK)
		label(x+14,241,card[2],13,INK)
	label(38,314,"1 / 2 / 3    Chọn và đi tiếp     ·     ENTER    Chọn món đầu",13,WHITE)
