---
name: thesis-orchestrator
description: >-
  Master workflow router for writing, illustrating, editing, de-AI polishing,
  and blind-reviewing Computer Science Master's theses in Microsoft Word (.docx).
  Activate when the user works on a Chinese/English CS graduate thesis, asks for
  an end-to-end thesis workflow, or combines multiple stages (plotting, drafting,
  Word Track Changes editing, de-AI polishing, citation auditing, or mock review).
---

# CS Master's Thesis (Word) Orchestrator

Use this skill as the **single coordination entrypoint** for a Computer Science Master's thesis targeting Microsoft Word (`.docx`) delivery. It enforces strict division of labor across the 7 bundled specialist skills so their instructions never conflict.

## 1. Non-Overlapping Skill Routing Table

| Stage / User Intent | Delegate to Bundled Skill | Hard Boundary |
|---|---|---|
| **Stage 1: Data & Figures** (CSV/JSON analysis, 300-DPI Matplotlib/Seaborn plots) | `scientific-plotting` | Plot directly from raw CSV/JSON; never hand-transcribe numbers. |
| **Stage 1b: Architecture Diagrams & Defense Slides** (Editable `.pptx`, export SVG/PNG) | `pptx` | Keep all vector diagrams editable in `.pptx`; export clean SVG/PNG for Word. |
| **Stage 2a: CS Technical Logic & Structure** (Abstract, Intro, Method, Ablation narrative, claim-evidence alignment) | `cs-paper-writing` | Governs *argument structure and reviewer-facing clarity* (what to claim and prove). |
| **Stage 2b: Chinese Thesis Prose** (Fluent Chinese graduate-thesis style, anti-fluff discipline) | `cn-academic-writing` | Governs *Chinese academic phrasing*; preserves English terms, formulas, and citations. |
| **Stage 3: Direct Word `.docx` Editing** (OOXML edits, Track Changes, comments, 3-line tables, template preservation) | `docx` | Never strip existing Word styles, OMML equations, Zotero field codes, or section breaks. |
| **Stage 4: De-AI Polishing & AIGC Reduction** (Removing LLM phrasing, mechanical parallelisms, inflated adjectives) | `academic-humanizer` | **Zero-mutation rule**: never alter any number, equation, metric, or citation key. |
| **Stage 5: Blind Review & Citation Audit** (Pre-submission mock review, CrossRef/Semantic Scholar/OpenAlex/Retraction checks) | `academic-paper-reviewer` | Runs read-only critique + deterministic script checks (`scripts/check_acronyms.py`, `scripts/check_manuscript_retractions.py`, etc.). |

## 2. Standard 5-Step Word Thesis Workflow

When the user asks for full-chapter or full-thesis assistance, execute in this exact sequence (pausing for confirmation before destructive overwrites):

1. **Lock Evidence & Figures**: Verify raw experiment CSV/JSON/log tables first; generate or refresh 300-DPI plots (`scientific-plotting`) and vector PPTX diagrams (`pptx`).
2. **Structure & Draft**: Establish the contribution-to-evidence spine (`cs-paper-writing`), then draft or revise prose in rigorous Chinese academic register (`cn-academic-writing`).
3. **Safe Word Write-Back**: When editing a `.docx` directly, use `docx` with **Track Changes** enabled by default so supervisors can inspect every edit without losing formatting or Zotero/AxMath fields.
4. **Academic De-AI Pass**: Run `academic-humanizer` on prose paragraphs only, eliminating template transitions, excessive hedging, and inflated qualifiers while keeping every digit and equation verbatim.
5. **Pre-Submission Gate**: Run `academic-paper-reviewer` for multi-perspective blind-review stress testing and verify every citation against live metadata / retraction checks before final Word `F9` TOC & cross-reference refresh.

## 3. Iron-Clad Thesis Integrity Rules

- **Evidence Locking**: Every reported PSNR/SSIM/accuracy/speedup/compression ratio must trace verbatim to a raw data file or user-provided benchmark. Mark missing data explicitly as `[待补充实测]` instead of estimating.
- **No Fabricated Citations**: Never invent DOIs, page numbers, venues, or paper titles. Flag unverified citations for live check via CrossRef / Semantic Scholar / OpenAlex.
- **Format & Tool Interop**: Respect Word styles (`Heading 1–3`, captions, cross-references), Zotero GB/T 7714 fields, OMML / AxMath equations, and binary vs decimal unit discipline (`MiB` vs `MB`).
- **Scope Discipline**: Do not load all 7 sub-skills simultaneously. Activate only the 1–2 sub-skills required for the current turn to keep context lean and avoid rule collisions.
