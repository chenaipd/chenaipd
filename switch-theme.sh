#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$ROOT_DIR/README.md"

usage() {
  cat <<'EOF'
Usage: ./switch-theme.sh <theme> [--with-actions]

Themes:
  a | cyber      方案 A：赛博终端 × 霓虹二次元 (Cyberdeck Terminal)
  b | rpg        方案 B：RPG 冒险者角色面板 (2D Roguelike HUD)
  c | bento      方案 C：高定 Bento Grid 暗黑工程风
  original       还原最初的原始 README.md
  status         查看当前生效的主题

Options:
  --with-actions 启用 GitHub Actions 生成的 3D 霓虹贡献图 + 赛博贪吃蛇
                 (请先 push 到 GitHub 并运行一次 Update Profile 3D & Snake workflow)

Examples:
  ./switch-theme.sh a
  ./switch-theme.sh b --with-actions
  ./switch-theme.sh status
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

CHOICE="$1"
WITH_ACTIONS="${2:-}"

if [[ "$CHOICE" == "status" ]]; then
  if [[ -f "$TARGET" ]]; then
    FIRST_LINE="$(head -n 1 "$TARGET")"
    echo "当前 README.md 头部标识: $FIRST_LINE"
    if grep -q '<!-- ACTIONS_CHARTS:' "$TARGET" && ! grep -q '^<!--$' "$TARGET"; then
      echo "Actions 3D/贪吃蛇图表: 已启用"
    else
      echo "Actions 3D/贪吃蛇图表: 未启用 (可用 --with-actions 开启)"
    fi
  else
    echo "未找到 README.md"
  fi
  exit 0
fi

case "$CHOICE" in
  a|A|cyber)
    SRC="$ROOT_DIR/themes/theme-a-cyber/README.md"
    LABEL="方案 A：赛博终端 × 霓虹二次元"
    ;;
  b|B|rpg)
    SRC="$ROOT_DIR/themes/theme-b-rpg/README.md"
    LABEL="方案 B：RPG 冒险者角色面板"
    ;;
  c|C|bento)
    SRC="$ROOT_DIR/themes/theme-c-bento/README.md"
    LABEL="方案 C：高定 Bento Grid 暗黑工程风"
    ;;
  original|backup)
    SRC="$ROOT_DIR/themes/original/README.md"
    LABEL="原始版本"
    ;;
  *)
    echo "❌ 未知主题: $CHOICE"
    usage
    exit 1
    ;;
esac

cp "$SRC" "$TARGET"

# themes/<name>/README.md 使用 ../../assets/ 以便直接预览；复制到根目录 README.md 时自动转回 ./assets/
python3 - "$TARGET" <<'PY'
import sys, pathlib
p = pathlib.Path(sys.argv[1])
text = p.read_text(encoding="utf-8").replace("../../assets/", "./assets/")
p.write_text(text, encoding="utf-8")
PY

if [[ "$WITH_ACTIONS" == "--with-actions" && "$CHOICE" != "original" && "$CHOICE" != "backup" ]]; then
  python3 - "$TARGET" <<'PY'
import sys, pathlib
p = pathlib.Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
marker = "<!-- ACTIONS_CHARTS:"
idx = text.find(marker)
if idx != -1:
    start_comment = text.find("\n<!--\n", idx)
    end_comment = text.find("\n-->\n", start_comment + 1) if start_comment != -1 else -1
    if start_comment != -1 and end_comment != -1:
        text = text[:start_comment] + "\n" + text[start_comment + 6:end_comment] + "\n" + text[end_comment + 5:]
        p.write_text(text, encoding="utf-8")
PY
  echo "✅ 已切换至【${LABEL}】（已启用 Actions 3D 贡献图 + 贪吃蛇）"
else
  echo "✅ 已切换至【${LABEL}】"
fi

echo "👉 下一步: 运行 'open preview.html' 预览效果，或 git add README.md && git commit -m 'Switch profile theme' && git push"
