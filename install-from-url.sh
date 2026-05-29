#!/usr/bin/env bash
# 从 GitHub URL 安装火灵 Skill
# 用法:
#   curl -fsSL https://raw.githubusercontent.com/Xiranwuxianxi/huolingskill/main/install-from-url.sh | bash
#   ./install-from-url.sh
#   ./install-from-url.sh https://github.com/Xiranwuxianxi/huolingskill

set -euo pipefail

DEFAULT_REPO="https://github.com/Xiranwuxianxi/huolingskill"
REPO_INPUT="${1:-$DEFAULT_REPO}"
SCOPE="${2:-project}"  # project | global

usage() {
  echo "Usage: $0 [github-url-or-owner/repo] [project|global]" >&2
  echo "Example: $0 https://github.com/Xiranwuxianxi/huolingskill" >&2
  echo "Default: $DEFAULT_REPO" >&2
  exit 1
}

[[ -z "$REPO_INPUT" ]] && usage

# 规范化 repo URL
if [[ "$REPO_INPUT" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
  REPO_URL="https://github.com/${REPO_INPUT}"
else
  REPO_URL="${REPO_INPUT%.git}"
fi

# 提取 owner/repo
if [[ "$REPO_URL" =~ github\.com[:/]([^/]+)/([^/]+) ]]; then
  OWNER="${BASH_REMATCH[1]}"
  REPO="${BASH_REMATCH[2]}"
else
  echo "无法解析 GitHub 地址: $REPO_INPUT" >&2
  exit 1
fi

SKILL_RAW="https://raw.githubusercontent.com/${OWNER}/${REPO}/main/skills/huoling"
INSTALL_RAW="https://raw.githubusercontent.com/${OWNER}/${REPO}/main/install.sh"

echo "火灵 install-from-url"
echo "  仓库: ${OWNER}/${REPO}"

# 优先: npx skills CLI（Agent Skills 标准）
if command -v npx >/dev/null 2>&1; then
  echo "  尝试: npx skills add ..."
  NPX_ARGS=(skills add "${OWNER}/${REPO}" --skill huoling -y)
  if [[ "$SCOPE" == "global" ]]; then
    NPX_ARGS+=(-g --all)
  else
    NPX_ARGS+=(--all)
  fi
  if npx "${NPX_ARGS[@]}" 2>/dev/null; then
    echo "安装完成 (npx skills)."
    exit 0
  fi
  echo "  npx skills 未成功，回退到文件复制..."
fi

# 回退: 下载 install.sh 与 skills/huoling
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

mkdir -p "$TMPDIR/skills"

echo "  下载 skill 文件..."
if command -v curl >/dev/null 2>&1; then
  FETCH="curl -fsSL"
elif command -v wget >/dev/null 2>&1; then
  FETCH="wget -qO-"
else
  echo "需要 curl 或 wget" >&2
  exit 1
fi

# 下载核心文件（最小集）
DEST_SKILL="$TMPDIR/skills/huoling"
mkdir -p "$DEST_SKILL/references" "$DEST_SKILL/templates" "$DEST_SKILL/scripts"

for f in SKILL.md; do
  $FETCH "${SKILL_RAW}/${f}" > "$DEST_SKILL/${f}"
done
for f in progress-model.md stop-gate.md platform-adapters.md interrupt-handling.md; do
  $FETCH "${SKILL_RAW}/references/${f}" > "$DEST_SKILL/references/${f}" 2>/dev/null || true
done
for f in progress-report.md; do
  $FETCH "${SKILL_RAW}/templates/${f}" > "$DEST_SKILL/templates/${f}" 2>/dev/null || true
done
for f in progress_state.py; do
  $FETCH "${SKILL_RAW}/scripts/${f}" > "$DEST_SKILL/scripts/${f}" 2>/dev/null || true
done

# 若可下载完整 install.sh 则用之
if $FETCH "$INSTALL_RAW" > "$TMPDIR/install.sh" 2>/dev/null; then
  chmod +x "$TMPDIR/install.sh"
  cp -R "$DEST_SKILL" "$TMPDIR/skills/"
  (cd "$TMPDIR" && ./install.sh)
  echo "安装完成 (install.sh)。"
  exit 0
fi

# 最终回退: 直接复制到各平台目录
ROOT="$(pwd)"
TARGETS=(
  "$ROOT/.cursor/skills/huoling"
  "$ROOT/.claude/skills/huoling"
  "$ROOT/.agents/skills/huoling"
  "$ROOT/.github/skills/huoling"
)
for t in "${TARGETS[@]}"; do
  rm -rf "$t"
  mkdir -p "$(dirname "$t")"
  cp -R "$DEST_SKILL" "$t"
  echo "  已安装: $t"
done
echo "安装完成 (直接复制)。"
