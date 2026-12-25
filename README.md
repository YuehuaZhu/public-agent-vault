# public-agent-vault

一份配置，通吃 **Claude Code、Codex、Antigravity、Gemini CLI**。  
仓库里的 `.agents/` 与你电脑上的 `~/.agents/` **1:1 完全对应**，不用记复杂路径。

---

## 两步安装（小白直接复制）

```bash
# 1. 拉取仓库
git clone https://github.com/YuehuaZhu/public-agent-vault.git
cd public-agent-vault

# 2. 一键安装（同时装好全局指令、Skills、Superpowers 和配套 CLI）
./install.sh --with-upstream --with-cli
```

> 只想更新仓库里的指令和 Skills（跳过重装 CLI）？直接跑 `./install.sh` 即可。

### 个人称呼 / 习惯不丢失
把 `.agents/personal.example.md` 复制成 `~/.agents/personal.md` 写上你自己的偏好；以后每次运行 `./install.sh` 会自动把它拼在公共指令最前面，仓库更新不会覆盖你的个人设置。

---

## 目录一览（与本机 `~/.agents/` 1:1 对应）

```text
public-agent-vault/
├── README.md                 # 使用说明（当前文件）
├── install.sh                # 一键安装脚本
├── tools.json                # 必装 CLI 清单（飞书 / 企微 / 抖音 / agent-reach / gh）
├── .agents/                  # → 直接对应本机 ~/.agents/
│   ├── AGENTS.md             #   全局指令（Claude / Codex / Gemini 共用）
│   ├── personal.example.md   #   个人偏好模板（本机放 ~/.agents/personal.md）
│   └── skills/               #   共享技能（自动软链给 Claude Code，Codex 原生直读）
│       ├── lark-router/      #   飞书统一路由（内含最新 25 个官方模块）
│       ├── wecom-router/     #   企微统一路由（内含最新 15 个官方模块）
│       ├── douyin-open-cli/  #   抖音开放平台
│       ├── office-kit-pptx/  #   本地可编辑 PPTX 生成
│       ├── repo-init/        #   新项目脚手架
│       └── team-collab/      #   团队 Issue / PR / 发版协作流
└── scripts/                  # 维护者脚本（日常使用无需关心）
    ├── refresh-routers.sh    #   拉取最新飞书/企微官方模块并自动校验
    └── validate.py           #   格式、路由死链与敏感信息检查
```

---

## 维护者常用命令

```bash
./scripts/refresh-routers.sh   # 更新飞书 / 企微双路由到最新
python3 scripts/validate.py    # 校验 YAML、路由链接与密钥安全
```

> 旧版双份目录结构（`builder/claude` + `builder/codex`）归档于 `v1-legacy` 标签。
