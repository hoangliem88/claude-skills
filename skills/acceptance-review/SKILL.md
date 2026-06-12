---
name: acceptance-review
description: >
  Quy trình TL/reviewer nghiệm thu MR theo ticket: review code đối chiếu ràng buộc
  kiến trúc và Definition of Done, chạy ứng dụng verify hành vi thật, đối chiếu UI
  với ảnh Figma, kiểm tra wiring (route/menu/permission/config), test tích hợp
  FE↔BE end-to-end, và kiểm tra hồi quy nhanh vùng bị ảnh hưởng. Output là báo cáo
  nghiệm thu Đạt / Trả lại kèm danh sách lỗi cụ thể cho dev. LUÔN dùng skill này khi
  người dùng nói: "nghiệm thu ticket", "nghiệm thu MR", "review MR theo ticket",
  "test lại ticket T-xx", "kiểm tra việc dev làm", "acceptance test", "verify ticket",
  hoặc TL muốn đánh giá một MR/nhánh trước khi approve merge.
---

# Acceptance Review — TL Nghiệm thu MR theo Ticket

Skill này dành cho TL (hoặc dev cứng được ủy quyền review) nghiệm thu công việc
của dev theo đúng ticket trong `08-tickets.md`. Khác với code review thuần:
nghiệm thu kiểm cả **code đúng chuẩn** lẫn **sản phẩm chạy đúng yêu cầu**.

## Nguyên tắc

1. **Nghiệm thu theo ticket, không theo cảm tính**: chuẩn so sánh là DoD + ràng
   buộc trong ticket + REQ gốc + ảnh Figma. Ý kiến ngoài phạm vi ticket ("chỗ này
   nên refactor") ghi mục Gợi ý, không tính vào Đạt/Trả lại.
2. **Mọi lỗi trả lại phải tái hiện được**: bước tái hiện cụ thể hoặc file:line,
   để dev sửa được ngay không phải hỏi lại.
3. **Chạy thật, không tin lời kể**: test/build tự chạy lại, hành vi tự thao tác —
   kết quả in ra làm bằng chứng trong báo cáo.
4. Phát hiện vấn đề NGOÀI phạm vi ticket (lỗi có sẵn, nợ cũ) → ghi nhận riêng
   để tạo ticket mới, không bắt dev hiện tại sửa kèm.

## Quy trình 7 bước

### Bước 1 — Nạp chuẩn nghiệm thu
1. Hỏi/nhận: mã ticket (T-xx) + nhánh hoặc MR cần nghiệm thu.
2. Đọc ticket trong `08-tickets.md` (workspace: `docs-workspace/gap/`): DoD,
   ràng buộc, REQ gốc trong `06-gap-matrix.md`, và Tham chiếu UI (ảnh Figma
   hoặc màn hình mẫu nếu dự án không dùng Figma).
3. Checkout nhánh của dev (`git fetch && git checkout <nhánh>`), xem phạm vi diff
   so với nhánh đích (`git diff <đích>...HEAD --stat`).

### Bước 2 — Review code theo ràng buộc
1. Đọc diff đầy đủ. Đối chiếu từng ràng buộc trong ticket:
   - Quy tắc kiến trúc (audit 01 §6): có vi phạm mới nào trong diff không —
     grep import/dependency theo từng quy tắc áp dụng.
   - Quy tắc nghiệp vụ ngầm (audit 03 §3): logic liên quan có bị phá không.
   - Cờ hotspot: thay đổi tại hotspot có kèm test tương xứng không.
2. Soát chất lượng: secret/hardcode lọt vào, debug code, error handling theo
   pattern repo, file ngoài phạm vi ticket lọt vào diff, N+1/query trong vòng lặp
   ở code mới.
3. Diff có sửa `docs/audit/` phần bị ảnh hưởng chưa (DoD bắt buộc).

### Bước 3 — Chạy verify tự động
Chạy lại và ghi kết quả: build → lint → test suite. So với baseline nhánh đích
(test nào fail sẵn từ trước thì không tính cho dev). Test mới của ticket có tồn
tại và có ý nghĩa không (không phải test rỗng cho qua).

### Bước 4 — Verify hành vi theo DoD
1. Khởi động ứng dụng (BE và/hoặc FE dev server) trong môi trường local.
2. Đi qua TỪNG ô DoD: thao tác/gọi API thật để xác nhận hành vi — với API dùng
   curl/httpie theo contract; với UI in URL để TL mở trình duyệt thao tác.
3. Ticket UI — đối chiếu theo Tham chiếu UI của ticket: có Figma thì so với
   ảnh/frame (bố cục, thành phần, trạng thái loading/empty/error); chế độ không
   Figma thì mở song song MÀN HÌNH MẪU và màn hình mới — kiểm tính đồng bộ:
   cùng layout pattern, cùng component, cùng cách hiển thị lỗi/loading/empty,
   không lệch phong cách. Responsive nếu ticket yêu cầu.
4. **Kiểm wiring**: đăng nhập bằng đúng role mục tiêu → tìm và vào màn hình qua
   điều hướng bình thường (menu/sidebar) chứ không gõ URL; role không có quyền
   phải bị chặn; config mới có trong `.env.example`.

### Bước 5 — Tích hợp FE↔BE (khi ticket thuộc REQ trải hai phía)
1. Chạy FE nối BE thật (không mock): luồng chính end-to-end theo Figma.
2. Trường hợp lỗi: BE trả validation/401/403/timeout → FE hiển thị đúng.
3. Dữ liệu khớp contract: kiểu, format ngày/tiền, phân trang, ký tự đặc biệt.
4. Nếu ticket INT (T-xx-INT) tồn tại: tick các ô của nó tại đây.

### Bước 6 — Hồi quy nhanh vùng ảnh hưởng
Từ "vùng code ảnh hưởng" của ticket + audit 02/03: chọn 2-4 luồng NGHIỆP VỤ CŨ
đi qua cùng module/endpoint/bảng DB → thao tác lại xác nhận không vỡ. Có migration:
kiểm dữ liệu cũ sau migrate còn đọc đúng không.

### Bước 7 — Báo cáo nghiệm thu  → `docs-workspace/gap/reviews/T-xx-review.md`

```markdown
# Nghiệm thu T-xx · <tiêu đề> · <ngày> · nhánh <tên>
## Kết luận: ĐẠT / TRẢ LẠI / ĐẠT CÓ ĐIỀU KIỆN <điều kiện gì>
## Bằng chứng DoD
| Ô DoD | Kết quả | Bằng chứng |
## Lỗi trả lại (nếu có)
### [A-01] [Chặn/Không chặn] <tiêu đề>
- Tái hiện: <bước cụ thể hoặc file:line> · Mong đợi: ... · Thực tế: ...
## Gợi ý (không tính Đạt/Trả lại)
## Vấn đề ngoài phạm vi → đề xuất ticket mới
```

Kết luận TRẢ LẠI → gửi dev danh sách [A-xx]; dev sửa xong, chạy lại skill này
ở chế độ tái nghiệm thu: chỉ kiểm các mục [A-xx] + hồi quy điểm sửa, cập nhật
cùng file review. ĐẠT → TL approve MR theo quy trình team (skill không tự merge).

## Lưu ý

- Nghiệm thu nhiều ticket cùng đợt: làm tuần tự từng ticket, mỗi ticket một
  file review — không gộp để khỏi lẫn bằng chứng.
- AI thao tác được API/CLI; phần thao tác trình duyệt do TL tự làm theo checklist
  skill in ra từng bước — kết quả TL mô tả lại để ghi vào báo cáo.
- Skill này KHÔNG thay thế QC/tester chuyên trách ở các dự án có quy trình test
  riêng — nó là chốt chặn của TL trước khi merge, nâng chất đầu vào cho QC.
