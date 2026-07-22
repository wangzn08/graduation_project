# Resume Project 4 Replacement Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the fourth resume project with the approved CPU+NPU heterogeneous SoC project while preserving the one-page layout and all prior PMIC/tensor edits.

**Architecture:** Use the latest approved PDF as the source. Cover the existing lower-page region with white, redraw project 4 plus the paper/skills/honors sections with ReportLab, omit the generic self-evaluation, merge the overlay with pypdf, then verify the text layer and render the page with Poppler.

**Tech Stack:** Python 3, pypdf, ReportLab, pdfplumber, Poppler, Microsoft YaHei fonts.

## Global Constraints

- Source PDF: `output/pdf/王泽楠的简历_成果表述统一版.pdf`.
- Final PDF: `output/pdf/王泽楠的简历_CPU_NPU异构SoC版.pdf`.
- Keep the resume to one page at 615 × 870 pt.
- Use Microsoft YaHei 9 pt for body text and 11.25 pt bold for section headers.
- Do not describe PicoRV32 as self-developed and do not attribute FPGA work to the candidate.
- Preserve the paper, skills, and honors sections; remove only the generic self-evaluation.

---

### Task 1: Generate the replacement PDF

**Files:**
- Create: `tmp/pdfs/update_resume_project4_soc.py`
- Consume: `output/pdf/王泽楠的简历_成果表述统一版.pdf`
- Produce: `output/pdf/王泽楠的简历_CPU_NPU异构SoC版.pdf`

**Interfaces:**
- Consumes: a one-page PDF with all approved project 1-3 edits.
- Produces: a one-page PDF with the lower page redrawn from project 4 onward.

- [ ] **Step 1: Add line-width assertions before PDF generation**

Register `C:\Windows\Fonts\msyh.ttc` and `msyhbd.ttc`, then assert every body line ends at or before x=592.5 pt using `pdfmetrics.stringWidth`.

- [ ] **Step 2: Build a ReportLab overlay**

Draw a white rectangle over page coordinates x=0..615, y=0..317. Redraw:

```text
（四）CPU+NPU异构SoC设计 - 主要设计者        2026-03 ~ 2026-07
基于开源PicoRV32与自研INT8 NPU构建异构SoC，负责主要架构、NPU RTL及SoC集成，参与功能验证和ASIC评估。
1. 设计16×16输出驻留脉动阵列，由16个4×4计算子阵列组成。每个PE并行完成16组INT8乘法，
   乘积经分组求和后累加到32位寄存器；计算结束后转入移位寄存器，按列级联输出。
2. 完成开源PicoRV32的SoC集成，打通CPU AXI-Lite/MMIO控制路径与NPU 128-bit AXI4 Burst数据路径，设计32-to-128位宽转换、CPU/NPU仲裁和DMA读写。
3. 采用Act/Wgt/Out三级片上SRAM与Ping-Pong缓存，设计im2col和权重预取；通过片上层间驻留和数据复用，减少中间特征的DDR往返。
4. 通过描述符引擎调度Conv、Pool、FC、upsample、eltwise和DFL等算子，同一套NPU完成MNIST与YOLOv8n端到端推理。
5. 在阵列、DMA、数据搬运和SRAM接口加入分层ICG及片选门控；SMIC55/PTPX评估动态功耗降低约78%。
成果：200MHz峰值算力1.64 TOPS，AXI Burst读写带宽利用率98%，20项模块测试全部通过，RTL覆盖率95.68%；MNIST 10/10、YOLO 4框匹配。
```

Use 12 pt leading. Place the paper header at top 673.444 pt, skills at 722.194 pt, and honors at 794.944 pt. Shift their body text by 36 pt from the source coordinates. Do not redraw self-evaluation.

- [ ] **Step 3: Merge and write the PDF**

Use `page.merge_page(overlay)` and `PdfWriter` to write the final one-page artifact.

- [ ] **Step 4: Run the generator**

Run:

```powershell
& 'C:\Users\Lenovo\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe' 'E:\code\hqc_vivado\tmp\pdfs\update_resume_project4_soc.py'
```

Expected: the final PDF path is printed and the command exits 0.

### Task 2: Verify text and layout constraints

**Files:**
- Create: `tmp/pdfs/verify_resume_project4_soc.py`
- Test: `output/pdf/王泽楠的简历_CPU_NPU异构SoC版.pdf`

**Interfaces:**
- Consumes: the generated PDF.
- Produces: pass/fail assertions for page count, required text, forbidden text, font size, and margins.

- [ ] **Step 1: Add required and forbidden phrase assertions**

Required phrases include `CPU+NPU异构SoC设计`, `开源PicoRV32`, `主要设计者`, `片上层间驻留和数据复用`, `1.64 TOPS`, and `RTL覆盖率95.68%`. Forbidden phrases include `以太网数据传输系统`, `自我评价`, `Digi_top`, `提交GDS`, and `自研PicoRV32`.

- [ ] **Step 2: Add geometry assertions**

Assert one page, all lower-page words end at x≤592.6 pt, body sizes are 9 pt, section headers are 11.25 pt, and the last honors line ends above top=852 pt.

- [ ] **Step 3: Run verification**

Run:

```powershell
& 'C:\Users\Lenovo\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe' 'E:\code\hqc_vivado\tmp\pdfs\verify_resume_project4_soc.py'
```

Expected: `PASS`, `pages=1`, and no assertion failures.

### Task 3: Render and inspect the final page

**Files:**
- Create: `tmp/pdfs/project4_soc_render/page-1.png`
- Inspect: `output/pdf/王泽楠的简历_CPU_NPU异构SoC版.pdf`

**Interfaces:**
- Consumes: the verified PDF.
- Produces: a 180 DPI PNG for visual QA.

- [ ] **Step 1: Render with Poppler**

Run `pdftoppm.exe -png -r 180 -f 1 -singlefile` against the final PDF.

- [ ] **Step 2: Inspect the PNG**

Confirm no clipping, overlap, black boxes, font mismatch, uneven rule placement, or crowded bottom margin. Confirm project 4 has eight body lines and self-evaluation is absent.

- [ ] **Step 3: Re-run text verification after the final visual iteration**

Run the Task 2 verification command again. Expected: `PASS`.
