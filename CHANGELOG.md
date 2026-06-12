# Changelog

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
