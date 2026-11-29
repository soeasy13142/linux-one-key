# .agents/ — 跨 agent 共享资产

本目录存放**与具体 AI 工具无关**的规则、技能与工作流，任何 agent 都可直接读取。
总入口与最高优先级指令见根目录 [`AGENTS.md`](../AGENTS.md)。

## 目录结构

```text
.agents/
├── README.md                 # 本文件
├── rules/                    # 按需阅读的细分规则（纯 Markdown）
│   └── handover.md           # HANDOVER.md 维护规则
└── skills/                   # 通用 Agent Skills 格式（<name>/SKILL.md + YAML frontmatter）
    └── feature-development/
        └── SKILL.md          # 安全加固功能开发工作流
```

## 约定

- **单一事实来源**：项目约定只写在 `AGENTS.md` 与本目录；工具专属文件（`.claude/CLAUDE.md`、`GEMINI.md`、`.cursor/rules/` 等）只做指向，不复制内容。
- **工具中立措辞**：不写某个工具独有的工具名 / 斜杠命令 / 模型名（如 `AskUserQuestion`、`TodoWrite`）；需要时用"向用户提问""子 agent"等通用描述。
- **Skills 格式**：每个技能一个目录，`SKILL.md` 带 `name` / `description` frontmatter，可被 Codex、Antigravity、Gemini CLI、Claude Code 等支持 Agent Skills 的工具识别。
- **工具专属配置**（权限、hooks、插件开关）仍放在各自目录（如 `.claude/settings.json`），且不入库。

## 各工具接入方式

| 工具 | 读取方式 |
|------|---------|
| Codex / Cursor / GitHub Copilot / Antigravity / Zed / Aider 等 | 原生读取根目录 `AGENTS.md` |
| Claude Code | `.claude/CLAUDE.md` 通过 `@../AGENTS.md` 导入（本地文件，未入库；新克隆可在根目录建 `CLAUDE.md` 写入 `@AGENTS.md`） |
| Gemini CLI | 在 `.gemini/settings.json` 设 `"context": {"fileName": ["AGENTS.md"]}`，或建 `GEMINI.md` 写入 `@AGENTS.md` |
| 其他 | 让 agent 启动时先读 `AGENTS.md` |
