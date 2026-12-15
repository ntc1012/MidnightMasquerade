# Midnight Masquerade — Art Direction & Asset Bible (v3.0 — GDD Aligned)

> **Phong cách:** Môi trường side-scrolling 2D chiều sâu, ánh sáng & độ chi tiết kiểu **Dead Cells** × Nhân vật, mặt nạ, chân dung & hiệu ứng *ONE MORE!* kiểu **Persona** × Mỹ thuật *Belle Époque* bi tráng kiểu **Clair Obscur: Expedition 33**.

---

## 1. Thông số kỹ thuật (Godot 4.8 — `640×360` Nearest)
- **Viewport:** `640 × 360` (scale `1280 × 720`), `default_texture_filter = 0`, Tile `32 × 32 px`.
- **Main Character Atlas:** `1440 × 1120` (`15 × 10` ô `96 × 112 px`).
- **Enemy Sprites:** `768 × 384` (`8 × 4` ô `96 × 96 px`).
- **Item / Mask / Weapon Icons:** `24 × 24 px` trong `art/icons_gdd.png` (nền tối `#0c0b19`, viền độ hiếm rõ nét).
- **Portraits & Cut-ins:** Bust-up & *ONE MORE!* slash HD kiểu Persona.

---

## 2. Hệ thống 6 Mặt nạ (Belle Époque × Persona)

| Mặt nạ | Hệ | Màu chủ đạo | Ngôn ngữ tạo hình |
|---|---|---|---|
| **Fox** | Fire | Đỏ cam (`#ed3042`, `#ff9951`) | Mặt nạ hồ ly sứ nứt dát vàng, tai nhọn viền lửa |
| **Oni** | Ice | Lam băng (`#5bdfd8`, `#bff4fc`) | Mặt nạ quỷ sừng ngắn chạm khắc băng giá & sương trắng |
| **Raijin** | Lightning | Vàng chớp (`#ffe066`, `#fff4e0`) | Mặt nạ lôi thần vòng trống đồng & tia sét |
| **Zephyr** | Wind | Ngọc gió (`#7ce8c2`, `#f5ead4`) | Mặt nạ chim/lông vũ vũ hội thanh thoát |
| **Nyx** | Dark | Tím thẫm (`#8f45b8`, `#ed3042`) | Mặt nạ đêm trăng khuyết, mắt sâu hắc ám |
| **Blank** | None | Ngà sứ (`#f5ead4`, `#d49b4b`) | Mặt nạ sứ trắng Kintsugi tinh khiết |

---

## 3. Hệ thống 8 Vũ khí & Độ hiếm / Trait

- **8 Vũ khí khởi đầu:**
  1. **Short Sword** (Nhanh, combo 3 nhịp — thép mảnh dát vàng)
  2. **Greatsword** (Chậm, nặng, hất tung — đại kiếm nghi lễ Belle Époque)
  3. **Twin Daggers** (Cực nhanh — song dao vũ hội)
  4. **Estoc / Rapier** (Đâm tầm trung chính xác)
  5. **Halberd / Pike** (Tầm xa, quét rộng)
  6. **Whip-Chain** (Xích roi đồng, tầm xa linh hoạt)
  7. **Crescent Scythe** (Lưỡi hái trăng khuyết, sát thương diện rộng)
  8. **Cane-Pistol / Scepter** (Gậy phép/súng kíp tầm trung)
- **Độ hiếm (Rarity Frame):** Common (`#9aa0b8` bạc xám), Rare (`#5bdfd8` lam ngọc), Legendary (`#ff9951` vàng rực).
- **Traits:** Bleed (giọt máu đỏ), Lifesteal (tim/nanh tím đỏ), Burn (ngọn lửa cam).

---

## 4. Khu vực trọng tâm: **The Mask Foundry** (Accent: **Blue**)

- **Không khí & Bối cảnh:** Xưởng đúc mặt nạ *Belle Époque* khổng lồ với tông **xanh lam công nghiệp (`#1d3b66`, `#4088c7`, `#83efed`)** tương phản ánh lò đồng nóng (`#ff9951`): dây chuyền băng tải, khuôn đúc sứ, bánh răng máy móc và **hàng ngàn chiếc mặt nạ trắng treo lơ lửng** trên trần.
- **3 Kẻ địch:**
  - **Apprentice:** Thợ học việc đeo tạp dề da & mặt nạ lỗi, cầm kìm/búa đúc.
  - **Running Mask:** Mặt nạ sống chạy bằng chân cơ khí/dây cót, lao nhanh.
  - **Piston Hammer:** Khôi lỗi cơ khí nặng nề mang búa thủy lực/piston hơi nước.
- **Boss — The Maskmaker (3 Phases):**
  - **Phase 1:** Tạo hình thợ đúc vĩ đại với áo choàng xưởng & mặt nạ chế tác.
  - **Phase 2:** Thay mặt nạ chiến đấu mới, kích hoạt cánh tay cơ khí/khuôn đúc.
  - **Phase 3:** Mặt nạ tối thượng nứt vỡ phát sáng lam-đỏ, điều khiển toàn bộ dây chuyền & mặt nạ treo.
