#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="034"
SKILL_SLUG="tax-cit-quarterly-80pct-guard"
REPO_URL="https://github.com/vbc-official/tax-cit-quarterly-80pct-guard.git"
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
  printf '  - %s: %s\n' "Báo cáo KQKD quý & lũy kế" "Doanh thu, giá vốn, chi phí hoạt động, thu nhập khác lũy kế từ đầu năm đến cuối quý."
  printf '  - %s: %s\n' "Ước tính chi phí không được trừ" "Các khoản chi phí dự kiến loại trừ tại chỉ tiêu B4 (phạt vi phạm, khấu hao vượt mức, lãi vay vượt 30% EBITDA...)."
  printf '  - %s: %s\n' "Lỗ năm trước được chuyển" "Số lỗ còn trong thời hạn 5 năm được phép chuyển sang bù trừ vào thu nhập tính thuế kỳ này."
  printf '  - %s: %s\n' "Số thuế TNDN đã tạm nộp" "Chứng từ nộp NSNN thuế TNDN của các quý trước trong năm."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng tính thuế TNDN tạm nộp từng quý (Q1, Q2, Q3, Q4)."
  printf '%s\n' "2. [ ] Báo cáo kiểm tra ngưỡng an toàn 80% trước hạn 30/01 năm sau."
  printf '%s\n' "3. [ ] Giấy nộp tiền NSNN (đúng tiểu mục 1052) cho các kỳ phát sinh số thuế phải nộp."
  printf '%s\n' "4. [ ] Bảng đối chiếu số thuế TNDN đã tạm nộp trên cổng eTax và sổ cái TK 3334."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Xác định lợi nhuận kế toán tạm tính theo quý"
  printf '   - %s\n' "Khóa sổ tạm thời doanh thu, giá vốn và chi phí phát sinh trong quý."
  printf '   - %s\n' "Ước tính các khoản trích trước, dự phòng hoặc phân bổ chi phí trả trước đúng kỳ."
  printf '%s\n' "2. Điều chỉnh tăng/giảm thu nhập chịu thuế và chuyển lỗ"
  printf '   - %s\n' "Cộng thêm các khoản chi phí không được trừ dự kiến phát sinh trong quý (chi phí không hóa đơn, phạt hành chính...)."
  printf '   - %s\n' "Trừ thu nhập miễn thuế (nếu có) và trừ số lỗ năm trước kết chuyển hợp lệ để ra Thu nhập tính thuế tạm tính."
  printf '%s\n' "3. Tính số thuế TNDN tạm nộp quý theo thuế suất phù hợp"
  printf '   - %s\n' "Áp dụng đúng thuế suất TNDN (15%, 17% hoặc 20% theo Luật 67/2025 hoặc ưu đãi miễn giảm NQ 198/2025 nếu đủ điều kiện)."
  printf '   - %s\n' "Nộp tiền thuế tạm tính vào NSNN chậm nhất ngày 30 của tháng đầu quý tiếp theo (không phải nộp tờ khai tạm tính)."
  printf '%s\n' "4. Kiểm tra ngưỡng an toàn 80% tại kỳ tạm nộp Quý IV (hạn 30/01)"
  printf '   - %s\n' "Dự phóng số thuế TNDN phải nộp cả năm theo quyết toán 03/TNDN trước ngày 30/01 năm sau."
  printf '   - %s\n' "Tính Mức sàn an toàn = 80% x Thuế TNDN dự kiến cả năm; nếu Tổng đã nộp Q1+Q2+Q3 < Mức sàn thì phải nộp bổ sung phần chênh lệch trong kỳ Quý IV."
  printf '%s\n' "5. Theo dõi và tính dự phòng rủi ro chậm nộp nếu thiếu"
  printf '   - %s\n' "Nếu quyết toán thực tế tháng 3 cao hơn dự kiến dẫn đến tổng 4 quý < 80%, tính ngay số tiền chậm nộp 0,03%/ngày từ ngày 31/01 đến ngày nộp bổ sung."
  printf '   - %s\n' "Lưu hồ sơ tính toán tạm nộp từng quý làm căn cứ giải trình."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Điều kiện an toàn: Tổng thuế TNDN tạm nộp (Q1 + Q2 + Q3 + Q4) >= 80% x Thuế TNDN phải nộp theo quyết toán năm 03/TNDN."
  printf '  * %s\n' "Số thuế thiếu so với ngưỡng 80% = (80% x Thuế quyết toán năm) - Tổng đã tạm nộp 4 quý."
  printf '  * %s\n' "Tiền chậm nộp (nếu thiếu) = Số thuế thiếu so với 80% x 0,03% x Số ngày (tính từ ngày tiếp theo ngày cuối hạn tạm nộp Q4 đến ngày thực nộp)."
    ;;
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
