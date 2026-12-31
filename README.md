# Midnight Masquerade V2 · v0.1.0

Phòng thử chuyển động Godot 4.8. Khung hình 640 × 360, nhân vật cao khoảng 48 px. Chạy Play.cmd trên Windows hoặc mở project.godot bằng Godot 4.8. Có thể chạy từ dòng lệnh với `godot --path .`.

| Phím | Chức năng |
|---|---|
| A / D hoặc ← / → | Chạy và đổi hướng |
| J | Chém xuống. Bấm lại khi đang chém để nối nhát ngược lên |
| Tab | Chạy hoặc thoát demo, gồm góc nhìn thường và phóng to |
| Z / V | Phóng to tại chỗ / bật tắt vệt kiếm |
| Space / . / S | Dừng / tiến 1 khung 60 Hz / chậm 32% |
| R / Esc | Đặt lại / thoát |

## Mốc thử nghiệm

Đánh vào không khí. Kiếm luôn hiện. Chưa có quái, sát thương, hit-stop hay hệ cảm xúc. Nền thành phố là phông tĩnh để xem tương phản. Khi phóng to, vị trí hiển thị được giới hạn để nhìn trọn nhân vật ở rìa.

- player/motion.gd chứa tư thế, giải khớp hai đoạn và đồng hồ combo. Kế thừa cách tính IK từ Vigil IV, mọi tư thế được đặt thủ công cho tỉ lệ mới. Không nhập sprite cũ, clip Mixamo hoặc tài nguyên ngoài.
- stage.gd điều khiển và vẽ hình học. Cửa sổ vệt kiếm 102–160 ms và 83–145 ms. Nhát đầu 396 ms, nhát sau 459 ms. Điểm nối 240 ms, đệm 180 ms trước điểm nối, nhận nối muộn tới 310 ms. Bấm sau đó có thể đệm chuỗi mới.
- Chạy `godot --headless --script tests/check.gd` để kiểm tra chuyển động, chiều dài kiếm, tầm chân, hướng và đệm phím. Tạo thư mục captures rồi chạy `godot --fixed-fps 60 --disable-vsync -- capture` để xuất demo.

Bản cũ ở nhánh main, mốc legacy-v0.29.6. V2 có lịch sử riêng trên nhánh midnight-v2.
