# Midnight Masquerade V2 · Tịch Thành · v0.4.0

Bản chơi thử Tháp Giờ Hành Chính. Chạy Play.cmd trên Windows nếu có Godot 4.8 trong Downloads hoặc godot trong PATH. Có thể mở project.godot hoặc chạy `godot --path .`. Gói mã nguồn không kèm engine.

Nhấn Enter đến ga, Enter lần nữa vào tầng đầu. Hai phòng đầu giới thiệu Người Gật Đầu và Máy Nhắc Việc. Phòng thứ ba kết hợp họ với Kẻ Giữ Cửa. Phòng cuối là trận Trưởng Phòng Mỉm Cười. Máu và thời gian cảm xúc còn lại được giữ khi chuyển tầng. Enter chơi lại sau khi thắng hoặc thua.

## Cảm xúc và nâng cấp

- Trong 8 giây, chịu hai đòn gây mất máu để kích hoạt Giận, hoặc có hai lần né hay phản đòn trong 55 ms đầu để kích hoạt Buồn. Mỗi trạng thái kéo dài 9 giây chiến đấu và cấp hai lượt phép. Không cộng dồn hay đổi trạng thái trong lúc hiệu lực.
- Giận tăng 50% sát thương kiếm và gấp đôi sát thương phải nhận. Sóng chém đi theo hướng Phong nhìn, phá được khiên.
- Buồn giảm tốc di chuyển 26%, mở rộng thời gian đỡ lên 185 ms. Gai nước nhắm vào kẻ địch gần nhất, làm chậm các mục tiêu trong vùng.
- Sau ba phòng đầu, Hạ đưa ba lựa chọn cố định mỗi lần từ sáu món. Chọn một bằng 1, 2, 3 hoặc Enter để chọn món đầu tiên. Cặp lồng hồi máu tức thì. Các món khác tồn tại đến cuối lượt.
- Trưởng Phòng Mỉm Cười có 300 máu. Né cú đóng dấu, phản giấy, tránh đường lao tới và nhảy khỏi vết nứt trước khi trần sập. Đồng hồ đổi sang 18:00 khi thắng.

| Phím | Chức năng |
|---|---|
| A / D hoặc ← / → | Di chuyển |
| J | Chém xuống → chém ngược → đâm lao → xoay chém. Bấm một lần cho mỗi nhát |
| W rồi J | Nhảy và chém trên không |
| Shift | Né, có thể hủy pha thu đòn của combo đất |
| K rồi J | Phản đòn rồi phản kích |
| E | Sóng chém hoặc Gai nước khi còn lượt phép |
| Space / R / Esc | Tạm dừng / về ga bắt đầu lại / thoát |
| F1 | Vào hoặc rời phòng thử chuyển động, bảo toàn lượt đang chơi |
| F2 / F3 / M | Bật tắt rung, chớp, âm thanh |

Trong phòng thử, Tab tự diễn, B đổi giữa bóng đen và bộ xương, Z phóng to, V bật tắt vệt chém, S quay chậm, Space dừng, dấu chấm tiến từng khung. H, F, L lần lượt diễn thử trúng đòn, ngã và phản kích.

## Nhịp chiến đấu

100 máu. Khi trúng đòn, tối đa 60% sát thương có thể hồi bằng cách đánh trả trong 2 giây. Mỗi đòn thường hồi 4, đòn kết hoặc phản kích hồi 8 trong phần máu hổ phách. Đánh vào lúc địch lấy đà để phá thế. Khiên chặn kiếm từ trước cho tới đòn kết. Phản giấy có thể đánh trúng đối thủ khác trên đường về.

- Đệm phím 180 ms. Điểm nối lần lượt 240, 235, 288 ms. Đòn thứ ba tiến 42 px.
- Rời mép bậc vẫn có thể nhảy trong 100 ms. Né bất tử 120 ms.
- Phản đòn 120 ms, hoàn hảo trong 55 ms đầu. Bấm J trong 600 ms sau khi đỡ thành công.
- Dừng hình 45 ms cho đòn thường, 95 ms cho đòn nặng.

## Kiểm tra

Chạy từng tệp bằng `godot --headless --script tests/<tên>.gd`. check kiểm tra chuyển động, combat kiểm tra đỡ đòn và hồi máu, office kiểm tra ba quái, emotions kiểm tra giới hạn và cái giá của cảm xúc, audio kiểm tra luồng âm thanh, run mô phỏng thua, chơi lại và hoàn thành bốn phòng. Để ghi video tự chơi, tạo thư mục captures rồi chạy `godot --fixed-fps 60 --write-movie captures/tich.avi --script tests/run.gd -- film movie`.

## Nguồn

- Hình học nhân vật, quái, nền và hiệu ứng được dựng bằng mã Godot. Cách giải khớp hai đoạn kế thừa từ thử nghiệm Vigil IV. Không nhập sprite cũ.
- Âm thanh PCM do feedback.gd tổng hợp, bao gồm mưa, gió, tiếng máy, âm báo loa và va chạm. Chưa có lời thoại thu âm hay nhạc nền.
- [Hồ sơ Tịch Thành](TICH_THANH.md) ghi hướng truyện và lộ trình ban đầu. Mốc v0.4.0 gộp Giận, Buồn, nâng cấp và trận trùm công sở. Nhánh midnight-v2 độc lập với mốc legacy-v0.29.6.
