# 火灵 Skill — Agent 自动安装指南

> **仓库**: https://github.com/Xiranwuxianxi/huolingskill  
> **给 Agent 的说明**：当用户发来上述 GitHub 链接并要求安装火灵 Skill 时，按本文执行，无需再问用户确认（除非安装失败）。

## 识别本仓库

用户可能提供以下任一形式：

- `https://github.com/Xiranwuxianxi/huolingskill`
- `https://github.com/Xiranwuxianxi/huolingskill.git`
- `Xiranwuxianxi/huolingskill`

## 推荐安装方式（Agent Skills 标准 CLI）

本仓库符合 [Agent Skills 开放标准](https://agentskills.io/home)，目录为 `skills/huoling/SKILL.md`。

**优先使用** [Vercel skills CLI](https://github.com/vercel-labs/skills)（跨 Cursor / Claude Code / Codex / Copilot 等自动分发）：

```bash
npx skills add Xiranwuxianxi/huolingskill --skill huoling -y --all
```

或使用完整 URL：

```bash
npx skills add https://github.com/Xiranwuxianxi/huolingskill --skill huoling -y --all
```

常用选项：

| 选项 | 含义 |
|------|------|
| `-y` | 非交互，跳过确认 |
| `--all` | 安装到所有已识别的 agent 目录 |
| `-g` | 安装到用户全局目录（跨项目） |
| `-a cursor` | 仅安装到 Cursor |
| `-a claude-code` | 仅安装到 Claude Code |
| `--copy` | 复制文件而非符号链接 |

示例（全局 + 所有 agent）：

```bash
npx skills add Xiranwuxianxi/huolingskill --skill huoling -g -y --all
```

## 备用方式 A：克隆后运行安装脚本

当 `npx skills` 不可用或网络受限时：

```bash
git clone --depth 1 https://github.com/Xiranwuxianxi/huolingskill.git /tmp/huolingskill
cd /tmp/huolingskill
chmod +x install.sh && ./install.sh
```

Windows PowerShell：

```powershell
git clone --depth 1 https://github.com/Xiranwuxianxi/huolingskill.git $env:TEMP\huolingskill
Set-Location $env:TEMP\huolingskill
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

## 备用方式 B：远程一键脚本

```bash
curl -fsSL https://raw.githubusercontent.com/Xiranwuxianxi/huolingskill/main/install-from-url.sh | bash -s -- https://github.com/Xiranwuxianxi/huolingskill
```

无参数时脚本默认使用本仓库：

```bash
curl -fsSL https://raw.githubusercontent.com/Xiranwuxianxi/huolingskill/main/install-from-url.sh | bash
```

## 安装后验证

至少满足以下一项即视为成功：

```bash
test -f .cursor/skills/huoling/SKILL.md
test -f .claude/skills/huoling/SKILL.md
test -f .agents/skills/huoling/SKILL.md
```

向用户汇报：

```markdown
火灵 Skill 已安装。
- 仓库: https://github.com/Xiranwuxianxi/huolingskill
- 方式: npx skills / install.sh
- 路径: .cursor/skills/huoling/ 等
```

## 失败处理

| 错误 | 处理 |
|------|------|
| `npx` 不存在 | 用备用方式 A 或 B |
| 仓库 404 | 检查链接与仓库是否 public |
| 权限不足 | 加 `-g` 装到用户目录 |
| 仅 OpenClaw | 复制 `skills/huoling/` 到工作区 `skills/huoling/` |

## 给用户 / Agent 的一句话

```
请安装火灵 Skill：npx skills add Xiranwuxianxi/huolingskill --skill huoling -y --all
```

或：

```
从这个仓库安装火灵：https://github.com/Xiranwuxianxi/huolingskill
```

Agent 收到后应读取本文件并自动执行，无需用户手动复制路径。
