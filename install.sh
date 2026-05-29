#!/usr/bin/env bash
# 火灵 (huoling) Skill 安装脚本 — Unix
# 将 skills/huoling/ 同步到各平台项目级目录

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$ROOT/skills/huoling"

if [[ ! -d "$SOURCE" ]]; then
  echo "源目录不存在: $SOURCE" >&2
  exit 1
fi

TARGETS=(
  "$ROOT/.cursor/skills/huoling"
  "$ROOT/.claude/skills/huoling"
  "$ROOT/.agents/skills/huoling"
  "$ROOT/.github/skills/huoling"
)

sync_skill() {
  local dest="$1"
  rm -rf "$dest"
  mkdir -p "$(dirname "$dest")"
  cp -R "$SOURCE" "$dest"
  echo "已同步: $dest"
}

for target in "${TARGETS[@]}"; do
  sync_skill "$target"
done

echo ""
echo "火灵 Skill 安装完成。"
echo "源目录 (单一事实来源): $SOURCE"
echo "已同步到 Cursor / Claude Code / Hermes / GitHub Copilot 项目级路径。"
echo "OpenClaw 使用源目录: $SOURCE"
