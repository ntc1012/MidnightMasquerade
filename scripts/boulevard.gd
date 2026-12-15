extends Node2D
# Cast iron galleries at two depths, snapped to the game's pixel grid.
var deep=false
func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))
func line(x,y,x2,y2,c):
	draw_line(Vector2(x,y),Vector2(x2,y2),Color(c),1)
func _draw():
	var base="302237" if deep else "191527"
	var edge="83505a" if deep else "835045"
	var gold="ffc47e"
	for i in 16:
		var x=i*128
		var y=(142 if deep else 186)+[0,-22,9,-6,11,-35][i%6]
		if deep and i in [3,4]:y+=52
		box(x,y,129,330-y,base)
		draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+15,y-32),Vector2(x+113,y-32),Vector2(x+128,y)]),Color("30253c" if deep else "211b31"))
		for j in 3:
			var u=x+16+j*38
			box(u,y-21,17,22,base)
			draw_arc(Vector2(u+8,y-20),8,PI,TAU,10,Color(edge))
			box(u+4,y-17,9,14,"a05e50" if (j+i)%3 else "503449")
			line(u+8,y-19,u+8,y,base)
			for floor_id in 3:
				var v=y+12+floor_id*42
				box(u,v,17,29,"0d1222")
				if (floor_id+i+j*3)%4!=0:
					box(u+2,v+2,13,25,"a1524e" if deep else "633244")
					box(u+3,v+3,11,8,"df915d" if deep else "b35f45")
					box(u+8,v,1,29,base)
				box(u-3,v-2,23,2,edge)
				box(u-4,v+27,25,2,edge)
		box(x,y,128,4,"120e21")
		box(x,y,128,1,edge)
		box(x+14,y-33,100,1,edge)
		box(x+26,y-48,8,16,base)
		box(x+24,y-49,12,2,edge)
		if deep:continue
		box(x,226,128,72,"131123")
		box(x,224,128,2,edge)
		for j in 8:
			box(x+j*16,228,16,8,"803048" if j%2 else "431f36")
			draw_circle(Vector2(x+j*16+8,236),8,Color("803048" if j%2 else "431f36"))
		for u in [x+9,x+88]:
			box(u,250,30,38,"331f32")
			for v in range(u+4,u+29,6):box(v,253,3,19,"583040")
		if i%2==0:
			box(x+60,185,4,104,"100f21")
			for r in range(5,0,-1):draw_circle(Vector2(x+62,181),r*6,Color("ff914509"))
			box(x+55,170,14,21,"181325")
			box(x+57,172,10,15,gold)
			box(x+60,173,4,13,"fff5c3")
			box(x+52,169,20,2,edge)
			box(x+61,163,2,6,gold)
			box(x+54,282,16,6,base)

