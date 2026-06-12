---
name: implement-ticket
description: >
  Quy trình dev thực hiện một ticket từ bộ gap-analysis (docs-workspace/gap/08-tickets.md
  hoặc docs/gap/08-tickets.md) hoàn toàn trong terminal: đọc ticket + context pack →
  lập kế hoạch và chờ dev duyệt → code theo ràng buộc kiến trúc → build/test/lint →
  tự review theo Definition of Done → cập nhật docs/audit → bàn giao sang bước tạo MR.
  LUÔN dùng skill này khi người dùng nói: "làm ticket T-xx", "implement ticket",
  "code ticket", "làm task T-xx", "bắt đầu ticket", "tiếp tục ticket", hoặc tham chiếu
  mã ticket dạng T-xx / REQ-xx kèm ý định triển khai. Dùng cho cả ticket backend
  (API/logic) và frontend (giao diện theo ảnh Figma).
---

# Implement Ticket — Quy trình Dev làm ticket trong terminal

Skill này dành cho dev làm việc 100% qua Claude Code trong terminal, trên dự án
đã có bộ `docs/audit/` (codebase-audit) và `08-tickets.md` (gap-analysis).

## Nguyên tắc bắt buộc

1. **KHÔNG viết code trước khi kế hoạch được dev duyệt.** Trình kế hoạch → chờ
   xác nhận → mới code. Dev là người quyết, AI là người thực thi có kỷ luật.
2. **Ràng buộc trong ticket là luật**: quy tắc kiến trúc, quy tắc nghiệp vụ ngầm,
   cờ hotspot trong context pack phải được đọc và tuân thủ. Nếu phát hiện ticket
   yêu cầu thứ vi phạm ràng buộc → DỪNG, báo dev, đề xuất hỏi lại TL — không tự
   "lách" cho xong.
3. **Theo convention hiện có của repo**, không theo sở thích: đặt tên, cấu trúc
   thư mục, cách viết test, thư viện đang dùng. Khi phân vân, tìm 2-3 file tương
   tự trong repo làm mẫu.
4. **Phạm vi = ticket, không hơn.** Thấy code xấu ngoài phạm vi → ghi chú lại
   báo dev/TL, không tự refactor kèm (tránh MR phình to khó review).
5. Mỗi bước chạy lệnh (build/test) phải cho dev thấy kết quả thật, không nói
   "có vẻ ổn" khi chưa chạy.

## Quy trình 6 bước

### Bước 1 — Nhận ticket & nạp context

1. Tìm ticket theo mã (T-xx) trong `docs-workspace/gap/08-tickets.md` (workspace
   đa repo) hoặc `docs/gap/08-tickets.md` (repo đơn). Không thấy → hỏi dev đường dẫn.
2. **Kiểm tra trạng thái chặn**: ticket có phụ thuộc T-yy chưa xong hoặc Q-xx chưa
   chốt → báo dev và dừng (hoặc dev xác nhận phụ thuộc đã xong ngoài tài liệu).
3. Đọc TOÀN BỘ context pack của ticket: lần theo từng link sang `docs/audit/0x-...`
   được tham chiếu, đọc đúng section đó. Ticket FE/UI: theo "Tham chiếu UI" của
   ticket — có Figma thì mở ảnh/frame được link xem bằng thị giác; chế độ không
   Figma thì ĐỌC CODE màn hình mẫu được chỉ định (layout, component dùng, pattern
   state/loading/error) làm chuẩn để màn hình mới đồng bộ.
4. Xem nhanh vùng code ảnh hưởng được liệt kê — đọc các file đó để nắm hiện trạng
   thật (audit có thể đã cũ vài commit).
5. Tạo nhánh làm việc nếu chưa có, theo convention nhánh của repo
   (xem các nhánh gần đây: `git branch -a --sort=-committerdate | head`).
   Nếu repo có quy ước riêng qua skill khác (vd git-upcode định nghĩa SOURCE_BRANCH),
   theo quy ước đó.

### Bước 2 — Lập kế hoạch & CHỜ DUYỆT

Trình cho dev một kế hoạch ngắn gọn:

```
KẾ HOẠCH T-xx: <tiêu đề>
1. Hiểu yêu cầu: <1-2 câu — diễn giải lại để dev xác nhận hiểu đúng>
2. File sẽ sửa/tạo: <danh sách kèm lý do từng file>
3. Cách tiếp cận: <các bước chính; với UI: dựng component nào, tái dùng gì>
4. Test sẽ viết/chạy: <...>
5. Điểm cần dev lưu ý/quyết: <trade-off nếu có>
Rủi ro: <hotspot chạm phải, migration, ảnh hưởng luồng khác>
```

DỪNG tại đây chờ dev phản hồi. Dev chỉnh kế hoạch → cập nhật rồi xác nhận lại.
Chỉ sang Bước 3 khi dev đồng ý.

### Bước 3 — Code

1. Thực hiện theo kế hoạch đã duyệt, thay đổi nhỏ — báo tiến độ theo từng cụm
   file hoàn thành.
2. Ticket UI: bám theo Tham chiếu UI của ticket — có Figma thì theo ảnh/frame
   (bố cục, thành phần, trạng thái loading/empty/error nếu có); không Figma thì
   theo MÀN HÌNH MẪU: tái dùng đúng layout, component, pattern hiển thị lỗi/
   loading/empty của màn mẫu — mục tiêu là người dùng không phân biệt được màn
   mới với màn cũ về phong cách. Tái dùng component hiện có trước khi tạo mới;
   tạo mới thì đặt đúng nơi theo cấu trúc design system hiện tại (audit 01 repo FE).
3. **Wiring — bắt buộc với ticket màn hình/tính năng mới, không được quên**:
   Trước hết kiểm tra `09-wiring-plan.md` có tồn tại và TL đã cấu hình trước chưa
   (hệ config-based: route/menu/quyền đã đăng ký trong DB/settings; hệ code-based:
   skeleton route đã có):
   - **TL đã config trước** → việc của dev là LẮP VÀO SLOT: dùng đúng route path /
     screen code / permission đã đăng ký trong wiring plan — KHÔNG tự chế path hay
     quyền khác; xong thì verify: đăng nhập đúng role, vào màn hình qua menu thật.
     Phát hiện slot chưa được config (TL sót) → báo TL, không tự đăng ký thay.
   - **Chưa có wiring plan / dự án không dùng mô hình config trước** → dev tự wiring
     đầy đủ theo checklist: đăng ký route theo cơ chế routing của repo (xem audit
     02 §4 — code-based hay config-based qua bảng DB/seed), thêm entry menu/sidebar
     đúng vị trí Figma, gắn quyền theo role của ticket, biến env/config mới khai
     vào `.env.example` kèm chú thích, key i18n / feature flag nếu repo dùng.
   Kết thúc wiring, tự kiểm: "người dùng đúng role mở web có TÌM THẤY và VÀO ĐƯỢC
   màn hình này qua điều hướng bình thường không?" — không chỉ gõ URL trực tiếp.
4. Ticket BE: theo đúng layer kiến trúc, viết migration qua cơ chế migration
   hiện có (không sửa schema tay), error handling theo pattern chung của repo.
   **Ticket BE có FE phụ thuộc**: ngay khi endpoint chạy được, công bố contract
   (endpoint, request/response schema, mã lỗi) vào nơi quy ước trong ticket —
   để dev FE bắt đầu được mà không chờ MR merge.
5. Lệch khỏi kế hoạch giữa chừng (phát hiện điều kế hoạch không lường) → báo dev
   trước khi rẽ hướng, không âm thầm đổi.

### Bước 4 — Verify

1. Chạy lần lượt và cho dev thấy kết quả: build/compile → linter/formatter →
   test liên quan → toàn bộ test suite nếu nhanh (<5 phút).
2. Viết test mới theo DoD của ticket, theo style test hiện có trong repo.
3. Ticket UI: khởi động dev server (`npm run dev`/tương đương), in URL để dev
   mở trình duyệt đối chiếu — với ảnh Figma, hoặc mở song song màn hình mẫu để
   so phong cách (chế độ không Figma). Đây là bước duy nhất rời terminal.
   Dev mô tả điểm lệch → sửa → lặp.
4. Fail ở bước nào → sửa ở bước đó, chạy lại, không đi tiếp khi đang đỏ.

### Bước 5 — Tự review theo DoD

1. Đi qua từng ô Definition of Done trong ticket, tick và dẫn chứng
   (test nào cover, hành vi verify thế nào).
2. Tự review diff (`git diff`) với tư cách reviewer khó tính: debug code còn sót,
   console.log/print, secret vô tình hardcode, file không liên quan lọt vào,
   import thừa. Báo dev tóm tắt diff: n file, +x/-y dòng, nội dung chính.
3. **Cập nhật `docs/audit/`** phần bị ảnh hưởng (DoD bắt buộc): sửa luồng nào thì
   cập nhật mô tả luồng đó, thêm endpoint thì thêm vào bảng endpoint 02 —
   sửa tối thiểu, đúng chỗ. Đánh dấu ticket trong `08-tickets.md` sang trạng thái
   hoàn thành (nếu file ghi được).

### Bước 6 — Bàn giao tạo MR

1. Tóm tắt cho dev: việc đã làm, DoD đã tick, test kết quả, file thay đổi.
2. Soạn sẵn mô tả MR (tiêu đề + thân: mã ticket/REQ, thay đổi chính, cách test,
   ảnh hưởng) để dev dùng.
3. Nhắc dev bước tiếp: nếu repo có skill đẩy code riêng (vd "upcode" tạo MR lên
   nhánh dev) thì gọi skill đó; không thì hướng dẫn lệnh git push + tạo MR thủ công.
   KHÔNG tự merge — MR luôn chờ reviewer theo quy trình team.

## Tình huống thường gặp

- **Ticket mô tả thiếu/mâu thuẫn với code thực tế**: dừng ở Bước 1-2, nêu cụ thể
  chỗ vênh, đề nghị dev hỏi TL — đừng đoán ý.
- **Làm dở bị ngắt session**: dev gõ "tiếp tục ticket T-xx" → đọc lại ticket,
  `git status`/`git diff` để biết đã làm tới đâu, trình lại kế hoạch phần còn lại.
- **Test có sẵn của repo đang fail từ trước khi sửa**: ghi nhận baseline trước khi
  code (chạy test ngay sau Bước 1) để phân biệt fail cũ vs fail do mình.
- **Ticket quá lớn khi vào việc mới thấy**: đề xuất TL tách ticket thay vì làm
  MR khổng lồ.
