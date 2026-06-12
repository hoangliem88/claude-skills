# Inputs — Đọc URD & Import Figma

Dùng ở Pha A.

## 1. Đọc URD theo định dạng

### .docx (Word) — định dạng phổ biến nhất
Ưu tiên trích text giữ cấu trúc heading (heading = ranh giới requirement):

```bash
# Cách 1: pandoc (giữ heading, bảng → markdown)
pandoc docs/requirements/URD.docx -t gfm -o /tmp/urd.md

# Cách 2: nếu môi trường có lệnh extract-text (Claude.ai code env)
extract-text docs/requirements/URD.docx

# Cách 3: python-docx khi cần đọc bảng phức tạp
pip install python-docx --break-system-packages 2>/dev/null
python3 - <<'EOF'
from docx import Document
d = Document('docs/requirements/URD.docx')
for p in d.paragraphs:
    style = p.style.name
    prefix = '#'*int(style[-1]) + ' ' if style.startswith('Heading') else ''
    if p.text.strip(): print(prefix + p.text)
for i, t in enumerate(d.tables):
    print(f"\n[BẢNG {i+1}]")
    for row in t.rows:
        print(' | '.join(c.text.strip() for c in row.cells))
EOF
```

Lưu ý: file `.doc` cũ phải convert sang `.docx` trước
(`libreoffice --headless --convert-to docx URD.doc`). URD có hình
(diagram/screenshot nhúng) → giải nén lấy ảnh nếu cần xem:
`unzip -o URD.docx 'word/media/*' -d /tmp/urd-media/`.

### .pdf
```bash
pdftotext -layout docs/requirements/URD.pdf /tmp/urd.txt
# PDF scan (pdftotext ra rỗng) → render ảnh từng trang rồi đọc bằng thị giác:
pdftoppm -png -r 150 docs/requirements/URD.pdf /tmp/urd-page
```

### .md / .txt / Google Docs
Đọc trực tiếp. Google Docs: đề nghị người dùng export ra .docx/.pdf đặt vào
`docs/requirements/`, hoặc dùng connector Google Drive nếu có.

## 2. Import Figma — 3 cách theo thứ tự ưu tiên

### Cách 1 (tốt nhất): Figma MCP server
Đọc được cấu trúc frame, component, token — không chỉ là ảnh.

- **Claude Code**: kết nối một lần:
  ```bash
  claude mcp add --transport http --scope user figma https://mcp.figma.com/mcp
  ```
  rồi mở session mới, gõ `/mcp` → chọn figma → Authenticate (cần quyền xem file).
- **Claude.ai**: bật connector Figma trong Settings → Connectors.

**Quy tắc chọn đúng version (file Figma thường có nhiều page, nhiều bản nháp):**
1. **Ưu tiên link cấp FRAME, không phải link cả file**: người dùng chuột phải vào
   từng frame ĐÃ DUYỆT → "Copy link to selection" (link chứa node-id của đúng
   frame đó). Link cấp frame = version đã được con người chọn, skill không phải đoán.
2. Nếu chỉ nhận được link cả file: liệt kê toàn bộ page + frame đọc được qua MCP,
   **DỪNG hỏi người dùng chọn page/frame chính thức** — không tự đoán. Có thể
   gợi ý loại trừ page có dấu hiệu nháp/lưu trữ (tên chứa archive/old/draft/WIP/
   backup/explore, hoặc v1 khi tồn tại v2) nhưng chỉ loại sau khi người dùng xác nhận.
3. Cùng một màn hình xuất hiện nhiều bản trong page đã chọn → liệt kê các bản
   (kèm screenshot thu nhỏ nếu lấy được) cho người dùng chỉ định bản đúng.
4. **Ghi vết vào `inputs-manifest.md`**: page/frame nào được chọn, node-id,
   ngày chốt, ai xác nhận — làm căn cứ khi có tranh cãi "làm theo bản nào"
   hoặc khi Figma được cập nhật sau này.

Quy ước file `docs-workspace/requirements/figma-links.md` (thêm cột version/ghi chú):
```markdown
| Màn hình | Link frame (Copy link to selection) | Page | Version/ngày duyệt |
| Đăng nhập | https://www.figma.com/design/<key>/...?node-id=<id> | Final v2 | v2.1 · 2026-06-10 |
```
Dùng tool MCP để lấy: metadata/cấu trúc node (danh sách frame, tên component),
screenshot frame để đối chiếu thị giác, và design context (token màu/typo/spacing)
khi cần đánh giá design-system gap. Tên tool cụ thể tùy phiên bản MCP — tra danh
sách tool Figma đang có trong session trước khi gọi.

### Cách 2: Link Figma công khai (không MCP)
Nếu file Figma share "anyone with link can view" — chỉ xem được qua trình duyệt,
KHÔNG fetch API được. Đề nghị người dùng chuyển sang Cách 3 (export ảnh) để skill
phân tích được nội dung.

### Cách 3 (fallback luôn hoạt động): Export ảnh
Người dùng export từng frame trong Figma (chọn frame → Export → PNG 1x hoặc 2x)
vào `docs/requirements/figma/`, **đặt tên file = tên màn hình**
(vd `dang-nhap.png`, `dashboard.png`). Skill đọc ảnh trực tiếp bằng thị giác để:
nhận diện thành phần UI, đối chiếu với screen hiện có, map vào requirement.

Hạn chế của Cách 3 so với MCP: không đọc được design token/tên component →
đánh giá design-system gap chỉ ở mức thị giác, ghi rõ hạn chế này vào
inputs-manifest.md.

## 3. Checklist hoàn thành Pha A

- [ ] Đã đọc được toàn văn URD (kể cả bảng); ghi nhận số section/requirement thô
- [ ] Đã có Figma qua ít nhất 1 trong 3 cách; liệt kê được danh sách màn hình
- [ ] Đã đọc 00-overview + 05-summary của audit
- [ ] Đã ghi `docs/gap/inputs-manifest.md` (nguồn, phiên bản, ngày, thiếu gì)
- [ ] Nếu thiếu đầu vào nào → đã báo người dùng và ghi hạn chế, không âm thầm bỏ qua
