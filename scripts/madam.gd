extends Node2D
# The silhouette opens into a folding fan as the cast approaches.
var dissolve=-1.0
var clock=0.0
var phase=1
var casting=false
var stunned=false
var summoning=false
func _process(dt):
	if get_parent().book.panel!="" or get_parent().frozen>0 or (get_parent().emo.full and get_parent().emo.banner>0):return
	clock+=dt
	queue_redraw()
func shape(c,pts):
	draw_colored_polygon(PackedVector2Array(pts),Color(c))
const Art=preload("res://scripts/night_art.gd")
var transition=-1.0
var previous=1
func fairy():
	if previous==1 and phase>1:transition=clock
	previous=phase
	var morph=transition>=0 and clock-transition<0.9
	var clip="phase%d_"%mini(phase,2)+("hurt" if stunned else ("castspell" if casting else "idle"))
	if dissolve>=0:clip="phase2_death"
	elif morph:clip="transformation_into_phase2"
	elif summoning:clip="phase2_summonspirits"
	var sheet=Art.asset("fairy_"+clip)
	if not sheet:return false
	var cols=int(sheet.get_width()/64)
	var total=cols*int(sheet.get_height()/64)
	var frame=int((clock-transition)*total/0.9) if morph else int(clock*9)%total
	if dissolve>=0:frame=mini(13,int(dissolve*14))
	var hue=Color("ff817a") if phase==3 else Color("ddcfff")
	draw_circle(Vector2.ZERO,58,Color(hue,0.13))
	draw_texture_rect_region(sheet,Rect2(-69,-69,138,138),Rect2(frame%cols*64,int(frame/cols)*64,64,64),hue*1.65)
	return true

func _draw():
	if dissolve>=0:modulate.a=1-smoothstep(0.6,1.0,dissolve)
	if fairy():return
	var glow=Color("ffb55e") if phase==1 else Color("83efed")
	if stunned:glow=Color.WHITE
	var ink=Color("180d28")
	var wave=sin(clock*3)
	if phase==2 or casting:
		for k in 12:
			var theta=clock*0.6+k*PI/6
			draw_arc(Vector2.ZERO,72+wave*4,theta,theta+0.38,12,Color(glow,0.72),2)
			draw_circle(Vector2.RIGHT.rotated(theta)*76,2,glow)
	for j in range(-5,6):
		var a=j*(0.22 if not casting else 0.31)+wave*0.045
		var tip=Vector2.UP.rotated(a)*(61+5*sin(clock*3+j)+10*int(casting))
		var normal=tip.orthogonal().normalized()*10
		shape("340f31",[Vector2.ZERO,tip+normal,tip*1.15,tip-normal])
		shape("d62b49" if j%2 else "932240",[Vector2.ZERO,tip+normal,tip,tip-normal])
		draw_line(Vector2.ZERO,tip,ink,2)
		draw_line(tip*0.84-normal*0.68,tip*0.84+normal*0.68,glow,1)
		shape("ffd892" if phase==1 else "83efed",[tip*0.55,tip*0.69+normal*0.34,tip*0.8,tip*0.69-normal*0.34])
		draw_circle(tip,2,glow)
	for side in [-1,1]:
		var end=Vector2(side*39,25+wave*6)
		shape("140f25",[Vector2(0,-15),end+Vector2(side*4,-7),end+Vector2(-side*6,10),Vector2(0,18)])
		draw_line(Vector2(0,-9),end,glow,2)
		var pos=Vector2(side*48,3+side*wave*6)
		draw_line(pos-Vector2(0,26),pos,ink,2)
		draw_circle(pos,10,ink)
		draw_circle(pos,8,Color("fa4047"))
		draw_line(pos-Vector2(0,7),pos+Vector2(0,7),glow,5)
		draw_line(pos+Vector2(0,10),pos+Vector2(0,21),glow,2)
	shape("140e24",[Vector2(-19,-8),Vector2(19,-8),Vector2(31,41),Vector2(-28,41)])
	shape("962042",[Vector2(-18,-5),Vector2(12,15),Vector2(-21,37)])
	draw_line(Vector2(-19,10),Vector2(18,12),glow,5)
	draw_circle(Vector2(0,-19),21,ink)
	shape("ffedd7",[Vector2(-15,-27),Vector2(15,-27),Vector2(9,-9),Vector2(0,-3),Vector2(-10,-10)])
	for side in [-1,1]:
		draw_line(Vector2(3*side,-16),Vector2(12*side,-21),ink,3)
		draw_line(Vector2(8*side,-14),Vector2(7*side,-10),Color("dd3549"),2)
	shape("160e27",[Vector2(-39,-25),Vector2(0,-46),Vector2(39,-25)])
	draw_line(Vector2(-39,-26),Vector2(39,-26),glow,3)
	draw_circle(Vector2(0,-31),5,glow)



	for side in [-1,1]:
		for j in 3:
			var start=Vector2(side*(23+j*6),-26)
			var tail=start+Vector2(wave*3,11+5*j)
			draw_line(start,tail,glow)
			draw_circle(tail,2,glow)
			draw_line(Vector2(side*(4+6*j),15),Vector2(side*(7+j*9),38),Color("c73a56"),2)
		draw_line(Vector2(0,-44),Vector2(side*21,-29),glow)
		draw_line(Vector2(0,-3),Vector2(side*17,8),glow,2)
	draw_circle(Vector2(0,11),6,ink)
	draw_circle(Vector2(0,11),4,glow)
	draw_circle(Vector2(0,-31),3,Color("e02451"))
