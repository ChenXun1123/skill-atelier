# Skill Atelier · 开源 AI 技能图鉴

> 把散落的能力，收进一座馆。

**在线预览** → https://chenxun1123.github.io/skill-atelier/ · **许可证** [MIT](LICENSE)

一个零依赖的技能图鉴模板：Fork 下来把示例技能换成自己的，就是一个你自己的技能馆。

给本地 AI 技能文件夹做一本可以翻的目录。技能装多了之后，你大概也遇到过这种事：某个东西明明写过，就是想不起来放在哪个文件夹、叫什么名字。

Skill Atelier 用一个静态页面 + 一份 JSON 描述文件解决它：把技能按系列摆进去，双击 `index.html`，像逛展一样翻。

**零依赖**：不联网、不加载外部字体和脚本、不需要 Node、不需要构建。整个文件夹拷到任何地方都能打开。

![封面](_资源/cover.svg)

---

## 快速开始

1. 把技能文件夹放进三个系列目录之一（`01 学术研究/`、`02 数据图表/`、`03 视觉演示/`），每个技能目录里要有 `SKILL.md`
2. 打开 `catalog.json`，复制一条现有条目，改 `id`、`name`、`display`、`brief`、`path`、`entry` 等字段
3. 跑一次更新脚本（Windows）：

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\_资源\更新图鉴.ps1"
   ```

4. 双击 `index.html` 查看

脚本会重算每个系列的件数、校验每个 `SKILL.md` 是否存在、提醒你有哪些文件夹还没登记，然后把数据写进页面。

> **仓库自带 3 条示例技能**（`demo-paper-notes`、`demo-chart-export`、`demo-cover-gen`），内容全部自造，用来演示条目长什么样。它们不是第三方技能，可以直接删掉或替换。

---

## 目录结构

```text
skill-atelier/
├─ index.html              ← 图鉴（双击打开，零依赖离线页）
├─ catalog.json            ← 唯一数据源：分类 + 技能条目
├─ README.md
├─ _资源/
│  ├─ cover.svg            ← 封面（可直接编辑这个 SVG）
│  ├─ 更新图鉴.ps1         ← 一键重算并注入页面
│  └─ icons/               ← 文件夹图标
├─ 01 学术研究/
│  └─ demo-paper-notes/SKILL.md
├─ 02 数据图表/
│  └─ demo-chart-export/SKILL.md
└─ 03 视觉演示/
   └─ demo-cover-gen/SKILL.md
```

---

## catalog.json 字段

| 字段 | 说明 |
| --- | --- |
| `id` | 唯一标识，用小写英文和连字符 |
| `name` | 技能目录名，一般与文件夹同名 |
| `display` | 中文标题，卡片上显示的名字 |
| `brief` | 一句话简介，卡片用 |
| `collection` | 属于哪个系列，填 `research` / `data` / `visual` |
| `path` | 技能目录相对库根的路径 |
| `entry` | `SKILL.md` 的完整相对路径 |
| `description` | 档案页的详细说明 |
| `triggers` | 触发词，点击即复制 |
| `tags` | 标签，参与搜索 |
| `version` / `size` / `source` / `license` | 元信息，按实际填写 |
| `note` | 备注，档案页底部显示 |

`root` 字段默认留空，页脚会显示"本地技能库"。想显示真实路径，填进去即可（脚本不会覆盖它）。

---

## 自定义

- **改分类**：`catalog.json` 里 `collections` 的 `name`、`dir`、`color`、`description`
- **改配色**：`index.html` 顶部的 CSS 变量
- **改封面**：直接编辑 `_资源/cover.svg`，是纯手写矢量，文字和色块都能改
- **加分类**：在 `collections` 里加一条（记得同时新建对应文件夹）

---

## 非 Windows 用户

`_资源/更新图鉴.ps1` 是 PowerShell 脚本。Mac/Linux 上用 Python 版本即可：

```bash
python3 _资源/update_catalog.py
```

它做的事和 ps1 一样：重算每个系列件数、校验 `SKILL.md` 是否存在、把数据注入 `index.html`。只需要 Python 3.6+，无第三方依赖。

如果连 Python 也不想装，也可以手动把 `catalog.json` 压缩成一行贴进 `index.html` 的 `/*DATA-START*/` 与 `/*DATA-END*/` 之间：

```js
/*DATA-START*/
const LIBRARY = { ...这里粘贴 catalog.json 的内容... };
/*DATA-END*/
```

页面只认这一段，不依赖脚本。

---

## 投稿

想让自己的东西出现在这里？两条路：

1. **Fork 自己用**（推荐，不需要征求任何人同意）：点右上角 Fork，删掉三条示例技能，换成你自己的，改 `catalog.json`，跑一次更新脚本。
2. **提 PR 合进主仓库**：如果你有示例、改进或文档补丁，开一个 Pull Request。

提 PR 前请自查：

- 技能**是你原创的**，或你**有再分发许可**；`license` 字段写清来源
- 不含密钥、token、私人绝对路径、公司内网资料
- `SKILL.md` 存在，`catalog.json` 字段填全

详见 [CONTRIBUTING.md](CONTRIBUTING.md)。

---

## 许可

本项目采用 [MIT License](LICENSE)。

- 页面代码（`index.html`、`catalog.json`、脚本）：MIT
- 三条示例技能（`demo-*`）：MIT，内容全部自造
- 本仓库不包含任何第三方技能；若你要收录别人的技能，请先确认其许可证

设计说明：配色为纸色 `#F3EDE2`、卡色 `#FBF7EF`、墨黑 `#1F1D1A`、海军蓝 `#1E2A44`、砖橙 `#B4552D`、苔绿 `#39543F`；中文衬线用系统宋体，拉丁衬线用 Georgia，等宽用 Cascadia Code / Consolas，全部来自系统字体，不联网加载。
