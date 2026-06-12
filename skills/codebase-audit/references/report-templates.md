# Report Templates

Template chuẩn cho 6 report. Giữ đúng cấu trúc heading để report nhất quán giữa
các dự án (dễ so sánh, dễ tra cứu). Nội dung trong `<...>` là placeholder.
Mỗi report bắt đầu bằng metadata block:

```markdown
> **Dự án:** <tên> · **Ngày audit:** <YYYY-MM-DD> · **Commit:** <hash ngắn nếu có>
> **Phạm vi quét:** <toàn bộ / liệt kê module đã quét> · **Pha:** <n>/6
```

---

## Template 00 — Overview (`00-overview.md`)

```markdown
# 00 · Tổng quan Dự án

## 1. Dự án làm gì
<2-4 câu, từ README + suy luận từ code. Đánh dấu (suy đoán) nếu README không nói rõ>

## 2. Tech Stack
| Thành phần | Công nghệ | Version | Ghi chú |
<ngôn ngữ, framework, ORM, DB, cache, queue, frontend nếu có>

## 3. Cấu trúc repo
<cây thư mục cấp 1-2 có chú thích vai trò từng thư mục; monorepo hay không>

## 4. Quy mô
<số file nguồn, LOC, số module/app con, số endpoint ước lượng, số bảng DB ước lượng>

## 5. Hạ tầng & môi trường
<Docker/k8s/CI-CD, các service phụ thuộc từ docker-compose, môi trường dev/staging/prod>

## 6. Tài liệu sẵn có
<README/docs hiện trạng, đánh giá độ cập nhật>

## 7. Tín hiệu chất lượng ban đầu
<test, linter, git activity, contributor — chỉ tín hiệu, chưa kết luận>
```

---

## Template 01 — Architecture (`01-architecture.md`)

```markdown
# 01 · Kiến trúc

## 1. Pattern kiến trúc
<tên pattern + dẫn chứng; nếu lai/không rõ thì nói thẳng>

## 2. Sơ đồ tổng thể
<Mermaid component diagram ≤15 node>

## 3. Các module chính
| Module | Vai trò | Phụ thuộc vào | File chính |

## 4. Sơ đồ dependency giữa module
<Mermaid graph; tô đậm circular dependency nếu có>

## 5. Cross-cutting concerns
<bảng: concern (logging/error/cache/config/DI/queue) | thư viện | nơi triển khai>

## 5b. Frontend Design Inventory (chỉ repo FE — bắt buộc khi làm UI mới không có Figma)
### Nền tảng UI
<thư viện/design system + version, CSS approach, file theme/config>
### Design token
<màu, typography, spacing, radius, breakpoint — định nghĩa ở đâu; cảnh báo nếu hardcode rải rác>
### Component lõi tái dùng
| Component | Đường dẫn | Props/biến thể | Mức dùng | Ghi chú (wrapper của lib?) |
### Mẫu màn hình (ứng viên "màn hình mẫu")
| Dạng | Màn đại diện | Route | File | Lắp từ component nào |
<List/Table, Form, Detail, Dashboard, Wizard, Auth...>
### Quy ước hiện hành
<state, data fetching + loading/error/empty pattern, routing, form, i18n, responsive>
### Tính nhất quán
<component trùng, style hardcode, nhiều cách làm 1 việc — cảnh báo vùng dễ chắp vá>

## 6. Quy tắc kiến trúc & kiểm tra tuân thủ
### Kiến trúc dự định
<nguồn: ADR/docs hay suy ra từ cấu trúc — ghi rõ>
### Bảng quy tắc
| # | Quy tắc | Nguồn |
### Vi phạm phát hiện
| Quy tắc | Vị trí (file:line) | Mức độ | Gợi ý sửa |
<ghi chú quy tắc nào nên đưa vào CI + tool tương ứng>

## 7. Đánh giá
### Điểm mạnh
### Điểm lệch chuẩn / nợ kiến trúc khác
<mỗi điểm có dẫn chứng file:line>
### Mức tuân thủ tổng thể
<nhận định ngắn>
```

---

## Template 02 — API & Data Flow (`02-api-flows.md`)

```markdown
# 02 · API & Luồng dữ liệu

## 1. Tổng quan API
<kiểu API: REST/GraphQL/gRPC, số endpoint, versioning, có OpenAPI spec không>

## 2. Bảng endpoint
<nhóm theo domain>
| Method | Path | Handler | Auth | Mô tả |

## 3. Middleware chain
<thứ tự từ request → handler, mỗi middleware: tên, vai trò, file>

## 4. Xác thực & phân quyền
<cơ chế, nơi cấp/verify token, mô hình phân quyền + Mermaid sequence luồng login>

## 5. Database schema
<bảng entity chính: tên | vai trò | quan hệ; ERD Mermaid nếu ≤15 entity>

## 6. Luồng bất đồng bộ
<queue/event/cron/webhook: tên | producer | consumer | mục đích>

## 7. Sequence diagram các luồng chính
<2-3 luồng quan trọng nhất, end-to-end>
```

---

## Template 03 — Business Logic (`03-business-logic.md`)

```markdown
# 03 · Business Logic

## 1. Bản đồ domain nghiệp vụ
<danh sách domain chính + service đảm nhiệm>

## 2. Chi tiết từng nghiệp vụ chính
### <Tên nghiệp vụ>
- **Entry**: <endpoint/event kích hoạt>
- **Luồng xử lý**: <các bước; flowchart Mermaid nếu phức tạp>
- **Quy tắc nghiệp vụ**: <điều kiện, giới hạn, công thức>
- **Side effects**: <ghi DB gì, bắn event gì, gọi external gì>
- **Xử lý lỗi**: <rollback/retry/compensation>

## 3. Quy tắc nghiệp vụ ngầm (implicit rules)
| Quy tắc | Vị trí | Rủi ro nếu không biết |
<magic number, hardcode, điều kiện đặc biệt không comment>

## 4. Tích hợp bên ngoài
| Service | Mục đích | Nơi gọi | Xử lý lỗi/retry |

## 5. Vùng mờ cần xác nhận
<TODO/FIXME đáng chú ý, dead code nghi ngờ, logic mâu thuẫn, chỗ chưa chắc ý đồ
— format câu hỏi để hỏi lại dev cũ/khách hàng>
```

---

## Template 04 — Security & Risks (`04-security-risks.md`)

```markdown
# 04 · Bảo mật & Rủi ro

## 1. Tổng hợp
| Mức độ | Số lượng |
| Critical | n | High | n | Medium | n | Low | n |
<1 đoạn nhận định chung>

## 2. Phương pháp & phạm vi
<tool đã chạy được / không chạy được, phần code đã quét tay>

## 3. Findings bảo mật
### [SEC-01] [Critical] <Tiêu đề>
- **Mô tả**: ...
- **Dẫn chứng**: `file:line`
- **Tác động**: ...
- **Khuyến nghị**: ...
<đánh số tuần tự, sắp theo mức độ giảm dần>

## 4. Rủi ro vận hành & bảo trì
### [RISK-01] [<mức độ>] <Tiêu đề>
<test coverage, bus factor, dependency EOL, thiếu CI/CD, SPOF...>

## 5. Hotspot (git history)
| File | Số lần đổi (12 tháng) | LOC | Có test | Nhận định |

## 6. Performance smell (phân tích tĩnh)
| Smell | Vị trí | Tác động tiềm năng | Gợi ý |
<ghi rõ cần đo thật để xác nhận>

## 7. Việc chưa kiểm được
<những gì cần môi trường thật/pentest/access mới đánh giá được>
```

---

## Template 05 — Summary (`05-summary.md`)

```markdown
# 05 · Tổng kết & Lộ trình

## 1. Tóm tắt 1 trang
<dự án làm gì, stack, kiến trúc, tình trạng tổng thể>

## 2. Điểm sức khỏe tổng thể: <A-F>
| Hạng mục | Điểm | Lý do |
<Kiến trúc / Chất lượng code / Bảo mật / Tài liệu / Khả năng bảo trì>

## 3. 5 điều quan trọng nhất người mới cần biết
1. ...

## 4. Action items
| # | Việc | Mức độ | Effort | Tham chiếu |
<sắp theo ưu tiên; effort S/M/L>

## 5. Checklist tiếp nhận (takeover readiness)
### P0 — Blocker bàn giao (phải có trước khi ký nhận)
- [ ] <secrets/credentials môi trường X — biến A, B chưa có nguồn>
- [ ] <quyền truy cập ..., tài khoản third-party ..., tài liệu deploy, backup>
### P1 — Tuần đầu sau nhận
- [ ] <rotate secret bị lộ [SEC-xx], vá CVE ..., verify build/run, chạy test suite>
### Câu hỏi cho bên bàn giao
- [ ] <từ vùng mờ Pha 3, format thành câu hỏi cụ thể kèm file:line>
- [ ] <câu vận hành: sự cố hay gặp, cron ngầm, dữ liệu cấm đụng, bug-as-feature>

## 6. Lộ trình onboarding gợi ý
<ngày 1: đọc gì, chạy dự án thế nào; tuần 1: module nào trước...>

## 7. Mục lục báo cáo
<link 00→04>

## 8. CLAUDE.md
<xác nhận đã tạo/cập nhật CLAUDE.md ở root, tóm tắt nội dung đã đưa vào>

## 9. Đề xuất sử dụng bộ report
<checklist: PR riêng cho docs/audit + CLAUDE.md, link vào README,
quy tắc kiến trúc vào CI (tool nào), action items → ticket, đẩy summary lên wiki>
```

## Quy ước chung

- Mermaid: dùng `graph LR` cho dependency, `sequenceDiagram` cho luồng,
  `erDiagram` cho schema, `flowchart TD` cho nghiệp vụ. Text trong node để trong
  ngoặc kép.
- Mức độ finding: **Critical** = khai thác được ngay/lộ dữ liệu (secrets trong repo,
  SQL injection xác nhận); **High** = lỗ hổng rõ nhưng cần điều kiện; **Medium** =
  thực hành xấu tăng bề mặt tấn công; **Low** = cải thiện nên làm.
- Effort: **S** ≤ 1 ngày, **M** ≤ 1 tuần, **L** > 1 tuần (ước lượng thô, ghi rõ là ước lượng).
