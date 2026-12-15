# 12S2P Modular Solderless Li-Ion Battery Pack

End-to-end engineering design, electro-thermo-mechanical optimization, dynamic **Simscape Battery / Simulink** verification, **SolidWorks 2026** 3D CAD assembly, and publication-grade **LaTeX** documentation for a serviceable **12S2P Molicel INR21700-P45B** solderless battery pack powering a 60 kg two-wheel differential-drive mobile robot base.

<p align="center">
  <img src="cad/renders/pack_12s2p_iso.png" alt="12S2P Modular Solderless Battery Pack CAD Isometric" width="48%" />
  <img src="outputs/figures/fig6_simscape_mission_verification.png" alt="Simscape Battery Electro-Thermal Verification" width="48%" />
</p>

---

## Key Specifications & Verified Performance

| Domain | Metric | Primary Design (`12S2P` P45B) | Requirement / Target | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Architecture** | Series / Parallel / Modularity | **12S2P** (`2 × 6S2P` bolted bricks) | Serviceable, $\le 60\text{ V}$ ES1 | **PASS** |
| **Voltage** | Nominal / Max / EoD Floor | `43.2 V` / `50.4 V` (`25.2 V`/brick) | $V_{\min} = 36.0\text{ V}$, $V_{\text{motor}} = 22.51\text{ V}$ | **PASS** |
| **Energy & Autonomy** | Rated Capacity / Energy / Mix Runtime | `9.00 Ah` / `388.8 Wh` / **`2.08 h`** | $\ge 8.40\text{ Ah}$, $\ge 2.00\text{ h}$ | **PASS** |
| **Peak & Continuous Load** | Peak ($V_{\min}$) / Cont. / Worst RMS | `17.36 A` (`593.79 W`) / `5.23 A` / `5.66 A` | `1.93C` burst ($\le 2.70\text{C}$), `0.60C` cont. | **PASS** |
| **Impedance & Pulse Sag** | Analytical / Simscape 20% SoC Loaded $V_{\min}$ | `36.71 V` (`132 mΩ`) / **`38.88 V`** (`95.8 mΩ`) | $\ge 36.0\text{ V}$ brownout floor | **PASS** |
| **Passive Thermal** | Uphill Steady-State / 30-min Simscape $\Delta T$ | **`+7.54 °C`** / **`+1.70 °C`** (`s = 3.00 mm`) | $< 10\text{ °C}$ rise, $T_{\text{cell}} < 60\text{ °C}$ | **PASS** |
| **Clamping & Creep** | M4 Tie-Rods / Belleville Travel / Creep SF | `9 × M4` (`40 N`/bolt) / `0.785 mm` / `SF = 24.5` | DIN 2093 `8×4.2×0.20` (4× series) | **PASS** |
| **SolidWorks Assembly** | Full Pack Envelope / Mass / Interferences | **`240.0 × 158.0 × 103.5 mm`** / `3.144 kg` | **`0` clashes** (`check_interference`) | **PASS** |

---

## Repository Structure

| Folder | Contents | Guide |
| :--- | :--- | :--- |
| [`src/`](src/README.md) | Modular MATLAB R2024a sizing, Kirchhoff imbalance, spacing Pareto, plotting, CAD export, and Simscape Battery builder | [src/README.md](src/README.md) |
| [`tests/`](tests/tSolderlessPackDesign.m) | `matlab.unittest.TestCase` suite (`7/7` passing in `1.34 s`) verifying PDF parity, $S=1,P=1$ reduction, KCL conservation, and constraints | — |
| [`models/`](models/README.md) | Generated Simscape Battery library (`SolderlessPackLib.slx`) and Simulink electro-thermal testbench (`solderless_pack_sim.slx`) | [models/README.md](models/README.md) |
| [`cad/`](cad/README.md) | SolidWorks 2026 parts (15 `.SLDPRT`), assemblies (`Brick_6S2P`, `BatteryPack_12S2P`), `.STEP`, 3D-print `.STL`, 2D `.PDF` drawings, renders | [cad/README.md](cad/README.md) |
| [`outputs/`](outputs/) | CAD CSV/JSON parameter tables, `6S2P` cell/bolt coordinates, Simscape verification JSON, and 7 high-DPI diagnostic figures | — |
| [`docs/`](docs/README.md) | Comprehensive Markdown report, verified 39-source bibliography, and complete Overleaf/LaTeX engineering report (`docs/report/`) | [docs/README.md](docs/README.md) |

---

## Quick Start

### 1. Run MATLAB Sizing, Optimization & Unit Tests (MATLAB R2024a+)
```matlab
run('run_solderless_pack_design.m')              % Runs sizing, trade study, CAD CSV/JSON & figures
results = runtests('tests/tSolderlessPackDesign.m'); % Verifies all 7 unit & integration tests
```

### 2. Run Dynamic Simscape Battery Verification (Requires Simscape Battery)
```matlab
addpath('src');
buildSimscapePackModel(); % Builds SolderlessPackLib, runs 30-min Uphill & 20% SoC pulse scenarios
```

### 3. Open SolidWorks CAD or Print/Cut Manufacturing Files
- Open [`cad/assemblies/BatteryPack_12S2P.SLDASM`](cad/assemblies/BatteryPack_12S2P.SLDASM) in SolidWorks 2026+, or import [`cad/exports/BatteryPack_12S2P.STEP`](cad/exports/BatteryPack_12S2P.STEP) in any MCAD suite.
- Slice 3D-printable PC-FR/ABS/ASA files in [`cad/exports/`](cad/exports/) (`Spacer_Frame_6S2P.STL`, `Compression_Plate_6S2P.STL`, `Pack_Base_Tray_12S2P.STL`).

### 4. Compile the Full LaTeX Engineering Report
See [`docs/report/README.md`](docs/report/README.md) or run `./build.ps1` inside `docs/report/` (or upload `docs/report/` + `outputs/figures/` + `cad/renders/` to Overleaf).

---

## Verification & Citations

- **Static Analysis:** `0` Code Analyzer issues across all `.m` files (`check_matlab_code`).
- **Unit Tests:** `7/7` passed (`runtests('tests/tSolderlessPackDesign.m')`).
- **Simulink / Simscape:** `model_check` healthy (`0` unconnected ports/lines); Scenario A (`30 min` uphill) and Scenario B (`2 s` pulse at 20% SoC) verified.
- **SolidWorks CAD:** `0` interferences (`check_interference`) across `CellUnit_21700`, `FastenerStack_M4`, `Brick_6S2P`, and `BatteryPack_12S2P`.
- **Academic & Standards Sources:** Compiled via `literature-search-openalex` ([OpenAlex](https://help.openalex.org/)) and `literature-search-arxiv` ([arXiv](https://info.arxiv.org/help/api/index.html)) plus manufacturer datasheets and IEC/DIN/UN standards in [`docs/references_verified.md`](docs/references_verified.md). Please check individual paper licenses in [`.licenses/`](.licenses/) for reuse terms.
