# Midnight Masquerade | Reverie v0.5.0

Bản thử combat và ghép khu vực cho Godot 4.8. Giải nén vào thư mục mới, Import project.godot, đợi nhập tài nguyên rồi bấm F5. Cây cảnh được dựng lúc chạy. Game dùng Compatibility với khung hình 640 × 360, phóng lên 1280 × 720. Không cần Python để chơi.

## Lượt chơi đầu tiên

Trong Mirror Room, dùng A/D đi đến Auntie Ba hoặc Master Do và nhấn E để trò chuyện. Bấm V rồi chọn hai số khác nhau từ 1 đến 6. Nhấn Enter để vào chợ. Tại Quiet Arcade có thể nhấn V để chọn lại cặp. Dùng S + Space để thả người xuống từ bục cao.

| Phím | Mặt nạ | K | Khi chuyển sang bằng Q |
| --- | --- | --- | --- |
| 1 | Fox | Gây nổ | Tăng sức mạnh đòn kế |
| 2 | Raijin | Lướt xuyên đội hình | Hồi lướt |
| 3 | Oni | Đóng băng địch thường | Miễn thương ngắn |
| 4 | Zephyr | Bật lên, đẩy địch và xóa đạn | Hồi một lần nhảy |
| 5 | Nyx | Tốn 1 HP, hút máu nếu trúng | Chuẩn bị đòn hút máu |
| 6 | Blank | Hồi 20 Identity | Hồi 5 Identity |

Chữ F, R, O, Z và N trên thanh thủ ứng với năm mặt nạ đầu. Nếu thiếu hệ phù hợp, dùng đòn thường để phá thủ. Mặt nạ Blank vẫn dùng được kỹ năng khi ở trạng thái thường. Khi hết thời gian Masquerade, mọi mặt nạ đều bị khóa tạm thời.

Reverie bổ sung cảnh riêng cho Bell Roofs, Ash Canal, Mirror Court, ánh sáng động và nhạc cho phòng gương, hành trình và boss. scripts/performance.gd điều khiển phần trình diễn. scripts/sockets.gd lưu vị trí đầu và tay theo khung hình. tools/sets.py tạo cảnh, tools/nocturnes.py tạo nhạc với NumPy và imageio-ffmpeg. Chỉ cần Godot để chơi. Ghi chú nghiên cứu v0.4 được giữ lại để tham khảo.

## Thử một lượt

- A/D di chuyển, Space nhảy hai lần. Shift lướt. Nếu chạm đòn trong khoảng 0,105 giây đầu khi lướt, Lam được Perfect Dodge, hồi dash và cường hóa đòn kế. Khi ở trạng thái thường, Lam còn hồi 15 Identity.
- J nhấn từng nhịp ba lần. Có thể nhập sớm tối đa 0,18 giây. Đòn thứ ba đẩy lùi và gây choáng lâu hơn. X đổi Edge và Lance khi kết thúc đòn. Lance đánh xa hơn, thêm một sát thương và mất thêm 23% thời gian.
- Q đổi giữa hai mặt nạ đã chọn. Chuyển sang Fox cường hóa một đòn, sang Raijin hồi dash. K dùng kỹ năng hướng theo mặt Lam. Fox gây nổ gần mục tiêu, Raijin lướt qua đội hình. Phím 1/2/3 thay trang phục độc lập với Q.
- Ngoại trừ Blank, K thường tốn 25 Identity dù đánh hụt. Khi về 0, Lam có 8 giây Masquerade, gây nhiều sát thương hơn, hồi chiêu nhanh hơn và chịu gấp đôi sát thương. Kết thúc là 3 giây mất kỹ năng (Blank), khóa Q và K. Sau đó hồi 65 Identity. Đánh trúng trong Blank hồi thêm 5 mỗi mục tiêu. Hai mốc mặc định 25 ID và 8 giây có thể thay đổi theo Memories. Hiện chỉ có Identity trong lượt.
- Thu thập tinh thể xanh để hồi 1 máu. Hạ mỗi 4 quái cũng hồi 1 máu. Hạ hết địch trong tầng mới mở cổng bên phải. Tại Ghost Market đứng trên bục cuối, nhấn E để vào Bell Roofs và hồi Identity. Đứng ở mặt đường, nhấn E để vào Ash Canal và hồi máu. Hai đường đều đến Mirror Court. Sau khi dọn tầng này và chọn Memory, hạ Madam Market để thắng.
- Tab mở sơ đồ và dừng logic chiến đấu. M bật tắt tiếng. R chơi lại seed hiện tại, N tạo seed khác. Để tái hiện video, khởi chạy Godot với đối số sau dấu phân cách -- seed=48126 (hay nhập trong Run Settings).

## Tính năng Encore

- Thanh thủ F cần Fox, R cần Raijin. K đúng điểm yếu sẽ phá thanh thủ. Đòn thường cũng bào thanh này. Bấm J sau Break trong 1,35 giây để nhận sát thương cộng thêm. Chữ R trên quái là Raijin, phím chuyển mặt nạ là Q.
- Đồ rơi tự vào túi. I mở túi khi hết đòn. W/S hoặc mũi tên chọn đồ, E trang bị, Esc đóng. Có một ô cho mỗi loại, X chuyển nhanh. Độ hiếm cộng 0, 1 hoặc 2 sát thương. Reach tăng tầm, Tempo giảm thời gian đòn, Echo tăng sát thương Encore.
- Mỗi khu có một Elite. Hạ hết quái mở màn chọn 1 trong 3 Memories bằng 1/2/3. Có 9 Memories, hiệu lực tới hết lượt.
- Sau khi qua cổng, đi ngang trong Quiet Arcade. E ở Rest để hồi, Cache để nhận đồ, Shop để xem giá rồi E mua hoặc Esc bỏ qua. E tại Exit để sang tầng. Mỗi trạm chỉ dùng một lần. Xu chỉ dùng trong lượt.
- Lưu tự động khi bắt đầu tầng. Mở lại rồi C để tiếp tục hoặc N để bỏ checkpoint. Nếu thoát trong Quiet Arcade, checkpoint vẫn ở đầu tầng trước. File user://reverie05.save riêng cho phiên bản này. R/N không nhận thưởng. Thua hoặc thắng nhận mảnh vĩnh viễn như mô tả trong Dead-Cells-Study-v04.md.
- Tệp scripts/ledger.gd quản lý trang bị, Memories và lưu. scripts/madam.gd vẽ boss. Mẫu soạn kịch bản trong DESIGN.md cùng ghi chú áp dụng ở Dead-Cells-Study-v04.md.

## Nguồn và kiểm thử

- scripts/routes.gd chứa PARTS, ZONES và hàm ghép. scripts/market.gd dựng TileMapLayer, chiến đấu, chuyển cảnh, HUD. scripts/cloth.gdshader xử lý màu trang phục. tools/rig.gd và tools/bake.gd xuất atlas 3 bộ trang phục, mỗi bộ 15 cột × 10 hàng. tools/city.py và tools/actors.py là nguồn tạo cảnh, quái và âm thanh từ phiên bản trước. Hai script tùy chọn này cần Pillow và NumPy. Chạy lại sẽ ghi đè tài nguyên.
- fx chứa 11 hiệu ứng dạng lưới từ PVFX Foundry 1.3 do người dùng cung cấp. Giấy phép CC0 trong fx/LICENSE.txt. Không gói Male Hero Free, SATYR hoặc Super Pixel Effects Gigapack.
- Sau khi import, chạy trong thư mục dự án với Godot trong PATH. Kiểm tra dòng kết quả và cả lỗi assertion. Chế độ headless bỏ qua phát âm thanh.

~~~sh
godot --headless --fixed-fps 60 --script res://tests/masks.gd --quit-after 100 -- hub fresh
godot --headless --fixed-fps 60 --script res://tests/check.gd --quit-after 600
godot --headless --fixed-fps 60 --script res://tests/play.gd -- seed=48126 upper fresh
godot --headless --fixed-fps 60 --script res://tests/play.gd -- seed=48126 lower fresh
godot --headless --fixed-fps 60 --script res://tests/save.gd --quit-after 60 -- savecheck fresh seed=43617
godot --headless --fixed-fps 60 --script res://tests/save.gd --quit-after 60 -- savecheck fresh read
godot --headless --fixed-fps 60 --script res://tests/save.gd --quit-after 60 -- savecheck meta
~~~

Bot thử dùng cùng thao tác kỹ năng, đòn đánh và chuyển tầng với người chơi, có hỗ trợ chọn hướng di chuyển. Nó không đánh giá được mức khó hay cảm giác điều khiển của người thật.