# Mẫu biên soạn màn chơi

## Cấu trúc đang chạy

Một lượt đi qua 4 tầng và 12 đoạn. Có 5 khu với 16 mẫu đoạn. Mỗi khu ráp 3 đoạn ngang, mỗi đoạn dài 20 ô, mỗi ô 32 px. Khu đầu có 2 cổng ở cùng cột, phân biệt bằng độ cao. Seed chọn mẫu tại từng vị trí.

Từ v0.11.0, hàng 9 có vực ở cột 18–20 và cầu ở cột 37–41, tính từ 0 trên toàn khu. Bộ sinh đặt bục qua vực ở hàng 6. Đường trên bắt đầu từ bục cao nhất của đoạn giữa, mỗi bậc cao thêm 64 px. Vị trí mảnh thứ hai chuyển lên đỉnh. Các ô va chạm và phần trang trí dùng chung thông số trong `scripts/routes.gd`.

| Tầng | Khu | Mở đầu | Giữa | Cuối |
|---|---|---|---|---|
| 1 | Ghost Market | arch / arcade | bell / stairs / gallery | crossing / lanes |
| 2A | Bell Roofs | stairs / bell | bridge / eaves | crossing / lanes |
| 2B | Ash Canal | canal / kiln | gallery / arcade | lanes / crossing |
| 3 | Mirror Court | eaves / kiln | canal / bridge / stairs | court / shrine |
| 4 | Mask Foundry | moulds / arch | press / kiln | forge / lanes |

## Phiếu trống cho tác giả

Nhân bản phần này cho từng khu. Dùng mã ngắn không dấu để nối với dữ liệu game sau này.

| Trường | Nội dung của bạn |
|---|---|
| Mã khu, tên, tầng | |
| Sự kiện Lam phải chứng kiến | |
| Điều kiện vào và cờ truyện cần có | |
| Đoạn mở đầu bắt buộc | |
| Đoạn giữa có thể thay nhau | |
| Cặp đoạn không được đứng cạnh nhau | |
| Khoảnh khắc nghỉ, lựa chọn hoặc thử thách | |
| Quái, địa hình, mối nguy | |
| Đoạn kết bắt buộc và điều kiện mở cửa | |
| Cửa trên, cửa dưới, đích và đánh đổi | |
| Ký ức, phần thưởng, tác động ngoài lượt | |
| Khi trở lại sau thất bại | |
| Seed và lỗi muốn tái hiện | |

## Thử thay đổi bố cục

Ví dụ từ scripts/routes.gd

~~~gdscript
"arch":[[[5,7,4],[10,5,4],[15,7,3]],[[0,10],[1,16]],[6,7]]
~~~

- Nhóm đầu là các bục theo thứ tự cột đầu, hàng và chiều dài. Hàng 7 cao hơn mặt đường 64 px. Hàng 5 cao hơn 128 px, cần bục trung gian. Cột từ 0 đến 19.
- Nhóm hai là các cặp loại quái và cột. 0 là người bán hàng, 1 là đèn bay, 2 là xe. Quái có thể đi qua ranh giới đoạn.
- Cặp cuối là cột và hàng của bục có tinh thể. Điểm xuất hiện ở giữa ô, cao hơn bục 24 px.
- Thêm một bản sao có mã khác vào PARTS rồi thêm mã vào danh sách slots tương ứng của ZONES. Nếu muốn luôn có một đoạn, cho vị trí đó đúng một lựa chọn. Giữ bục hàng 6 tại cột 17 của đoạn cuối tầng 1 để lên được cổng trên.
- Khi đổi số mẫu, cập nhật điều kiện đếm ở tests/check.gd. Seed chỉ tái hiện cùng bố cục nếu dữ liệu và bộ sinh không đổi.

Các cờ truyện, điều kiện ghép nâng cao và hội thoại trong phiếu là chỗ dành cho kịch bản tương lai. Hiện vị trí cổng, chuyển khu, phần thưởng và độ dài 3 đoạn được quy định trong scripts/market.gd.
