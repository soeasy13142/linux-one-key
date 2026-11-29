<div align="center">

# Linux One-Key

**面向 Linux 云服务器的交互式安全加固与环境初始化工具箱**

纯 Bash 零依赖 · 防锁死 SSH 自动回滚 · 改前自动备份 · Lite / Full 双模式

<p>
  <a href="https://github.com/soeasy13142/linux-one-key/releases"><img src="https://img.shields.io/github/v/release/soeasy13142/linux-one-key?style=flat-square&color=0969da&label=Release" alt="Release"></a>
  <a href="https://github.com/soeasy13142/linux-one-key/actions/workflows/test.yml"><img src="https://img.shields.io/github/actions/workflow/status/soeasy13142/linux-one-key/test.yml?branch=main&style=flat-square&label=CI" alt="CI"></a>
  <a href="https://www.shellcheck.net/"><img src="https://img.shields.io/badge/ShellCheck-passing-2da44e?style=flat-square&logo=gnu-bash&logoColor=white" alt="ShellCheck"></a>
  <a href="tests/unit/"><img src="https://img.shields.io/badge/Bats-827%20tests-2da44e?style=flat-square" alt="Bats Tests"></a>
  <a href="tests/docker/"><img src="https://img.shields.io/badge/Docker%20Matrix-9%20distros-0969da?style=flat-square&logo=docker&logoColor=white" alt="Docker Matrix"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/soeasy13142/linux-one-key?style=flat-square&color=24292f&label=License" alt="License"></a>
</p>

<p>
  <a href="#快速开始">快速开始</a> ·
  <a href="#精简版与完整版">模式对比</a> ·
  <a href="#功能一览">功能一览</a> ·
  <a href="#独立合规扫描器">合规扫描 CLI</a> ·
  <a href="#支持的系统">支持系统</a> ·
  <a href="#安全保障机制">安全机制</a> ·
  <a href="#质量与测试验证">测试覆盖</a> ·
  <a href="#参与贡献">参与贡献</a>
</p>

</div>

---

新购一台 Linux 云主机，手动配 SSH、防火墙、Fail2Ban、审计规则和基础服务费时且容易遗漏；网上随手找来的一键脚本又常常黑盒执行、缺少回滚，改坏 SSH 配置就直接失联。

**Linux One-Key** 把常见的基线安全加固与服务器环境初始化拆成独立、幂等、可确认的 Bash 模块。默认以交互式向导推进，每一步先说明影响范围再等待确认，交互界面支持中文与英文切换。

- **防锁死 SSH 流程**：严格按「修改端口 → 配置 Ed25519 密钥 → 禁用密码与 root 登录」的顺序执行；重载前检查活动会话，连接验证失败时由回滚定时器自动恢复原配置。
- **改前备份与写入护栏**：涉及系统配置修改前自动备份至 `/var/log/linux-one-key/backups/`，写入前校验符号链接与文件大小边界，拒绝异常目标写入。
- **按机器规格分层**：1 GB 以下内存的轻量主机可用 `--lite` 模式，只做零/低内存开销的核心加固；标准云主机用完整版覆盖 14 个安全模块、主流服务端软件栈与合规仪表盘。
- **软件安装自带安全基线**：Docker、Nginx、数据库、缓存、消息队列与监控组件不是裸装，安装时同步落盘本地监听、强认证、禁高危命令等基线配置，且子菜单实时显示安装与运行状态。
- **交互加固与只读巡检分离**：支持 `--status` 快速体检，另附独立只读命令行扫描器 `check.sh`，输出终端表格或 `--json`，方便接入 CI 与日常巡检。

---

## 快速开始

所有运行方式均需要 `root` 或 `sudo` 权限。通过 `curl` 管道执行时，脚本会自动拉取仓库压缩包到临时目录并接管终端交互。

### 完整版（默认，推荐 2 GB+ 内存服务器）

包含全部安全加固模块、服务器软件栈、开发工具、备份回滚中心与安全仪表盘：

```bash
curl -fsSL https://raw.githubusercontent.com/soeasy13142/linux-one-key/main/install.sh | sudo bash
```

### 精简版（推荐 <1 GB 低配主机 / VPS）

只启用 SSH、防火墙、内核参数三项核心安全加固与软件源更换，不常驻 Fail2Ban 和 auditd，约可省下 70–150 MB 内存：

```bash
curl -fsSL https://raw.githubusercontent.com/soeasy13142/linux-one-key/main/install.sh | sudo bash -s -- --lite
```

### 只读体检（不改动系统任何配置）

在动手加固之前，可以先看一遍当前主机的安全现状：

```bash
curl -fsSL https://raw.githubusercontent.com/soeasy13142/linux-one-key/main/install.sh | sudo bash -s -- --status
```

> [!IMPORTANT]
> 本脚本会修改 SSH、防火墙、sudo、内核参数等关键系统配置，请务必先在测试机验证后再用于生产环境。
>
> - 修改 SSH 端口或关闭密码登录前，请先确认新端口已在云厂商安全组放行，并能通过密钥成功建立新连接。
> - 请仅从本仓库官方地址获取脚本；向 Issue 反馈问题时，记得脱敏公网 IP、主机名、密钥与配置敏感段。
> - 所有修改前都会在 `/var/log/linux-one-key/backups/` 保留原配置备份，可在主菜单 `[17] 备份与回滚中心` 恢复。

<details>
<summary>其他运行方式与命令行参数（下载审查 / Git 克隆 / npm / CLI 选项）</summary>

#### 下载审查后运行

习惯先读代码再执行时，可以先下载脚本本地审阅：

```bash
wget https://raw.githubusercontent.com/soeasy13142/linux-one-key/main/install.sh
chmod +x install.sh
sudo ./install.sh          # 完整版
sudo ./install.sh --lite   # 精简版
```

#### 克隆仓库运行

适合需要二次定制或离线内网分发的场景：

```bash
git clone https://github.com/soeasy13142/linux-one-key.git
cd linux-one-key
sudo bash install.sh
```

#### 通过 GitHub Packages（npm）安装

仓库同时发布了 `@soeasy13142/linux-one-key` 至 GitHub Packages（需先配置 GitHub Packages 访问令牌，Node.js >= 18）：

```bash
npm install -g @soeasy13142/linux-one-key --registry=https://npm.pkg.github.com
sudo linux-one-key
```

#### 命令行参数一览

| 参数 | 说明 |
|------|------|
| 无参数 | 启动完整版交互式菜单 |
| `--lite` | 启动精简模式（仅核心加固与软件源更换） |
| `--status` | 只读检测当前主机安全状态并给出建议，不写入任何修改 |
| `--version`, `-V` | 显示当前版本号与最近更新摘要 |
| `--help`, `-h` | 显示命令行用法说明 |

</details>

---

## 精简版与完整版

两种模式共享同一套代码和交互体验。在 `--lite` 模式下，完整版专属菜单项会标记为「仅在完整版中可用」，不会误触发高内存组件安装。

| 维度 | 精简版 (`--lite`) | 完整版（默认） |
|------|-------------------|----------------|
| 适用规格 | 1 GB 以下内存的轻量主机 / 小内存 VPS | 2 GB 及以上内存的标准云服务器 |
| 核心安全加固 | SSH 加固、防火墙、内核参数 | 同左 |
| 进阶防护与审计 | 不启用 | Fail2Ban、auditd、用户与 sudo 加固、日志加固、文件系统/服务审计、自动更新、AIDE、ClamAV、Rootkit |
| 软件栈与开发工具 | 仅含软件源更换 | 11 项服务端软件（含安全基线）、4 项开发工具、软件源更换、Swap 扩容 |
| 运维面板 | 无 | 备份与回滚中心、安全仪表盘 |
| 后台内存开销 | 仅防火墙 1 个轻量守护进程（省约 70–150 MB） | 按实际启用的守护进程而定（Fail2Ban、auditd 等） |
| 退出清理 | 正常退出前询问是否清理脚本日志、备份与临时文件（默认清理，选 `n` 保留） | 长期保留备份与报告，支持随时回滚 |

> [!NOTE]
> 精简版选择清理运行痕迹后，已生效的安全加固配置会原样保留，仅移除 `/var/log/linux-one-key` 与 `/tmp` 下的临时文件（清理后将无法通过内置工具回滚，Ctrl+C 中断退出时不会触发清理）。后续新增功能统一合入完整版，精简版长期维持最小安全基线。

---

## 功能一览

### 1. 安全加固（14 个模块）

| 分类 | 模块 | 核心能力 | 模式 |
|------|------|----------|------|
| **基础防线** | SSH 安全加固 | 改非标端口（默认 2222）、Ed25519 密钥、强加密算法、禁 root/密码登录、连接测试与自动回滚 | Lite / Full |
| | 防火墙配置 | 自动识别并配置 UFW / firewalld 规则，放行必要端口并默认拒绝入站 | Lite / Full |
| | 内核安全加固 | sysctl 网络与内核参数加固（SYN cookies、关闭重定向等）及高危内核模块限制 | Lite / Full |
| **入侵防护与权限** | Fail2Ban | 针对 SSH 暴力破解自动封禁异常 IP，带自定义 `jail.local` 模板 | Full |
| | 用户管理 | 创建常规运维账号、配置 sudo 授权与公钥部署 | Full |
| | sudo 权限加固 | `requiretty`/`secure_path`/会话超时收紧、NOPASSWD 巡检、命令全量日志、`visudo -c` 双校验失败回滚 | Full |
| **审计与日志** | auditd 系统审计 | 基于 CIS 基准提供三档审计规则级别，监控关键系统事件 | Full |
| | 日志安全加固 | journald 持久化与空间/保留期限制、logrotate 加固、`/var/log` 关键文件属主与权限修复 | Full |
| | 文件系统审计 | SUID/SGID 文件盘点、关键目录权限检查与无主文件排查 | Full |
| | 系统服务审计 | 扫描监听端口与运行中服务，按需禁用多余服务 | Full |
| **持续与主动防御** | 自动安全更新 | 配置发行版原生无人值守安全补丁更新 | Full |
| | AIDE 完整性监控 | 建立关键系统文件基线，检测未授权篡改 | Full |
| | ClamAV 病毒扫描 | 病毒库更新、定时扫描配置及可选 `clamd` 守护进程 | Full |
| | Rootkit 检测 | 集成 `rkhunter` 与 `chkrootkit` 扫描常见后门与 Rootkit | Full |

### 2. 服务器软件栈（自带安全基线）

所有 11 个服务端软件子菜单均内置**状态感知**，进入菜单即可看到当前组件是「未安装」还是「已安装 · 运行中 / 未运行」，支持一键安装、卸载与状态检查。

| 类别 | 组件 | 内置安全基线要点 |
|------|------|------------------|
| **容器与编排** | Docker | 写入保守 `daemon.json` 基线（日志轮转限幅、容器间隔离 `icc`、`live-restore`），支持按需开启 `userns-remap` |
| | K3s | 轻量级 Kubernetes 安装与卸载管理 |
| **Web 服务** | Nginx | 注入安全响应头 drop-in（隐藏版本号、`X-Frame-Options`、`nosniff`、`Referrer-Policy`），HSTS 可选开启 |
| **数据库与缓存** | PostgreSQL | 默认强制 `scram-sha-256` 认证并仅监听 `localhost` |
| | MySQL / MariaDB | 非交互式安全初始化，默认绑定 `127.0.0.1` |
| | Redis | 绑定 `localhost`，禁用 `FLUSHALL` / `FLUSHDB` / `CONFIG` / `EVAL` 等高危命令 |
| | Memcached | 仅监听 `localhost`、关闭 UDP 防反射放大、配置内存上限 |
| **消息队列** | RabbitMQ | 删除默认 `guest` 账号，管理插件按需启用 |
| **监控栈** | Node Exporter / Prometheus / Grafana | systemd 加固 drop-in、Prometheus 与 Grafana 默认绑定 `localhost`、Grafana 使用官方 OSS 源并禁用匿名访问 |

### 3. 开发环境与系统运维

| 模块 | 说明 | 模式 |
|------|------|------|
| **开发工具** | Git（`.gitconfig` 默认分支与别名）、Vim / Nano 安全配置、Node.js / Python / Go 运行时、编译工具链（`gcc` / `make` / `cmake`） | Full |
| **基础环境初始化** | 自动探测发行版与架构、NTP 时间同步（`chrony` / `ntpd`）与时区设置、Swap 自动检测与扩容（Full） | Lite / Full |
| **更换软件源** | 内嵌 MIT 协议的 [LinuxMirrors](https://github.com/SuperManito/LinuxMirrors)（运行于独立 subshell），支持交互选站、协议切换、EPEL 与恢复官方源 | Lite / Full |
| **备份与回滚中心** | 主菜单 `[17]`，按时间线浏览备份、按模块恢复原路径（双重确认 + 路径校验）、管理 SSH 回滚定时器、清理旧备份 | Full |
| **安全仪表盘** | 主菜单 `[18]`，覆盖 12 个安全模块共 31 项检查，输出综合合规得分与风险等级（≥90 Low / 75–89 Medium / 60–74 High / <60 Critical） | Full |

<details>
<summary>展开交互式主菜单速览与完整向导流程（菜单 [1]–[22]）</summary>

完整版启动时提供四种加固档位预设（基础 / 标准 / 高级 / 自定义），进入主菜单后既可按向导一路推进，也可以只挑需要的模块单独执行。

#### 主菜单结构

- **状态与报告**：`[1]` 系统状态检测 · `[12]` 查看上次加固报告
- **核心与进阶加固**：`[2]` SSH · `[3]` 防火墙 · `[4]` Fail2Ban · `[5]` 审计日志 · `[6]` 用户管理 · `[7]` 内核加固 · `[8]` 文件系统 · `[9]` 服务管理 · `[10]` 自动安全更新 · `[22]` sudo 与日志加固
- **一键向导**：`[11]` 完整安全配置向导（逐步确认，每步可跳过）
- **软件与开发**：`[13]` K3s · `[20]` 服务器软件 · `[21]` 开发工具
- **增强安全工具**：`[14]` AIDE · `[15]` ClamAV · `[16]` Rootkit 检测
- **运维工具**：`[17]` 备份与回滚中心 · `[18]` 安全仪表盘 · `[19]` 更换软件源

#### 完整安全配置向导（菜单 `[11]`）执行顺序

```text
Step 0: 系统初始化（更新软件源索引、时间同步、目录准备）
Step 1: SSH 安全加固（端口、Ed25519 密钥、登录策略、回滚保护）
Step 2: 防火墙配置（UFW / firewalld）
Step 3: Fail2Ban 入侵防护
Step 4: 用户管理（运维用户、公钥、sudo 授权）
Step 5: auditd 审计日志规则
Step 6: 服务管理与开放端口审计
Step 7: 文件系统安全（SUID/SGID 与权限检查）
Step 8: 内核安全参数加固（sysctl）
Step 9: 生成本次安全加固报告
```

> 在 `--lite` 模式下，向导自动精简为 `init → SSH → 防火墙 → 内核参数` 四个核心步骤。

</details>

---

## 独立合规扫描器

如果只想定期巡检服务器基线而不进入交互式菜单，克隆仓库后可直接运行独立只读工具 [`scripts/utils/check.sh`](scripts/utils/check.sh)。它只解析配置文件，不改动系统任何状态，覆盖 `ssh`、`sudo`、`log`、`kernel` 四个检查节。

```bash
# 终端表格输出，扫描全部检查节
bash scripts/utils/check.sh

# 仅扫描指定检查节（可重复指定）
bash scripts/utils/check.sh --section ssh --section sudo

# JSON 结构化输出，配合 jq 提取未通过项接入 CI 或监控告警
bash scripts/utils/check.sh --json | jq -r '.[] | select(.status=="FAIL") | "\(.section).\(.id): \(.detail)"'
```

退出码严格遵循自动化脚本约定：`0` 表示全部通过，`1` 表示存在 `FAIL` 项，`2` 表示参数错误。完整参数与自定义路径环境变量见 [`scripts/utils/README.md`](scripts/utils/README.md)。

---

## 支持的系统

| 发行版 | 版本 | 架构 | 验证状态 |
|--------|------|------|----------|
| Ubuntu | 20.04, 22.04, 24.04 | x86_64, ARM64 | 已通过 Docker Phase 1 / Phase 2（22.04）及 ARM64 真机验证 |
| Debian | 11, 12 | x86_64, ARM64 | 已通过 Docker Phase 1 / Phase 2（12）及 curl Lite 实测 |
| CentOS | 7 | x86_64, ARM64 | 已通过 Docker Phase 1 / Phase 2 及 curl Lite 实测 |
| Rocky Linux | 8, 9 | x86_64, ARM64 | 已通过 Docker Phase 1 及 curl Lite 实测（9） |
| AlmaLinux | 9 | x86_64 | 已通过 Docker Phase 1 验证 |
| Fedora | 最新版 | x86_64, ARM64 | 已通过 curl Lite 核心实测，完整矩阵持续补齐 |
| RHEL | 7+ | x86_64 | 兼容适配，待完整矩阵实测 |

---

## 安全保障机制

线上机器的容错率很低，所有涉及系统关键配置的改动都按「能校验、能撤回」的底线实现：

1. **自动备份与写入护栏**：改配置前自动归档原文件到 `/var/log/linux-one-key/backups/` 并记录元数据；写入前经 `assert_safe_config_target` 校验，拒绝符号链接与超出边界阈值的异常文件；sudo drop-in 写入后会执行 `visudo -c` 双重校验，语法异常立即回滚。
2. **SSH 防锁死回滚**：修改前先检测活动 SSH 会话；配置重载后进行新连接测试，连通失败时由后台回滚定时器自动恢复原有 `sshd_config`。
3. **幂等设计**：每个模块先读取当前状态，已符合基线的项目直接跳过，反复运行不会叠加重复配置或破坏现有规则。

### 执行前建议确认的四件事

- 新 SSH 端口未被其他服务占用，且已在云厂商控制台的安全组放行。
- 先在本地测通密钥登录，再关闭密码登录。
- 禁用 root 远程登录之前，确认已有带 sudo 权限的普通运维账号。
- 改 SSH 配置时保留当前终端窗口不要关闭，等新窗口验证登录成功后再退出。

---

## 质量与测试验证

核心模块均经过 ShellCheck 静态检查、Bats 单元测试和跨发行版 Docker 实测：

| 验证维度 | 覆盖范围 | 当前结果 | 详情入口 |
|----------|----------|----------|----------|
| **ShellCheck 静态分析** | `install.sh`、`scripts/base/`、`scripts/security/` 等脚本 | 全部通过 | [CI 工作流](.github/workflows/test.yml) |
| **Bats 单元测试** | 全模块正常路径、边界条件、幂等性、回滚及中英文 `MSG_*` 键集对称校验 | **827 / 827 通过** | [`tests/unit/`](tests/unit/) |
| **Docker Phase 1** | 9 个发行版 × 8 个核心安全模块配置落盘验证 | **72 / 72 通过** | [`tests/docker/`](tests/docker/) |
| **Docker Phase 2** | 3 个代表发行版 × 7 项特权容器 systemd 服务与回滚实测 | **21 / 21 通过** | [Phase 2 测试报告](tests/docker/phase2-report.md) |
| **curl Lite 端到端实测** | 5 个发行版通过真实 `curl` 管道拉取执行 13 项核心用例 | **65 / 65 通过** | [curl Lite 测试报告](docs/test-reports/curl-lite-mode-test.md) |
| **代码审查** | 5 轮全项目安全、代码质量与静默失败排查 | 累计修复 280+ 问题 | [审查报告归档](docs/code-reviews/) |

<details>
<summary>展开 Docker Phase 1 / Phase 2 详细矩阵与调试记录</summary>

#### Docker Phase 1：配置验证（72 / 72）

| 模块 \ 发行版 | Ubuntu 20.04 | Ubuntu 22.04 | Ubuntu 24.04 | Debian 11 | Debian 12 | CentOS 7 | Rocky 8 | Rocky 9 | Alma 9 |
|----------------|:------------:|:------------:|:------------:|:---------:|:---------:|:--------:|:-------:|:-------:|:------:|
| SSH | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Firewall | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Fail2Ban | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| auditd | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Users | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Kernel | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Filesystem | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Services | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

#### Docker Phase 2：特权容器服务实测（21 / 21）

| 验证项 \ 发行版 | Ubuntu 22.04 | Debian 12 | CentOS 7 |
|----------------|:------------:|:---------:|:--------:|
| SSH 服务监听 | ✅ | ✅ | ✅ |
| 防火墙运行状态 | ✅ | ✅ | ✅ |
| Fail2Ban 服务 | ✅ | ✅ | ✅ |
| auditd 规则加载 | ✅ | ✅ | ✅ |
| 用户 SSH 登录 | ✅ | ✅ | ✅ |
| 安全扫描（nmap） | ✅ | ✅ | ✅ |
| 回滚验证 | ✅ | ✅ | ✅ |

> 容器实测过程中定位并修复的 20 个跨发行版问题（含子 Shell 状态丢失、RHEL 包冲突、CentOS 7 EOL、容器内 D-Bus/firewalld 兼容等）均完整记录在 [`tests/docker-test-debug-log.md`](tests/docker-test-debug-log.md)。

</details>

---

## 项目结构与文档

脚本按职责严格分层，`base`、`security`、`server`、`dev` 与 `lang` 之间保持清晰的依赖边界，便于独立测试和维护。

| 路径 | 职责说明 |
|------|----------|
| `install.sh` | 主入口、参数解析、curl 引导拉取与交互式菜单流程 |
| `scripts/base/` | 日志、系统探测、初始化、模式注册表、备份/回滚、痕迹清理、安全仪表盘与报告 |
| `scripts/security/` | 14 个安全加固模块（SSH、防火墙、内核、Fail2Ban、auditd、sudo、日志等） |
| `scripts/server/` | 11 个带安全基线的服务端软件模块与软件源更换模块 |
| `scripts/dev/` | Git、编辑器、语言运行时与编译工具链模块 |
| `scripts/utils/` | 独立运维工具 CLI（`check.sh` 只读合规扫描器） |
| `scripts/lang/` | 中英文双语翻译键表（`zh.sh` / `en.sh`） |
| `config/` | Fail2Ban、auditd、sysctl 等配置模板 |
| `tests/` | Bats 单元测试集与多发行版 Docker 集成测试框架 |

<details>
<summary>展开完整目录树与模块加载顺序</summary>

```text
linux-one-key/
├── install.sh                       # 主入口脚本（CLI 参数、curl 引导、交互菜单）
├── scripts/
│   ├── base/                        # 基础与运维核心
│   │   ├── utils.sh                 # 日志、写入护栏、SSH/通用工具函数
│   │   ├── detect.sh                # 发行版、架构、权限、网络与包管理器探测
│   │   ├── init.sh                  # 目录初始化、包索引更新、NTP 与时区
│   │   ├── mode.sh                  # Lite / Full 模式与档位注册表
│   │   ├── backup.sh                # 写前备份与原路径恢复原语
│   │   ├── rollback.sh              # SSH 防锁死回滚定时器
│   │   ├── cleanup.sh               # Lite 退出前痕迹清理
│   │   ├── swap.sh                  # Swap 自动检测与智能扩容（Full）
│   │   ├── backup_center.sh         # 备份与回滚中心交互界面（Full）
│   │   ├── dashboard.sh             # 12 模块安全仪表盘（Full）
│   │   └── report.sh                # 加固报告生成
│   ├── security/                    # 14 个安全加固模块
│   │   ├── ssh.sh · firewall.sh · kernel.sh
│   │   ├── fail2ban.sh · audit.sh · users.sh · sudo.sh · logging.sh
│   │   ├── filesystem.sh · services.sh · autoupdate.sh
│   │   └── aide.sh · clamav.sh · rootkit.sh
│   ├── server/                      # 服务器软件与软件源
│   │   ├── docker.sh · nginx.sh · k3s.sh
│   │   ├── postgresql.sh · mysql.sh · redis.sh · memcached.sh · rabbitmq.sh
│   │   ├── node_exporter.sh · prometheus.sh · grafana.sh
│   │   └── mirror.sh                # 软件源更换（subshell 隔离加载 mirrors/lm_core.sh）
│   ├── dev/                         # 开发环境工具
│   │   └── git.sh · editor.sh · runtimes.sh · build_toolchain.sh
│   ├── utils/                       # 独立运维 CLI
│   │   └── check.sh                 # CIS/STIG 只读合规扫描器
│   └── lang/                        # 国际化语言包
│       └── zh.sh · en.sh
├── config/                          # fail2ban / audit / sysctl 配置模板
├── tests/                           # unit/ (827 Bats) + docker/ (9 发行版测试框架)
├── docs/                            # 设计文档、计划、Code Review 与测试报告
└── .github/workflows/               # CI、CodeQL、Markdown Lint 与发布工作流
```

**模块加载顺序**：`utils.sh` → `lang(zh/en)` → `detect.sh` → `init.sh` → `mode.sh` → `cleanup.sh`（Lite）/ `swap.sh`（Full）→ `security/*` → `report.sh` → `server/*` → `dev/*` → `mirror.sh` → `backup_center.sh` → `dashboard.sh`。

</details>

### 延伸文档

| 文档 | 内容 |
|------|------|
| [文档总索引](docs/README.md) | 全部设计文档、计划、审查与测试报告的统一入口 |
| [产品需求文档（PRD）](docs/design/linux-security-hardening-prd.md) | 安全加固范围与模块设计目标 |
| [Lite / Full 双模式设计](docs/design/lite-vs-full-mode.md) | 低内存模式边界与取舍说明 |
| [Docker 测试方案](docs/design/docker-test-design.md) | Phase 1 / Phase 2 自动化验证架构 |
| [开发进度与交接记录](HANDOVER.md) | 当前状态快照、架构决策与已知限制 |

---

## 参与贡献

欢迎通过 Issue 反馈兼容性问题或提交 Pull Request。提交前请先阅读 [`CONTRIBUTING.md`](CONTRIBUTING.md)，并确保本地检查全部通过：

```bash
# 静态代码检查
shellcheck -x install.sh scripts/*/*.sh

# 运行 827 项 Bats 单元测试
bats tests/unit/*.bats

# 运行 Docker 集成测试（需本地安装 Docker）
bash tests/docker/test-all.sh --phase 1
bash tests/docker/test-all.sh --phase 2
```

---

## 版本记录

| 版本 | 日期 | 主要变更 |
|------|------|----------|
| **v1.9.0** | 2026-08-18 | 新增 `--version` 版本与变更查询、中英文语言键对称性守护测试、写配置安全护栏（防符号链接与超限写入）、11 个服务端软件子菜单实时状态感知；单元测试增至 827 项 |
| **v1.8.0** | 2026-08-14 | 新增 Lite 模式退出前运行痕迹清理（保留已生效加固配置） |
| **v1.7.0** | 2026-08-14 | 新增 `[22] sudo 与日志加固` 及独立只读合规扫描器 `scripts/utils/check.sh` |
| **v1.6.0** | 2026-08-01 | 新增备份/回滚中心、安全仪表盘、软件源更换、10 项服务器软件与 4 项开发工具模块 |
| **v1.5.0** | 2026-07-24 | 完成 5 发行版 curl Lite 端到端验证，补齐自动更新 / AIDE / ClamAV / Rootkit / K3s 等模块 |

<details>
<summary>查看早期版本历史（v0.1 – v1.0-alpha）</summary>

| 版本 | 日期 | 主要变更 |
|------|------|----------|
| v1.0-alpha | 2026-07-12 | 通过 9 发行版 Docker Phase 1（72/72）验证，完成主菜单重构与前 4 轮 Code Review |
| v0.4 | 2026-06-24 | 新增 auditd 审计日志与系统服务审计模块 |
| v0.3 | 2026-06-24 | 新增用户管理、内核安全加固与文件系统安全审计 |
| v0.2 | 2026-06-20 | 新增防火墙（UFW / firewalld）与 Fail2Ban 入侵防护 |
| v0.1 | 2026-06-20 | 搭建基础框架、SSH 安全加固、交互式向导与双语支持 |

更细粒度的演进记录见 [`HANDOVER.md`](HANDOVER.md)。

</details>

---

## 参考与致谢

安全基线与工程工具链参考或使用了以下规范与开源项目：

- **安全规范与基线**：[CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks)、[DISA STIG](https://public.cyber.mil/stigs/)、[NIST 安全指南](https://www.nist.gov/itl/smallbusinesscyber/guidance-document/technical-guide-securing-network-devices)、[OpenSSH 手册](https://man.openbsd.org/sshd_config)、[Fail2Ban Wiki](https://github.com/fail2ban/fail2ban/wiki)、[auditd 手册](https://man7.org/linux/man-pages/man8/auditd.8.html)、[dev-sec/linux-baseline](https://github.com/dev-sec/linux-baseline)、[konstruktoid/hardening](https://github.com/konstruktoid/hardening)
- **测试与质量工具**：[Bats-core](https://github.com/bats-core/bats-core)、[ShellCheck](https://www.shellcheck.net/)
- **内嵌组件**：[SuperManito/LinuxMirrors](https://github.com/SuperManito/LinuxMirrors) — 软件源更换功能（MIT License，详见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)）

---

## 许可协议

本项目基于 [MIT License](LICENSE) 开源 © [soeasy13142](https://github.com/soeasy13142)。
