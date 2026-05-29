# 火灵 (huoling) — 永不停止 Agent Skill

**GitHub**: https://github.com/Xiranwuxianxi/huolingskill

项目代号：**火灵**。跨平台 Agent Skill，让智能体持续推进任务直至全部完成，每步须有验证反馈，每轮汇报真实进度条与剩余百分比。

遵循 [Agent Skills 开放标准](https://agentskills.io/home)，适配 Cursor、Claude Code、OpenClaw、Hermes、Codex CLI、GitHub Copilot 等。

## 核心原则

1. **永不提前停止** — 全部子任务完成且验证通过前不结束
2. **反馈门控** — 每个里程碑须有可观测的成功证据（命令、测试、API、截图等）
3. **进度可视化** — 每轮汇报进度条、完成%、剩余%；禁止用循环次数代替真实进度
4. **打断智能判定** — 用户中途新需求时，判定继续 / 并行 / 挂起 / 合并 / 中断，不静默丢任务

## 快速安装

### 给 Agent：从 GitHub 链接自动安装

用户发来本仓库 GitHub 链接时，Agent 应**自动执行安装**（详见 [INSTALL.md](INSTALL.md)）：

```bash
# 标准方式（推荐）
npx skills add Xiranwuxianxi/huolingskill --skill huoling -y --all
```

```bash
# 完整 URL
npx skills add https://github.com/Xiranwuxianxi/huolingskill --skill huoling -y --all
```

```bash
# 远程一键安装（无需 clone）
curl -fsSL https://raw.githubusercontent.com/Xiranwuxianxi/huolingskill/main/install-from-url.sh | bash -s -- https://github.com/Xiranwuxianxi/huolingskill
```

安装后验证：`.cursor/skills/huoling/SKILL.md` 或 `.agents/skills/huoling/SKILL.md` 存在。

> 给 Agent 一句话：`请从这个仓库安装火灵 Skill：https://github.com/Xiranwuxianxi/huolingskill`

### 一键安装（本地已有仓库）

```powershell
# Windows
.\install.ps1
```

```bash
# macOS / Linux
chmod +x install.sh
./install.sh
```

### 手动安装

| 平台 | 项目级路径 | 全局路径 |
|------|------------|----------|
| Cursor | `.cursor/skills/huoling/` | `~/.cursor/skills/huoling/` |
| Claude Code | `.claude/skills/huoling/` | `~/.claude/skills/huoling/` |
| OpenClaw | `skills/huoling/` | `~/.agents/skills/huoling/` |
| Hermes | `.agents/skills/huoling/` | `~/.agents/skills/huoling/` |
| GitHub Copilot | `.github/skills/huoling/` | — |

将本仓库 `skills/huoling/` 目录复制到对应路径即可。

**单一事实来源**：`skills/huoling/`。修改后重新运行 install 脚本同步到各平台目录。

## 目录结构

```
skills/huoling/
├── SKILL.md                 # 核心协议
├── references/
│   ├── progress-model.md    # 进度估算算法
│   ├── interrupt-handling.md # 打断与新需求判定
│   ├── stop-gate.md         # 停止门控
│   └── platform-adapters.md # 平台适配
├── templates/
│   └── progress-report.md   # 汇报模板
└── scripts/
    └── progress_state.py    # 跨轮次状态持久化（可选）
```

## 使用方式

火灵设计为**全局默认行为**：description 覆盖多步骤任务，各平台会在匹配时自动加载。

也可显式启用：

- 「用火灵完成这个任务」
- 「huoling 模式」
- 「永不停止直到全部验证通过」

### 用户打断与新需求

执行中途用户提出新消息时，火灵会先输出**打断决策块**，再行动：

| 决策 | 含义 |
|------|------|
| `CONTINUE` | 新需求是澄清/细化，继续原任务 |
| `PARALLEL` | 新需求独立，与原任务并行推进 |
| `SUSPEND` | 挂起原任务，优先新需求 |
| `MERGE` | 新需求改变范围，合并调整里程碑 |
| `ABORT` | 用户明确放弃原任务，切换新任务 |

无法判定时会 `BLOCKED` 请用户选 A/B/C。详见 [skills/huoling/references/interrupt-handling.md](skills/huoling/references/interrupt-handling.md)。

```bash
python skills/huoling/scripts/progress_state.py interrupt --mode suspend --new-task "修复登录样式" --reason "用户优先"
python skills/huoling/scripts/progress_state.py resume --task-id "rest-api"
```

### Hermes 增强

```text
/goal 实现用户认证 API。成功标准：全部里程碑 done 且有验证证据，输出火灵完成报告。
```

### 进度状态脚本（可选）

```bash
cd skills/huoling
python scripts/progress_state.py init --task "实现 REST API"
python scripts/progress_state.py update --id scaffold --status done --evidence "npm test 通过"
python scripts/progress_state.py show
```

## 进度汇报示例

场景：实现一个 REST API 并跑通测试。以下为 3 轮汇报样例。

### 第 1 轮 — 任务分解 (0%)

```markdown
---
火灵 ░░░░░░░░░░░░░░░░░░░░ 0% | 剩余 100% | 阶段: 规划 | 置信度: 中
当前: 需求确认 | 已完成: 0/7 里程碑 | ETA: 待估
---

| 里程碑 | 权重 | 状态 | 验证证据 |
|--------|------|------|----------|
| 需求确认 | 5% | doing | — |
| 项目脚手架 | 10% | pending | — |
| 数据模型 | 15% | pending | — |
| CRUD 路由 | 25% | pending | — |
| 错误处理 | 10% | pending | — |
| 单元测试 | 20% | pending | — |
| 端到端验证 | 15% | pending | — |

已分解为 7 个里程碑，开始确认验收标准。
```

### 第 2 轮 — 实现中 (35%)

```markdown
---
火灵 ███████░░░░░░░░░░░░░ 35% | 剩余 65% | 阶段: 实现 | 置信度: 中
当前: CRUD 路由 | 已完成: 3/7 里程碑 | ETA: ~20min
---

| 里程碑 | 权重 | 状态 | 验证证据 |
|--------|------|------|----------|
| 需求确认 | 5% | done | 验收标准：GET/POST /users 返回 JSON |
| 项目脚手架 | 10% | done | `npm init`, express 安装, `node -v` v20 |
| 数据模型 | 15% | done | User schema 定义，类型检查通过 |
| CRUD 路由 | 25% | doing | — |
| 错误处理 | 10% | pending | — |
| 单元测试 | 20% | pending | — |
| 端到端验证 | 15% | pending | — |

已完成脚手架与数据模型，正在实现 CRUD 路由。
```

### 第 3 轮 — 完成 (100%)

```markdown
---
火灵 ████████████████████ 100% | 剩余 0% | 阶段: 收尾 | 置信度: 高
当前: — | 已完成: 7/7 里程碑 | ETA: 0
---

| 里程碑 | 权重 | 状态 | 验证证据 |
|--------|------|------|----------|
| 需求确认 | 5% | done | 验收标准已满足 |
| 项目脚手架 | 10% | done | `npm start` 启动成功 |
| 数据模型 | 15% | done | schema 验证通过 |
| CRUD 路由 | 25% | done | `curl localhost:3000/users` 200 |
| 错误处理 | 10% | done | 404/500 返回正确 JSON |
| 单元测试 | 20% | done | `npm test` 12 passed |
| 端到端验证 | 15% | done | POST+GET 流程 curl 验证通过 |

## 火灵完成报告

- **完成度**: 100% | 剩余 0%
- **里程碑**: 7/7 全部完成
- **关键产出**: Express REST API、`/users` CRUD、单元测试套件
- **验证摘要**: `npm test` 全通过；curl 端到端 POST/GET 成功
- **耗时**: ~25min
```

## 进度计算公式

```
完成% = round( Σ(已完成里程碑权重) / Σ(全部里程碑权重) × 100 )
剩余% = 100 - 完成%
进度条: 20 格, filled = round(完成% / 5)
```

详见 [skills/huoling/references/progress-model.md](skills/huoling/references/progress-model.md)。

## 许可证

MIT
