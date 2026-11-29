# AGENTS.md — Linux One-Key

> **本文件是所有 AI 编码 agent 的唯一权威指令源**（Codex / Cursor / GitHub Copilot / Gemini CLI / Antigravity / Claude Code / Aider / Zed 等通用）。
> 各工具专属入口（如 `.claude/CLAUDE.md`）只做指向，**内容冲突时以本文件为准**。
> 共享的规则 / 技能 / 工作流放在 [`.agents/`](.agents/)，见 [`.agents/README.md`](.agents/README.md)。

Linux 云服务器安全加固 + 一键环境初始化脚本（Bash, ShellCheck, Bats, Docker CI）。
详见 [README.md](README.md) 完整介绍。

- **Tech**: Bash 5.x, ShellCheck, Bats-core, Docker CI
- **Tests**: 827 Bats 单元测试, Docker Phase 1 (72/72) + Phase 2 (21/21)（以 README / HANDOVER 中的最新数字为准）

## Key Conventions

- **Session resume**: 每次启动会话时先读 `HANDOVER.md` 恢复上下文，缺失则 `git log --oneline -20`
- **Shell**: `#!/usr/bin/env bash` + `set -euo pipefail`
- **Naming**: `snake_case` 函数, `UPPER_SNAKE_CASE` 常量
- **i18n**: 用户可见文本使用 `MSG_*` 翻译变量（见 `scripts/lang/`），不硬编码
- **Output**: 使用 `utils.sh` 的 `log_info/success/warn/error`，不直接 `echo`
- **Backup**: 修改配置文件前必须备份原文件
- **Test**: 新增脚本/函数必须配 Bats 测试用例
- **TDD**: 先写测试 → 通过 → 重构（详见 `CONTRIBUTING.md`）
- **HANDOVER sync**: 里程碑/决策变更后更新 `HANDOVER.md` 状态快照，不追 per-file changelog（git 已记录）；细则见 [`.agents/rules/handover.md`](.agents/rules/handover.md)
- **Git**: 完成修改后必须提交，但别擅自 push
- **Sub-agents**: 若所用工具支持子 agent / 后台任务，优先把调研、批量阅读、独立子任务委派出去，保持主会话上下文精简

## Module Boundaries

| Module | Responsibility | Must NOT import |
|--------|---------------|-----------------|
| `scripts/base/` | 基础环境（utils/detect/init/report/mode/backup/rollback/swap/cleanup/dashboard） | security, server, lang |
| `scripts/security/` | 安全加固（ssh/firewall/fail2ban/audit/users/kernel/filesystem/services/autoupdate/aide/clamav/rootkit/sudo/logging） | dev, server |
| `scripts/server/` | 服务器软件安装（docker/nginx/mysql/postgresql/redis/memcached/rabbitmq/prometheus/grafana/node-exporter/k3s/mirror） | security (except utils) |
| `scripts/dev/` | 开发工具（git/editor/runtimes/build_toolchain） | security, server |
| `scripts/utils/` | 独立 CLI 工具（check.sh 合规扫描） | — |
| `scripts/lang/` | i18n 翻译（zh.sh, en.sh） | 任何业务模块 |
| `install.sh` | 主入口·菜单·交互流程 | 所有模块 |

## DO / DON'T

### ✅ DO

- 复杂任务先写 plan 文件到 `docs/plans/`（读 `docs/plans/README.md`）
- 遇到不清楚的决策或任何问题，必须先向用户提问确认（使用所用工具的提问机制，没有则直接在对话中问）
- 完成任何修改必须 commit
- 高频小颗粒本地 commit，push 前整理
- 修改 `scripts/security/*` 后跑 `shellcheck + bats`
- 任务收尾前主动确认是否符合预期

### 🚫 DON'T

- 不要主动 `git push`（先问用户）
- 不要在没有 plan 的情况下做跨模块重构
- 不要长串 micro-commit 直接 push
- 不要使用 `echo` 替代 `log_*` 函数
- 不要跳过 ShellCheck / Bats
- 不要硬编码密钥、密码、token

## Commands

```bash
shellcheck -x install.sh scripts/*/*.sh   # 静态检查（CI 至少覆盖 base/ security/ install.sh）
bats tests/unit/*.bats                    # 单元测试
bash tests/docker/test-all.sh             # Docker 集成测试（需 Docker）
```

## Architecture

```text
install.sh (菜单·交互入口)
  └─ scripts/
       ├─ base/     → utils.sh → detect.sh → init.sh → report.sh（+ mode/backup/rollback/cleanup/...）
       ├─ security/ → ssh/firewall/fail2ban/audit/users/kernel/filesystem/services/...
       ├─ server/   → docker/nginx/mysql/redis/k3s/mirror/...
       ├─ dev/      → git/editor/runtimes/build_toolchain
       ├─ utils/    → check.sh
       └─ lang/     → zh.sh / en.sh
```

**Key invariants:** 所有 source 使用 `${SCRIPT_DIR}` 绝对路径；幂等设计重复运行安全；修改前自动备份到 `/var/log/linux-one-key/backups/`。

## 参考外部项目：科技lion（kejilion.sh）

本地克隆：`科技lion脚本/sh/`（2026-08-18，v4.5.7，约 19MB 含 .git，未纳入本仓库版本管理）

- **来源**: github.com/kejilion/sh（Apache-2.0）· 著名 Linux 一键工具箱 · 单文件 `kejilion.sh` 约 2.85 万行
- **定位**: 全能交互式工具箱（主菜单 + `k` CLI 子命令双入口；7 语言整文件副本 + 翻译 CI；KPanel Web 面板经 `KJ_*_NONINTERACTIVE` 环境变量驱动；异步埋点 send_stats 可关）
- **深度分析**: [`docs/research/kejilion-study.md`](docs/research/kejilion-study.md)（文档 / 脚本设计 / 代码逻辑 / 测试方法 4 个视角）
- **值得借鉴**: `k` 命令别名层（含中文别名，如 `k 安装 nano`）；多包管理器 `install()/remove()` 抽象（apt/yum/dnf/apk/pacman/zypper/opkg/pkg）；`systemctl()` 跨发行版包装（Alpine→service）；环境变量非交互协议（`KJ_*_NONINTERACTIVE=1`）供 Web 面板与测试复用；内置 `k` 命令速查表（帮助/教学）；版本自更新入口
- **对比差异（我方优势，勿模仿其缺点）**: kejilion 是单文件 monolith、无 `set -euo pipefail`、状态持久化靠 sed 改自身安装副本、埋点默认开启；我方为多文件模块化 + ShellCheck/Bats + 幂等 + 备份 + 显式 i18n（MSG_*），这些优势保持即可

## Reference

| Purpose | File |
|---------|------|
| 人类入口（特性、快速开始、测试覆盖） | [`README.md`](README.md) |
| 项目进度、变更日志 | [`HANDOVER.md`](HANDOVER.md) |
| 开发者指南（TDD、Git 工作流） | [`CONTRIBUTING.md`](CONTRIBUTING.md) |
| Agent 共享规则 / 技能 | [`.agents/`](.agents/) |
| 架构设计文档 | [`docs/design/`](docs/design/) |
| 执行计划文件 | [`docs/plans/`](docs/plans/) |
| Code Review 报告 | [`docs/code-reviews/`](docs/code-reviews/) |
| 测试报告 | [`docs/test-reports/`](docs/test-reports/) |
| 发布检查清单 | [`docs/release-checklist.md`](docs/release-checklist.md) |
