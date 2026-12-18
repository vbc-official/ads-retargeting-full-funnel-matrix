#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "140",
  "slug": "ads-retargeting-full-funnel-matrix",
  "title": "Thiết kế phễu Remarketing đa tầng (3, 7, 14, 30 và 90 ngày)",
  "description": "Xây dựng ma trận Remarketing đa kênh theo từng cửa sổ thời gian (3, 7, 14, 30, 90 ngày) với thông điệp xử lý rào cản riêng biệt, loại trừ chéo chính xác và kiểm soát tần suất (Frequency Cap) chống gây phản cảm.",
  "category": "Quảng cáo Trả phí Đa kênh (Paid Ads & Growth)",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Lưu lượng tệp nguồn (Audience Pool)",
      "detail": "Số lượt truy cập web/tháng, lượt AddToCart/InitiateCheckout, lượng tương tác Fanpage/IG/Video và tệp khách đã mua."
    },
    {
      "field": "Chu kỳ cân nhắc mua hàng (Buying Cycle)",
      "detail": "Thời gian trung bình từ lúc khách biết đến sản phẩm đến khi ra quyết định mua (1-3 ngày với FMCG/Thời trang; 14-30 ngày với giá trị cao)."
    },
    {
      "field": "Chính sách ưu đãi & Bằng chứng xã hội",
      "detail": "Mã giảm giá cứu giỏ hàng (Cart Abandonment), chính sách đổi trả/bảo hành, feedback khách hàng, video review."
    },
    {
      "field": "Kênh triển khai",
      "detail": "Meta Ads (DPA/Catalog + Video/Image), Google Display/YouTube/RLSA, TikTok Retargeting."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Phân tầng tệp đối tượng theo 5 cửa sổ thời gian và loại trừ chéo",
      "actions": [
        "Tầng 1 (0-3 ngày - Siêu nóng): Bỏ giỏ hàng / Bắt đầu thanh toán (AddToCart/IC 3D) nhưng chưa mua -> Loại trừ Purchased 30D.",
        "Tầng 2 (4-7 ngày - Nóng): Xem sản phẩm / Bỏ giỏ hàng 7D -> Loại trừ tầng 0-3D và Purchased 30D. Tầng 3 (8-14 ngày - Ấm): Website Visitors / Engaged Social 14D -> Loại trừ 0-7D. Tầng 4 (15-30 ngày) & Tầng 5 (31-90 ngày - Khách cũ mua lại)."
      ]
    },
    {
      "stepTitle": "Thiết kế thông điệp (Messaging) đúng tâm lý từng tầng",
      "actions": [
        "0-3 ngày: Nhắc nhở nhẹ nhàng + Dynamic Product Ads (hiển thị đúng sản phẩm vừa xem) + cam kết giao nhanh/freeship hoặc mã giảm nhẹ chốt đơn.",
        "4-14 ngày: Đập tan rào cản nghi ngờ bằng Social Proof (review thực tế, chứng nhận chất lượng, hướng dẫn sử dụng chi tiết, chính sách bảo hành)."
      ]
    },
    {
      "stepTitle": "Kích hoạt chiến dịch Tái kích hoạt & Bán chéo (30-90 ngày)",
      "actions": [
        "Nhắm tệp khách đã mua hàng (Purchasers 30-90D) với sản phẩm bổ trợ (Cross-sell), gói nạp lại (Refill) hoặc bộ sưu tập mới.",
        "Sử dụng tệp Customer List (email/SĐT) kết hợp Pixel Purchase để tăng độ phủ trên cả Meta và Google."
      ]
    },
    {
      "stepTitle": "Kiểm soát ngân sách và Frequency Cap tránh làm phiền",
      "actions": [
        "Phân bổ ngân sách Retargeting chỉ chiếm 10%-20% tổng ngân sách (nếu tệp nhỏ < 10.000 người, chạy Reach hoặc gộp vào CBO/ASC tự phân phối).",
        "Giữ Frequency 7 ngày ở mức 3-5 lần/người cho tầng nóng (0-7 ngày) và <= 2-3 lần/tuần cho tầng ấm (14-30 ngày)."
      ]
    },
    {
      "stepTitle": "Theo dõi Incrementality (Hiệu quả gia tăng thực tế)",
      "actions": [
        "So sánh CPA và ROAS của từng tầng; chú ý nếu tầng 14-30 ngày chỉ đạt ROAS thấp hoặc Frequency > 7 thì thu hẹp ngân sách.",
        "Kiểm tra tỷ lệ khách hàng tự quay lại mua qua Organic/Direct để không trả tiền Retargeting cho những đơn vốn dĩ khách đã định mua."
      ]
    }
  ],
  "rules": [
    "Quy tắc loại trừ bắt buộc: Tầng sau luôn phải EXCLUDE tệp của Tầng trước và EXCLUDE tệp Đã mua hàng (trừ chiến dịch Up-sell/Cross-sell).",
    "Ngưỡng quy mô tệp tối thiểu để tách chiến dịch Retargeting riêng: >= 5.000 - 10.000 người/tệp (nếu nhỏ hơn, gộp chung 30D hoặc để Broad CBO tự retarget).",
    "Tỷ trọng ngân sách Retargeting khuyến nghị: 10%-15% tổng ngân sách (20% vào mùa Big Sale)."
  ],
  "pitfalls": [
    "Không loại trừ khách đã mua (Purchasers), khiến khách vừa thanh toán xong vẫn thấy quảng cáo mời mua lại đúng món đó suốt 2 tuần.",
    "Đổ quá 40%-50% ngân sách vào một tệp Retargeting nhỏ xíu khiến Frequency vọt lên 15-20 lần và khách bấm 'Hide Ad / Report Spam'.",
    "Chỉ dùng đúng 1 ảnh khuyến mãi 'Giảm 10%' cho tất cả các tầng từ 3 ngày đến 90 ngày."
  ],
  "checklist": [
    "Ma trận Phễu Remarketing 5 tầng (0-3D, 4-7D, 8-14D, 15-30D, 31-90D) kèm quy tắc Include/Exclude chi tiết.",
    "Kịch bản thông điệp và định dạng Creative tương ứng cho từng tầng.",
    "Bảng phân bổ ngân sách và ngưỡng Frequency Cap an toàn.",
    "Checklist kiểm tra Dynamic Catalog (DPA) và đồng bộ tệp Customer Match."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
