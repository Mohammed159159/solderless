# LaTeX Engineering Report (`docs/report/`)

Complete multi-chapter LaTeX report documenting the 12S2P modular solderless battery pack from initial actuator load requirements through MATLAB analytical sizing, Kirchhoff parallel imbalance, Simscape Battery electro-thermal simulation, SolidWorks 2026 CAD assembly, and Stage-4 bench validation.

## Structure

- `main.tex` — Master `report` document (title page, abstract, ToC, LoF, LoT, bibliography)
- `references.bib` — 41 verified BibTeX entries (`OpenAlex`, `arXiv`, textbooks, DIN/IEC/UN standards, datasheets)
- `sections/01_introduction_and_requirements.tex` — Ch. 1 (Design Methodology & V-Model) & Ch. 2 (Mobile Base Load Budget & Profile Reconciliation)
- `sections/02_electrical_sizing_and_trade_study.tex` — Ch. 3 (Electrical Sizing, 5-Cell Trade Study, Joule Heat, Kirchhoff Parallel Imbalance)
- `sections/03_mechanical_thermal_and_safety_design.tex` — Ch. 4 (2-Brick Mechanics, Holm Contact Physics, Polymer Creep, Belleville Springs, Spacing Pareto, Passive Cooling, Mass & Safety)
- `sections/04_matlab_simscape_verification.tex` — Ch. 5 (MATLAB R2024a Module Traceability, 7/7 Unit Tests, 3D Simscape Battery & Simulink Verification)
- `sections/05_solidworks_cad_and_manufacturing.tex` — Ch. 6 (SolidWorks 2026 Parts, Sub-Assemblies, Clash Resolution, Master CAD Tables, Bolt Coordinates, BOM & Exports)
- `sections/06_bench_validation_and_conclusion.tex` — Ch. 7 (Stage-4 1S2P Coupon Bench Protocol, IEC/UN Compliance Checklist, Conclusions)
- `build.ps1` — PowerShell build helper (`pdflatex` + `bibtex` + `pdflatex` × 2)

## Compiling to PDF

### Option A: Local TeX Live / MiKTeX
```powershell
cd d:\Projects\MATLAB\solderless_battery_pack\docs\report
.\build.ps1
```

### Option B: Overleaf
`main.tex` sets `\graphicspath{{../../outputs/figures/}{../../cad/renders/}}`. When uploading to Overleaf, either upload the full repository zip (keeping `docs/report/`, `outputs/figures/`, and `cad/renders/`) or copy the PNGs from `outputs/figures/` and `cad/renders/` alongside `main.tex`.
