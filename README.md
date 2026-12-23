# CS Thesis Word Kit（计算机硕士 Word 毕业论文全栈 Agent 插件）

面向**计算机科学（CS / AI / CV / CG / NLP）中文硕士毕业论文（Microsoft Word `.docx` 交付）**的一体化多端 Agent 插件，原生兼容 **Antigravity（Orca）**、**Claude Code** 与 **Codex**。

本插件将 5 套 GitHub 头部高星（6.9k–211k ★）开源学术/文档 Skills 按最小无冗余切片打包，并通过自定义总控路由 `thesis-orchestrator` 与统一规则 `rules/AGENTS.md` 划分严格边界，彻底避免多技能同时安装时的触发冲突。

---

## 内置 8 大 Skill 与分工边界

| Skill 名称 | 来源仓库 | 职责边界 |
|---|---|---|
| **`thesis-orchestrator`** | 本插件自研总控 | 5 步毕业论文全流程调度、证据锁定、格式保护与单步路由 |
| **`docx`** | `anthropics/skills` (Apache-2.0) | Word `.docx` 原生 OOXML 读写、**修订模式（Track Changes）**、批注、三线表与样式保护 |
| **`pptx`** | `anthropics/skills` (Apache-2.0) | 架构图/机理图矢量 `.pptx` 编辑（导出 SVG/PNG）与开题/答辩 PPT |
| **`cs-paper-writing`** | `Master-cai/Research-Paper-Writing-Skills` (MIT) | 计算机论文论证骨架（摘要/绪论/方法/消融实验与主张-证据对齐） |
| **`cn-academic-writing`** | `zLanqing/codex-claude-academic-skills` (MIT) | 中文硕博学位论文表达润色、学术语体规范与去空泛套话 |
| **`scientific-plotting`** | `zLanqing/codex-claude-academic-skills` (MIT) | Python / Matplotlib / Seaborn 300 DPI 期刊级实验配图与统计检验（已裁除无关物理/天文重资源） |
| **`academic-humanizer`** | `AIScientists-Dev/academic-humanizer` (MIT) | 学术专用去 AI 味、压低 AIGC 疑似率，**绝不改动数据、公式与引文** |
| **`academic-paper-reviewer`** | `Imbad0202/academic-research-skills` (CC-BY-NC-4.0) | 5 席位多视角模拟盲审 + CrossRef / OpenAlex / Semantic Scholar / 撤稿与缩写脚本核验 |

---

## 快速安装

### 1. 一键脚本安装（推荐，支持 Antigravity / Claude Code / Codex）

```bash
git clone https://github.com/FlyPeo/cs-thesis-word-kit.git
cd cs-thesis-word-kit

# 同时安装到 Antigravity、Claude Code 和 Codex 全局目录
./scripts/install.sh --all

# 或按需单端安装：
./scripts/install.sh --antigravity              # -> ~/.gemini/config/plugins/cs-thesis-word-kit
./scripts/install.sh --claude                   # -> ~/.claude/skills/*
./scripts/install.sh --codex                    # -> ~/.codex/skills/*
./scripts/install.sh --workspace /path/to/Paper # -> 仅绑定到单个论文项目 .agents/plugins/
```

### 2. Claude Code 原生插件市场安装（备选）

在 Claude Code 中直接执行：

```text
/plugin marketplace add FlyPeo/cs-thesis-word-kit
/plugin install cs-thesis-word-kit
```

---

## 标准 5 步写作与改稿工作流

1. **出图定数据**（`scientific-plotting` + `pptx`）：直接读取实验 CSV/JSON 出 300 DPI 数据图；架构图用 PPT 矢量绘制并导出 SVG。
2. **搭骨架与中文成文**（`cs-paper-writing` + `cn-academic-writing`）：先对齐每章贡献点与消融证据，再写成平实克制的中文硕博学术正文（桌面端配合 Zotero 7 GB/T 7714 与 AxMath）。
3. **Word 修订模式改稿**（`docx`）：直接在 `.docx` 上开启 Track Changes 留痕修订，保留模板样式、OMML/AxMath 公式与 Zotero 引用域，方便导师审阅。
4. **学术去 AI 味**（`academic-humanizer`）：消除大模型套话、机械排比与营销形容词，压低 AIGC 疑似率且不破坏任何实测数字与公式。
5. **引文核验与模拟盲审**（`academic-paper-reviewer`）：送盲审前执行多视角高压挑刺、缩写核查与参考文献存在性校验，改完后在 Word 全选按 `F9` 刷新目录与交叉引用。

---

## 维护与自检命令

```bash
# 校验三端 manifest JSON、全部 SKILL.md frontmatter、Python 语法及内部依赖路径
python3 scripts/verify_plugin.py

# 一键拉取 5 个上游仓库最新切片并更新 UPSTREAM_LOCK.json
./scripts/sync_upstream.sh
```

上游许可证与精确 commit SHA 见 [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md) 与 [`UPSTREAM_LOCK.json`](./UPSTREAM_LOCK.json)。
