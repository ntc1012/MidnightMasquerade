# Từ tài liệu Dead Cells đến Midnight Masquerade 0.4.0

Ghi chú dành cho người thiết kế màn chơi. Đọc kèm “Tài liệu học tập Dead Cells” bản 14/12/2026 bạn cung cấp. Các con số, thử nghiệm và giả thuyết bên dưới thuộc về Midnight Masquerade. Phần tham khảo cuối bài dẫn lại các tài liệu đọc thêm trong bản gốc.

## 1. Xác định thứ tự trải nghiệm trước khi xếp địa hình

Từ mục 2 của tài liệu, điều quan trọng nhất là xác định những nơi người chơi phải đi qua và những nơi họ có thể chọn. Hãy viết một câu cho từng lựa chọn trước khi vẽ phòng.

**Ví dụ.** Lam đã dùng gần hết Identity nhưng còn đủ máu. Người chơi có sẵn sàng nhảy lên cổng trên để phục hồi Identity hay đi đường dưới cho nhanh? Nếu ở mọi lượt họ đều chọn cùng một cổng, hãy xem lại lợi ích hai nhánh trước khi thêm phòng mới.

| Điểm trên đường đi | Phần cố định trong 0.4 | Phần có thể đổi theo seed |
|---|---|---|
| Ghost Market | 3 đoạn, đánh xong mới mở 2 cổng | Bục, quái, vị trí mảnh và đồ rơi |
| Quiet Arcade lần 1 | Nghỉ, rương, quầy, cửa ra | Món trong rương, mặt hàng và giá |
| Bell Roofs hoặc Ash Canal | Người chơi chọn đường trên hoặc dưới | 3 đoạn thuộc tập lựa chọn của nhánh |
| Quiet Arcade lần 2 | Có thể bỏ qua các trạm | Mặt hàng, độ hiếm, thuộc tính |
| Mirror Court | Chọn Memory thứ ba, sau đó chạm trán Madam Market | Địa hình trận cuối, các lựa chọn Memory |

Hiện tại bộ sinh chỉ chọn mẫu trong từng vị trí. Vị trí khu an toàn và boss do mã chuyển cảnh quy định. Một số mẫu vẫn lặp giữa các khu. Nếu viết màn mới, nên phân biệt quy tắc bắt buộc, nhóm mẫu được dùng và điều kiện nối. Ví dụ, cổng trên tại Ghost Market cần chỗ đứng ở hàng 6, cột 17 trong đoạn cuối. Đổi hình mái nhưng quên chỗ đứng có thể làm mất cả một nhánh.

## 2. Thiết kế phản hồi để người chơi học được sau mỗi lần trượt

Mục 3 phân biệt nhận định từ đội phát triển với kỹ thuật phổ biến. Bảng dưới đây mô tả thử nghiệm riêng trong prototype.

| Tình huống | Dấu hiệu | Câu hỏi sau khi chơi |
|---|---|---|
| Gặp đèn lồng bay | Vạch ngắm trước khi bắn | Bạn biết cần né lúc nào hay chỉ né liên tục? |
| Nhìn thanh thủ trên quái | F màu cam và R màu xanh | Bạn nhận ra mặt nạ tương ứng trước khi mở bản đồ không? |
| Đánh trúng điểm yếu | Thanh thủ rỗng, thông báo Break và đồng hồ Encore | Bạn kịp bấm J trong 1,35 giây không? |
| Madam Market qua nửa máu | Act II, đổi điểm yếu, vùng báo đòn rộng hơn | Bạn hiểu vì sao vị trí đứng cũ trở nên nguy hiểm không? |

Khi thử nhịp giao tranh, giữ nguyên seed và chỉ thay một tham số. Ví dụ, thử hai lượt với thời gian Encore khác nhau. Ghi số lần kích hoạt, số lần tận dụng được và lý do bỏ lỡ. Nếu người thử không nhìn thấy thông báo, sửa tín hiệu trước khi tăng thời gian.

## 3. Tách ba loại tiến trình

Mục 4 gợi ý giữ động lực qua thất bại. Bản 0.4 có ba thời hạn rõ ràng.

- **Trong giao tranh.** Thanh thủ và cửa sổ Encore thuộc trạng thái chiến đấu.
- **Trong lượt.** Xu, trang bị, Memories và tuyến đường đi theo Lam qua từng tầng. Khi thoát, tiếp tục từ đầu tầng gần nhất. Một lần tải lại không khôi phục từng quái đã hạ giữa tầng.
- **Qua nhiều lượt.** Kho mảnh chỉ quyết toán khi thắng hoặc thua. Mỗi mảnh nhặt được cộng 1, mỗi 4 đối thủ hạ được cộng 1 và thắng cộng 3. Mốc 3 cho 4 xu đầu lượt. Mốc 8 thêm một món ít nhất Rare trong túi. R và N là chủ động bỏ lượt, không quyết toán mảnh.

**Điểm nên thử lại.** Phần thưởng hồi máu ở cổng dưới có thể kém hấp dẫn vì ngay sau cổng đã có trạm nghỉ. Thử cách thứ hai là cho trạm nghỉ hồi Identity hoặc nâng cấp khả năng né thay vì hồi cả hai tài nguyên. Đây là giả thuyết cân bằng, chưa đưa vào bản 0.4.

## 4. Hoạt ảnh và khả năng sửa nhanh

Mục 5 gợi ý tách bộ khớp và thời điểm xuất hình. Bản này vẫn dùng rig 2D, xuất atlas 15 cột × 10 hàng, giữ riêng thời gian đòn đánh trong mã. Khi thử nhịp mới, hãy chỉnh thời gian rồi xem frame tay vươn xa nhất có còn khớp với khoảnh khắc gây sát thương. Chưa có model Blender 3D hoặc normal map cho Lam.

## 5. Bài thử dành cho Game Director

1. Dùng seed 48126. Thử tuyến trên, lấy Memory 1. Ghi lại lúc nào bạn quyết định đổi mặt nạ lần đầu.
2. Chơi lại cùng seed, thử tuyến dưới. Giữ cách chọn đồ gần giống lần trước để quan sát riêng tác động của tuyến.
3. Thử seed 59888 tuyến trên. Bot đã thua khi đến Madam Market với 19 đối thủ thường và Elite bị hạ. Ghi xem bạn mất máu ở chợ, ở tầng giữa hay khi boss đổi pha.
4. Sau mỗi lượt ghi theo mẫu sau. Chỉ thay một yếu tố giữa hai lượt so sánh.

| Seed | Tuyến | Mốc đã mở | HP trước boss | Memory quan trọng nhất | Lý do mất máu | Một thay đổi cần thử |
|---|---|---|---|---|---|---|
| | | | | | | |

Kết quả kỹ thuật 0.4 với tài khoản thử mới, dùng 5 seed, mỗi seed 2 nhánh. Bot tới boss 10/10 lượt và thắng 9/10. Bot biết tọa độ đối thủ và có thể căn thời điểm né bằng dữ liệu nội bộ. Kết quả này không dự đoán độ khó đối với người chơi.

## 6. Mẫu viết một module

| Trường | Ví dụ thử nghiệm |
|---|---|
| Mã, vai trò | bell_low, đoạn giữa |
| Điều người chơi học | Đổi mặt nạ trước khi tiến vào tầm đèn lồng |
| Nền bắt buộc | Hai đầu nối cùng mặt đường ở hàng 9 |
| Lối tùy chọn | Hai bục dẫn lên mảnh hồi máu |
| Mối nguy | Đèn lồng canh lối cao, quái mặt đất chặn đường ngắn |
| Cờ truyện, lời thoại | Tác giả điền sau |
| Điều kiện đạt | Cả hai lối đi qua được và không có đòn đánh ngoài tầm nhìn lúc vào |

Đây là ví dụ để soạn kịch bản. Tên bell_low chưa có trong dữ liệu game.

## Đọc thêm theo danh mục tài liệu bạn gửi

- [Sébastien Bénard — The Level Design of Dead Cells, a hybrid approach](https://deepnight.net/tutorial/the-level-design-of-dead-cells-a-hybrid-approach/)
- [GDC — Bài nói của Sébastien Bénard năm 2019](https://gdconf.com/article/get-game-design-tips-and-tricks-from-dead-cells-co-creator-at-gdc-2019/)
- [Thomas Vasseur — Using a 3D pipeline for 2D animation in Dead Cells](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-)
