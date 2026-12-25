---
name: wecom-router
version: 2.0.0
description: >-
  企业微信（WeCom）统一路由入口：仅当用户明确提到「企微 / 企业微信 / 微盘 / 企微文档 / 智能文档 / 智能表格」或提供企微链接（doc.weixin.qq.com、page.weixin.qq.com、drive.weixin.qq.com）时触发。统一路由企微消息、通讯录、日程、会议、待办、邮件、微盘、文档/表格/智能表格/智能文档/PPT 与媒体搬运。纯本地写作/PPT/表格任务勿触发。先读本路由定位模块，再按需读子目录 SKILL.md。
metadata:
  requires:
    bins: ["wecom-cli"]
---

# 企业微信（WeCom）统一路由表

所有企微操作遵循**三层按需加载**：① 查本表定位模块 → ② 首次执行前**必读** [`wecomcli-shared/SKILL.md`](wecomcli-shared/SKILL.md) 做环境与鉴权检查 → ③ 读目标子模块的 `SKILL.md`（及所需 `references/`），勿凭记忆拼参数。

## 0. 公共前置与安全红线（所有操作必读）

- 入口：[`wecomcli-shared/SKILL.md`](wecomcli-shared/SKILL.md)
- 必做：检查 `wecom-cli` 已安装且版本 ≥ 1.2.1、凭证已授权、识别机器人 vs 授权真人身份，并严格遵守 **ID 类内部字段禁止外露** 约束。

## 1. URL 与易混淆边界快速分流

| 信号 / URL 特征 | 目标模块 | 易错提醒 |
| :--- | :--- | :--- |
| `doc.weixin.qq.com/smartpage/...` 或 `page.weixin.qq.com/smartpage/...` | `wecomcli-smartpage` | 智能文档；企微内未指定文档类型时默认用它 |
| `doc.weixin.qq.com/doc\|flowchart\|mind/...` | `wecomcli-doc` | 在线 doc / 流程图 / 脑图文档（**不是生图**；画在智能文档页内走 `smartpage`） |
| `doc.weixin.qq.com/smartsheet/s3_...` | `wecomcli-smartsheet` | 智能表格（类数据库）；企微内未明确说“在线表格”时默认用它 |
| `doc.weixin.qq.com/sheet/...` | `wecomcli-sheet` | 普通在线表格，以及本地 `.xlsx/.csv/.tsv` 读写分析 |
| `drive.weixin.qq.com/s?k=...` 或问“文件在微盘哪” | `wecomcli-disk` | 文件级操作（搜索/路径/上传下载/改名/建目录）；读写文档内容仍走对应文档模块 |
| 说“企微约个会/开会”未明说线上还是线下 | **先消歧再建** | 线下日程/会议室走 `wecomcli-calendar`；含入会链接的线上会议走 `wecomcli-meeting`，未明确须先追问确认 |

## 2. 全量模块路由表（15 模块，不重不漏）

### 基础与媒体搬运
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **公共前置** | CLI 安装/版本检查、授权状态、机器人与真人身份查询、通用输出红线（必读前置） | [`wecomcli-shared/SKILL.md`](wecomcli-shared/SKILL.md) |
| **媒体搬运** | 基于 `media_id` 下载媒体到本地，或上传本地文件换取 `media_id`（只搬运，不解析内容） | [`wecomcli-media/SKILL.md`](wecomcli-media/SKILL.md) |

### 沟通与通讯录
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **聊天消息** | 查可发送会话范围，向单聊/群聊发送文本、Markdown、图片、文件、语音、视频 | [`wecomcli-message/SKILL.md`](wecomcli-message/SKILL.md) |
| **通讯录** | 按姓名/拼音/英文名/别名查人、区分同名、查 `userid`/部门/职务 | [`wecomcli-contact/SKILL.md`](wecomcli-contact/SKILL.md) |
| **企微邮箱** | 内部邮件发送/回复/转发、搜索列表、详情与附件解析、发会议日程邀约邮件 | [`wecomcli-email/SKILL.md`](wecomcli-email/SKILL.md) |

### 日程、会议与待办
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **日程管理** | 不含在线会议链接的日程/线下碰头预约、会议室预定、查改删、查忙闲 | [`wecomcli-calendar/SKILL.md`](wecomcli-calendar/SKILL.md) |
| **在线会议** | 含会议号/入会链接的线上会议创建/查询/改删、纪要、待办、逐字转写原文 | [`wecomcli-meeting/SKILL.md`](wecomcli-meeting/SKILL.md) |
| **待办管理** | 待办创建、查询筛选、修改标题/描述/参与人/截止时间、完成与删除退出 | [`wecomcli-todo/SKILL.md`](wecomcli-todo/SKILL.md) |

### 文档、演示与权限管理
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **智能文档** | SmartPage 新建、导入 `.md`、读写/局部编辑、子页面、附件、看板/图表/表单页 | [`wecomcli-smartpage/SKILL.md`](wecomcli-smartpage/SKILL.md) |
| **在线文档/脑图/流程图** | doc 文档 / Word 导入 / 流程图文档 / 脑图文档创建与读写 | [`wecomcli-doc/SKILL.md`](wecomcli-doc/SKILL.md) |
| **在线 PPT** | 企微在线 slide 演示文稿生成、页面级编辑、导入本地 `.ppt/.pptx` | [`wecomcli-pptx/SKILL.md`](wecomcli-pptx/SKILL.md) |
| **文档公共管理** | 跨类型文档搜索（最近浏览/创建）、改名、添加成员权限、设置加入规则 | [`wecomcli-doc-manage/SKILL.md`](wecomcli-doc-manage/SKILL.md) |

### 表格与微盘
| 模块 | 核心职责 | 文档入口 |
| :--- | :--- | :--- |
| **智能表格** | SmartSheet 结构/子表/字段/记录/视图/图表、下载附件、行列填色高亮、Webhook 兜底 | [`wecomcli-smartsheet/SKILL.md`](wecomcli-smartsheet/SKILL.md) |
| **在线表格** | Sheet 创建导入、单元格/公式/样式/筛选/条件格式/版本历史，及本地 Excel/CSV 处理 | [`wecomcli-sheet/SKILL.md`](wecomcli-sheet/SKILL.md) |
| **微盘 / 共享空间** | 文件列表/搜索/查位置路径/元信息、上传下载、重命名、新建文件夹 | [`wecomcli-disk/SKILL.md`](wecomcli-disk/SKILL.md) |
