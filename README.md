# Midnight Masquerade V2 · v0.3.0

Phòng thử chuyển động riêng cho Godot 4.8, màn hình 640 × 360. Khởi động Play.cmd trên Windows hoặc mở project.godot. Có thể chạy `godot --path .` tại thư mục này.

| Phím | Chức năng |
|---|---|
| Tab | Xem demo cả tốc độ thường và quay chậm, hoặc trở về điều khiển tay |
| A / D hoặc ← / → | Di chuyển |
| J | Bấm từng lần để nối bốn đòn kiếm |
| W / Shift / K | Nhảy / né / diễn thử phản đòn |
| H / F / R | Diễn thử trúng đòn / ngã và nằm lại / đặt lại |
| B / Z / V | Đổi silhouette và stickman / phóng to / bật tắt vệt kiếm |
| Space / . / S | Tạm dừng / bước 1 khung 60 Hz / giảm tốc còn 32% |
| Esc | Thoát |

## Chuỗi kiếm

| Đòn | Thời lượng nếu đứng riêng | Pha ra đòn | Mốc nối | Nối muộn đến |
|---|---:|---:|---:|---:|
| Chém xuống | 396 ms | 102–160 | 240 | 310 |
| Chém ngược | 459 ms | 83–145 | 235 | 309 |
| Đâm lao 42 px | 464 ms | 135–217 | 288 | 366 |
| Xoay chém ngang | 666 ms | 212–335 | — | — |

Đệm phím 180 ms trước mốc nối. Nếu bấm trong cửa sổ nối muộn, đòn kế tiếp lấy tư thế hiện tại làm điểm đầu. Có thể né hủy trong pha thu. Sau đòn 4, đệm phím cuối pha thu sẽ mở chuỗi mới.

Nhân vật khoảng 48 px. Hai chế độ vẽ dùng chung dữ liệu tư thế và IK trong player/motion.gd. player/silhouette.gd dựng hình học, tay chân xa nhạt hơn, khăn và tà áo theo lịch sử khoảng 2 khung. Mũi kiếm khi xoay được chiếu theo cung elip. Phông thành phố tĩnh để thử tương phản. Tất cả được vẽ bằng code trong dự án, không nhập ảnh hay chuyển động bên ngoài. Cách tính IK kế thừa từ Vigil IV.

Đây là bản chuyển động. Chưa có quái, va chạm chiến đấu, khung bất tử, sát thương hay hiệu ứng cảm xúc. Phản đòn, trúng đòn và ngã hiện chỉ là hoạt ảnh. Khi phóng to, vị trí hiển thị được giới hạn để nhìn trọn nhân vật ở rìa.

Chạy `godot --headless --script tests/check.gd` để kiểm thử. Tạo thư mục captures rồi chạy `godot --fixed-fps 60 --disable-vsync -- capture` để ghi PNG demo. Lệnh ghi lại các tệp trùng tên trong captures.

Nhánh midnight-v2 có lịch sử riêng. Bản cũ nằm ở main, thẻ legacy-v0.29.6.
Phong • J khi nhảy để chém trên không. L xem thử phản kích. Hồ sơ thế giới trong TICH_THANH.md.
