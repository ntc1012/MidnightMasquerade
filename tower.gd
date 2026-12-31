extends RefCounted
var c
var t=0.0
var offset=0.0
var rng=RandomNumberGenerator.new()
func box(x,y,w,h,color):
	c.rect(c,x,y,w,h,color)
func line(x,y,a,b,col,w=1):
	c.draw_line(Vector2(x,y),Vector2(a,b),Color(col),w)
func disk(x,y,r,col):
	c.draw_circle(Vector2(x,y),r,Color(col))

func skyline(i):
	var x=-110
	while x<740:
		var w=rng.randi_range(22,56)
		var h=rng.randi_range(59+i*36,172+i*26)
		var col=["b0c1ca","8ea5b4"][i]
		c.draw_set_transform(Vector2(x-offset*(.035+.08*i),h),rng.randf_range(-.13,.13))
		box(0,0,w,240,col)
		box(4,-6,w-10,7,col)
		box(7,-24,1,20,col)
		box(0,0,w*.28,220,"415a6e34")
		for y in range(4,210,7):
			box(3,y,w-6,2,"ecf5f661")
			if rng.randf()<.4:box(6,y,4,2,"f2f9fa")
		x+=w+rng.randi_range(2,14)
	c.draw_set_transform(Vector2.ZERO)

func clock_face():
	var x=320-offset*.15
	var y=105
	disk(x,y,54,"8da3b1")
	disk(x,y,51,"e5eef1")
	c.draw_arc(Vector2(x,y),40,0,TAU,80,Color("adbfca"),1)
	for i in 60:
		var u=Vector2.UP.rotated(i*TAU/60)
		var long_tick=i%5==0
		var p=Vector2(x,y)
		c.draw_line(p+u*47,p+u*(39 if long_tick else 44),Color("556e80"),2 if long_tick else 1)
	line(x,y,x if c.mode=="won" else x-4,y-36,"30465b",2)
	line(x,y,x+1,y+23,"30465b",4)
	disk(x,y,4,"33485a")
	box(x-19,y+24,38,13,"546777")
	c.label(x-14,y+34,"18:00" if c.mode=="won" else "17:59",10,Color.WHITE)
	for i in 3:
		line(x+8+i*7,y+2,x+13+i*8,y-9,"a2b2bc")
		line(x+13+i*8,y-9,x+24+i*8,y-6,"a2b2bc")

func paint(node,seconds,shift):
	c=node
	t=seconds
	offset=shift
	rng.seed=551
	for y in range(-30,270,2):
		box(-80,y,800,2,Color("7892a7").lerp(Color("eff5f6"),(y+30)/300.0))
	disk(449-offset*.025,101,39,"f4f7f5")
	skyline(0)
	skyline(1)
	clock_face()
	for side in [0,1]:
		var x=side*640-offset*.09
		var s=1-side*2
		line(x,147,x+s*207,160,"6b8294",6)
		line(x,139,x+s*207,152,"6b8294",1)
		for j in 5:line(x+s*j*47,147+j*3,x+s*j*47,260,"778e9d",8)
	var train=fmod(t*110,1740)-440-offset*.09
	for i in 5:
		var x=train+i*81
		var y=130+(train+i*81)*.062
		if x<200:
			box(x,y,79,15,"586e7f")
			for j in 8:box(x+4+j*9,y+3,6,6,"edf6f7")
	for y in range(118,262,2):
		box(-70,y,800,2,Color("e6eef1",smoothstep(118,254,y)*.94))
	for i in range(-1,9):
		var x=i*96-16-offset*.17
		box(x,12,5,247,"5a758548")
		box(x+5,12,1,247,"f7ffff90")
		for j in 2:line(x+16+j*10,54,x-27+j*10,172,"f6ffff28",5)
	for i in 6:
		var x=424+i*22-offset*.18
		disk(x,168,3,"758c9b")
		box(x-3,172,6,13,"758c9b")
		box(x-3,185,2,11,"758c9b")
		box(x+1,185,2,11,"758c9b")
	box(400-offset*.18,196,184,3,"8299a8")
	var ad=58-offset*.15
	box(ad,74,152,51,"5e778b")
	box(ad+2,76,148,47,"d2e1e6")
	disk(ad+24,99,17,"738b9b")
	for i in [-1,1]:disk(ad+24+i*6,94,2,"eef8f6")
	c.draw_arc(Vector2(ad+24,98),10,.29,2.85,16,Color("eef8f6"),2)
	c.label(ad+46,95,"Cảm ơn bạn đã",11,Color("344c60"))
	c.label(ad+46,111,"làm thêm giờ.",12,Color("344c60"))
	for i in 3:
		var pos=Vector2([105,526,225][i]-offset*.21, [178,122,151][i]+4*sin(t+i*4))
		c.draw_set_transform(pos,.15*sin(t*.6+i)+.2*(i-1))
		box(-26,0,52,4,"748a99")
		for k in [-21,18]:box(k,3,3,21,"8397a3")
		box(-4,-17,19,13,"617b8b")
		box(-2,-15,15,9,"e2eef0")
		box(4,-4,3,4,"647e8c")
		box(-23,-4,12,4,"f7fbfc")
	c.draw_set_transform(Vector2.ZERO)
	for x in [-22,613]:
		box(x,0,49,265,"344958")
		box(x+6,0,12,265,"4b6273")
		box(x+28,0,2,265,"728895")
	box(-60,0,770,51,"253948")
	for i in 12:
		var x=i*59-32
		box(x,50,48,4,"536b7d")
		box(x+2,53,41,2,"eaf9fc")
	for x in [30,484]:
		c.draw_polyline([Vector2(x,49),Vector2(x+12,79),Vector2(x+44,87),Vector2(x+56,79),Vector2(x+69,51)],Color("384b5c"),2)
		line(x+12,79,x+17,127,"364859")
		box(x+14,126,7,10,"485a65")
	for i in 134:
		var x=fposmod(i*153.4-t*27,720)-32
		var y=fposmod(i*75.66+t*(96+i%7*14),207)+54
		line(x,y,x-2,y+9,"ffffff66")
	for i in 18:
		var x=fposmod(i*83+t*14,690)-25
		var y=80+fposmod(i*103+t*13,169)
		line(x,y,x+6,y+sin(t*3+i)*4,"f9ffff",3)
	box(-80,262,800,144,"7f96a5")
	for i in 180:
		box(rng.randi_range(-45,670),rng.randi_range(265,350),rng.randi_range(3,46),1,"d2e5eb62")
	for i in range(-2,13):line(i*64,263,i*84-98,360,"5d7585")
	for y in [262,277,302,345]:box(-70,y,790,2,"40596c")
	for x in [65,228,408,498]:
		c.draw_polyline([Vector2(x,262),Vector2(x+13,271),Vector2(x-2,282),Vector2(x+23,294)],Color("415a69"),2)
	box(272,252,90,10,"53697a")
	box(272,252,90,2,"d7eaed")
	box(-80,332,800,75,"1e303e")
	for x in [22,593]:
		line(x,382,x+25+offset*.06,308,"233544",11)
		line(x,366,x-24,297,"243746",3)
