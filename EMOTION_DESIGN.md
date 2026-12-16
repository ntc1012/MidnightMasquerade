# Hệ thống Cảm xúc và Phản ứng nguyên tố

Mã nguồn: `scripts/emotion.gd`. Test: `tests/emotion.gd`.

## Ý tưởng

Mặt nạ không còn là một ô skill. Mỗi mặt nạ là một **cảm xúc** mà nhân vật phải nuôi bằng cách chơi đúng kiểu cảm xúc đó, và cảm xúc càng mạnh thì cách chiến đấu càng đổi. Đồng thời mỗi đòn đánh mang **nguyên tố** của mặt nạ đang đeo, nên đổi mặt nạ giữa chuỗi đòn là cách chính để gây **phản ứng nguyên tố**.

Vòng lặp cốt lõi: nuôi cảm xúc, để lại aura, đổi mặt nạ, đánh tiếp để gây phản ứng, phản ứng lại nuôi cảm xúc.

## Cảm xúc, nguyên tố và cách nuôi

| Mặt nạ | Cảm xúc | Nguyên tố | Nuôi bằng |
|---|---|---|---|
| Fox | Anger (Giận) | Lửa | đánh trúng +5, bị đánh +24, hạ quái +8, Break +6 |
| Raijin | Joy (Vui) | Sét | dash +9, né hoàn hảo +22, hạ quái +12, Break +8, phản ứng +10 |
| Oni | Sorrow (Buồn) | Băng | bình tĩnh +6/giây (2 giây không bị đánh), Break +16, phản ứng +10 |
| Zephyr | Serenity (Thanh thản) | Gió | ở trên không +9/giây, dash +6, né +10, đánh trúng +2.5, phản ứng +10 |
| Nyx | Dread (Sợ hãi) | Bóng tối | bị vây từ 2 quái trở lên +8/giây, bị đánh +10, hạ quái +7, né +12, phản ứng +10 |
| Blank | Numb (Vô cảm) | không | không có mood, không có nguyên tố |

Chỉ cảm xúc của mặt nạ đang đeo được nuôi. Mood có ba mốc ở 30, 60 và 90, tương ứng Lv1, Lv2, Lv3. Cảm xúc đang đeo bắt đầu giảm sau 1,5 giây không được nuôi. Cảm xúc không đeo giảm nhanh gấp 1,5 lần. Tốc độ giảm mỗi giây: Anger 3.5, Joy 3, Sorrow 1.5, Serenity 2.5, Dread 3.

Khi đổi mặt nạ (Q), cảm xúc mới nhận 40% mood của cảm xúc cũ nếu cao hơn mức hiện có, nên đổi mặt nạ không làm mất đà.

## Tác dụng theo cấp

| Cảm xúc | Mỗi cấp | Lv3 |
|---|---|---|
| Anger | đòn nặng (kết combo, charge, Greatsword) +Lv sát thương | đòn thường +1, Break làm cháy quái xung quanh 90 px |
| Joy | chạy +4%, thời gian hồi dash -8% | hạ quái làm K hồi ngay |
| Sorrow | skill rẻ hơn 3, 6, 10 ID, +Lv sát thương lên quái đóng băng hoặc vừa Break | Break cho 0,35 giây bất tử (từ Lv2) |
| Serenity | nhảy cao +3%, +Lv sát thương khi đánh trên không | phản ứng khôi phục cả hai lần nhảy |
| Dread | +Lv sát thương lên quái dưới nửa máu | hạ quái cho 0,4 giây bất tử |

Chi phí tối thiểu của skill luôn là 5 ID.

## Aura và phản ứng

Mỗi đòn đánh thường mang nguyên tố mặt nạ đang đeo. Skill và Ultimate vẫn mang nguyên tố như trước. Trúng đòn nguyên tố để lại **aura** 4 giây (cộng 0,5 giây mỗi cấp của cảm xúc đó) trên quái. Nguyên tố **khác** rơi vào quái đang có aura sẽ gây phản ứng và xóa aura. Cùng nguyên tố chỉ làm mới aura.

Đòn thường trúng đúng điểm yếu trừ thêm 1 guard (không Break ngay như skill).

Sát thương và hiệu ứng phản ứng nhân với `1 + 0.25 × cấp cao nhất của hai cảm xúc liên quan`.

| Cặp | Tên | Hiệu ứng (trước khi nhân) |
|---|---|---|
| Lửa + Sét | Overload | +3 lên mục tiêu, nổ 2 sát thương trong 76 px, đẩy lùi |
| Lửa + Băng | Shatter | +3 (+2 nếu đang đóng băng), trừ thêm 2 guard |
| Lửa + Gió | Cinderstorm | +2, đốt cháy mọi quái trong 120 px và gây 1 sát thương |
| Lửa + Bóng | Wither | +3, hồi 1 HP (tối đa mỗi 2,5 giây) |
| Sét + Băng | Superconduct | +2, trừ thêm 2 guard, quái chịu +1 sát thương trong 3,5 giây |
| Sét + Gió | Arc Gale | +2, nhảy sang tối đa 2 quái trong 170 px, mỗi quái 2 sát thương |
| Sét + Bóng | Siphon | +2, hồi 15 ID, làm quái choáng 0,8 giây |
| Băng + Gió | Whiteout | +1, đóng băng mục tiêu và quái trong 96 px trong 1,2 giây |
| Băng + Bóng | Brittle | +2, trừ thêm 3 guard, nhân vật bất tử 0,5 giây |
| Gió + Bóng | Terror | +2, quái trong 120 px choáng 1,1 giây và bị đẩy lùi |

Quái mini-boss và boss không bị choáng hay đóng băng bởi phản ứng. Boss vẫn nhận sát thương và trừ guard bình thường.

## Cách chơi minh họa

- Đánh hai đòn bằng Fox (lửa), bấm Q sang Raijin, đánh tiếp: Overload.
- Dùng K của Fox lên cả nhóm (đốt), đổi sang Oni và K: Shatter trên toàn bộ quái bị đốt.
- Đứng giữa đám đông với Nyx để lên Lv2 nhanh, rồi dùng Wither để hồi máu.

## Núm chỉnh cân bằng

Tất cả nằm đầu `scripts/emotion.gd`: `LEVEL_AT`, `GAIN`, `DECAY`, `CARRY`, `AURA_TIME`, bảng `RX`, và các con số trong `react()`, `target_bonus()` và các hàm `*_mult`.

## Kiểm thử

`tests/emotion.gd` kiểm tra: làm mới aura, mười cặp phản ứng theo cả hai thứ tự, các hiệu ứng riêng (choáng, đóng băng, trừ guard, hồi máu), phản ứng giết quái bên cạnh đúng một lần, phản ứng giết mục tiêu rồi đánh vào quái đã chết, mood và giảm dần, hiệu ứng từng cấp, đổi mặt nạ giữ mood, chuỗi đòn thật (đánh, Q, đánh) gây phản ứng, và boss không bị choáng.

`tests/mask_art.gd` được sửa nhẹ: xóa aura giữa các vòng lặp vì test dùng lại một con quái.

## Tích hợp v0.13.0

Nhấn P rồi Tab để tra phản ứng của cặp mặt nạ hiện tại. Màn chọn mặt nạ hiển thị cảm xúc và nguyên tố. Checkpoint lưu mức cảm xúc, thời gian tích lũy, hồi máu và số phản ứng. Aura của quái chỉ tồn tại trong phòng.

Các bài kiểm tra Mirror Room và Foundry dùng tham số `hub fresh`. Bài kiểm tra checkpoint chạy ba lần với `savecheck` theo README. Cân bằng các cấp cảm xúc vẫn cần đánh giá qua chơi thực tế.
