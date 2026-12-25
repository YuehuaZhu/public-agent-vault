---
name: lark-router
version: 2.0.0
description: >-
  飞书 / Lark 统一路由入口：所有飞书操作（消息群聊、云文档/Markdown/知识库/云盘/画板、多维表格 Base、电子表格、幻灯片、日历、会议/妙记、任务、邮箱、审批、考勤、OKR、通讯录、妙搭应用、实时事件）或飞书/豆包云文档链接（*.feishu.cn、*.larkoffice.com、/docx/、/wiki/、/base/、/sheets/、/slides/、/app/、/page/）的单一入口。先读本路由定位模块，再按需读对应子目录的 SKILL.md。
metadata:
  requires:
    bins: ["lark-cli"]
---

# 飞书 / Lark 统一路由表

所有飞书操作遵循**三层按需加载**：① 查本表定位模块 → ② 首次执行前读前置鉴权 `lark-shared/SKILL.md` → ③ 读目标子模块的 `SKILL.md`（及所需 `references/`），勿盲猜参数，随时可用 `lark-cli <模块> --help` / `lark-cli schema` 核验。

## 0. 认证与前置（所有操作必读）

- 入口：[`lark-shared/SKILL.md`](lark-shared/SKILL.md)
- 覆盖：`lark-cli config init`、`lark-cli auth login --domain <域>`、`--as user` vs `--as bot` 身份切换、缺少 scope 补授权与 `_notice` 处理。

## 1. URL 路径防踩坑分流（按路径而非域名判断，兼容 `doubao.com`）

| URL 路径 / 特征 | 目标模块 | 易错提醒 |
| :--- | :--- | :--- |
| `/docx/<token>` | `lark-doc` | 正文/图片/思维笔记读写；独立评论走 `lark-drive` |
| `/wiki/<token>` | `lark-wiki` / `lark-doc` | 空间与节点结构走 `lark-wiki`，正文编辑走 `lark-doc` |
| `/base/<token>` 或 BaseApp `/app/` | `lark-base` | Base 应用模式（BaseApp）走 `lark-base`，**不走 `lark-apps`** |
| `/page/<token>`、`/app/app_xxx`、`*.feishuapp.com` | `lark-apps` | 妙搭应用，**不是飞书云文档** |
| `/sheets/<token>` | `lark-sheets` | 普通电子表格；按关键词搜云盘文件先走 `lark-drive` |
| `/slides/<token>` | `lark-slides` | 原生飞书幻灯片；独立画板走 `lark-whiteboard` |
| 妙记 URL / `minute_token` / `meeting_id` | `lark-meeting` | 过去或进行中的会议/纪要/逐字稿；预约未来会议走 `lark-calendar` |
| 未知云空间链接 / 需导入本地文件 | `lark-drive` | `lark-cli drive +inspect` 识类型，`drive +import` 导入 Office/CSV/MD |

## 2. 全量模块路由表（25 模块，不重不漏）

### 沟通与人员
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **即时通讯** | 发/回消息、搜聊天记录、群聊与成员管理、收发文件图片、表情回复、加急、交互卡片与回调 | [`lark-im/SKILL.md`](lark-im/SKILL.md) |
| **飞书邮箱** | 邮件起草、收发/回复/转发、搜索、文件夹/标签/联系人、收信规则与监听 | [`lark-mail/SKILL.md`](lark-mail/SKILL.md) |
| **通讯录** | 姓名/邮箱 ↔ `open_id` 互查、员工资料与签名、搜索可见机器人/智能体（组织树遍历走 OpenAPI） | [`lark-contact/SKILL.md`](lark-contact/SKILL.md) |

### 文档与知识空间
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **云文档** | Docx / Wiki 文档读取、创建、编辑、插入/下载图片附件、思维笔记 | [`lark-doc/SKILL.md`](lark-doc/SKILL.md) |
| **原生 Markdown** | 飞书云盘原生 `.md` 文件查看、创建、上传、patch 编辑与 diff 对比（非本地文件） | [`lark-markdown/SKILL.md`](lark-markdown/SKILL.md) |
| **知识库** | 知识空间创建/查询、空间成员管理、节点层级移动/复制与快捷方式 | [`lark-wiki/SKILL.md`](lark-wiki/SKILL.md) |
| **云空间 Drive** | 目录与文件上传下载/移动复制删除、权限/评论/订阅/密级标签、本地文件导入 | [`lark-drive/SKILL.md`](lark-drive/SKILL.md) |
| **画板** | 文档内画板查询、导出预览图/节点结构、DSL/Mermaid 更新画板 | [`lark-whiteboard/SKILL.md`](lark-whiteboard/SKILL.md) |

### 数据表格与演示
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **多维表格 Base** | 建表/字段/记录/视图/公式/表单/仪表盘/BaseApp/权限/workflow/模板中心 | [`lark-base/SKILL.md`](lark-base/SKILL.md) |
| **电子表格 Sheets** | 工作表与行列操作、单元格值/公式/样式、图表/透视表/条件格式、财务建模、Excel/CSV 导入导出 | [`lark-sheets/SKILL.md`](lark-sheets/SKILL.md) |
| **幻灯片 Slides** | 创建演示文稿、读取与增删/局部替换幻灯片页面 | [`lark-slides/SKILL.md`](lark-slides/SKILL.md) |

### 协同与行政办公
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **日历与会议室** | 查看/搜索/创建/更新日程、管理参会人、查忙闲与推荐时段、预定会议室 | [`lark-calendar/SKILL.md`](lark-calendar/SKILL.md) |
| **视频会议与妙记** | 会议记录/纪要/逐字稿/妙记读写搜索、进行中会议实时问答与会中聊天（兼容旧入口 [`lark-note`](lark-note/SKILL.md)） | [`lark-meeting/SKILL.md`](lark-meeting/SKILL.md) |
| **任务与清单** | 待办任务增删改查、子任务、清单、协作成员、附件、任务智能体注册与记录 | [`lark-task/SKILL.md`](lark-task/SKILL.md) |
| **审批** | 查询处理审批待办/已办/实例、搜索审批定义并发起原生审批（非任务、不含三方审批） | [`lark-approval/SKILL.md`](lark-approval/SKILL.md) |
| **考勤打卡** | 查询个人考勤打卡记录 | [`lark-attendance/SKILL.md`](lark-attendance/SKILL.md) |
| **OKR** | 查看/编辑 OKR 周期、目标、关键结果、对齐关系、量化指标与进展 | [`lark-okr/SKILL.md`](lark-okr/SKILL.md) |

### 应用开发、事件与扩展
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **妙搭应用** | Spark/Miaoda 全栈应用开发/云端生成/部署发布、原型设计、DB/存储/日志/监控/权限/自动化触发器 | [`lark-apps/SKILL.md`](lark-apps/SKILL.md) |
| **实时事件流** | `lark-cli event consume` 订阅消息/审批/任务/会议/妙记/评论等实时 NDJSON 事件 | [`lark-event/SKILL.md`](lark-event/SKILL.md) |
| **原生 OpenAPI** | 现有 CLI 未封装的接口探索与 `lark-cli api` 原始调用 | [`lark-openapi-explorer/SKILL.md`](lark-openapi-explorer/SKILL.md) |
| **自定义 Skill 制作** | 将飞书原子 API 或多步流程封装为可复用 Skill | [`lark-skill-maker/SKILL.md`](lark-skill-maker/SKILL.md) |

### 编排工作流
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **会议纪要周报** | 汇总指定时间范围的会议纪要并生成结构化报告 | [`lark-workflow-meeting-summary/SKILL.md`](lark-workflow-meeting-summary/SKILL.md) |
| **日程待办摘要** | 编排 `calendar +agenda` 与 `task +get-my-tasks` 生成今日/本周安排摘要 | [`lark-workflow-standup-report/SKILL.md`](lark-workflow-standup-report/SKILL.md) |
