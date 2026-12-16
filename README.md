# Midnight Masquerade v0.17.1 | Weapon Overhaul

Roguelite hành động theo phòng, chạy bằng Godot 4.8. Mở `project.godot`, bấm F5 và chọn một vũ khí dùng suốt lượt. Tên thư mục lưu cũ được giữ nguyên.

- **1 · Short Sword** đánh nhanh và dễ nối combo trên không.
- **2 · Greatsword** chậm hơn, tầm xa hơn, trừ hai điểm guard. Đòn thứ ba và đòn tích lực quét cả phía sau.
- **3 · Twin Blades** đánh nhanh nhất. Đòn thứ ba và đòn tích lực chạm hai lần, mỗi lần kích hoạt hiệu ứng thẻ đòn đánh.
- **4 · Longbow** bắn tên ngang theo hướng nhìn. Đòn thứ ba và đòn tích lực xuyên nhiều mục tiêu.
- **5 · Iron Fists** tầm ngắn, cộng 2 sát thương lên địch vỡ giáp. Đòn cuối đẩy lùi mạnh.

Với Adventurer, màn chọn phát thử động tác của từng vũ khí. Kiếm dùng tư thế cầm và chém theo từng khung hình. Cung có động tác giương và nhả dây trên mặt đất lẫn trên không.

Thẻ đòn đánh đổi màu hiệu ứng và chọn mẫu kiếm theo nguyên tố khi có bộ ảnh cục bộ. Cấp II thêm các hạt sáng quanh tay.

## Một đêm ở chợ

Đi qua tám phòng rồi đấu Madam Market. Mỗi lượt có hai lần được chọn ghé Auntie Ba ở phòng 3 và 6. Phòng 4 và 8 có mini-boss. Dùng phím số để chọn lối. Hai thanh kiếm cho biết phòng săn hồi 1 HP, đồng vàng thưởng 9 coin, hai mũi tên thưởng 8 EXP. Quái thường cho 10 EXP và 3 coin, mini-boss cho 20 EXP và 5 coin. Trong shop, bấm 1–3 để mua, Enter để rời đi.

Cần 30 EXP cho lần lên cấp đầu tiên, sau đó mỗi mốc tăng 5 EXP. Khi lên cấp, thời gian dừng để chọn một trong ba thẻ. Thẻ cùng ô thay thế thẻ cũ. Nếu đủ EXP cho nhiều cấp, chọn lần lượt trước khi đi tiếp.

Có 32 thẻ thuộc 8 nguyên tố. Khi hai ô trở lên cùng nguyên tố, tất cả thẻ đó tự lên cấp II. Nếu chỉ còn một thẻ thuộc nguyên tố đó, thẻ trở về cấp I. Mỗi lần lên cấp có ba ô và ba nguyên tố khác nhau để chọn. Từ lần thứ hai luôn có lựa chọn ghép cặp nếu chưa đủ bốn thẻ cùng nguyên tố. Xem trang bị bằng Tab.

| Nguyên tố | Đòn đánh | Nội tại | K | U |
|---|---|---|---|---|
| Ember | +1 sát thương | Hồi 1 HP sau 4 mạng | Nổ gần | Lửa toàn phòng |
| Frost | Làm chậm | Hồi lướt nhanh | Đóng băng | Bão tuyết và miễn thương |
| Storm | Đòn thứ ba lan điện | Chạy nhanh hơn 18% | Sét tầm xa | Sấm toàn phòng |
| Wind | Đẩy lùi | Tăng tốc nhảy | Đẩy và xóa đạn | Lốc hút và xóa đạn |
| Shadow | +2 khi địch còn tối đa nửa máu | Miễn thương lâu hơn sau khi trúng đòn | Hút máu | Kết liễu địch yếu |
| Holy | Phá giáp thêm 12 năng lượng | Chặn 1 đòn mỗi phòng | Nhận khiên | Hồi 2 HP |
| Venom | Độc 3 nhịp | Né hoàn hảo gây độc | Mây độc | Độc toàn phòng |
| Tide | Kéo gần | Hạ quái giảm 1 giây hồi K | Hút địch | Sóng hồi ngay K |

K cần thẻ kỹ năng và hồi sau 4 giây. U cần thẻ chiêu cuối và 100 năng lượng. Đánh trúng hồi 9, phá giáp cận chiến thêm 10, né hoàn hảo hồi 15. Không còn ID.

## Điều khiển

| Phím | Chức năng |
|---|---|
| A D, Space, Shift | Di chuyển, nhảy đôi, lướt |
| J, giữ L, S + J trên không | Combo, tích lực, bổ xuống |
| K, U | Kỹ năng và chiêu cuối từ thẻ |
| Tab, I, T | Bản đồ và thẻ, nhật ký cảm xúc, thông tin địch |
| M, R, N | Âm thanh, chơi lại seed, lượt mới |

Chú ý manh mối dưới thanh máu. Nhật ký lưu những cảm xúc đã khám phá trong `user://discoveries14.save`. Mỗi lượt mới đặt lại vũ khí, thẻ, coin và EXP. Bản này không đọc hay ghi đè checkpoint tuyến đường của v0.13.

## Asset cục bộ

Game dùng Adventurer khi có gói cục bộ, sau đó ưu tiên Male Hero của Ozzbit Games (cá nhân phi thương mại). Khi có cả hai, nhấn V trước khi chọn vũ khí để đổi nhân vật. Nếu thiếu cả hai, game chạy độc lập bằng Soldier.

Chạy `python tools/import_combat.py` để nhập `Adventurer-1.5.zip` và bốn lớp âm thanh từ `FREE_01_Fantasy_RPG_Magic_Starter_Kit_200_WAV.zip` nếu có. Thư mục nguồn mặc định là Downloads, có thể truyền thư mục khác làm đối số.

Cùng công cụ nhập thêm `Adventurer-Bow.zip`, `Adventurer-Hand-Combat.zip`, `File.png`, `File (1).png` và `File 2022.png` nếu có trong thư mục nguồn. Thiếu bộ hình cục bộ vẫn chơi được cả năm vũ khí.

Chạy `python tools/import_emotion.py` trước khi mở Godot để nhập thêm sprite và âm thanh từ Downloads. Có thể truyền đường dẫn thư mục khác làm đối số.

- `Monsters_Creatures_Fantasy.zip` và `Monsters Creatures Fantasy 2.zip`
- `Necromancer_creativekind-Sheet.png`
- `FREE_01_Fantasy_RPG_Magic_Starter_Kit_200_WAV.zip`

Bộ hiệu ứng nguyên tố PVFX Foundry đã đi kèm game. Để dùng thêm 32 icon Quintino Pixels và 24 âm thanh Fantasy RPG Magic, chạy `python tools/import_skills.py` trước khi mở Godot. Công cụ dùng 7-Zip và nhận hai đối số tùy chọn theo thứ tự `skill_icons_by_quintino_pixels.rar` và `FREE_01_Fantasy_RPG_Magic_Starter_Kit_200_WAV.zip`. Mặc định công cụ tìm cả hai ở Downloads. Nếu thiếu gói cục bộ, game dùng hình trích từ hiệu ứng và âm thanh có sẵn.

Xem nguồn asset trong [ASSET_MANIFEST.md](ASSET_MANIFEST.md) và điều khoản PVFX trong [fx/LICENSE.txt](fx/LICENSE.txt).

## Kiểm thử

Chạy `godot --headless --import` rồi `python tools/test_night.py godot`. Có thể thay godot bằng đường dẫn đến bản console. Mỗi bài dùng thư mục lưu tạm. Bài play mô phỏng các cuộc chạm trán bằng cách đặt nhân vật cạnh mục tiêu, không đo độ khó khi chơi thực tế.
