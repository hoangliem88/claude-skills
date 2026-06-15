---
name: codebase-audit
description: >
  Quét và phân tích toàn diện codebase của một dự án (mới tiếp nhận hoặc dự án cũ)
  để tạo bộ report kỹ thuật: tổng quan công nghệ, kiến trúc hệ thống, luồng API & dữ liệu,
  business logic, bảo mật và rủi ro. LUÔN dùng skill này khi người dùng nói:
  "quét codebase", "scan codebase", "audit dự án", "phân tích dự án", "tiếp nhận dự án",
  "onboard dự án", "review kiến trúc", "tạo report dự án", "đánh giá rủi ro code",
  "tài liệu hóa hệ thống", hoặc bất kỳ yêu cầu nào về việc hiểu/đánh giá/tài liệu hóa
  một codebase hiện có. Hỗ trợ đa stack (JS/TS, Java, .NET, Python, Go, PHP, Ruby...).
  Output là bộ file Markdown trong thư mục docs/audit/ của dự án.
---

# Codebase Audit — Quét & Báo cáo Dự án

Skill này thực hiện pipeline **6 pha tuần tự**, mỗi pha tạo 1 file report Markdown.
Pha sau ĐỌC LẠI output của pha trước để có context, không đọc lại toàn bộ codebase.

Đối tượng đọc report: **dev mới onboard, dev cũ tiếp nhận lại, tech lead, solution architect**.
Giọng văn: kỹ thuật, súc tích, không cần giải thích khái niệm cơ bản.

## Nguyên tắc bắt buộc (áp dụng mọi pha)

1. **Mọi finding phải có dẫn chứng**: ghi rõ `đường/dẫn/file.ext:dòng` hoặc tên file.
   Không được đưa nhận định không thể verify.
2. **Phân biệt FACT và INFERENCE**: điều đọc trực tiếp từ code đánh dấu bình thường;
   điều suy đoán phải ghi rõ `(suy đoán)` kèm lý do.
3. **Không đọc tuần tự toàn bộ codebase.** Dùng `grep`, `find`, `glob`, đọc có chủ đích.
   Ưu tiên: manifest files → entry points → config → routing → service chính.
4. **Bỏ qua thư mục rác**: `node_modules`, `vendor`, `dist`, `build`, `.git`, `bin`, `obj`,
   `__pycache__`, `target`, `.next`, `coverage`, file minified, file generated.
5. **Output ghi vào `docs/audit/`** trong thư mục dự án (tạo nếu chưa có).
   Nếu môi trường không cho ghi vào repo, ghi vào thư mục output và báo người dùng.
6. **Codebase lớn (>2000 file nguồn)**: ở mỗi pha, chọn mẫu đại diện (sampling) —
   module quan trọng nhất, file lớn nhất, file được import nhiều nhất — và ghi rõ
   trong report phạm vi đã quét / chưa quét.
7. **Có thể chạy lại 1 pha riêng lẻ** nếu người dùng yêu cầu (vd: "chạy lại pha security").
   Khi đó đọc các report đã có để lấy context.
8. **Đa repo (vd BE/FE tách)**: chạy audit RIÊNG cho từng repo — mỗi repo có
   `docs/audit/` và `CLAUDE.md` riêng (quy tắc kiến trúc, git history, hotspot
   của BE và FE độc lập nhau). Nếu được mở từ thư mục cha chứa nhiều repo, hỏi
   người dùng audit repo nào trước, chạy tuần tự từng repo. Sau khi xong tất cả,
   tạo thêm `docs-workspace/00-workspace-overview.md` ở thư mục cha: 1 trang mô tả
   các repo, vai trò, cách chúng nói chuyện với nhau (FE gọi BE qua API nào —
   đối chiếu base URL/client trong FE với endpoint BE), và link sang audit từng repo.

## Quy trình 6 pha

Trước khi bắt đầu, hỏi người dùng đường dẫn codebase nếu chưa rõ, và xác nhận
sẽ chạy đủ 6 pha hay chỉ một số pha. Tạo TodoList với 6 pha nếu có công cụ todo.

### Pha 0 — Discovery (Tổng quan)  → `docs/audit/00-overview.md`

Mục tiêu: nhận diện stack, cấu trúc, quy mô. KHÔNG đọc business code ở pha này.

1. Liệt kê cấu trúc thư mục cấp 1-3 (`find . -maxdepth 3 -type d` có loại trừ thư mục rác).
2. Đọc reference `references/discovery-playbook.md` để biết cách nhận diện stack
   từ manifest files và đặc trưng từng hệ sinh thái.
3. Đếm quy mô: số file nguồn theo extension, tổng LOC (dùng `cloc` nếu có,
   không thì `find` + `wc -l`).
4. Xác định: monorepo/polyrepo, số "ứng dụng" con, ngôn ngữ & version, framework chính,
   package manager, database (từ config/ORM), hạ tầng (Dockerfile, docker-compose,
   k8s manifests, CI/CD config), môi trường (file .env.example, config theo env).
5. Đọc README, CHANGELOG, docs/ có sẵn nếu tồn tại — tóm tắt và đánh giá độ cập nhật.
6. Ghi report theo template trong `references/report-templates.md` (mục Template 00).

### Pha 1 — Architecture (Kiến trúc)  → `docs/audit/01-architecture.md`

Đọc `00-overview.md` trước. Mục tiêu: mô tả kiến trúc tổng thể và quan hệ module.

1. Xác định pattern kiến trúc: layered (controller/service/repository), MVC,
   clean/hexagonal, DDD, microservices, modular monolith, hay "không pattern rõ ràng".
   Dẫn chứng bằng cấu trúc thư mục và import thực tế.
2. Vẽ **Mermaid diagram** cho: (a) kiến trúc tổng thể (component diagram),
   (b) dependency giữa các module chính. Giữ diagram ≤ 15 node, gộp nhóm nếu cần.
3. Liệt kê các cross-cutting concern: logging, error handling, caching, config
   management, dependency injection, message queue/event bus — mỗi cái dùng thư viện gì,
   triển khai ở đâu.
5. **(CHỈ repo Frontend) Danh mục Component & Ngôn ngữ thiết kế** — bắt buộc khi
   dự án sẽ làm UI mới mà KHÔNG có Figma (bám giao diện hiện có). Mục tiêu: lập
   "catalog" đủ để sau này gán màn hình mẫu và biết tái dùng gì. Đọc reference
   `references/fe-design-inventory.md` để biết cách quét từng hệ FE. Gồm:
   a. **Thư viện UI nền**: dùng design system/component lib nào (MUI, Ant, shadcn,
      Bootstrap, Tailwind thuần, hay custom), version; theme/config ở đâu.
   b. **Design token**: màu, typography, spacing, radius, shadow, breakpoint —
      định nghĩa ở đâu (theme file, CSS variables, tailwind.config, SCSS vars).
   c. **Component tái dùng**: liệt kê component dùng chung (Button, Input, Modal,
      Table, Card, Form field, Layout, Pagination...) — tên, đường dẫn, props/biến
      thể chính. Đánh dấu component "lõi" được dùng nhiều nhất.
   d. **Mẫu màn hình (page archetype)**: phân loại các màn hiện có theo dạng —
      list/table, form (create/edit), detail, dashboard, wizard, master-detail —
      mỗi dạng nêu 1-2 màn ĐẠI DIỆN (route + file) làm ứng viên "màn hình mẫu".
   e. **Quy ước hiện hành**: cách tổ chức state (store/context/hook), data fetching
      (gọi API ở đâu, loading/error/empty xử lý theo pattern nào), routing, i18n,
      responsive — vì màn mới phải theo cùng quy ước mới đồng bộ.
   f. **Tính nhất quán**: ghi nhận chỗ lệch chuẩn (component trùng chức năng,
      style inline rải rác, nhiều cách làm cùng một việc) — cảnh báo vùng dễ
      sinh UI chắp vá.
   Ghi vào report Template 01 mục "Frontend Design Inventory".
6. **Kiểm tra vi phạm kiến trúc (architecture conformance)**:
   a. Suy ra "kiến trúc dự định": ưu tiên từ docs/ADR có sẵn; nếu không có thì từ
      cấu trúc thư mục + naming convention, và ghi rõ là suy ra.
   b. Phát biểu thành **bảng quy tắc tường minh** dạng "X không được phụ thuộc Y"
      (vd: controller → repository trực tiếp; domain → infrastructure;
      module A → module B; circular dependency).
   c. Quét vi phạm: ưu tiên tool nếu hệ sinh thái có — `dependency-cruiser` (JS/TS),
      `ArchUnit` (Java), `NetArchTest` (.NET), `import-linter` (Python);
      không có tool thì grep import/using/require theo từng quy tắc.
   d. Liệt kê vi phạm thành bảng: quy tắc | vị trí vi phạm (file:line) | mức độ |
      gợi ý sửa. Ghi chú quy tắc nào có thể đưa vào CI để chặn vi phạm mới.
7. Đánh giá: điểm mạnh kiến trúc, điểm "lệch chuẩn" khác chưa nằm trong quy tắc
   (god class/module, coupling cao giữa module), tổng hợp mức tuân thủ.
8. Ghi report theo Template 01.

### Pha 2 — API & Data Flow  → `docs/audit/02-api-flows.md`

Đọc `00-overview.md` và `01-architecture.md` trước.

1. Tìm toàn bộ entry point HTTP: route definitions, controller annotations,
   API gateway config. Grep theo đặc trưng framework (xem discovery-playbook).
2. Lập **bảng endpoint**: Method | Path | Handler (file:line) | Auth yêu cầu |
   Mô tả ngắn. Nhóm theo domain/module. Nếu >80 endpoint, liệt kê đầy đủ ở bảng
   nhưng chỉ mô tả chi tiết nhóm quan trọng.
   **Chống sót (bắt buộc)**: đếm endpoint bằng ÍT NHẤT HAI cách độc lập rồi đối
   chiếu — vd grep pattern route của framework (xem discovery-playbook) ĐẾM tổng,
   so với số dòng trong bảng vừa lập; chênh lệch → truy tìm phần thiếu (route
   khai báo động, gom nhóm bằng prefix/router con, file route phụ, versioned API
   v1/v2, route đăng ký runtime). Ghi cả con số đối chiếu vào report để người đọc
   biết độ phủ. Nếu có OpenAPI/Swagger spec → đối chiếu bảng với spec, chênh thì nêu.
3. Mô tả **middleware/filter chain**: thứ tự thực thi từ request vào đến handler
   (auth, validation, rate limit, logging...).
4. **Cơ chế đăng ký màn hình/menu/route** — xác định dự án thuộc loại nào:
   - **Code-based**: route + menu khai báo trong code FE (router config, sidebar
     component hardcode).
   - **Config-based**: màn hình/menu/quyền lưu trong DB (tìm bảng kiểu
     `menu|screen|page|function|permission|role_*` trong schema/migration/seed),
     quản trị qua trang Settings/Admin; FE render menu động từ API.
   - **Lai**: route trong code, menu/quyền trong DB.
   Mô tả CỤ THỂ quy trình "thêm 1 màn hình mới cần đụng những đâu" (bảng nào,
   seed/migration hay thao tác trang admin, file code nào) — kiến thức bắt buộc
   cho mọi ticket màn hình về sau.
5. Mô tả **luồng xác thực & phân quyền**: cơ chế (JWT/session/OAuth/API key),
   nơi cấp token, nơi verify, cách phân quyền (role/permission/policy), kèm
   sequence diagram Mermaid cho luồng login.
6. **Database schema**: liệt kê entity/table chính từ ORM model hoặc migration,
   quan hệ chính (ERD Mermaid nếu ≤ 15 entity, không thì chỉ nhóm chính).
7. Luồng bất đồng bộ nếu có: queue, event, cron/scheduled job, webhook —
   producer/consumer ở đâu.
8. Chọn **2-3 luồng API quan trọng nhất** vẽ sequence diagram end-to-end
   (request → middleware → service → DB/external → response).
9. Ghi report theo Template 02.

### Pha 3 — Business Logic  → `docs/audit/03-business-logic.md`

Đọc 3 report trước. Đây là pha tốn công nhất — phải đọc code service thật sự.

1. Từ Pha 2, xác định các **domain nghiệp vụ chính** (vd: đặt hàng, thanh toán,
   quản lý user...). Với mỗi domain, đọc service/use-case chủ chốt.
2. Với mỗi nghiệp vụ chính, mô tả theo HAI PHẦN TÁCH BẠCH (không trộn lẫn):
   - **Hành vi (FACT — bám code)**: input → các bước xử lý → điều kiện rẽ nhánh →
     side effect (ghi DB, gửi event, gọi external) → output. Mỗi bước dẫn file:line.
     Phần này phải đọc code xác nhận, KHÔNG suy diễn. Flowchart Mermaid nếu phức tạp.
   - **Ý đồ nghiệp vụ (SUY ĐOÁN — gắn nhãn rõ)**: "tại sao" code làm vậy, mục đích
     nghiệp vụ. LUÔN đánh dấu `(suy đoán)` và mức độ chắc. Mọi suy đoán về ý đồ
     được đẩy thành câu hỏi trong mục "vùng mờ" để BA/dev cũ xác nhận — KHÔNG trình
     bày như sự thật. Người đọc phải phân biệt được đâu là code chắc chắn làm,
     đâu là phỏng đoán của skill.
3. Ghi nhận **quy tắc nghiệp vụ ngầm** (implicit business rules): magic number,
   hằng số hardcode có ý nghĩa nghiệp vụ, điều kiện đặc biệt không có comment.
   Ghi giá trị + vị trí (fact); ý nghĩa nghiệp vụ của nó gắn `(suy đoán)` nếu không
   có tài liệu xác nhận. Đây là phần giá trị nhất cho người tiếp nhận dự án.
4. Liệt kê **vùng mờ**: TODO/FIXME/HACK comment (grep), code có vẻ dead/unreachable,
   logic mâu thuẫn giữa các nơi, chỗ skill không chắc chắn ý đồ — đánh dấu rõ để
   dev cũ (nếu còn) xác nhận.
5. Tích hợp bên ngoài: liệt kê external service/API được gọi (payment gateway,
   SMS, email, third-party API), nơi gọi, cách xử lý lỗi/retry.
6. Ghi report theo Template 03.

### Pha 4 — Security & Risks  → `docs/audit/04-security-risks.md`

Đọc các report trước. Đọc reference `references/security-checklist.md` để có
checklist đầy đủ theo từng nhóm và các lệnh grep/scan gợi ý.

1. **Chạy tool tĩnh trước nếu có sẵn trong môi trường** (kết quả tool đáng tin hơn
   đọc tay): `npm audit` / `pip-audit` / `composer audit` / `dotnet list package
   --vulnerable`, `gitleaks` hoặc grep pattern secrets, `semgrep` nếu cài được.
   Nếu môi trường không có mạng/tool, ghi rõ trong report là chưa scan dependency CVE
   và khuyến nghị chạy sau.
2. Đi qua checklist trong security-checklist.md: secrets, injection, authN/authZ,
   input validation, error & logging, dependency, config & deploy, data exposure.
3. Mỗi finding ghi theo format: **[Mức độ] Tiêu đề** — mô tả, dẫn chứng file:line,
   tác động, khuyến nghị khắc phục. Mức độ: Critical / High / Medium / Low.
   KHÔNG viết exploit code chi tiết — chỉ mô tả lỗ hổng và cách sửa.
4. **Rủi ro phi bảo mật**: test coverage (đếm file test vs file nguồn), bus factor
   (file >500 dòng hoặc phức tạp cao không có test), dependency lỗi thời/EOL,
   thiếu tài liệu, thiếu CI/CD, single point of failure trong kiến trúc.
5. **Hotspot từ git history** (nếu là git repo): file vừa thay đổi thường xuyên
   vừa lớn/phức tạp = ứng viên refactor và vùng nguy hiểm cho dev mới.
   ```bash
   git log --format= --name-only --since="12 months ago" | grep -vE "^$" \
     | sort | uniq -c | sort -rn | head -20
   ```
   Đối chiếu top file với LOC + có test hay không → bảng hotspot.
6. **Performance smell (đọc tĩnh)**: N+1 query (query trong vòng lặp, lazy loading
   trong loop), API trả danh sách không pagination, gọi đồng bộ blocking trong
   request path (gọi external tuần tự thay vì song song), thiếu index gợi ý từ
   query theo cột không phải khóa, cache không có cho dữ liệu đọc nhiều.
   Ghi rõ đây là phân tích tĩnh — cần đo thật để xác nhận.
7. Ghi report theo Template 04, có bảng tổng hợp finding theo mức độ ở đầu.

### Pha 5 — Synthesis (Tổng hợp)  → `docs/audit/05-summary.md`

Đọc lại toàn bộ 5 report trước.

1. Viết **tóm tắt 1 trang**: dự án làm gì, stack gì, kiến trúc gì, tình trạng
   sức khỏe tổng thể (thang A-F có giải thích tiêu chí), 5 điều quan trọng nhất
   người mới cần biết.
2. **Bảng action items** ưu tiên: việc cần làm | mức độ | effort ước lượng
   (S/M/L) | tham chiếu report chi tiết. Sắp theo (mức độ × effort).
3. **Checklist tiếp nhận (takeover readiness)** — tổng hợp tự động từ các pha trước,
   chia 3 nhóm theo thời điểm:
   - **P0 — Blocker bàn giao** (phải có trước khi ký nhận): secrets/credentials thật
     cho từng môi trường (đối chiếu `.env.example`/config Pha 0 — biến nào cần mà
     không có hướng dẫn lấy?), quyền truy cập repo/server/DB/CI-CD, tài khoản
     third-party phát hiện ở Pha 3 (payment, SMS, email...), tài liệu deploy,
     backup dữ liệu hiện tại.
   - **P1 — Tuần đầu sau nhận**: rotate secrets bị lộ (nếu Pha 4 phát hiện),
     vá Critical/High CVE, verify build + chạy local thành công, chạy test suite
     ghi nhận tỷ lệ pass, deploy thử lên staging nếu có.
   - **Câu hỏi cho bên bàn giao**: toàn bộ "vùng mờ" từ Pha 3 (format thành câu hỏi),
     cộng các câu vận hành chuẩn: sự cố nào hay gặp? job/cron nào chạy ngầm và
     hậu quả nếu fail? dữ liệu nào không được đụng? có khách hàng/luồng nào đang
     phụ thuộc hành vi "bug-as-feature" không?
   Mỗi mục đánh dấu trạng thái `[ ]` để dùng như checklist thật trong buổi handover.
4. **Lộ trình onboarding gợi ý** cho dev mới: đọc gì trước, chạy dự án thế nào
   (nếu xác định được từ README/script), module nào nên đụng vào đầu tiên.
5. Mục lục liên kết tới 5 report chi tiết.
6. **Sinh/cập nhật `CLAUDE.md` ở root dự án** (file context mà Claude Code tự đọc
   mỗi session — biến audit thành "bộ nhớ dài hạn" của dự án):
   - Nếu chưa có: tạo mới gồm: tóm tắt 5-10 dòng về dự án + stack, các quy tắc
     kiến trúc bắt buộc tuân thủ (từ Pha 1), vùng nguy hiểm/hotspot cần cẩn trọng
     (từ Pha 4), quy tắc nghiệp vụ ngầm quan trọng nhất (từ Pha 3), và dòng
     "Chi tiết xem `docs/audit/05-summary.md`".
   - Nếu đã có: KHÔNG ghi đè — thêm/cập nhật section `## Codebase Audit`
     với nội dung trên, giữ nguyên phần còn lại.
   - Giữ CLAUDE.md ngắn (<80 dòng phần audit); chi tiết để ở docs/audit/.
7. **Đề xuất cách sử dụng bộ report** (in ra cuối, cho người dùng quyết):
   - Commit `docs/audit/` + `CLAUDE.md` vào repo qua một PR riêng để team review —
     chính việc review PR này là buổi knowledge-transfer hiệu quả.
   - Link `docs/audit/05-summary.md` vào README mục "Tài liệu".
   - Đưa bảng quy tắc kiến trúc (Pha 1) vào CI nếu có tool tương ứng
     (dependency-cruiser/ArchUnit/NetArchTest/import-linter) để chặn vi phạm mới.
   - Action items (mục 4) → tạo ticket trong tracker của team.
   - Nếu team dùng wiki (Confluence/Notion): đẩy 05-summary lên làm trang
     onboarding, link ngược về repo cho phần chi tiết.
8. Kết thúc: present toàn bộ thư mục `docs/audit/` + `CLAUDE.md` cho người dùng,
   tóm tắt ngắn các finding Critical/High nếu có.

## Chạy lại / cập nhật

Khi người dùng yêu cầu cập nhật audit sau khi code thay đổi:
- Dùng `git diff --stat <commit-cũ>..HEAD` (nếu là git repo) để xác định vùng thay đổi.
- Chỉ chạy lại các pha bị ảnh hưởng, cập nhật report tương ứng và `05-summary.md`.
- Ghi ngày cập nhật + phạm vi cập nhật ở đầu mỗi report.

## Reference files

- `references/discovery-playbook.md` — Đọc ở **Pha 0**: cách nhận diện stack,
  manifest files, đặc trưng routing/config từng framework, lệnh grep gợi ý.
- `references/report-templates.md` — Đọc ở **đầu mỗi pha**: template Markdown
  chuẩn cho từng report (00→05) để output nhất quán giữa các dự án.
- `references/security-checklist.md` — Đọc ở **Pha 4**: checklist bảo mật đầy đủ
  theo nhóm, pattern grep tìm secrets/injection, tiêu chí xếp mức độ.
