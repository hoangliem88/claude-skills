#!/usr/bin/env bash
# install.sh — Cài bộ skill vào Claude Code từ repo này.
#
# Cách dùng:
#   ./install.sh                 # cài bằng SYMLINK (khuyến nghị): git pull là tự cập nhật
#   ./install.sh --copy          # cài bằng COPY: máy không dùng được symlink / muốn bản đóng băng
#   ./install.sh --project DIR   # cài vào .claude/skills của một repo dự án (dạng copy)
#   ./install.sh --uninstall     # gỡ các skill do script này cài
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$REPO_DIR/skills"
TARGET="$HOME/.claude/skills"
MODE="symlink"

SKILL_LIST=()
for d in "$SKILLS_SRC"/*/; do
  [ -f "$d/SKILL.md" ] && SKILL_LIST+=("$(basename "$d")")
done
[ ${#SKILL_LIST[@]} -eq 0 ] && { echo "❌ Không tìm thấy skill nào trong $SKILLS_SRC"; exit 1; }

case "${1:-}" in
  --copy)      MODE="copy" ;;
  --project)   MODE="copy"; TARGET="${2:?Cần đường dẫn dự án}/.claude/skills" ;;
  --uninstall) MODE="uninstall" ;;
  "")          ;;
  *) echo "Tham số không hợp lệ: $1"; exit 1 ;;
esac

mkdir -p "$TARGET"

for s in "${SKILL_LIST[@]}"; do
  dest="$TARGET/$s"
  case "$MODE" in
    symlink)
      # Xóa bản cũ (kể cả symlink hỏng hay thư mục copy cũ) rồi link mới
      rm -rf "$dest"
      ln -s "$SKILLS_SRC/$s" "$dest"
      echo "🔗 $s → symlink (git pull là tự cập nhật)"
      ;;
    copy)
      rm -rf "$dest"
      cp -r "$SKILLS_SRC/$s" "$dest"
      echo "📁 $s → copy vào $TARGET"
      ;;
    uninstall)
      rm -rf "$dest"
      echo "🗑  Đã gỡ $s"
      ;;
  esac
done

if [ "$MODE" != "uninstall" ]; then
  echo ""
  echo "✅ Xong. Mở session Claude Code MỚI và gõ /skills để xác nhận."
  [ "$MODE" = "symlink" ] && echo "ℹ️  Cập nhật sau này: cd $REPO_DIR && git pull (không cần chạy lại script)."
  [ "$MODE" = "copy" ]    && echo "ℹ️  Cập nhật sau này: git pull rồi chạy lại ./install.sh --copy."
fi
