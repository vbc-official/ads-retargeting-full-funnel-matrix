#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="140"
SKILL_SLUG="ads-retargeting-full-funnel-matrix"
REPO_URL="https://github.com/vbc-official/ads-retargeting-full-funnel-matrix.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Lưu lượng tệp nguồn (Audience Pool)" "Số lượt truy cập web/tháng, lượt AddToCart/InitiateCheckout, lượng tương tác Fanpage/IG/Video và tệp khách đã mua."
  printf '  - %s: %s\n' "Chu kỳ cân nhắc mua hàng (Buying Cycle)" "Thời gian trung bình từ lúc khách biết đến sản phẩm đến khi ra quyết định mua (1-3 ngày với FMCG/Thời trang; 14-30 ngày với giá trị cao)."
  printf '  - %s: %s\n' "Chính sách ưu đãi & Bằng chứng xã hội" "Mã giảm giá cứu giỏ hàng (Cart Abandonment), chính sách đổi trả/bảo hành, feedback khách hàng, video review."
  printf '  - %s: %s\n' "Kênh triển khai" "Meta Ads (DPA/Catalog + Video/Image), Google Display/YouTube/RLSA, TikTok Retargeting."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Ma trận Phễu Remarketing 5 tầng (0-3D, 4-7D, 8-14D, 15-30D, 31-90D) kèm quy tắc Include/Exclude chi tiết."
  printf '%s\n' "2. [ ] Kịch bản thông điệp và định dạng Creative tương ứng cho từng tầng."
  printf '%s\n' "3. [ ] Bảng phân bổ ngân sách và ngưỡng Frequency Cap an toàn."
  printf '%s\n' "4. [ ] Checklist kiểm tra Dynamic Catalog (DPA) và đồng bộ tệp Customer Match."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
