#!/usr/bin/env bash
set -euo pipefail

# Refresh bundled upstream skill slices from the 5 canonical GitHub repositories
# and update UPSTREAM_LOCK.json with the new commit SHAs.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "[1/3] Cloning minimal sparse upstream snapshots into ${TMP_DIR}..."
git clone --depth 1 --filter=blob:none --sparse https://github.com/anthropics/skills.git "${TMP_DIR}/anthropics-skills"
git -C "${TMP_DIR}/anthropics-skills" sparse-checkout set skills/docx skills/pptx

git clone --depth 1 https://github.com/Master-cai/Research-Paper-Writing-Skills.git "${TMP_DIR}/master-cai"
git clone --depth 1 https://github.com/zLanqing/codex-claude-academic-skills.git "${TMP_DIR}/zlanqing"
git clone --depth 1 https://github.com/AIScientists-Dev/academic-humanizer.git "${TMP_DIR}/academic-humanizer"

git clone --depth 1 --filter=blob:none --sparse https://github.com/Imbad0202/academic-research-skills.git "${TMP_DIR}/imbad0202"
git -C "${TMP_DIR}/imbad0202" sparse-checkout set academic-paper-reviewer shared scripts academic-paper

echo "[2/3] Syncing clean slices & recomputing transitive script dependencies..."
python3 - "$PLUGIN_ROOT" "$TMP_DIR" <<'PY'
import ast, json, re, shutil, subprocess, sys
from pathlib import Path

BASE = Path(sys.argv[1])
UP = Path(sys.argv[2])

def copy_clean(src: Path, dst: Path):
    if dst.exists():
        shutil.rmtree(dst)
    def _ignore(d, names):
        return [n for n in names if n in (".git", "__pycache__", ".DS_Store") or n.endswith(".pyc")]
    shutil.copytree(src, dst, ignore=_ignore)

def set_frontmatter_name(skill_md: Path, new_name: str):
    txt = skill_md.read_text(encoding="utf-8")
    m = re.match(r'^---\n(.*?)\n---\n', txt, re.S)
    assert m, f"Missing YAML frontmatter in {skill_md}"
    fm = re.sub(r'^name:\s*.*$', f'name: {new_name}', m.group(1), count=1, flags=re.M)
    skill_md.write_text(f"---\n{fm}\n---\n" + txt[m.end():], encoding="utf-8", newline="\n")

copy_clean(UP / "anthropics-skills/skills/docx", BASE / "skills/docx")
copy_clean(UP / "anthropics-skills/skills/pptx", BASE / "skills/pptx")

copy_clean(UP / "master-cai/research-paper-writing", BASE / "skills/cs-paper-writing")
shutil.copy2(UP / "master-cai/LICENSE", BASE / "skills/cs-paper-writing/LICENSE")
set_frontmatter_name(BASE / "skills/cs-paper-writing/SKILL.md", "cs-paper-writing")

copy_clean(UP / "zlanqing/research-writing-skill", BASE / "skills/cn-academic-writing")
shutil.copy2(UP / "zlanqing/LICENSE", BASE / "skills/cn-academic-writing/LICENSE")
set_frontmatter_name(BASE / "skills/cn-academic-writing/SKILL.md", "cn-academic-writing")

sci_src = UP / "zlanqing/scientific-toolkit-skill"
sci_dst = BASE / "skills/scientific-plotting"
if sci_dst.exists():
    shutil.rmtree(sci_dst)
sci_dst.mkdir(parents=True)
shutil.copy2(sci_src / "SKILL.md", sci_dst / "SKILL.md")
shutil.copy2(UP / "zlanqing/LICENSE", sci_dst / "LICENSE")
if (sci_src / "agents").is_dir():
    copy_clean(sci_src / "agents", sci_dst / "agents")
(sci_dst / "references/scientific-skills").mkdir(parents=True)
for f in (sci_src / "references").iterdir():
    if f.is_file():
        shutil.copy2(f, sci_dst / "references" / f.name)
for sub in [
    "citation-management", "exploratory-data-analysis", "literature-review",
    "matplotlib", "networkx", "paper-lookup", "pdf", "scientific-visualization",
    "scikit-learn", "seaborn", "statistical-analysis", "statsmodels", "sympy",
]:
    sp = sci_src / "references/scientific-skills" / sub
    if sp.is_dir():
        copy_clean(sp, sci_dst / "references/scientific-skills" / sub)
set_frontmatter_name(sci_dst / "SKILL.md", "scientific-plotting")

hum_dst = BASE / "skills/academic-humanizer"
if hum_dst.exists():
    shutil.rmtree(hum_dst)
hum_dst.mkdir(parents=True)
for item in ["SKILL.md", "LICENSE", "README.md", "examples"]:
    p = UP / "academic-humanizer" / item
    if p.is_dir():
        copy_clean(p, hum_dst / item)
    elif p.is_file():
        shutil.copy2(p, hum_dst / item)

im = UP / "imbad0202"
copy_clean(im / "academic-paper-reviewer", BASE / "skills/academic-paper-reviewer")
for lic in ["LICENSE", "NOTICE.md", "THIRD_PARTY.md"]:
    if (im / lic).is_file():
        shutil.copy2(im / lic, BASE / "skills/academic-paper-reviewer" / lic)
for cit_ref in sorted((im / "academic-paper/references").glob("*cit*")):
    if cit_ref.is_file():
        shutil.copy2(cit_ref, BASE / "skills/academic-paper-reviewer/references" / cit_ref.name)
copy_clean(im / "shared", BASE / "shared")

sc_src = im / "scripts"
seed_scripts = {
    "ars_write_scope_guard.py", "audit_panel_claims.py", "check_acronyms.py",
    "check_author_letter.py", "check_manuscript_retractions.py", "check_panel_synthesis.py",
    "check_phase_conformance.py", "check_pipeline_integrity.py", "check_re_review_synthesis.py",
    "check_reviewer_sprint_prompt_sync.py", "check_sprint_contract.py", "recompute_receipts.py",
    "review_panel_provenance.py", "revision_roadmap.py", "verify_panel_recommendations.py",
    "arxiv_client.py", "crossref_client.py", "openalex_client.py", "semantic_scholar_client.py",
    "retraction_status.py", "citation_verification_summary.py", "uncited_assertion_detector.py",
    "check_392_citation_verification_intake.py", "verify_submission_package.py",
}
resolved, queue = set(), [s for s in seed_scripts if (sc_src / s).exists()]
while queue:
    cur = queue.pop()
    if cur in resolved:
        continue
    resolved.add(cur)
    try:
        tree = ast.parse((sc_src / cur).read_text(encoding="utf-8", errors="ignore"))
    except SyntaxError:
        continue
    for node in ast.walk(tree):
        mods = [a.name.split(".")[0] for a in node.names] if isinstance(node, ast.Import) else (
            [node.module.split(".")[0]] if isinstance(node, ast.ImportFrom) and node.module else []
        )
        for mod in mods:
            cand = f"{mod}.py"
            if (sc_src / cand).exists() and cand not in resolved:
                queue.append(cand)
            if (sc_src / mod).is_dir() and (sc_src / mod / "__init__.py").exists():
                copy_clean(sc_src / mod, BASE / "scripts" / mod)

for fn in sorted(resolved):
    shutil.copy2(sc_src / fn, BASE / "scripts" / fn)
if (sc_src / "ars_phase_scope_manifest.json").is_file():
    shutil.copy2(sc_src / "ars_phase_scope_manifest.json", BASE / "scripts/ars_phase_scope_manifest.json")

lock = {}
for name, url in [
    ("anthropics-skills", "https://github.com/anthropics/skills"),
    ("master-cai", "https://github.com/Master-cai/Research-Paper-Writing-Skills"),
    ("zlanqing", "https://github.com/zLanqing/codex-claude-academic-skills"),
    ("academic-humanizer", "https://github.com/AIScientists-Dev/academic-humanizer"),
    ("imbad0202", "https://github.com/Imbad0202/academic-research-skills"),
]:
    sha = subprocess.check_output(["git", "-C", str(UP / name), "rev-parse", "HEAD"], text=True).strip()
    lock[name] = {"repo": url, "commit": sha}
(BASE / "UPSTREAM_LOCK.json").write_text(json.dumps(lock, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY

echo "[3/3] Verifying plugin integrity..."
python3 "${PLUGIN_ROOT}/scripts/verify_plugin.py"
