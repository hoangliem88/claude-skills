# Brownfield Takeover Skills — Bộ skill Claude Code cho quy trình tiếp nhận dự án

Bộ 4 skill chuẩn hóa vòng đời tiếp nhận dự án brownfield:
`codebase-audit` (quét hiện trạng) → `gap-analysis` (đối chiếu URD/Figma, sinh ticket)
→ `implement-ticket` (dev làm ticket trong terminal) → `acceptance-review` (TL nghiệm thu).

Tài liệu sử dụng đầy đủ: [`docs/huong-dan-su-dung-bo-skill.md`](docs/huong-dan-su-dung-bo-skill.md)

## Cài đặt (mỗi người một lần)

```bash
git clone <url-repo-nay> ~/claude-skills
cd ~/claude-skills && ./install.sh
```

Script tạo **symlink** từ `~/.claude/skills/<tên-skill>` về repo. Mở session
Claude Code mới, gõ `/skills` để xác nhận 4 skill xuất hiện.

Máy không dùng được symlink (một số môi trường Windows): `./install.sh --copy`.

## Cập nhật

```bash
cd ~/claude-skills && git pull
```

Xong — vì là symlink nên skill tự mới, chỉ cần mở session Claude Code mới.
(Nếu cài bằng `--copy` thì sau `git pull` chạy thêm `./install.sh --copy`.)

## Cài cho một dự án cụ thể (cả team dùng chung qua repo dự án)

```bash
./install.sh --project /đường/dẫn/repo-dự-án
cd /đường/dẫn/repo-dự-án && git add .claude/skills && git commit -m "Add team skills"
```

Lưu ý: cài theo project là bản copy đóng băng tại thời điểm cài — khi bộ skill
có phiên bản mới cần chạy lại lệnh trên và commit.

## Đóng góp / tinh chỉnh skill

Skill là Markdown thuần trong `skills/<tên>/`. Quy trình sửa:

1. Tạo nhánh, sửa `SKILL.md` hoặc file trong `references/`.
2. Cập nhật `docs/huong-dan-su-dung-bo-skill.md` nếu thay đổi ảnh hưởng cách dùng
   (quy ước: skill đổi thì tài liệu đổi cùng).
3. Ghi vào `CHANGELOG.md`, tạo MR để review — đặc biệt các thay đổi về
   quy tắc kiến trúc mặc định và template ticket vì ảnh hưởng mọi dự án.

## Cấu trúc repo

```
skills/
├── codebase-audit/      SKILL.md + references/ (discovery, templates, security checklist)
├── gap-analysis/        SKILL.md + references/ (inputs & figma, templates)
├── implement-ticket/    SKILL.md
└── acceptance-review/   SKILL.md
docs/
└── huong-dan-su-dung-bo-skill.md
install.sh
CHANGELOG.md
```
