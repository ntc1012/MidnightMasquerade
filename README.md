# Midnight Masquerade v0.13.0 | Mask Emotions

Đeo Fox, đánh trúng một quái rồi nhấn Q đổi sang Raijin và đánh lại cùng mục tiêu trong 4 giây để kích hoạt Overload. Mỗi mặt nạ có cách tích cảm xúc riêng. Các mốc 30, 60 và 90 mở ba cấp sức mạnh. Blank không có nguyên tố.

- Nhấn P rồi Tab khi đang chơi để xem 10 phản ứng. Tab quay lại Mask Arts, Esc tiếp tục chơi.
- Checkpoint lưu cảm xúc và thời gian hồi. Bản lưu cũ bắt đầu với cảm xúc bằng 0.
- Xem [thiết kế và chỉ số](EMOTION_DESIGN.md).

### Asset thử nghiệm cục bộ

Game dùng đồ họa và âm thanh đi kèm khi thiếu gói ngoài. Để thử 6 diện mạo và 10 âm thanh phản ứng, đặt các tệp sau trong Downloads rồi chạy `python tools/import_emotion.py` trước khi mở Godot. Có thể truyền đường dẫn thư mục khác làm đối số.

- `Monsters_Creatures_Fantasy.zip` và `Monsters Creatures Fantasy 2.zip`
- `Necromancer_creativekind-Sheet.png`
- `FREE_01_Fantasy_RPG_Magic_Starter_Kit_200_WAV.zip`

Các tệp trong `art/local_trial/` chỉ dùng trên máy cá nhân. Nếu có `male_hero.png` của Ozzbit Games trong thư mục này, dùng phím 4 để chọn và phím 1–3 để trở về Lam.

### Di chuyển và chiến đấu

Sau khi chạy khỏi mép bục, bạn có 120 ms để nhảy mà vẫn giữ lần nhảy thứ hai. S + Space chủ động thả xuống sẽ bỏ qua khoảng này. Game giữ lệnh nhảy trong 130 ms thời gian chơi.

Ở 60 Hz, đòn thường khựng 2 khung hình, đòn nặng 4, phá giáp hoặc chí mạng 5, hạ quái 6. Lam khựng 3 khung khi trúng đòn. Nếu một đòn trúng nhiều mục tiêu, chỉ mức mạnh nhất có hiệu lực.

Mở project.godot bằng Godot 4.8, bấm F5. Từ Mirror Room chọn Enter để đi Ghost Market hoặc F để tập tại Foundry. Tên trong danh sách Godot giữ đuôi 0.6 để game tiếp tục đọc đúng thư mục lưu.

Forward+ và HDR 2D cho phép đèn đổ bóng qua bục, đổi màu theo mặt nạ khi tung chiêu và tạo quầng sáng. Mỗi khu có màu sương riêng. Ghost Market có mưa, Bell Roofs có tuyết tiền cảnh, Ash Canal có phản chiếu nền trên nước. Lam để lại dư ảnh khi lướt. Chiêu cuối tạo sóng biến dạng và quái tan thành tia lửa khi bị hạ.

Mặc định game render ở 640 × 360 để phóng đúng 2 lần lên 1280 × 720. Chạy `godot -- hd` để thử 960 × 540 với cùng góc nhìn và bố cục HUD. Chữ và pixel có thể không đều khi phóng theo tỷ lệ lẻ.

Đo 900 khung hình qua 5 khu với hiệu ứng chiêu cuối bằng `godot --resolution 1280x720 --disable-vsync --audio-driver Dummy --script res://tests/graphics.gd -- test fresh seed=48126`. Thêm `hd` cuối lệnh để đo chế độ 960 × 540.

## v0.11.0 | High Roads

Camera trong màn chơi hiển thị 800 × 450 đơn vị thế giới ở mức zoom 0,8×. Camera nhìn trước theo hướng Lam quay mặt, giữ ổn định khi nhảy thấp và bám theo độ cao khi leo tầng. Mirror Room và Quiet Arcade giữ góc nhìn 1×. HUD và Paper UI vẫn ở 640 × 360.

- Nhấn Space để nhảy qua vực gai hoặc nhấn hai lần để lên bục phía trên. Rơi xuống mất 1 HP và đưa Lam về bờ gần nhất.
- Ở đoạn giữa, leo các bục có lan can và đèn treo để lấy mảnh thứ hai. Giữ S và nhấn Space để đi xuống qua bục. Cầu treo nối sang đoạn cuối.
- Nhấn I để mở túi, T để xem Field Notes, P để nâng cấp mặt nạ. Đến quầy Shop trong Quiet Arcade và nhấn E để xem hàng. Bốn màn này dùng Paper UI.

Chạy kiểm thử camera và di chuyển bằng `godot --headless --fixed-fps 60 --script res://tests/high_roads.gd --quit-after 3000 -- fresh seed=48126`.

Mỗi bản cập nhật phiên bản được kiểm thử trước khi đẩy nhánh main và thẻ phiên bản lên GitHub trong cùng một lần.

## v0.10.0 | Living Enemies

Bấm T trong màn chơi để tạm dừng và xem Field Notes. Tại Quiet Arcade, sổ hiển thị khu sắp tới. Bấm T hoặc Esc để trở lại. Mỗi khu có ba kiểu quái thường. Tùy seed mà một lượt có thể chỉ gặp một phần trong số đó. Cả 15 quái thường và 5 mini-boss đều có hình riêng. Mỗi vũ khí và mỗi chiêu cuối có hiệu ứng riêng.

| Khu | Quái thường | Mini-boss | Hai đòn luân phiên |
| --- | --- | --- | --- |
| Ghost Market | Hawker, Lantern, Porter | Toll Collector | Ba tia hình quạt, lao ngang |
| Bell Roofs | Bell Monk, Kite, Ringer | Choirmaster | Hai tia, sóng chuông hai phía |
| Ash Canal | Ferryman, Cinder, Boiler | Ash Warden | Hai cột hơi, chấn động mặt đất |
| Mirror Court | Mirror Dancer, Prism, Glass Knight | Glass Regent | Hai vùng đối xứng, ba tia hình quạt |
| Mask Foundry | Apprentice, Running Mask, Piston | Foreman | Ép piston, chạy nước rút |

## Đọc đòn và chọn mục tiêu

- Vòng báo chuyển từ vàng sang đỏ trước khi ra đòn. Nét đứt chỉ hướng, khung tô màu chỉ vùng tác động. Đường xanh lá nối quái hỗ trợ với đồng đội. Ringer hồi 2 HP, Prism phục hồi giáp chưa bị phá.
- Mỗi tầng có một Elite nhận thuộc tính theo seed. Haste di chuyển và hồi đòn nhanh hơn, Iron cộng 2 giáp, Echo bắn thêm một tia.
- Mini-boss đứng cuối khu, còn nửa HP sẽ giảm 20% thời gian báo đòn. Đòn đánh thường không ngắt chiêu khi còn giáp. Phá giáp để gây choáng hoặc đóng băng bằng Oni. Tại Foundry, hạ hết quái và Foreman để gặp Maskmaker.
- Không cần tạo lại save. Khi tiếp tục checkpoint, game dựng lại tầng theo luật mới.

Chạy kiểm tra riêng bằng `godot --headless --fixed-fps 60 --script res://tests/enemies.gd --quit-after 100 -- fresh seed=48126`.

## v0.9.0 | The Art of Masks

Mở project.godot bằng Godot 4.8 và bấm F5. Trong Mirror Room, bấm V rồi chọn hai số khác nhau từ 1 đến 6. Sau số đầu tiên, các thẻ còn lại cho xem hiệu ứng cặp. Bấm F để tập với 100 năng lượng và nâng cấp miễn phí, hoặc Enter để bắt đầu lượt chính. Có thể chọn lại cặp tại Quiet Arcade.

## Chiêu cuối và nội tại

Bấm Q đổi mặt nạ, K dùng kỹ năng, U tung chiêu cuối của mặt nạ đang đeo kèm hiệu ứng của cặp. Thanh năng lượng dùng chung cho cả hai. Đánh trúng một mục tiêu nhận 8, phá thủ cộng thêm 12, né hoàn hảo cộng 15. Chiêu cuối cần 100, không tiêu hao khi ngoài tầm và không tự tích năng lượng từ các đòn của chính nó. Khi mặt nạ vỡ, U bị khóa và các đòn đánh không tích năng lượng.

| Mặt nạ | Khi phá thủ bằng đòn thường hoặc kỹ năng | Chiêu cuối |
| --- | --- | --- |
| Fox | Cường hóa đòn kế tiếp | Sunfall gây 10 sát thương quanh Lam |
| Raijin | Hồi lướt | Thunder Road đánh theo hàng ngang và hồi lướt |
| Oni | Miễn thương 0,5 giây | Deep Winter đóng băng địch thường 2 giây |
| Zephyr | Hồi hai lần nhảy | Eye of the Storm đẩy lùi và xóa đạn |
| Nyx | Hồi 1 HP | Night Harvest hút tối đa 3 HP |
| Blank | Thêm 10 năng lượng | Stillness hồi 35 Identity và miễn thương 2 giây |

## Nâng cấp trong lượt

Mỗi Memory cho một điểm. Nhấn P để tạm dừng và xem cặp hiện tại. A/D chọn mặt nạ. E mua bậc I giảm 20% thời gian hồi K. Bậc II chọn E để cộng 2 sát thương chiêu cuối hoặc R để hoàn 20 năng lượng khi tung chiêu. Mỗi bậc tốn một điểm. Trong buổi tập có thể đổi nhánh tự do. P hoặc Esc đóng bảng. Ngoài bảng, R vẫn là chơi lại.

Điểm, năng lượng và nâng cấp đi theo checkpoint đầu tầng. Khi tải checkpoint phiên bản cũ, mỗi Memory đang sở hữu được quy thành một điểm chưa dùng. Tên dự án trong Godot giữ đuôi 0.6 để tiếp tục dùng đường dẫn lưu cũ.

Kiểm thử bằng `godot --headless --fixed-fps 60 --script res://tests/mask_art.gd --quit-after 600 -- fresh seed=48126`.

## v0.8.0 | Combat Reborn

Mở project.godot bằng Godot 4.8, bấm F5 và chọn F để tập tại Foundry. Enter ở Mirror Room bắt đầu lượt chính. Tên trong danh sách dự án của Godot vẫn ghi 0.6 để giữ đường dẫn lưu. Thanh tiêu đề khi chơi hiển thị 0.8.0.

| Thao tác | Phím | Hiệu ứng |
| --- | --- | --- |
| Combo | J theo nhịp | Ba đòn. Có thể nhập sớm 0,18 giây trước khi kết thúc đòn. |
| Không chiến | Space rồi J theo nhịp | Tối đa ba lần ra đòn mỗi lần rời mặt đất. Tiếp đất kể cả trên bệ sẽ đặt lại giới hạn. |
| Tích lực | Giữ L khi đứng trên mặt đất | Thả khi hiện READY sau 0,72 giây để đánh mạnh. Thả sớm ra đòn thường. |
| Bổ xuống | Giữ S và bấm J trên không hoặc bấm mũi tên xuống | Lao xuống bệ gần nhất. Khi đáp, gây 3 sát thương cộng cấp trang bị trong phạm vi 96 px mỗi bên và 80 px phía trên. |
| Hủy đòn | Shift khi lướt đã hồi | Hủy đòn đang đánh, tích lực hoặc bổ xuống. |

CRIT đánh dấu đòn tích đủ lực hoặc đòn được cường hóa bởi Perfect Dodge hay chuyển sang Fox. Tích đủ lực cộng sát thương cơ bản đòn I và thêm 3. Cường hóa cộng 1. Số nổi hiển thị lượng máu thực tế bị trừ sau giảm sát thương và giới hạn chuyển giai đoạn của boss.

Tám loại trang bị có quỹ đạo, thời điểm chạm và lớp âm thanh riêng. Lam dùng bộ sprite hiện có, với tư thế, góc nghiêng và nhịp phát được điều chỉnh trong lúc chơi. Không cần nhập lại asset.

Chạy kiểm tra bằng `godot --headless --fixed-fps 60 --script res://tests/combat.gd --quit-after 600 -- fresh seed=48126`. Xem phần v0.7 nếu cần đổi thư mục lưu khi kiểm thử.

## v0.7.0 | Midnight Workshop

Mở project.godot bằng Godot 4.8 và bấm F5. Để thử nhanh, nhấn F tại Mirror Room hoặc màn hình Continue, rồi B để mở xưởng miễn phí. Thay đổi trong buổi luyện tập không ghi vào lượt đang lưu.

Trong lượt chính, mở xưởng bằng B tại Quiet Arcade. B mở món đang cầm. Từ túi I, nhấn B để chỉnh món đang chọn. Dùng A/D đổi món, W/S chọn thao tác, E hoặc Enter áp dụng ngay, B hoặc Esc về túi, I đóng. Trong túi, E trang bị món đã chọn.

| Thao tác | Chi phí | Tác dụng |
| --- | --- | --- |
| Temper | 10 xu lên Rare, 18 xu lên Legendary | +1 sát thương mỗi đòn và +1 cấp hiệu ứng. Món chưa có hiệu ứng nhận Bleed. |
| Bleed | 5 xu | Thêm sát thương đòn thứ ba |
| Leech | 5 xu | Hồi máu theo số mục tiêu trúng đòn thứ ba |
| Burn | 5 xu | Thêm sát thương kỹ năng |
| Sell | Nhận 2 / 4 / 7 xu theo phẩm chất | Bán ngay món nhặt được, trừ đồ đang trang bị và 8 món khởi đầu |

Đổi hiệu ứng giữ nguyên cấp hiện có, tối thiểu là 1. Xưởng chỉ tác động tới lượt hiện tại. Checkpoint ghi khi đi qua EXIT sang tầng kế tiếp. Tên dự án trong danh sách của Godot vẫn có 0.6 để giữ đường dẫn lưu cũ.

Kiểm tra xưởng bằng lệnh `godot --headless --fixed-fps 60 --script res://tests/workshop.gd --quit-after 100 -- fresh`. Khi chạy headless, có thể đặt MM_TEST_DIR tới một thư mục tạm có quyền ghi. Dùng cùng một thư mục cho cả ba bước kiểm tra lưu game.

## Hướng dẫn bản 0.6


Dùng Godot 4.8 Standard. Giải nén sang thư mục riêng, chọn Import và mở project.godot ở thư mục gốc. Bấm F5. Không cần chạy Python hoặc tạo lại sprite. Game dùng giao diện tiếng Anh, khung hình 640 × 360 phóng lên 1280 × 720.

## Thử ngay

Trong Mirror Room, bấm V rồi chọn hai số khác nhau từ 1 đến 6. Enter bắt đầu lượt thường. F vào thẳng The Mask Foundry để tập. Cũng có thể bấm F ở màn hình tiếp tục. Lượt tập không thay checkpoint và không nhận mảnh vĩnh viễn. R tập lại cùng seed, N quay về màn hình đầu.

Nhấn I sau khi kết thúc đòn. W/S chọn món rồi E trang bị vào ô đang dùng. Nếu món ở ô thứ hai, E chuyển sang ô đó. X chuyển nhanh giữa hai ô. Tám món cơ bản đều có trong túi để thử nghiệm. Đồ rơi có thêm độ hiếm và thuộc tính.

| Món | Tầm cơ bản (px) | Đặc điểm |
|---|---:|---|
| Short Sword | 83 | Ba nhịp cân bằng |
| Greatsword | 111 | Chậm, mỗi đòn đánh mạnh vào thanh thủ |
| Twin Daggers | 65 | Ra đòn nhanh, tăng sát thương nhịp cuối |
| Rapier | 112 | Cộng 2 sát thương khi xa hơn 75 px |
| Halberd | 139 | Quét lên cao |
| Whip-Chain | 159 | Kéo địch thường về gần |
| Scythe | 107 | Quét cả phía sau |
| Scepter | 202 | Xung xuyên nhiều mục tiêu |

Bleed cộng sát thương ở nhịp ba, Leech hồi máu ở nhịp ba, Burn tăng sát thương kỹ năng. Trong bản thử, Bleed và Burn tính ngay khi trúng. Phá thủ rồi dùng J trong 1,35 giây để nhận One More. Trúng điểm yếu bằng K phá thủ ngay khi địch hết miễn nhiễm.

## Điều khiển

- A/D di chuyển, Space nhảy hai lần, S + Space xuống bục, Shift lướt. Lướt đúng lúc để kích hoạt Perfect Dodge.
- J đánh liên tiếp, Q đổi mặt nạ, K dùng kỹ năng. 1/2/3 đổi trang phục ngoài menu. V chọn lại cặp tại Quiet Arcade.
- Thứ tự mặt nạ là Fox, Raijin, Oni, Zephyr, Nyx, Blank. Khi hết Identity, Lam vào Masquerade, sau đó mất kỹ năng trong 3 giây.
- E tương tác hoặc đi qua cổng. Tab mở bản đồ, M bật tắt âm thanh. R chơi lại lượt thường, N bắt đầu seed mới. Khi có checkpoint, C tiếp tục và N bỏ checkpoint.

## Hành trình

Ghost Market → Bell Roofs (cổng trên) hoặc Ash Canal (cổng dưới) → Mirror Court → The Mask Foundry. Hạ toàn bộ địch, chọn một Memory rồi sang phải. Qua Quiet Arcade để hồi phục, lấy đồ và mua sắm. Sau Memory cuối, Maskmaker xuất hiện, chuyển giai đoạn ở 80 và 40 HP. Quan sát vệt đỏ trên sàn trước khi boss đập xuống.

Bản này lưu riêng trong user://foundry06.save ở đầu tầng. Không nhập tiến trình v0.5. Tài liệu README-v05.md và DESIGN.md mô tả các bản cũ. Ưu tiên README.md hiện tại.

## Ghi chú triển khai

Giữ nguyên các PNG của bản do bạn chỉnh. scripts/boulevard.gd dựng phố mới, scripts/sockets.gd theo công thức của tools/gen_protagonist.py. Không chạy tools/bake.gd của bản cũ vì sẽ ghi lại atlas và điểm neo. Dùng main.tscn gốc. Bộ hiệu ứng PVFX dùng theo fx/LICENSE.txt. Nguồn và giấy phép các hình ảnh bổ sung cần được kiểm tra trước khi phát hành thương mại.

## Kiểm thử

Sau khi import, chạy từng lệnh trong thư mục game với Godot trong PATH. Các bài test dùng tệp lưu riêng. Bot dùng seed cố định để kiểm tra đường đi, không đánh giá độ khó thay người chơi.

~~~sh
godot --headless --fixed-fps 60 --script res://tests/emotion.gd --quit-after 300 -- test fresh seed=48126
godot --headless --fixed-fps 60 --script res://tests/check.gd --quit-after 700
godot --headless --fixed-fps 60 --script res://tests/masks.gd --quit-after 100 -- hub fresh
godot --headless --fixed-fps 60 --script res://tests/foundry.gd --quit-after 100 -- hub fresh
godot --headless --fixed-fps 60 --script res://tests/play.gd -- seed=48126 upper fresh
godot --headless --fixed-fps 60 --script res://tests/play.gd -- seed=48126 lower fresh
godot --headless --fixed-fps 60 --script res://tests/save.gd --quit-after 100 -- savecheck seed=43617
godot --headless --fixed-fps 60 --script res://tests/save.gd --quit-after 100 -- savecheck read
godot --headless --fixed-fps 60 --script res://tests/save.gd --quit-after 100 -- savecheck meta
~~~
