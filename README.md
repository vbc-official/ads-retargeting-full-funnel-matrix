# Thiết kế phễu Remarketing đa tầng (3, 7, 14, 30 và 90 ngày)

> **Nhóm chuyên môn:** Quảng cáo Trả phí Đa kênh (Paid Ads & Growth) | **Kho độc lập:** `vbc-official/ads-retargeting-full-funnel-matrix` | **Giấy phép:** MIT

Xây dựng ma trận Remarketing đa kênh theo từng cửa sổ thời gian (3, 7, 14, 30, 90 ngày) với thông điệp xử lý rào cản riêng biệt, loại trừ chéo chính xác và kiểm soát tần suất (Frequency Cap) chống gây phản cảm.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Thiết kế phễu Remarketing đa tầng (3, 7, 14, 30 và 90 ngày)** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Website/App có lưu lượng truy cập lớn từ quảng cáo Cold nhưng tỷ lệ chuyển đổi ngay lần đầu thấp (< 1.5%-2%).
- Chạy Retargeting nhưng chỉ gộp chung một tệp 'All Website Visitors 180 days' và chạy lặp đi lặp lại một mẫu quảng cáo bán hàng khiến khách hàng khó chịu.
- Khách hàng cũ đã mua nhưng chưa được kích hoạt mua lại (Repeat Purchase / Cross-sell) trong vòng 30-90 ngày.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `ads-retargeting-full-funnel-matrix` để thực hiện: Thiết kế phễu Remarketing đa tầng (3, 7, 14, 30 và 90 ngày)."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Thiết kế phễu Remarketing đa tầng (3, 7, 14, 30 và 90 ngày)."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Thiết kế phễu Remarketing đa tầng (3, 7, 14, 30 và 90 ngày)."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Nguyên lý hành vi tiêu dùng theo độ nóng (Recency & Intent): khách vừa rời giỏ hàng 3 ngày có xác suất mua cao gấp 5x-10x khách xem web cách đây 30 ngày.
- Kỹ thuật loại trừ lồng nhau (Sequential Exclusion) trên Meta Pixel/CAPI, Google Ads Audience và TikTok Pixel.
- Quản trị Frequency Cap (giới hạn tần suất hiển thị) để bảo vệ hình ảnh thương hiệu và tránh lãng phí CPM.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Lưu lượng tệp nguồn (Audience Pool)** | Số lượt truy cập web/tháng, lượt AddToCart/InitiateCheckout, lượng tương tác Fanpage/IG/Video và tệp khách đã mua. |
| **Chu kỳ cân nhắc mua hàng (Buying Cycle)** | Thời gian trung bình từ lúc khách biết đến sản phẩm đến khi ra quyết định mua (1-3 ngày với FMCG/Thời trang; 14-30 ngày với giá trị cao). |
| **Chính sách ưu đãi & Bằng chứng xã hội** | Mã giảm giá cứu giỏ hàng (Cart Abandonment), chính sách đổi trả/bảo hành, feedback khách hàng, video review. |
| **Kênh triển khai** | Meta Ads (DPA/Catalog + Video/Image), Google Display/YouTube/RLSA, TikTok Retargeting. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Lưu lượng tệp nguồn (Audience Pool)": "<Số lượt truy cập web/tháng, lượt AddToCart/Initi>",
  "Chu kỳ cân nhắc mua hàng (Buying Cycle)": "<Thời gian trung bình từ lúc khách biết đến sản p>",
  "Chính sách ưu đãi & Bằng chứng xã hội": "<Mã giảm giá cứu giỏ hàng (Cart Abandonment), chí>",
  "Kênh triển khai": "<Meta Ads (DPA/Catalog + Video/Image), Google Dis>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Phân tầng tệp đối tượng theo 5 cửa sổ thời gian và loại trừ chéo
  - Tầng 1 (0-3 ngày - Siêu nóng): Bỏ giỏ hàng / Bắt đầu thanh toán (AddToCart/IC 3D) nhưng chưa mua -> Loại trừ Purchased 30D.
  - Tầng 2 (4-7 ngày - Nóng): Xem sản phẩm / Bỏ giỏ hàng 7D -> Loại trừ tầng 0-3D và Purchased 30D. Tầng 3 (8-14 ngày - Ấm): Website Visitors / Engaged Social 14D -> Loại trừ 0-7D. Tầng 4 (15-30 ngày) & Tầng 5 (31-90 ngày - Khách cũ mua lại).

### Bước 2: Thiết kế thông điệp (Messaging) đúng tâm lý từng tầng
  - 0-3 ngày: Nhắc nhở nhẹ nhàng + Dynamic Product Ads (hiển thị đúng sản phẩm vừa xem) + cam kết giao nhanh/freeship hoặc mã giảm nhẹ chốt đơn.
  - 4-14 ngày: Đập tan rào cản nghi ngờ bằng Social Proof (review thực tế, chứng nhận chất lượng, hướng dẫn sử dụng chi tiết, chính sách bảo hành).

### Bước 3: Kích hoạt chiến dịch Tái kích hoạt & Bán chéo (30-90 ngày)
  - Nhắm tệp khách đã mua hàng (Purchasers 30-90D) với sản phẩm bổ trợ (Cross-sell), gói nạp lại (Refill) hoặc bộ sưu tập mới.
  - Sử dụng tệp Customer List (email/SĐT) kết hợp Pixel Purchase để tăng độ phủ trên cả Meta và Google.

### Bước 4: Kiểm soát ngân sách và Frequency Cap tránh làm phiền
  - Phân bổ ngân sách Retargeting chỉ chiếm 10%-20% tổng ngân sách (nếu tệp nhỏ < 10.000 người, chạy Reach hoặc gộp vào CBO/ASC tự phân phối).
  - Giữ Frequency 7 ngày ở mức 3-5 lần/người cho tầng nóng (0-7 ngày) và <= 2-3 lần/tuần cho tầng ấm (14-30 ngày).

### Bước 5: Theo dõi Incrementality (Hiệu quả gia tăng thực tế)
  - So sánh CPA và ROAS của từng tầng; chú ý nếu tầng 14-30 ngày chỉ đạt ROAS thấp hoặc Frequency > 7 thì thu hẹp ngân sách.
  - Kiểm tra tỷ lệ khách hàng tự quay lại mua qua Organic/Direct để không trả tiền Retargeting cho những đơn vốn dĩ khách đã định mua.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Quy tắc loại trừ bắt buộc: Tầng sau luôn phải EXCLUDE tệp của Tầng trước và EXCLUDE tệp Đã mua hàng (trừ chiến dịch Up-sell/Cross-sell).
- Ngưỡng quy mô tệp tối thiểu để tách chiến dịch Retargeting riêng: >= 5.000 - 10.000 người/tệp (nếu nhỏ hơn, gộp chung 30D hoặc để Broad CBO tự retarget).
- Tỷ trọng ngân sách Retargeting khuyến nghị: 10%-15% tổng ngân sách (20% vào mùa Big Sale).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Không loại trừ khách đã mua (Purchasers), khiến khách vừa thanh toán xong vẫn thấy quảng cáo mời mua lại đúng món đó suốt 2 tuần.
- [!] Đổ quá 40%-50% ngân sách vào một tệp Retargeting nhỏ xíu khiến Frequency vọt lên 15-20 lần và khách bấm 'Hide Ad / Report Spam'.
- [!] Chỉ dùng đúng 1 ảnh khuyến mãi 'Giảm 10%' cho tất cả các tầng từ 3 ngày đến 90 ngày.

### Checklist đầu ra bắt buộc
- [ ] Ma trận Phễu Remarketing 5 tầng (0-3D, 4-7D, 8-14D, 15-30D, 31-90D) kèm quy tắc Include/Exclude chi tiết.
- [ ] Kịch bản thông điệp và định dạng Creative tương ứng cho từng tầng.
- [ ] Bảng phân bổ ngân sách và ngưỡng Frequency Cap an toàn.
- [ ] Checklist kiểm tra Dynamic Catalog (DPA) và đồng bộ tệp Customer Match.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/ads-retargeting-full-funnel-matrix.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\ads-retargeting-full-funnel-matrix` (Windows) hoặc `~/.gemini/config/plugins/ads-retargeting-full-funnel-matrix` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/ads-retargeting-full-funnel-matrix/` vào `.agents/skills/ads-retargeting-full-funnel-matrix` hoặc `.claude/skills/ads-retargeting-full-funnel-matrix`.

### Cấu trúc tệp trong Repository
```text
ads-retargeting-full-funnel-matrix/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/ads-retargeting-full-funnel-matrix/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
