# Tài liệu Sử dụng Bộ Skill Tiếp Nhận Dự Án Brownfield

> Phiên bản 1.5 · Tháng 6/2026 · Áp dụng cho Claude Code (terminal)
> Bộ gồm 4 skill: `codebase-audit` → `gap-analysis` → `implement-ticket` → `acceptance-review`

---

## 1. Bộ skill này giải quyết bài toán gì

Khi một team tiếp nhận dự án có sẵn (brownfield) kèm tài liệu URD và thiết kế Figma từ BA, các vấn đề kinh điển là: không ai hiểu hệ thống đang chạy thế nào, requirement mới không biết đụng vào đâu, dev mới "tự bơi", chất lượng code mỗi người một kiểu, và tài liệu (nếu có) chết sau vài tháng.

Bộ skill này chuẩn hóa toàn bộ vòng đời đó thành một quy trình có kỷ luật, trong đó AI làm phần khảo sát - đối chiếu - thực thi, còn con người (TL, dev, reviewer) giữ quyền quyết định ở các chốt quan trọng:

```
TIẾP NHẬN                    LẬP KẾ HOẠCH                THỰC THI                 NGHIỆM THU
codebase-audit      →        gap-analysis        →       implement-ticket   →     acceptance-review
(quét as-is,                 (đối chiếu URD/Figma,       (dev làm ticket          (TL test lại,
 6 report + CLAUDE.md)        ticket + wiring plan)       trong terminal)          Đạt/Trả lại)
                                                                                        ↓
                                                                              upcode → MR → merge
```

Nguyên tắc xuyên suốt: mọi nhận định có dẫn chứng `file:line`, phân biệt fact với suy đoán, AI không bao giờ tự merge, và tài liệu được cập nhật trong chính vòng làm việc nên luôn sống.

---

## 2. Thành phần và vai trò sử dụng

| Skill | Ai dùng | Khi nào | Output chính |
|---|---|---|---|
| `codebase-audit` | TL / SA | Ngày 0-2 khi nhận dự án | `docs/audit/00→05*.md`, `CLAUDE.md` |
| `gap-analysis` | TL | Sau audit, khi có URD + Figma | `06-gap-matrix.md`, `07-questions-for-ba.md`, `08-tickets.md`, `09-wiring-plan.md` |
| `implement-ticket` | Dev | Mỗi ticket được giao | Code + test + mô tả MR, audit được cập nhật |
| `acceptance-review` | TL / reviewer | Trước khi approve MR | `reviews/T-xx-review.md` (Đạt / Trả lại) |

---

## 3. Cài đặt (một lần cho mỗi máy)

Yêu cầu: Linux/macOS, đã cài Claude Code, có `unzip` và `git`.

```bash
# Giải nén bundle tải về
unzip ~/Downloads/brownfield-takeover-skills.zip -d /tmp/skills

# Cài 4 skill vào thư mục skill cá nhân
mkdir -p ~/.claude/skills
for s in codebase-audit gap-analysis implement-ticket acceptance-review; do
  unzip -o /tmp/skills/$s.skill -d ~/.claude/skills/
done

# Kiểm tra: mỗi skill phải có SKILL.md ngay cấp đầu
ls ~/.claude/skills/*/SKILL.md
```

Mở session Claude Code mới và gõ `/skills` để xác nhận 4 skill xuất hiện. Lỗi thường gặp nhất là giải nén lồng thừa một cấp thư mục (`codebase-audit/codebase-audit/SKILL.md`) — nếu gặp, kéo thư mục con lên một cấp.

Tùy chọn cài theo project thay vì cá nhân: giải nén vào `.claude/skills/` bên trong repo và commit — cả team checkout là có sẵn, không cần ai tự cài.

---

## 4. Chuẩn bị workspace

### 4.1. Dự án một repo

Mở Claude Code ngay tại thư mục repo. Tài liệu BA đặt vào `docs/requirements/`.

### 4.2. Dự án tách BE/FE (khuyến nghị cho đa số dự án)

Giữ nguyên hai repo, đặt cạnh nhau trong một thư mục cha và làm việc từ đó:

```
~/work/du-an-x/
├── backend/                       # git repo BE (giữ nguyên)
├── frontend/                      # git repo FE (giữ nguyên)
└── docs-workspace/
    ├── requirements/
    │   ├── URD.docx               # tài liệu Word của BA (tên tự do, .docx/.pdf/.md đều được)
    │   ├── figma-links.md         # link frame Figma nếu dùng MCP
    │   └── figma/                 # HOẶC ảnh export PNG từ Figma
    └── (gap/ — skill tự tạo)
```

Không trộn hai source vào một folder: audit, git history và quy tắc kiến trúc của BE và FE phải độc lập.

### 4.3. Thiết kế giao diện — ba chế độ, chọn một

**Chế độ 0 — Không dùng Figma (bám giao diện hiện có):** dự án không có thiết kế mới; FE làm màn hình mới theo component và phong cách sẵn trong codebase. Không cần chuẩn bị gì thêm — khi chạy gap analysis nói rõ *"bỏ qua Figma, UI bám theo giao diện hiện có"*. Mỗi ticket màn hình sẽ được gán một **màn hình mẫu** (màn hiện có cùng dạng list/form/detail) làm chuẩn: dev tái dùng layout và component của màn mẫu, TL nghiệm thu bằng cách mở song song hai màn so độ đồng bộ. Yêu cầu UI trong URD không khớp pattern nào hiện có sẽ được đưa vào câu hỏi cho BA thay vì tự sáng tác.

Nếu có thiết kế Figma, hai cách đưa vào:

**Cách A — Figma MCP** (đọc được cả design token, component): kết nối một lần:

```bash
claude mcp add --transport http --scope user figma https://mcp.figma.com/mcp
```

rồi mở session Claude Code mới → gõ `/mcp` → chọn `figma` → Authenticate → bấm Allow Access trong trình duyệt. Kiểm tra bằng cách hỏi "Who am I in Figma?". Tài khoản Figma đăng nhập phải được share quyền xem file thiết kế của dự án.

Sau đó liệt kê thiết kế vào `docs-workspace/requirements/figma-links.md`. Vì file Figma thường có nhiều page và nhiều version nháp, quy ước bắt buộc là **link cấp frame đã duyệt** (chuột phải frame → *Copy link to selection*), không dùng link cả file, kèm cột version:

```markdown
| Màn hình | Link frame | Page | Version/ngày duyệt |
| Đăng nhập | https://www.figma.com/design/<key>/...?node-id=<id> | Final v2 | v2.1 · 2026-06-10 |
```

Người copy link chính là người chốt version. Nếu lỡ đưa link cả file, skill sẽ liệt kê page/frame và dừng hỏi bạn chọn bản chính thức chứ không tự đoán; lựa chọn được ghi vết vào `inputs-manifest.md` (node-id, ngày, người xác nhận). Khuyến nghị thêm: thống nhất với BA/designer quy ước đặt tên page (`✅ Final vX.Y` / `🚧 WIP` / `📦 Archive`) và ghi version Figma tham chiếu vào URD để hai tài liệu khóa vào nhau.

**Cách B — Export ảnh** (đơn giản, luôn hoạt động): trong Figma chọn frame → Export PNG scale 2x, lưu vào `docs-workspace/requirements/figma/`. Quy ước đặt tên: tên file = tên màn hình không dấu (`dang-nhap.png`, `quan-ly-don-hang.png`); trạng thái phụ của màn hình đặt dạng `man-hinh--trang-thai.png` (vd `quan-ly-don-hang--popup-xoa.png`). Nếu Figma có trang user flow, export thêm thành `_flow-tong-the.png` — giúp map requirement chính xác hơn đáng kể. Hạn chế của cách này: không đọc được design token, phần đánh giá design-system gap chỉ ở mức thị giác.

---

## 5. Quy trình chuẩn theo dòng thời gian

### Giai đoạn 1 — TL quét codebase (ngày 0-2)

```bash
cd ~/work/du-an-x
claude
```

Gõ: **"quét codebase: audit backend trước, xong đến frontend"**

Skill chạy 6 pha cho từng repo: Tổng quan → Kiến trúc (kèm kiểm tra vi phạm kiến trúc; **riêng repo FE còn lập Frontend Design Inventory: danh mục component lõi, design token, và các mẫu màn hình làm ứng viên "màn hình mẫu"**) → API & luồng dữ liệu (kèm cơ chế đăng ký màn hình/menu) → Business logic → Bảo mật & rủi ro (kèm hotspot, performance smell) → Tổng hợp. Mỗi repo nhận bộ `docs/audit/` và file `CLAUDE.md` riêng; thư mục cha nhận thêm `docs-workspace/00-workspace-overview.md` mô tả hai repo nói chuyện với nhau thế nào.

**Việc của TL sau khi skill chạy xong (2-3 giờ, bắt buộc):** đọc và verify các report — duyệt bảng quy tắc kiến trúc (Pha 1) theo "gu" của team, đánh dấu finding bảo mật nào là false positive, bổ sung điều skill bỏ sót. Report chưa qua verify của TL không được coi là sự thật chính thức của dự án.

Nếu audit chạy trước khi ký nhận bàn giao, dùng ngay section "Checklist tiếp nhận" trong `05-summary.md`: nhóm P0 là điều kiện ký nhận (secrets, quyền truy cập, tài khoản third-party, tài liệu deploy), nhóm câu hỏi mang vào buổi handover hỏi team cũ — sau khi họ rời đi thì cơ hội này mất vĩnh viễn.

### Giai đoạn 2 — TL chạy gap analysis (ngày 2-4)

Trước hết xác định **chế độ**: tài liệu mô tả hệ thống ĐANG chạy (đối soát) hay mô tả thứ cần XÂY thêm (lập kế hoạch). Đảm bảo URD + Figma đã nằm trong `docs-workspace/requirements/`, rồi gõ:

**"chạy gap analysis với URD và Figma trong docs-workspace/requirements"** (dùng ảnh thì thêm: *"Figma dùng ảnh trong thư mục figma/, bỏ qua MCP"*)

(Chế độ không Figma thì gõ: *"chạy gap analysis với URD trong docs-workspace/requirements, bỏ qua Figma, UI bám giao diện hiện có"*.)

Skill trích requirement thành mã `REQ-xx`, đối chiếu từng REQ với hiện trạng code và phân loại **Đã có / Sửa / Mới / Mâu thuẫn**, rồi sinh 4 file trong `docs-workspace/gap/`:

- `06-gap-matrix.md` — ma trận REQ với vùng code ảnh hưởng ghi rõ theo repo, effort thô, cờ hotspot/phụ thuộc.
- `07-questions-for-ba.md` — câu hỏi cần BA/khách hàng chốt, xếp theo mức chặn. REQ Mâu thuẫn chưa chốt thì ticket tương ứng bị blocked.
- `08-tickets.md` — ticket nháp kèm context pack: vùng code, ràng buộc kiến trúc, quy tắc nghiệp vụ ngầm, Definition of Done (có sẵn các ô wiring và contract), gợi ý phân công. REQ trải cả FE và BE tự tách thành ticket BE + ticket FE + ticket tích hợp `T-xx-INT`.
- `09-wiring-plan.md` — bảng tổng mọi màn hình mới: route path, vị trí menu, role/permission, screen code, config mới — kèm seed/migration SQL soạn sẵn nếu dự án quản lý menu/quyền qua DB.

### Giai đoạn 3 — Họp BA và chốt mâu thuẫn (buổi handover)

Mang `07-questions-for-ba.md` đi hỏi, điền câu trả lời và ngày chốt trực tiếp vào file. Về gõ: **"cập nhật gap analysis"** — skill cập nhật phân loại REQ và mở khóa các ticket blocked. Đừng cho ticket Mâu thuẫn chưa chốt vào sprint: trong brownfield, hành vi "sai so với URD" có thể là thứ khách hàng đang phụ thuộc.

### Giai đoạn 4 — TL cấu hình wiring và phát ticket (ngày 4-5)

TL review `09-wiring-plan.md`, thực hiện cấu hình một lượt cho cả đợt: hệ config-based chạy seed/migration đã soạn sẵn (ưu tiên script commit vào repo để chạy lại được trên mọi môi trường, hạn chế click tay trên trang Settings); hệ code-based đăng ký skeleton route trỏ placeholder hoặc ẩn sau feature flag. Sau bước này, khung điều hướng của cả đợt đã đứng sẵn — dev chỉ lắp component vào slot.

Tiếp đó TL review `08-tickets.md`, hiệu chỉnh effort, đẩy vào tracker (Jira/GitLab issue...) và gán người. Gợi ý phân công skill đã đề xuất: ticket Sửa tại hotspot cho dev cứng, ticket Mới vùng độc lập cho dev mới, ticket cùng module cho cùng người.

Cuối giai đoạn: mở PR commit `docs/audit/` + `CLAUDE.md` vào từng repo, yêu cầu mỗi dev đọc và comment ít nhất phần module mình phụ trách — chính buổi review PR này là buổi knowledge-transfer của team.

### Giai đoạn 5 — Dev làm ticket (terminal, lặp cho mỗi ticket)

```bash
cd ~/work/du-an-x/backend     # hoặc frontend, tùy ticket
claude
```

Vòng làm việc:

```
> làm ticket T-05
   → skill đọc ticket + context pack, kiểm tra ticket có bị chặn không,
     mở ảnh Figma nếu là ticket UI, rồi TRÌNH KẾ HOẠCH và dừng chờ
> ok / chỉnh chỗ này...
   → code theo kế hoạch đã duyệt → wiring (lắp vào slot TL đã config,
     không tự chế route/quyền) → build, lint, test chạy thật
   → ticket UI: dev server bật sẵn, mở trình duyệt đối chiếu với ảnh Figma
     (hoặc mở song song màn hình mẫu nếu không dùng Figma), mô tả điểm lệch để sửa
   → tự review theo DoD, cập nhật docs/audit phần bị ảnh hưởng
> upcode
   → skill git-upcode đẩy code và tạo MR lên nhánh dev, chờ reviewer
```

Quy tắc cho dev: kế hoạch chưa duyệt thì chưa có dòng code nào; phạm vi đúng bằng ticket — thấy code xấu ngoài phạm vi thì ghi chú báo TL chứ không refactor kèm; ticket vênh với code thực tế thì hỏi TL chứ không đoán ý. Làm dở bị ngắt session: gõ "tiếp tục ticket T-05", skill tự đọc git diff để biết đã tới đâu.

### Giai đoạn 6 — TL nghiệm thu (trước khi approve MR)

```bash
cd ~/work/du-an-x
claude
```

Gõ: **"nghiệm thu ticket T-05, nhánh feature/t05-xyz"**

Skill chạy 7 bước: nạp chuẩn (DoD + ràng buộc + Figma) → review diff theo quy tắc kiến trúc → chạy lại build/test có so baseline → verify từng ô DoD bằng hành vi thật (API tự gọi bằng curl; UI in checklist từng bước để TL thao tác trình duyệt) → kiểm wiring bằng đúng role qua menu thật → tích hợp FE↔BE end-to-end nếu thuộc REQ trải hai phía → hồi quy nhanh 2-4 luồng nghiệp vụ cũ cùng vùng code.

Kết quả ghi vào `docs-workspace/gap/reviews/T-05-review.md` với kết luận **ĐẠT / TRẢ LẠI / ĐẠT CÓ ĐIỀU KIỆN**. Lỗi trả lại đánh mã [A-xx] kèm bước tái hiện cụ thể — dev sửa xong, TL gõ "tái nghiệm thu T-05" để chỉ kiểm lại các mục lỗi. ĐẠT thì TL approve MR theo quy trình team; skill không bao giờ tự merge.

---

## 6. Vận hành dài hạn — giữ tài liệu sống

Cơ chế đã cài sẵn trong quy trình, chỉ cần giữ kỷ luật:

Mỗi ticket có ô DoD "cập nhật docs/audit phần bị ảnh hưởng trong cùng PR" — skill implement tự làm, skill nghiệm thu kiểm lại. Khi có thay đổi lớn ngoài luồng ticket (merge nhánh lớn, refactor), gõ **"cập nhật audit, code đã thay đổi từ commit \<hash\>"** — skill dùng git diff xác định vùng đổi và chỉ chạy lại pha bị ảnh hưởng. URD ra phiên bản mới: thay file trong `requirements/` và gõ **"cập nhật gap analysis"** — chỉ REQ thay đổi được làm lại, có changelog.

`CLAUDE.md` ở root mỗi repo là thứ làm mọi session Claude Code của cả team tự có context về kiến trúc, quy tắc, vùng nguy hiểm — giữ nó ngắn (phần audit dưới 80 dòng), chi tiết để ở `docs/audit/`.

---

## 7. Câu lệnh tra nhanh

| Tình huống | Gõ |
|---|---|
| Quét dự án lần đầu | `quét codebase dự án này` |
| Quét workspace BE+FE | `quét codebase: audit backend trước, xong frontend` |
| Chạy lại một pha audit | `chạy lại pha security` |
| Cập nhật audit sau thay đổi | `cập nhật audit, code đổi từ commit <hash>` |
| Đối chiếu URD/Figma | `chạy gap analysis với URD và Figma trong docs-workspace/requirements` |
| BA đã trả lời câu hỏi | `cập nhật gap analysis` |
| Dev bắt đầu ticket | `làm ticket T-xx` |
| Dev làm tiếp việc dở | `tiếp tục ticket T-xx` |
| Đẩy code tạo MR | `upcode` (skill git-upcode của team) |
| TL nghiệm thu | `nghiệm thu ticket T-xx, nhánh <tên>` |
| Nghiệm thu lại sau sửa lỗi | `tái nghiệm thu T-xx` |

---

## 8. Giới hạn cần biết và lưu ý an toàn

Report là **bản nháp chất lượng cao cần người thẩm định**, không phải sự thật tuyệt đối. Pha Business Logic dễ sai nhất — AI mô tả code làm gì khá chính xác nhưng suy ý đồ nghiệp vụ có thể sai một cách tự tin; vì thế mới có nhãn "(suy đoán)" và mục "vùng mờ". Phần bảo mật là sàng lọc tĩnh, không thay thế pentest — report có riêng mục "việc chưa kiểm được". Repo trên 2000 file nguồn sẽ được sampling, report ghi rõ phạm vi đã quét.

Effort S/M/L trong ticket là ước lượng thô để TL hiệu chỉnh, không dùng trực tiếp để cam kết với khách hàng. Lần đầu chạy trên một dự án, Claude Code sẽ xin phép các lệnh scan (`npm audit`, `gitleaks`, `git log`...) — approve để kết quả đầy đủ; trong môi trường không có mạng, report sẽ ghi rõ phần CVE chưa scan được.

Cuối cùng: quy trình này không thay thế con người ở ba chốt — TL duyệt kế hoạch và verify report, TL nghiệm thu trước merge, reviewer duyệt MR. Bỏ chốt nào là chất lượng rơi ở chốt đó.

---

## 9. Cập nhật bộ skill

**Nhận bản phát hành mới (bundle mới):** xóa bản cũ trước rồi giải nén bản mới — không giải nén đè để tránh sót file lỗi thời của version cũ:

```bash
unzip -o ~/Downloads/brownfield-takeover-skills.zip -d /tmp/skills
for s in codebase-audit gap-analysis implement-ticket acceptance-review; do
  rm -rf ~/.claude/skills/$s
  unzip -q /tmp/skills/$s.skill -d ~/.claude/skills/
done
ls ~/.claude/skills/*/SKILL.md   # kiểm tra
```

Cài theo project thì làm tương tự tại `.claude/skills/` trong repo rồi commit. Sau khi update phải mở session Claude Code mới — skill chỉ load lúc khởi động session.

**Tinh chỉnh hằng ngày sau pilot:** sửa trực tiếp `SKILL.md` và các file trong `references/` của từng skill tại `~/.claude/skills/<tên-skill>/` (text thuần, không cần đóng gói lại), session mới tự nhận bản đã sửa. Các điểm thường cần chỉnh theo đặc thù team: bảng quy tắc kiến trúc mặc định, cách trích REQ theo format URD của BA bên bạn, template ticket cho khớp tracker đang dùng, và quy ước nhánh/MR cho khớp skill upcode.
