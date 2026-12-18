#!/usr/bin/env python3
"""Python runner and input validator for tax-cit-quarterly-80pct-guard."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "034",
  "slug": "tax-cit-quarterly-80pct-guard",
  "title": "Tính tạm nộp Thuế TNDN quý và kiểm soát ngưỡng an toàn 80%",
  "description": "Tính toán số thuế TNDN tạm nộp hàng quý chính xác theo kết quả kinh doanh và kiểm soát chặt chẽ nghĩa vụ tạm nộp 4 quý tối thiểu 80% số thuế quyết toán năm để tránh bị tính tiền chậm nộp.",
  "category": "Thuế & Kế toán Doanh nghiệp 2026",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Báo cáo KQKD quý & lũy kế",
      "detail": "Doanh thu, giá vốn, chi phí hoạt động, thu nhập khác lũy kế từ đầu năm đến cuối quý."
    },
    {
      "field": "Ước tính chi phí không được trừ",
      "detail": "Các khoản chi phí dự kiến loại trừ tại chỉ tiêu B4 (phạt vi phạm, khấu hao vượt mức, lãi vay vượt 30% EBITDA...)."
    },
    {
      "field": "Lỗ năm trước được chuyển",
      "detail": "Số lỗ còn trong thời hạn 5 năm được phép chuyển sang bù trừ vào thu nhập tính thuế kỳ này."
    },
    {
      "field": "Số thuế TNDN đã tạm nộp",
      "detail": "Chứng từ nộp NSNN thuế TNDN của các quý trước trong năm."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Xác định lợi nhuận kế toán tạm tính theo quý",
      "actions": [
        "Khóa sổ tạm thời doanh thu, giá vốn và chi phí phát sinh trong quý.",
        "Ước tính các khoản trích trước, dự phòng hoặc phân bổ chi phí trả trước đúng kỳ."
      ]
    },
    {
      "stepTitle": "Điều chỉnh tăng/giảm thu nhập chịu thuế và chuyển lỗ",
      "actions": [
        "Cộng thêm các khoản chi phí không được trừ dự kiến phát sinh trong quý (chi phí không hóa đơn, phạt hành chính...).",
        "Trừ thu nhập miễn thuế (nếu có) và trừ số lỗ năm trước kết chuyển hợp lệ để ra Thu nhập tính thuế tạm tính."
      ]
    },
    {
      "stepTitle": "Tính số thuế TNDN tạm nộp quý theo thuế suất phù hợp",
      "actions": [
        "Áp dụng đúng thuế suất TNDN (15%, 17% hoặc 20% theo Luật 67/2025 hoặc ưu đãi miễn giảm NQ 198/2025 nếu đủ điều kiện).",
        "Nộp tiền thuế tạm tính vào NSNN chậm nhất ngày 30 của tháng đầu quý tiếp theo (không phải nộp tờ khai tạm tính)."
      ]
    },
    {
      "stepTitle": "Kiểm tra ngưỡng an toàn 80% tại kỳ tạm nộp Quý IV (hạn 30/01)",
      "actions": [
        "Dự phóng số thuế TNDN phải nộp cả năm theo quyết toán 03/TNDN trước ngày 30/01 năm sau.",
        "Tính Mức sàn an toàn = 80% x Thuế TNDN dự kiến cả năm; nếu Tổng đã nộp Q1+Q2+Q3 < Mức sàn thì phải nộp bổ sung phần chênh lệch trong kỳ Quý IV."
      ]
    },
    {
      "stepTitle": "Theo dõi và tính dự phòng rủi ro chậm nộp nếu thiếu",
      "actions": [
        "Nếu quyết toán thực tế tháng 3 cao hơn dự kiến dẫn đến tổng 4 quý < 80%, tính ngay số tiền chậm nộp 0,03%/ngày từ ngày 31/01 đến ngày nộp bổ sung.",
        "Lưu hồ sơ tính toán tạm nộp từng quý làm căn cứ giải trình."
      ]
    }
  ],
  "rules": [
    "Điều kiện an toàn: Tổng thuế TNDN tạm nộp (Q1 + Q2 + Q3 + Q4) >= 80% x Thuế TNDN phải nộp theo quyết toán năm 03/TNDN.",
    "Số thuế thiếu so với ngưỡng 80% = (80% x Thuế quyết toán năm) - Tổng đã tạm nộp 4 quý.",
    "Tiền chậm nộp (nếu thiếu) = Số thuế thiếu so với 80% x 0,03% x Số ngày (tính từ ngày tiếp theo ngày cuối hạn tạm nộp Q4 đến ngày thực nộp)."
  ],
  "pitfalls": [
    "Quên tính tạm nộp Quý IV trước ngày 30/01 năm sau do đợi đến tháng 3 làm quyết toán năm mới nộp một lần, dẫn đến bị phạt chậm nộp trên toàn bộ 80%.",
    "Ước tính lợi nhuận Quý IV quá thấp mà không cộng thêm doanh thu ghi nhận cuối năm hoặc chi phí bị loại B4.",
    "Nhầm lẫn giữa số thuế TNDN nộp thừa năm trước chuyển sang (được trừ vào số phải tạm nộp) nhưng quên kiểm tra tình trạng bù trừ trên eTax."
  ],
  "checklist": [
    "Bảng tính thuế TNDN tạm nộp từng quý (Q1, Q2, Q3, Q4).",
    "Báo cáo kiểm tra ngưỡng an toàn 80% trước hạn 30/01 năm sau.",
    "Giấy nộp tiền NSNN (đúng tiểu mục 1052) cho các kỳ phát sinh số thuế phải nộp.",
    "Bảng đối chiếu số thuế TNDN đã tạm nộp trên cổng eTax và sổ cái TK 3334."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
