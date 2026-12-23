# Third-Party Notices & Upstream Licenses

`cs-thesis-word-kit` bundles curated slices from 5 upstream open-source Agent Skill repositories for personal academic and research use. Exact pinned commit SHAs are tracked in [`UPSTREAM_LOCK.json`](./UPSTREAM_LOCK.json).

| Bundled Path | Upstream Repository | License | Scope Included |
|---|---|---|---|
| `skills/docx/`, `skills/pptx/` | [anthropics/skills](https://github.com/anthropics/skills) | Apache-2.0 (`LICENSE.txt` preserved inside each skill) | `skills/docx`, `skills/pptx` (OOXML editors, Track Changes, validators, schemas) |
| `skills/cs-paper-writing/` | [Master-cai/Research-Paper-Writing-Skills](https://github.com/Master-cai/Research-Paper-Writing-Skills) | MIT (`LICENSE` preserved) | `research-paper-writing` (curated from Prof. Peng Sida's ML/CV/NLP writing notes) |
| `skills/cn-academic-writing/`, `skills/scientific-plotting/` | [zLanqing/codex-claude-academic-skills](https://github.com/zLanqing/codex-claude-academic-skills) | MIT (`LICENSE` preserved) | `research-writing-skill` + CS/plotting/statistics/citation subset of `scientific-toolkit-skill` |
| `skills/academic-humanizer/` | [AIScientists-Dev/academic-humanizer](https://github.com/AIScientists-Dev/academic-humanizer) | MIT (`LICENSE` preserved) | `SKILL.md`, `examples/` |
| `skills/academic-paper-reviewer/`, `shared/`, `scripts/` (reviewer & citation checkers) | [Imbad0202/academic-research-skills](https://github.com/Imbad0202/academic-research-skills) | CC-BY-NC-4.0 (`LICENSE`, `NOTICE.md`, `THIRD_PARTY.md` preserved) | `academic-paper-reviewer`, citation verification references, `shared/` protocols, and transitive checker/citation verification Python scripts (non-commercial academic use only) |

All custom glue code (`plugin.json`, `.claude-plugin/`, `.codex-plugin/`, `rules/AGENTS.md`, `skills/thesis-orchestrator/`, `scripts/install.sh`, `scripts/sync_upstream.sh`, `scripts/verify_plugin.py`) is provided for personal research workflows; please respect each upstream repository's license terms (notably CC-BY-NC-4.0 non-commercial terms for `academic-paper-reviewer`).
