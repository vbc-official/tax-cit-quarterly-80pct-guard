# Tính tạm nộp Thuế TNDN quý và kiểm soát ngưỡng an toàn 80%

> **Nhóm chuyên môn:** Thuế & Kế toán Doanh nghiệp 2026 | **Kho độc lập:** `vbc-official/tax-cit-quarterly-80pct-guard` | **Giấy phép:** MIT

Tính toán số thuế TNDN tạm nộp hàng quý chính xác theo kết quả kinh doanh và kiểm soát chặt chẽ nghĩa vụ tạm nộp 4 quý tối thiểu 80% số thuế quyết toán năm để tránh bị tính tiền chậm nộp.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Tính tạm nộp Thuế TNDN quý và kiểm soát ngưỡng an toàn 80%** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Cuối mỗi quý (Quý I, II, III, IV) cần tính số thuế TNDN tạm nộp trước ngày 30 của tháng đầu quý sau.
- Tháng 1 năm sau (trước hạn 30/01 nộp tạm nộp Quý IV) cần rà soát tổng số đã tạm nộp 4 quý so với ước tính quyết toán cả năm.
- Doanh nghiệp có biến động lợi nhuận lớn vào cuối năm (thưởng Tết, trích lập dự phòng, thanh lý tài sản, doanh thu tăng đột biến).

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `tax-cit-quarterly-80pct-guard` để thực hiện: Tính tạm nộp Thuế TNDN quý và kiểm soát ngưỡng an toàn 80%."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Tính tạm nộp Thuế TNDN quý và kiểm soát ngưỡng an toàn 80%."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Tính tạm nộp Thuế TNDN quý và kiểm soát ngưỡng an toàn 80%."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Nghị định 91/2022/NĐ-CP và quy định quản lý thuế về nghĩa vụ tạm nộp thuế TNDN 4 quý tối thiểu bằng 80% số thuế TNDN phải nộp theo quyết toán năm.
- Luật Thuế TNDN số 67/2025/QH15 về mức thuế suất TNDN áp dụng (15%, 17%, 20%).
- Luật Quản lý thuế 108/2025/QH15 về cách tính tiền chậm nộp 0,03%/ngày đối với phần thiếu so với ngưỡng 80%.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Báo cáo KQKD quý & lũy kế** | Doanh thu, giá vốn, chi phí hoạt động, thu nhập khác lũy kế từ đầu năm đến cuối quý. |
| **Ước tính chi phí không được trừ** | Các khoản chi phí dự kiến loại trừ tại chỉ tiêu B4 (phạt vi phạm, khấu hao vượt mức, lãi vay vượt 30% EBITDA...). |
| **Lỗ năm trước được chuyển** | Số lỗ còn trong thời hạn 5 năm được phép chuyển sang bù trừ vào thu nhập tính thuế kỳ này. |
| **Số thuế TNDN đã tạm nộp** | Chứng từ nộp NSNN thuế TNDN của các quý trước trong năm. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Báo cáo KQKD quý & lũy kế": "<Doanh thu, giá vốn, chi phí hoạt động, thu nhập >",
  "Ước tính chi phí không được trừ": "<Các khoản chi phí dự kiến loại trừ tại chỉ tiêu >",
  "Lỗ năm trước được chuyển": "<Số lỗ còn trong thời hạn 5 năm được phép chuyển >",
  "Số thuế TNDN đã tạm nộp": "<Chứng từ nộp NSNN thuế TNDN của các quý trước tr>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Xác định lợi nhuận kế toán tạm tính theo quý
  - Khóa sổ tạm thời doanh thu, giá vốn và chi phí phát sinh trong quý.
  - Ước tính các khoản trích trước, dự phòng hoặc phân bổ chi phí trả trước đúng kỳ.

### Bước 2: Điều chỉnh tăng/giảm thu nhập chịu thuế và chuyển lỗ
  - Cộng thêm các khoản chi phí không được trừ dự kiến phát sinh trong quý (chi phí không hóa đơn, phạt hành chính...).
  - Trừ thu nhập miễn thuế (nếu có) và trừ số lỗ năm trước kết chuyển hợp lệ để ra Thu nhập tính thuế tạm tính.

### Bước 3: Tính số thuế TNDN tạm nộp quý theo thuế suất phù hợp
  - Áp dụng đúng thuế suất TNDN (15%, 17% hoặc 20% theo Luật 67/2025 hoặc ưu đãi miễn giảm NQ 198/2025 nếu đủ điều kiện).
  - Nộp tiền thuế tạm tính vào NSNN chậm nhất ngày 30 của tháng đầu quý tiếp theo (không phải nộp tờ khai tạm tính).

### Bước 4: Kiểm tra ngưỡng an toàn 80% tại kỳ tạm nộp Quý IV (hạn 30/01)
  - Dự phóng số thuế TNDN phải nộp cả năm theo quyết toán 03/TNDN trước ngày 30/01 năm sau.
  - Tính Mức sàn an toàn = 80% x Thuế TNDN dự kiến cả năm; nếu Tổng đã nộp Q1+Q2+Q3 < Mức sàn thì phải nộp bổ sung phần chênh lệch trong kỳ Quý IV.

### Bước 5: Theo dõi và tính dự phòng rủi ro chậm nộp nếu thiếu
  - Nếu quyết toán thực tế tháng 3 cao hơn dự kiến dẫn đến tổng 4 quý < 80%, tính ngay số tiền chậm nộp 0,03%/ngày từ ngày 31/01 đến ngày nộp bổ sung.
  - Lưu hồ sơ tính toán tạm nộp từng quý làm căn cứ giải trình.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Điều kiện an toàn: Tổng thuế TNDN tạm nộp (Q1 + Q2 + Q3 + Q4) >= 80% x Thuế TNDN phải nộp theo quyết toán năm 03/TNDN.
- Số thuế thiếu so với ngưỡng 80% = (80% x Thuế quyết toán năm) - Tổng đã tạm nộp 4 quý.
- Tiền chậm nộp (nếu thiếu) = Số thuế thiếu so với 80% x 0,03% x Số ngày (tính từ ngày tiếp theo ngày cuối hạn tạm nộp Q4 đến ngày thực nộp).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Quên tính tạm nộp Quý IV trước ngày 30/01 năm sau do đợi đến tháng 3 làm quyết toán năm mới nộp một lần, dẫn đến bị phạt chậm nộp trên toàn bộ 80%.
- [!] Ước tính lợi nhuận Quý IV quá thấp mà không cộng thêm doanh thu ghi nhận cuối năm hoặc chi phí bị loại B4.
- [!] Nhầm lẫn giữa số thuế TNDN nộp thừa năm trước chuyển sang (được trừ vào số phải tạm nộp) nhưng quên kiểm tra tình trạng bù trừ trên eTax.

### Checklist đầu ra bắt buộc
- [ ] Bảng tính thuế TNDN tạm nộp từng quý (Q1, Q2, Q3, Q4).
- [ ] Báo cáo kiểm tra ngưỡng an toàn 80% trước hạn 30/01 năm sau.
- [ ] Giấy nộp tiền NSNN (đúng tiểu mục 1052) cho các kỳ phát sinh số thuế phải nộp.
- [ ] Bảng đối chiếu số thuế TNDN đã tạm nộp trên cổng eTax và sổ cái TK 3334.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/tax-cit-quarterly-80pct-guard.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\tax-cit-quarterly-80pct-guard` (Windows) hoặc `~/.gemini/config/plugins/tax-cit-quarterly-80pct-guard` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/tax-cit-quarterly-80pct-guard/` vào `.agents/skills/tax-cit-quarterly-80pct-guard` hoặc `.claude/skills/tax-cit-quarterly-80pct-guard`.

### Cấu trúc tệp trong Repository
```text
tax-cit-quarterly-80pct-guard/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/tax-cit-quarterly-80pct-guard/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
