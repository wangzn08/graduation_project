# Resume Skills Section Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the current skills section with the approved digital-IC-front-end wording while preserving the one-page resume layout and searchable text layer.

**Architecture:** Reuse the existing ReportLab/PyPDF resume generator that already reconstructs project 4 and the lower page. Change only the skills copy and the output filename, then extend the existing verifier to assert the new phrases and reject the old categories. Render the generated PDF with Poppler for visual QA.

**Tech Stack:** Python 3, pypdf, ReportLab, Poppler (`pdftoppm`), PowerShell

## Global Constraints

- Input PDF: `E:\code\hqc_vivado\output\pdf\王泽楠的简历_成果表述统一版.pdf`.
- Output PDF: `E:\code\hqc_vivado\output\pdf\王泽楠的简历_技能特长优化版.pdf`.
- Keep the approved CPU+NPU project and all upper-page content unchanged.
- Keep Microsoft YaHei, 9 pt body text, the existing colors, and a single-page 615 × 870 pt layout.
- Remove the old `语言能力：`、`技术技能：` and `团队能力：` text from the searchable layer.

---

### Task 1: Update the lower-page generator

**Files:**
- Modify: `E:\code\hqc_vivado\tmp\pdfs\update_resume_project4_soc.py`

**Interfaces:**
- Consumes: `SOURCE: Path` and the existing `make_overlay() -> PageObject` implementation.
- Produces: `E:\code\hqc_vivado\output\pdf\王泽楠的简历_技能特长优化版.pdf`.

- [ ] **Step 1: Change the output path without overwriting the approved previous PDF**

```python
OUTPUT = Path(r"E:\code\hqc_vivado\output\pdf\王泽楠的简历_技能特长优化版.pdf")
```

- [ ] **Step 2: Replace the four skill rows with the approved copy**

```python
skills = [
    ("硬件设计：", "熟练使用Verilog进行RTL设计，具备数字IP、SoC与NPU微架构设计、模块集成、参数化设计及流水线、低功耗优化经验。"),
    ("验证与实现：", "熟悉VCS、Verdi仿真调试与覆盖率分析，能够完成Testbench搭建和功能验证；熟悉Design Compiler综合及PrimeTime时序、功耗分析。"),
    ("接口与系统：", "熟悉AXI4、AXI-Lite、APB总线，具备DMA、SRAM接口、片上互联及商用IP集成调试经验。"),
    ("工具与语言：", "熟悉Linux开发环境及常用命令，能够使用MATLAB进行算法建模与结果比对；CET-6，可阅读英文技术文档和数据手册。"),
]
```

- [ ] **Step 3: Measure every physical line before drawing**

```python
for label, value in skills:
    assert_fits(label + value, 22.5)
```

If a row exceeds `CONTENT_RIGHT = 592.5`, split it once at the approved punctuation boundary and run `assert_fits` on both physical lines. Do not reduce the font size or alter the wording.

- [ ] **Step 4: Generate the PDF**

Run:

```powershell
& 'C:\Users\Lenovo\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe' 'E:\code\hqc_vivado\tmp\pdfs\update_resume_project4_soc.py'
```

Expected: prints the new `技能特长优化版.pdf` path and exits with code 0.

### Task 2: Verify searchable text and geometry

**Files:**
- Modify: `E:\code\hqc_vivado\tmp\pdfs\verify_resume_project4_soc.py`

**Interfaces:**
- Consumes: the generated optimized-skills PDF.
- Produces: exit code 0 and a `PASS` report only when content and geometry are valid.

- [ ] **Step 1: Point the verifier at the new file and add required phrases**

```python
PDF_PATH = Path(r"E:\code\hqc_vivado\output\pdf\王泽楠的简历_技能特长优化版.pdf")
REQUIRED.extend(["硬件设计", "验证与实现", "接口与系统", "工具与语言", "商用IP集成调试", "CET-6"])
```

- [ ] **Step 2: Reject the old skill categories**

```python
FORBIDDEN.extend(["语言能力", "技术技能", "团队能力", "具有丰富的团队组建与扩充经验"])
```

- [ ] **Step 3: Check page count and lower-page bounds**

```python
assert len(reader.pages) == 1
assert max(word[3] for word in words) < 870
assert max(word[2] for word in words) <= 592.5
```

- [ ] **Step 4: Run the verifier**

Run:

```powershell
& 'C:\Users\Lenovo\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe' 'E:\code\hqc_vivado\tmp\pdfs\verify_resume_project4_soc.py'
```

Expected: `PASS`, `pages=1`, and no missing or forbidden phrase error.

### Task 3: Render and visually inspect the final page

**Files:**
- Create: `E:\code\hqc_vivado\tmp\pdfs\skills_render\page-1.png`

**Interfaces:**
- Consumes: the verified optimized-skills PDF.
- Produces: a 180-DPI PNG for final visual inspection.

- [ ] **Step 1: Render the final page**

Run:

```powershell
& 'C:\Users\Lenovo\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\poppler\Library\bin\pdftoppm.exe' -png -r 180 -singlefile 'E:\code\hqc_vivado\output\pdf\王泽楠的简历_技能特长优化版.pdf' 'E:\code\hqc_vivado\tmp\pdfs\skills_render\page-1'
```

Expected: `page-1.png` exists and is non-empty.

- [ ] **Step 2: Inspect the rendered page**

Confirm that the four bold category labels align, body rows do not touch the right margin, the honors section remains fully visible, and no text overlaps or clips.

- [ ] **Step 3: Run the verifier once more after the final visual iteration**

Run the Task 2 verification command again. Expected: `PASS` with one page and zero content or geometry failures.
