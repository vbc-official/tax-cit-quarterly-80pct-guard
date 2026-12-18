import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
