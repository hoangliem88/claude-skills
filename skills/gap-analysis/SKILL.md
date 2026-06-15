---
name: gap-analysis
description: >
  Đối chiếu tài liệu yêu cầu (URD/SRS/BRD dạng Word, PDF, Markdown) và thiết kế Figma
  với hiện trạng codebase (bộ report từ skill codebase-audit) để tạo: ma trận gap
  analysis (Đã có / Sửa / Mới / Mâu thuẫn), danh sách câu hỏi cần BA/khách hàng chốt,
  và bộ ticket (implementation spec) để bàn giao cho dev. Có HAI chế độ: ĐỐI SOÁT
  (tài liệu cũ — kiểm code có khớp đặc tả) và LẬP KẾ HOẠCH (tài liệu mới — sinh
  feature/ticket để build). LUÔN dùng skill này khi người dùng nói: "gap analysis",
  "đối chiếu URD", "đối soát tài liệu", "so sánh requirement với code", "sinh feature từ URD",
  "phân tích URD/SRS", "import Figma", "tách ticket từ URD", "lập kế hoạch feature",
  "bàn giao việc cho dev", "tiếp nhận tài liệu BA", hoặc đưa file URD/link Figma
  kèm yêu cầu phân tích trên một dự án brownfield. Yêu cầu: dự án nên đã chạy
  skill codebase-audit trước (nếu chưa, skill này sẽ đề nghị chạy trước).
---

# Gap Analysis — Đối chiếu URD/Figma với Codebase

Skill này là bước nối tiếp sau `codebase-audit`: audit cho biết hệ thống **đang là gì
(as-is)**, URD/Figma cho biết hệ thống **phải trở thành gì (to-be)** — skill này tạo
bản đồ đường đi giữa hai điểm đó.

Pipeline 5 pha (A→E). Output ghi vào `docs/gap/` trong repo.
Đối tượng đọc: TL, SA, dev nhận ticket, BA (phần câu hỏi).

## Nguyên tắc bắt buộc

1. **Mọi đối chiếu phải truy vết hai chiều**: requirement trích từ URD ghi rõ
   vị trí (section/heading/trang); vùng code ghi rõ file hoặc tham chiếu report
   audit (`docs/audit/0x-...md#section`).
2. **Không tự quyết mâu thuẫn.** Khi URD/Figma khác hành vi code hiện tại,
   KHÔNG mặc định bên nào đúng — đưa vào danh sách câu hỏi cho BA. Trong brownfield,
   hành vi "sai so với URD" có thể là thứ khách hàng đang phụ thuộc.
3. **Phân biệt fact / suy đoán** như codebase-audit: mapping nào suy ra từ tên/
   ngữ cảnh (không có tham chiếu tường minh) phải đánh dấu `(suy đoán)`.
4. Nếu `docs/audit/` chưa tồn tại hoặc cũ hơn nhiều so với HEAD (kiểm commit hash
   trong metadata report), đề nghị người dùng chạy/cập nhật `codebase-audit` trước.
   Có thể tiếp tục nếu người dùng xác nhận, nhưng ghi rõ hạn chế vào report.
5. Requirement đánh mã `REQ-xx` ổn định — dùng xuyên suốt ma trận, câu hỏi, ticket.
6. **Đa repo (vd BE/FE tách trong 1 workspace)**: gap analysis chạy MỘT LẦN ở mức
   workspace (thư mục cha) vì 1 REQ thường cần cả hai phía. Đọc audit của TẤT CẢ
   repo (`<repo>/docs/audit/`). Cột "Vùng code ảnh hưởng" và ticket phải ghi rõ
   repo: `backend: src/...` / `frontend: src/...`. REQ cần cả hai phía → tách
   thành ticket BE và ticket FE riêng, ticket FE đánh phụ thuộc vào ticket BE
   (FE cần contract API trước). Output ghi vào `docs-workspace/gap/` ở thư mục cha
   (tài liệu yêu cầu đặt ở `docs-workspace/requirements/`).

## Đầu vào & quy ước thư mục

Đọc `references/inputs-and-figma.md` ở Pha A để biết chi tiết cách đọc từng định dạng.
Quy ước vị trí đầu vào — **repo đơn**:

```
docs/
├── audit/              # output của codebase-audit (bắt buộc có)
├── requirements/       # NGƯỜI DÙNG đặt tài liệu vào đây
│   ├── URD.docx        # hoặc .pdf / .md — tên tự do, skill tự quét thư mục
│   ├── figma-links.md  # danh sách link Figma (file/frame) nếu dùng MCP
│   └── figma/          # HOẶC ảnh export từ Figma (PNG/JPG, tên = tên màn hình)
└── gap/                # output của skill này
```

**Workspace đa repo** (BE/FE tách):

```
workspace/
├── backend/docs/audit/        # audit riêng từng repo (đã chạy trước)
├── frontend/docs/audit/
└── docs-workspace/
    ├── requirements/          # URD + figma đặt ở mức workspace
    └── gap/                   # output gap analysis (chạy 1 lần cho cả workspace)
```

Nếu không tìm thấy tài liệu trong `docs/requirements/`, hỏi người dùng đường dẫn
hoặc đề nghị họ kéo file vào (Claude Code đọc được file ở bất kỳ đâu trong máy
nếu được cấp quyền; trên Claude.ai thì upload vào hội thoại).

## Quy trình 5 pha

### Pha A — Thu thập đầu vào & CHỌN CHẾ ĐỘ

**Bước đầu tiên: xác định chế độ làm việc** (hỏi người dùng nếu không rõ):

- **Chế độ ĐỐI SOÁT** (tài liệu CŨ — URD mô tả hệ thống ĐANG chạy): mục tiêu là
  kiểm chứng "code có khớp tài liệu không". Output = bảng lệch yêu cầu ↔ code/API
  (`06-conformance-matrix.md`), KHÔNG sinh ticket. Dùng để biết tài liệu còn đáng
  tin tới đâu, phát hiện code-thừa/thiếu/khác so với đặc tả.
- **Chế độ LẬP KẾ HOẠCH** (tài liệu MỚI — URD mô tả thứ cần XÂY thêm): mục tiêu là
  lập kế hoạch build trên nền có sẵn. Output = ma trận gap + câu hỏi BA + ticket
  (implementation spec) + wiring plan. Đây là luồng Pha B→E mô tả bên dưới.
- Tài liệu vừa mô tả phần cũ vừa thêm phần mới: chạy ĐỐI SOÁT cho phần cũ trước
  (để chốt baseline), rồi LẬP KẾ HOẠCH cho phần mới.

Tiếp theo (chung cho cả hai chế độ):
1. Kiểm tra `docs/audit/` tồn tại và đọc `05-summary.md` + `00-overview.md` để nắm as-is.
2. Quét `docs/requirements/`: liệt kê file tìm thấy, xác nhận với người dùng
   file nào là URD chính (nếu nhiều file).
3. Đọc URD theo định dạng (xem inputs-and-figma.md): docx → trích text giữ heading;
   pdf → trích text/OCR nếu scan; chú ý bảng và hình trong tài liệu.
4. Thu thập Figma NẾU CÓ (Figma là tùy chọn — chi tiết trong inputs-and-figma.md):
   MCP Figma (ưu tiên — đọc được cấu trúc frame/component) → link công khai →
   ảnh export trong `docs/requirements/figma/`. **File Figma nhiều page/nhiều
   version**: chỉ làm việc trên frame đã được người dùng chỉ định (link cấp frame);
   nhận link cả file thì liệt kê page/frame và DỪNG hỏi người dùng chọn bản
   chính thức — không tự đoán version.
   **Chế độ KHÔNG có Figma** (người dùng nói "bỏ qua Figma" hoặc không có thiết kế):
   chuẩn UI là GIAO DIỆN HIỆN CÓ — FE làm màn hình mới theo component và pattern
   sẵn trong codebase. Khi đó đọc kỹ audit 01 của repo FE (design system, component
   library hiện hành) và ghi rõ chế độ này vào inputs-manifest.
5. Ghi `docs/gap/inputs-manifest.md`: nguồn nào đã đọc, phiên bản/ngày, **page +
   frame Figma đã chốt (node-id, ngày, người xác nhận)**, nguồn nào thiếu —
   để sau này biết gap analysis dựa trên đầu vào nào.

## Nhánh CHẾ ĐỘ ĐỐI SOÁT (tài liệu cũ)  → `06-conformance-matrix.md`

Chỉ chạy khi chọn chế độ Đối soát. Bỏ qua Pha B→E; làm các bước sau rồi kết thúc.

1. Trích yêu cầu từ URD theo cách HAI LỚP của Pha B (quét rộng → chuẩn hóa, có
   bảng phủ URD chống sót, trích nguyên văn câu gốc). Đánh mã `REQ-xx`.
2. Với TỪNG REQ, đối chiếu với code/API THẬT (theo nguyên tắc Pha C: grep + đọc
   code, kèm bằng chứng file:line, độ tin cậy). Phân loại trạng thái khớp:
   - **Khớp** — code làm đúng như tài liệu mô tả.
   - **Thiếu** — tài liệu có, code chưa thấy (ghi đã tìm ở đâu).
   - **Khác** — code làm KHÁC tài liệu (mô tả cả hai phía + file:line). Đây là
     phát hiện quan trọng nhất: tài liệu sai/cũ, hay code lệch — đẩy thành câu hỏi.
   - **Một phần** — khớp phần lớn nhưng lệch chi tiết (giá trị mặc định, điều kiện,
     thông báo lỗi...).
3. **Chiều ngược lại — code có, tài liệu không nhắc**: rà bảng endpoint (audit 02)
   và business logic (audit 03), liệt kê chức năng/endpoint THỰC TẾ không tìm thấy
   yêu cầu tương ứng trong URD → "undocumented". Trong brownfield đây thường là
   bug-as-feature hoặc chức năng thêm sau mà tài liệu chưa cập nhật.
4. Ghi `06-conformance-matrix.md` theo Template Đối soát: bảng REQ với trạng thái
   khớp + bằng chứng, danh sách "undocumented", và **đánh giá độ tin cậy tài liệu**
   (% khớp, số điểm Khác/Thiếu) — để TL biết có nên dựa vào tài liệu này không.
5. Các điểm Khác + Một phần + undocumented gom vào `07-questions-for-ba.md` (cùng
   format câu hỏi) để chốt: cập nhật tài liệu hay sửa code.

Kết thúc: present matrix + tóm tắt số liệu khớp/thiếu/khác/undocumented.

---

## Nhánh CHẾ ĐỘ LẬP KẾ HOẠCH (tài liệu mới)

### Pha B — Trích xuất requirement (HAI LỚP, chống sót)  → `06-gap-matrix.md`

**Lớp 1 — Quét rộng, không bỏ sót.** Đi qua URD TOÀN BỘ, không chỉ heading:
liệt kê MỌI mục có thể là requirement, kể cả khi nằm trong:
- câu văn xuôi ("hệ thống phải...", "người dùng có thể...", "khi X thì Y"),
- bảng (mỗi dòng bảng đặc tả thường là 1+ requirement),
- chú thích, ghi chú, acceptance criteria, mô tả use-case/luồng,
- ràng buộc phi chức năng (hiệu năng, bảo mật, phân quyền) — dễ bị bỏ quên nhất.
Ở lớp này CHẤP NHẬN trùng/thô — thà thừa rồi gộp còn hơn sót.

**Lớp 2 — Chuẩn hóa.** Từ danh sách thô, gom/tách thành REQ ở mức hợp lý:
- Một REQ = một khả năng kiểm thử độc lập được. Tách nếu một mục chứa nhiều hành vi
  rời (CRUD = thường 4 REQ); gộp nếu nhiều câu cùng mô tả một hành vi.
- Mỗi REQ: `REQ-xx | Mô tả | Loại (CN/PCN/UI) | Nguồn (section + trích nguyên văn
  câu gốc) | Tham chiếu UI | Ưu tiên (nếu URD ghi) | Độ tin cậy trích`.
- **Trích kèm nguyên văn câu gốc** từ URD vào cột Nguồn — để TL verify nhanh
  skill hiểu đúng không, và để truy vết.

**Tự kiểm phủ (bắt buộc, ghi kết quả vào đầu 06):** liệt kê mọi heading/mục/dòng
bảng của URD và đánh dấu mỗi cái đã sinh ra REQ nào — phần nào CHƯA map sang REQ
phải giải thích lý do (vd: chỉ là văn cảnh, không phải requirement). Đây là lưới
chống sót: nếu một section URD không xuất hiện trong bảng phủ → đã bỏ quên.

Requirement mơ hồ/đa nghĩa: vẫn đánh mã, cờ `[mơ hồ]`, đưa câu hỏi vào Pha D.
Map tham chiếu UI: theo chế độ (Figma hoặc màn hình mẫu) như mô tả ở Pha A/C.

### Pha C — Đối chiếu as-is (lõi của skill)  → `06-gap-matrix.md`

**Nguyên tắc số 1: KHÔNG phân loại REQ chỉ từ report audit.** Report là điểm khởi
đầu để định vị; phân loại phải dựa trên CODE THẬT. Với mỗi REQ, bắt buộc:
- Dùng audit (endpoint Pha 2, business logic Pha 3, module Pha 1) để khoanh vùng
  cần tìm, rồi GREP + ĐỌC code thực tế trong vùng đó để xác minh.
- Mọi phân loại phải kèm **bằng chứng file:line**. Không tìm được bằng chứng →
  KHÔNG được kết luận "Mới"; đánh dấu `[chưa xác minh]` và ghi đã tìm ở đâu —
  để TL kiểm lại, vì "không thấy" có thể do tìm chưa tới chứ không phải chưa có.

1. Phân loại (kèm bằng chứng code):
   - **Đã có** — code đáp ứng; dẫn file:line chứng minh; còn lại chỉ verify/test.
   - **Sửa** — có nền sẵn; ghi rõ file/endpoint/hàm sẽ đụng (đã đọc, không đoán).
   - **Mới** — đã TÌM mà không có; ghi đã grep gì/ở đâu + module nên đặt vào.
   - **Mâu thuẫn** — code chạy khác URD/Figma; mô tả CẢ HAI phía kèm file:line,
     KHÔNG kết luận bên nào đúng, đẩy sang Pha D. **Chủ động soi mâu thuẫn**:
     so từng quy tắc nghiệp vụ trong URD (giá trị mặc định, điều kiện, giới hạn,
     luồng trạng thái) với hành vi code — mâu thuẫn hay nấp ở chi tiết nhỏ.
2. **Độ tin cậy phân loại** mỗi REQ: `Cao` (đọc code xác nhận chắc) / `Vừa`
   (suy từ audit, chưa đọc hết) / `Thấp` (không chắc, cần người xác minh).
   REQ độ tin cậy Thấp + mọi `[chưa xác minh]` được DỒN LÊN ĐẦU bảng 06 thành
   mục "Cần TL review trước" — không giấu trong đống đã phân loại.
3. Với requirement UI — tùy chế độ:
   - **Có Figma**: map từng màn hình Figma với screen/component hiện có. Đánh giá
     **design-system gap**: Figma dùng hệ component/token khác hệ hiện tại của code
     không? Nếu khác đáng kể → ghi thành REQ ẩn loại "Mới" (refactor UI nền) với
     cảnh báo effort — đây là chỗ vỡ estimate phổ biến nhất.
   - **Không Figma (bám giao diện hiện có)**: với mỗi màn hình mới, CHỌN MỘT
     "MÀN HÌNH MẪU" từ mục **Frontend Design Inventory** của audit 01 repo FE
     (phần "Mẫu màn hình" liệt kê sẵn ứng viên theo dạng list/form/detail/
     dashboard) — chọn màn cùng dạng làm chuẩn bố cục + component; ghi vào cột
     tham chiếu UI của REQ kèm route/file của màn hình mẫu và danh sách component
     lõi cần tái dùng. Yêu cầu UI trong URD không khớp pattern/archetype nào hiện
     có → đưa vào câu hỏi BA (Pha D) thay vì tự sáng tác.
4. Ghi phụ thuộc giữa các REQ (REQ-05 cần làm trước REQ-08...) và REQ nào chạm
   hotspot/vùng rủi ro từ `04-security-risks.md` — đánh cờ `[hotspot]`.
5. Effort thô mỗi REQ: S / M / L (quy ước như codebase-audit), ghi rõ là ước lượng
   để TL hiệu chỉnh.

### Pha D — Câu hỏi cho BA/khách hàng  → `07-questions-for-ba.md`

1. Gom: toàn bộ REQ loại **Mâu thuẫn**, REQ `[mơ hồ]`, và "vùng mờ" còn treo từ
   `03-business-logic.md` nếu liên quan tới scope URD.
2. Format mỗi mục thành câu hỏi cụ thể, trả lời được: bối cảnh (code đang làm X
   tại file:line, URD mục Y nói Z) → câu hỏi → các phương án nếu có → ô
   `Trả lời: ...` và `Ngày chốt: ...` để điền sau buổi làm việc với BA.
3. Xếp theo mức chặn: câu nào chặn việc tách ticket để hỏi trước.
4. Nhắc người dùng: **REQ Mâu thuẫn chưa chốt thì ticket tương ứng ở trạng thái
   blocked** — không đưa vào sprint.

### Pha E — Ticket / Implementation Spec  → `08-tickets.md`

Đọc template trong `references/templates.md`. Mục tiêu: mỗi ticket là một
**implementation spec** đủ giàu để dev (qua skill `implement-ticket`) triển khai
có kiểm soát mà không phải tự khảo cổ lại codebase — nhưng KHÔNG bỏ chốt: dev vẫn
trình kế hoạch chờ duyệt, TL vẫn nghiệm thu. Với từng REQ (hoặc nhóm gộp tự nhiên):

1. Tạo ticket gồm đủ các phần (chi tiết format ở template):
   - Tiêu đề + REQ ref + **trích yêu cầu nguyên văn** từ URD.
   - **Tham chiếu UI**: Figma frame, hoặc màn hình mẫu (route+file) + component tái dùng.
   - **Vùng code ảnh hưởng**: file/endpoint/hàm/bảng DB cụ thể (từ Pha C đã đọc code
     thật, kèm file:line) — không ghi chung chung "module auth" mà ghi điểm vào.
   - **Hợp đồng kỹ thuật** (đủ để code): với BE — chữ ký endpoint (method, path,
     request/response schema, mã lỗi); với FE — props/state chính, API gọi tới.
     Đây là phần biến ticket thành spec code được.
   - **Ràng buộc**: quy tắc kiến trúc phải theo (audit 01), quy tắc nghiệp vụ ngầm
     liên quan (audit 03), cờ hotspot.
   - **Definition of Done**: hành vi mong đợi (theo Figma/màn mẫu), test, migration,
     wiring (route/menu/quyền/config), contract công bố, cập nhật docs/audit.
   - **Độ tin cậy + cờ** kế thừa từ ma trận; REQ độ tin cậy Thấp ghi rõ "cần làm rõ
     trước khi code".
   - Effort, phụ thuộc.
2. **Gợi ý phân công** (TL quyết cuối): ticket "Sửa" tại hotspot → dev cứng;
   ticket "Mới" vùng độc lập → phù hợp dev mới onboard; ticket cùng module nên
   cùng một dev để giảm context switch.
3. Đề xuất thứ tự thực hiện theo phụ thuộc + ưu tiên, nhóm thành đợt (sprint gợi ý).
4. **Wiring Plan**  → `docs-workspace/gap/09-wiring-plan.md` (hoặc `docs/gap/`):
   bảng tổng TẤT CẢ màn hình/route mới của cả đợt để TL cấu hình MỘT LẦN từ đầu:
   `Màn hình | Route path | Vị trí menu (cha/con, thứ tự) | Role/permission |
   Screen code (nếu hệ config-based) | Config/env mới | Ticket liên quan`.
   - Đọc audit 02 §4 của repo FE để biết cơ chế đăng ký màn hình của dự án
     (code-based / config-based / lai) và sinh kèm hướng dẫn config tương ứng:
     hệ config-based → soạn sẵn seed/migration SQL hoặc checklist thao tác trang
     Settings/Admin; hệ code-based → danh sách route + entry menu để TL đăng ký
     skeleton (placeholder trỏ tới trang "đang phát triển" hoặc feature-flag ẩn).
   - Naming route/screen code đề xuất theo convention hiện có của dự án.
   - Sau khi TL thực hiện wiring plan, ticket màn hình chỉ còn việc "lắp component
     vào slot đã đăng ký" — DoD wiring của ticket chuyển thành "verify slot".
5. Kết thúc: cập nhật section `## Codebase Audit` trong `CLAUDE.md` thêm dòng
   trỏ tới `docs/gap/`; present các file output; tóm tắt số liệu
   (n REQ: x Đã có / y Sửa / z Mới / k Mâu thuẫn, m câu hỏi chặn).

## Chạy lại / cập nhật

- BA trả lời câu hỏi → người dùng điền vào `07-questions-for-ba.md` rồi yêu cầu
  "cập nhật gap analysis": skill cập nhật phân loại REQ tương ứng và mở khóa ticket.
- URD có phiên bản mới → so diff nội dung với bản đã trích (theo REQ-xx), chỉ
  cập nhật REQ thay đổi, ghi changelog đầu `06-gap-matrix.md`.

## Reference files

- `references/inputs-and-figma.md` — Đọc ở **Pha A**: cách đọc URD .docx/.pdf/.md,
  3 cách import Figma (MCP / link / ảnh export) và lệnh cụ thể.
- `references/templates.md` — Đọc ở **Pha B và E**: template gap matrix,
  question log, ticket + context pack.
