---
name: feature-development
description: linux-one-key 安全加固 / 服务器 / 开发工具模块的功能开发工作流（Bash + ShellCheck + Bats + i18n）。在本仓库新增或修改 scripts/ 下的功能时使用。
---

# Feature Development（linux-one-key）

在本仓库开发 Shell 脚本功能时遵循此流程。总约定见根目录 [`AGENTS.md`](../../../AGENTS.md)。

## Common Files

- `scripts/**/*.sh`
- `scripts/lang/zh.sh`、`scripts/lang/en.sh`（新增用户可见文本时两边同步）
- `config/**`
- `tests/unit/*.bats`

## Suggested Sequence

1. 阅读 `HANDOVER.md` 了解当前进度
2. 阅读 [`docs/design/linux-security-hardening-prd.md`](../../../docs/design/linux-security-hardening-prd.md) 了解需求；复杂任务先在 `docs/plans/` 写 plan
3. 先写 Bats 测试（RED）
4. 实现功能，遵循开发规范：
   - 首行 `#!/usr/bin/env bash`，紧跟 `set -euo pipefail`
   - 函数命名 `snake_case`，常量 `UPPER_SNAKE_CASE`
   - 每个函数必须有注释
   - 用户可见文本使用 `MSG_*` 变量，输出使用 `log_info/success/warn/error`
   - 修改配置文件前先备份
   - 遵守 `AGENTS.md` 中的 Module Boundaries
5. 运行 `shellcheck -x` 与 `bats tests/unit/*.bats`，全部通过（GREEN）后再重构
6. 里程碑完成时按 [`.agents/rules/handover.md`](../../rules/handover.md) 更新 `HANDOVER.md`
7. 本地 commit（conventional commits），**不要擅自 push**

## Typical Commit Signals

- `feat: add <module> hardening`
- `test: add bats cases for <module>`
- `docs: update HANDOVER / README`

## Notes

- 兼容 CentOS 7+ / Ubuntu 20.04+ / Debian 11+（及 README 列出的其他发行版）
- 幂等：重复运行必须安全
