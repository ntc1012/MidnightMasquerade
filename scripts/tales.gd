extends RefCounted
const Art=preload("res://scripts/night_art.gd")
const NAMES=["Auntie Ba","Gipsy","Black Scarf","Linh"]
# Six short exchanges per voice. Columns are Vietnamese and English.
const VOICES=[
["Con về rồi. Bát thứ hai vẫn nóng.|Back already? The second bowl is still warm.",
"Đêm qua có người hỏi mua tên con.|Someone tried to buy your name last night.",
"Dì tính giá cao lắm. Họ bỏ đi rồi.|I named a steep price. They left.",
"Có đồng bạc trong bát. Con giữ đi.|A silver coin in the bowl. Keep it.",
"Hôm nay dì nấu cho ba người.|Today I cooked for three.",
"Nghe kìa. Chuông chợ vừa gọi tên dì.|Listen. The market bell just called my name."],
["Ta đổi vận may lấy một giọt máu.|A drop of blood buys a turn of luck.",
"Đừng đưa tay thuận. Con còn phải đánh.|Spare your sword hand. You still need it.",
"Đồng tiền này từng thuộc về dì Ba.|This coin belonged to Ba once.",
"Mặt sau có khắc tên một cô bé.|A little girl's name is etched on the back.",
"Con có nghe thấy tiếng chìa khóa?|Can you hear the keys?",
"Cửa đã mở. Ta hết nợ nhau.|The door is open. We are even."],
["Hạ hai tên tinh nhuệ. Ta trả công.|Take down two elites. I pay well.",
"Đừng tin chiếc áo choàng màu đỏ.|Never trust the red cloak.",
"Chúng canh một cái lồng dưới võ đài.|They guard a cage beneath the ring.",
"Ta từng đứng gác ở đó.|I used to stand guard there.",
"Chiếc khăn này là của em gái ta.|This scarf belonged to my sister.",
"Nếu gặp Linh, bảo ta vẫn đợi.|If you see Linh, tell her I waited."],
["Em đếm đủ ba hồi trống rồi.|I counted all three drum rolls.",
"Anh em vẫn đeo chiếc khăn cũ à?|Does my brother still wear that scarf?",
"Em nhớ quầy chè của dì Ba.|I missed Ba's tea stall.",
"Em giấu chìa khóa dưới cái bát.|I hid the key beneath the bowl.",
"Cái lồng mở được từ bên trong.|The cage opens from the inside.",
"Lần tới em sẽ đi cứu người khác.|Next time I'll free someone else."],
["Bước qua vạch. Ta thử rìu.|Cross that line. I need to test my axe.",
"Ta chỉ chém kẻ mắc nợ.|I cut down debtors alone.",
"Đừng cúi đầu sớm thế.|Don't bow so soon.",
"Một nhát cho mỗi đồng.|A swing for every coin.",
"Ngươi nghe tiếng thép chứ?|Hear the steel?",
"Ta biết bước chân này.|I know those footsteps."],
["Rìu nặng quá rồi.|The axe has grown heavy.",
"Tờ lệnh ấy giả đấy.|That warrant was forged.",
"Đừng nhặt chiếc rìu.|Leave the axe.",
"Ngươi đã trả đủ.|Your debt is paid.",
"Chìa khóa ở võ đài.|The key is in the ring.",
"Ta được về chưa?|May I go home now?"],
["Đất này còn nhớ tên ngươi.|This earth remembers your name.",
"Người chết cũng phải trả tiền.|Even the dead must pay.",
"Nghe họ gọi ngươi kìa.|Hear them calling you.",
"Ta mượn bóng ngươi một lát.|Let me borrow your shadow.",
"Chuông reo, xương thức.|Bells ring. Bones wake.",
"Đừng giẫm lên bùa.|Mind the hex."],
["Cuối cùng họ được ngủ.|At last they can sleep.",
"Ta quên mất tên mình.|I forgot my own name.",
"Chuông đã im rồi sao?|Has the bell gone quiet?",
"Trả bóng lại cho ngươi.|Take your shadow back.",
"Hãy đốt sổ nợ.|Burn the ledger.",
"Bà ta vẫn đang đợi.|She is still waiting."],
["Mở giá bằng một linh hồn.|Bidding starts at one soul.",
"Chợ này chưa từng đóng cửa.|This market has never closed.",
"Ngươi mang gì đến bán?|What have you brought to sell?",
"Không ai ra về tay trắng.|Nobody leaves empty-handed.",
"Ta đã mua cả bình minh.|I bought the dawn itself.",
"Nghe giá cuối cho kỹ.|Listen for the final bid."],
["Bình minh không bán nữa.|Dawn is off the market.",
"Ta nghe tiếng chim rồi.|I can hear birds now.",
"Đừng kể với dì Ba.|Don't tell Ba.",
"Giữ lấy tiền lẻ.|Keep the change.",
"Chợ đóng rồi. Về đi.|Market's closed. Go home.",
"Mai ta lại gặp nhau.|We'll meet again tomorrow."]]
var npc=0
var intro=0.0
var trades=0
var rescued_now=false
var completed=false
func tr_line(h,s):return s.split("|")[int(h.extra.get("english",false)==true)]
func voice(g,id):
	var h=g.stall.hub
	var turn=g.stall.runs
	if id<4:turn=int(h.extra.get("line"+str(id),0))
	return tr_line(h,VOICES[id][turn%6])
func talk(g,k):
	var h=g.stall.hub
	if k==KEY_V:h.extra.english=not h.extra.get("english",false)
	elif k in [KEY_A,KEY_D]:npc=posmod(npc+(1 if k==KEY_D else -1),4 if h.extra.get("rescued",false) else 3)
	elif k==KEY_E:h.extra["line"+str(npc)]=(int(h.extra.get("line"+str(npc),0))+1)%6
	elif k==KEY_1:
		if npc==1:h.extra.offer=not h.extra.get("offer",false)
		if npc==2 and not h.extra.get("hunt",false):
			h.extra.hunt=true
			h.extra.tally=0
	g.stall.save()
func kill(g,m):
	var h=g.stall.hub
	if m.elite and h.extra.get("hunt",false):
		h.extra.tally=int(h.extra.get("tally",0))+1
		if h.extra.tally>=2:
			h.extra.hunt=false
			h.shards+=4
			completed=true
			g.stall.save()
	if g.book.node().kind=="arena" and g.book.passage.wave==3 and g.mobs.is_empty() and not h.extra.get("rescued",false):
		h.extra.rescued=true
		rescued_now=true
		h.shards+=3
		g.stall.save()
func bargain(g):
	var h=g.stall.hub
	if h.extra.get("offer",false) and g.hp>10 and trades==0:
		g.hp-=10
		g.book.purse+=16
		trades=1
		g.book.status="Gipsy   +16"
func memory(g,cause):
	var h=g.stall.hub
	h.extra.cause=cause
	h.extra.room=g.book.depth+1
	h.extra.weapon=g.book.NAMES[g.gear]
func draw(ui,g):
	var h=g.stall.hub
	ui.backdrop(NAMES[npc],tr_line(h,"CHUYỆN ĐÊM|NIGHT STORIES"))
	var img=Art.asset(["old_sage","trader","scarf","elf_archer"][npc])
	if npc==0:g.hud.draw_texture_rect_region(preload("res://art/portraits_sheet.png"),Rect2(282,95,76,95),Rect2(128,0,128,160))
	elif img:
		var side=[256,80,128,256][npc]
		var frame=int(h.clock*7)%[1,6,6,1][npc]
		g.hud.draw_texture_rect_region(img,Rect2(265,87,110,110),Rect2(side*frame,0,side,side))
	ui.center(0,219,640,voice(g,npc),15,ui.GOLD)
	var hint=tr_line(h,"Qua ba đợt võ đài để cứu Linh.|Clear three arena waves to rescue Linh.")
	if npc==0 and h.extra.has("cause"):
		hint=tr_line(h,"Dì nhớ lần trước ở phòng %d|I remember room %d")%int(h.extra.room)+"   /   "+h.extra.weapon+"   /   "+h.extra.cause
	if npc==1:hint=tr_line(h,"1   Hẹn ở shop   /   10 HP lấy 16 xu|1   Meet at shop   /   10 HP for 16 coins")+("   [ON]" if h.extra.get("offer",false) else "")
	if npc==2:hint=tr_line(h,"1   Săn tinh nhuệ   /   4 mảnh trăng|1   Elite hunt   /   4 shards")+("   %d/2"%int(h.extra.tally) if h.extra.get("hunt",false) else "")
	if npc==3:hint=tr_line(h,"Cảm ơn vì đã cứu em.|Thank you for saving me.")
	ui.center(0,257,640,hint,12,ui.JADE)
	ui.center(0,317,640,tr_line(h,"A D   Đổi người     E   Tiếp     V   English     Esc   Về|A D   Speaker     E   Next     V   Vietnamese     Esc   Back"),12)
