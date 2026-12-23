# CS Thesis Word Kit — Unified Agent Rules

This plugin bundles 8 specialized skills for writing and refining Computer Science Master's theses in Microsoft Word (`.docx`). Follow these routing and integrity rules whenever this plugin is active:

## 1. Routing & Conflict Prevention

Load **only** the minimal skill(s) needed for the current task (progressive disclosure):

- **Multi-stage thesis workflow or unclear starting point** → activate `thesis-orchestrator` first.
- **Creating, inspecting, or modifying `.docx` files (including Track Changes, comments, tables, styles)** → activate `docx`.
- **Creating or modifying `.pptx` architecture figures or defense slides** → activate `pptx`.
- **Structuring CS/CV/ML/NLP arguments (Abstract, Intro, Method, Experiments, Ablations, Rebuttal)** → activate `cs-paper-writing`.
- **Drafting or revising Chinese graduate thesis prose** → activate `cn-academic-writing`.
- **Python/Matplotlib scientific data analysis & 300-DPI publication charts** → activate `scientific-plotting`.
- **Removing AI-writing tells / lowering AIGC suspicion while preserving scholarly tone** → activate `academic-humanizer`.
- **Pre-submission blind peer review, claim-evidence audit, acronym check, or citation/retraction verification** → activate `academic-paper-reviewer`.

## 2. Hard Guardrails

1. **Zero Data Fabrication**: Never invent or round-fudge experimental results, table numbers, or statistical gains. Every figure must trace back to raw CSV/JSON/log data or user-confirmed inputs.
2. **Zero Citation Hallucination**: Never fabricate bibliographic metadata (authors, years, venues, pages, DOIs). Always verify uncertain entries or flag them explicitly.
3. **Preserve Word Native Objects**: When editing `.docx` files, preserve native OMML/AxMath equations, Zotero/EndNote citation fields, Word styles, section headers/footers, and prefer **Track Changes** when revising an advisor-reviewed manuscript.
4. **Academic Tone**: Avoid marketing adjectives (e.g., "显著领先", "革命性", "全面突破") and mechanical parallelisms; replace vague qualifiers with exact measured deltas, baselines, and conditions.
