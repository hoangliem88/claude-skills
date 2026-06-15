# Templates — Gap Analysis

## Template 06 — Gap Matrix (`docs/gap/06-gap-matrix.md`)

```markdown
> **Dự án:** <tên> · **Ngày:** <YYYY-MM-DD> · **URD:** <tên file, phiên bản/ngày>
> **Figma:** <nguồn: MCP/ảnh export, số màn hình> · **Audit base:** <commit hash audit>

# 06 · Gap Matrix — URD/Figma vs Codebase

## 0. Cần TL review trước (độ tin cậy Thấp / chưa xác minh)
<dồn các REQ skill không chắc lên đây để TL kiểm trước khi tách ticket>
| REQ | Vấn đề | Skill đã tìm ở đâu | Cần xác nhận gì |

## 0b. Bảng phủ URD (chống sót)
<mọi heading/mục/dòng bảng của URD → map sang REQ nào; phần không map ghi lý do>
| Mục URD | REQ sinh ra | Ghi chú (nếu không sinh REQ: vì sao) |

## 1. Tổng hợp
| Phân loại | Số REQ | Effort tổng (thô) |
| Đã có | n | — | Sửa | n | xS yM zL | Mới | n | ... | Mâu thuẫn | n | blocked |
<2-3 câu nhận định: scope nặng ở đâu, rủi ro lớn nhất, bao nhiêu REQ độ tin cậy thấp>

## 2. Ma trận chi tiết
| REQ | Mô tả | Nguồn URD (trích câu gốc) | Tham chiếu UI | Phân loại | Bằng chứng code (file:line) | Độ tin cậy | Effort | Cờ |
| REQ-01 | ... | §2.1.3 "..." | dang-nhap | Sửa | `src/auth/login.ts:40` | Cao | M | [hotspot] |
<Cờ: [hotspot] [mơ hồ] [blocked] [design-system] [chưa xác minh] [phụ-thuộc:REQ-xx]>

## 3. Chi tiết REQ loại Sửa/Mới/Mâu thuẫn
### REQ-xx — <tên>
- **Yêu cầu (to-be)**: <trích/diễn giải từ URD + Figma>
- **Hiện trạng (as-is)**: <code đang làm gì, dẫn chứng file:line hoặc audit ref>
- **Khoảng cách**: <cần thay đổi gì>
- **Ghi chú rủi ro/phụ thuộc**: ...

## 4. Design-system gap (UI)
<so sánh hệ component/token Figma vs code hiện tại; kết luận: tái dùng được /
cần mở rộng / cần refactor nền — nếu refactor nền thì REQ ẩn nào đã được tạo>

## 5. Sơ đồ phụ thuộc REQ
<Mermaid graph nếu có ≥4 quan hệ phụ thuộc>

## Changelog
| Ngày | Thay đổi |
```

## Template 07 — Câu hỏi cho BA (`docs/gap/07-questions-for-ba.md`)

```markdown
# 07 · Câu hỏi cần chốt với BA/Khách hàng

> Quy ước: câu CHẶN (chặn tách ticket/estimate) xếp trước. REQ Mâu thuẫn chưa chốt
> → ticket tương ứng blocked.

## Nhóm CHẶN
### Q-01 [REQ-xx] <tiêu đề ngắn>
- **Bối cảnh**: Code hiện tại <X> (`file:line`); URD §<y> mô tả <Z>; Figma màn <m> thể hiện <...>
- **Câu hỏi**: ...
- **Phương án** (nếu nêu được): (a)... (b)...
- **Tác động của câu trả lời**: <ticket nào mở khóa, effort đổi thế nào>
- **Trả lời**: _(điền sau)_ · **Người chốt**: · **Ngày chốt**:

## Nhóm KHÔNG CHẶN (làm rõ dần)
<cùng format>
```

## Template Conformance Matrix — chế độ ĐỐI SOÁT (`06-conformance-matrix.md`)

```markdown
> **Dự án:** <tên> · **Ngày:** <YYYY-MM-DD> · **URD:** <tên, version/ngày>
> **Chế độ:** ĐỐI SOÁT (tài liệu cũ vs code) · **Audit base:** <commit>

# 06 · Conformance Matrix — URD vs Code

## 1. Đánh giá độ tin cậy tài liệu
<% REQ khớp; số điểm Thiếu/Khác/Một phần; kết luận: tài liệu có đáng dựa vào không>

## 2. Bảng phủ URD
| Mục URD | REQ | Ghi chú |

## 3. Đối soát yêu cầu ↔ code
| REQ | Yêu cầu (trích URD) | Trạng thái | Bằng chứng code (file:line) | Độ tin cậy | Ghi chú |
<Trạng thái: Khớp / Thiếu / Khác / Một phần>

## 4. Chức năng code KHÔNG có trong tài liệu (undocumented)
| Chức năng/endpoint | Vị trí (file:line) | Phỏng đoán mục đích (suy đoán) |

## 5. Điểm cần chốt với BA
<các điểm Khác/Một phần/undocumented → link sang 07-questions-for-ba.md>
```

---

## Template 08 — Ticket / Implementation Spec (`08-tickets.md`)

```markdown
# 08 · Ticket nháp + Context Pack

> TL review trước khi đẩy vào tracker. Gợi ý phân công là gợi ý — TL quyết.

## Kế hoạch đợt
| Đợt | Ticket | Lý do thứ tự |
<theo phụ thuộc + ưu tiên; ticket blocked không xếp đợt>

## Danh sách ticket
### T-01 · <Tiêu đề hành động được> `[REQ-xx]` `[Sửa]` `[M]`
**Yêu cầu**: <tóm tắt + trích URD §x>
**Tham chiếu UI**: <link/tên frame Figma; HOẶC chế độ không Figma: màn hình mẫu
`<tên màn hình>` (route, file component) — làm theo bố cục/component của màn này>
**Hợp đồng kỹ thuật** (đủ để code):
- BE: `<METHOD> <path>` · request `{...}` · response `{...}` · mã lỗi `<...>`
- FE: props/state chính `<...>` · gọi API `<endpoint>` · điều hướng tới `<route>`
**Độ tin cậy REQ**: <Cao/Vừa/Thấp — Thấp thì ghi "làm rõ trước khi code">
**Vùng code ảnh hưởng**:
- <file/module> — <vai trò> (audit: `docs/audit/0x-...md#...`)
- Endpoint/bảng DB liên quan: ...
**Ràng buộc bắt buộc đọc trước khi code**:
- Quy tắc kiến trúc: <từ audit 01 §6 — quy tắc nào áp vào ticket này>
- Quy tắc nghiệp vụ ngầm: <từ audit 03 §3 nếu chạm>
- ⚠️ Hotspot: <nếu có — file nào, vì sao nguy hiểm>
**Definition of Done**:
- [ ] <hành vi mong đợi cụ thể, theo Figma frame nào>
- [ ] Test: <unit/integration cho phần nào>
- [ ] Migration: <có/không>
- [ ] **Wiring** (ticket FE/màn hình): đăng ký route, thêm entry menu/sidebar/điều hướng,
      gắn quyền truy cập (role/permission), key i18n nếu repo dùng, biến env/config
      mới khai báo vào `.env.example` + tài liệu config
- [ ] **Contract** (ticket BE có FE phụ thuộc): công bố contract API (endpoint,
      request/response schema, mã lỗi) vào <nơi quy ước: OpenAPI/file md> ngay khi xong
- [ ] Cập nhật `docs/audit/` phần bị ảnh hưởng trong cùng PR
**Phụ thuộc**: <T-xx / Q-xx> · **Gợi ý phân công**: <dev cứng vì hotspot / phù hợp
dev mới vì vùng độc lập / cùng người làm T-yy vì chung module>

### Ticket tích hợp (REQ trải cả FE và BE)
Mỗi REQ tách thành ticket BE + FE phải kèm 1 ticket tích hợp `T-xx-INT` nhẹ:
- [ ] FE gọi BE thật (không mock) chạy đúng luồng chính theo Figma
- [ ] Trường hợp lỗi: BE trả lỗi → FE hiển thị đúng (validation, 401/403, timeout)
- [ ] Dữ liệu hiển thị khớp schema contract (kiểu, format ngày/tiền, phân trang)
Ticket INT phụ thuộc cả ticket BE và FE; thường do dev FE chạy, TL verify lại ở nghiệm thu.
```

## Quy ước chung

- REQ-xx và T-xx ổn định, không đánh số lại khi cập nhật — thêm mới thì tăng số.
- Effort S ≤1 ngày, M ≤1 tuần, L >1 tuần — ước lượng thô để TL hiệu chỉnh.
- Mỗi ticket có dòng DoD "cập nhật docs/audit trong cùng PR" — đây là cơ chế giữ
  tài liệu sống, không bỏ dòng này khỏi template.
- Khi REQ chỉ là verify (loại "Đã có"): tạo ticket loại kiểm thử nhẹ thay vì
  ticket dev, hoặc gộp nhiều REQ "Đã có" vào 1 ticket verify chung.
