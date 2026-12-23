# 参与这个项目

先谢一句。这是个很小的工具，任何能让它更好用的改动都欢迎。

## 三种参与方式

**1. Fork 自己用（最推荐，不用问我）**

点右上角 Fork，把三条 `demo-*` 示例技能删掉，换成你自己的，改 `catalog.json`，跑一次更新脚本，推到你自己的仓库。想让别人能在线看，去 Settings → Pages 打开。

这条路不需要 PR，也不需要许可。

**2. 提 Pull Request**

如果你有：一个值得当示例的技能、一个页面/脚本的改进、一处文档修正——开 PR。

**3. 开 Issue**

发现 bug、页面在某个浏览器上错位、文案有错，直接开 Issue 描述清楚：你做了什么、期望什么、实际什么、用的什么系统/浏览器。

## PR 检查清单

提交前请自己过一遍：

- [ ] 技能是**你原创的**，或者你**有再分发许可**（在条目的 `license` 字段写清来源，例如 `MIT`、`CC BY 4.0`、`作者授权`）
- [ ] **不含** API key、token、密码、私人绝对路径（如 `C:\Users\你的名字\...`）、公司内网资料
- [ ] `SKILL.md` 文件真实存在，`catalog.json` 里的 `entry` 路径能对上
- [ ] 跑过 `_资源/更新图鉴.ps1`（Windows）或 `python3 _资源/update_catalog.py`（Mac/Linux），没有报缺文件
- [ ] 一个 PR 只做一件事（加一个技能 / 修一个 bug / 改一处文档），方便回滚

## 技能条目怎么填

`catalog.json` 的 `skills` 数组里，一个技能一条：

```json
{
  "id": "your-skill-id",
  "name": "your-skill-id",
  "display": "中文标题",
  "brief": "一句话说清它解决什么问题",
  "collection": "research | data | visual",
  "path": "01 学术研究/your-skill-id",
  "entry": "01 学术研究/your-skill-id/SKILL.md",
  "description": "详细说明：什么时候用、做什么、产出什么",
  "triggers": ["一句能唤起它的话", "另一句"],
  "tags": ["标签", "参与搜索"],
  "version": "1.0.0",
  "size": "1.2 MB",
  "source": "原创",
  "license": "MIT",
  "note": "可选：一句提醒，比如依赖什么环境"
}
```

## 不接受的东西

- 从别人仓库直接拷来、没写来源的技能
- 带密钥、token、内部资料的内容
- 只改空格/换行的无意义 PR
- 把项目改成需要构建工具或联网加载资源（整个项目的卖点是"零依赖、双击能开"）

## 许可

你提交的内容默认按 [MIT](LICENSE) 授权。
