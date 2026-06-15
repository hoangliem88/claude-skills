# Changelog

## v1.5 — 2026-06 (tách 2 chế độ gap)
- gap-analysis: tách rõ 2 chế độ chọn ở Pha A:
  * ĐỐI SOÁT (tài liệu cũ): bảng lệch yêu cầu↔code (Khớp/Thiếu/Khác/Một phần) +
    phát hiện chức năng undocumented + đánh giá độ tin cậy tài liệu. Không sinh ticket.
  * LẬP KẾ HOẠCH (tài liệu mới): luồng B→E sinh ticket như trước.
- gap-analysis Pha E: ticket nâng thành "implementation spec" — thêm Hợp đồng kỹ
  thuật (chữ ký API / props-state) đủ để dev triển khai có kiểm soát qua
  implement-ticket (vẫn qua chốt duyệt kế hoạch + nghiệm thu, không bỏ chốt)
- Template mới: Conformance Matrix cho chế độ đối soát

## v1.4 — 2026-06 (tăng độ chính xác)
- gap-analysis Pha B: trích REQ hai lớp (quét rộng → chuẩn hóa) + bảng phủ URD
  chống sót + trích nguyên văn câu gốc vào cột Nguồn
- gap-analysis Pha C: CẤM phân loại chỉ từ report — bắt grep/đọc code thật, mọi
  phân loại kèm bằng chứng file:line; thêm thang Độ tin cậy (Cao/Vừa/Thấp) và mục
  "Cần TL review trước"; chủ động soi Mâu thuẫn theo từng quy tắc nghiệp vụ
- codebase-audit Pha 2: chống sót endpoint bằng đối chiếu chéo số đếm (>=2 cách)
  + đối chiếu OpenAPI nếu có
- codebase-audit Pha 3: tách bạch "Hành vi (FACT, bám code)" khỏi "Ý đồ (SUY ĐOÁN,
  gắn nhãn, đẩy thành câu hỏi BA)"

## v1.3 — 2026-06
- codebase-audit (repo FE): thêm bước "Frontend Design Inventory" — danh mục
  component lõi, design token, mẫu màn hình (page archetype), quy ước UI hiện hành.
  Reference mới: fe-design-inventory.md. Phục vụ chế độ làm UI không có Figma.
- gap-analysis: chọn "màn hình mẫu" dựa trên Frontend Design Inventory của audit

## v1.2 — 2026-06
- Figma trở thành TÙY CHỌN: thêm chế độ "không Figma" — UI bám giao diện hiện có
  qua cơ chế "màn hình mẫu" (gap-analysis gán, implement-ticket bám theo,
  acceptance-review đối chiếu song song)
- Ticket template: trường "Figma" → "Tham chiếu UI" (Figma frame hoặc màn hình mẫu)

## v1.1 — 2026-06
- gap-analysis: quy ước chọn version Figma (link cấp frame, hỏi xác nhận khi link cả file, ghi vết manifest)
- codebase-audit: phát hiện cơ chế đăng ký màn hình/menu (code-based / config-based)
- gap-analysis: sinh 09-wiring-plan.md cho TL config route/menu/quyền trước
- implement-ticket: wiring rẽ nhánh "lắp vào slot TL đã config" / tự wiring
- Thêm acceptance-review (TL nghiệm thu) và ticket tích hợp T-xx-INT

## v1.0 — 2026-06
- Phát hành: codebase-audit, gap-analysis, implement-ticket + tài liệu sử dụng
