# Solderless Li-Ion Battery Pack Design & Engineering Defense Report

**Project:** Modular Bolted-Compression Battery Pack for 60 kg Mobile Robot Base  
**MATLAB / Simscape Environment:** MATLAB R2024a (`24.1.0.2537033`), Simulink, Simscape, Simscape Battery  
**Date:** 2026-12-15  

---

## 1. Executive Summary & Recommended Architecture

Based on the actuator and battery sizing specifications from the attached MATLAB Live Script PDFs (`base_sizing_analytical_approach.pdf` and `battery_sizing_analytical_approach.pdf`), the recommended baseline architecture is a **12S2P Molicel INR21700-P45B** solderless pack split into **two modular 6S2P bolted-compression bricks** wired in series via a **10 AWG silicone jumper + XT90-S anti-spark connector**.

| Metric | Primary Recommended (`12S2P` Molicel P45B) | Alternate (`12S3P` Samsung 30Q) | Requirement / Limit | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Cell Count & Modularity** | 24 cells (`2 × 6S2P` bricks) | 36 cells (`2 × 6S3P` bricks) | Serviceable modular bricks | **PASS** |
| **Brick / Pack Max Voltage** | 25.2 V / brick · 50.4 V pack max | 25.2 V / brick · 50.4 V pack max | $\le 60\text{ V}$ DC (ES1/SELV) | **PASS** |
| **Pack Nominal Voltage ($3.6\text{ V/cell}$)** | 43.2 V nominal (36.0 V floor) | 43.2 V nominal (36.0 V floor) | $V_{\text{motor,needed}} = 22.51\text{ V}$ | **PASS** |
| **Rated Capacity / Energy** | 9.00 Ah / 388.8 Wh | 9.00 Ah / 388.8 Wh | $\ge 8.40\text{ Ah}$ (with derating) | **PASS** |
| **Achievable Runtime (Mix)** | **2.08 h** | **2.08 h** | $\ge 2.00\text{ h}$ | **PASS** |
| **Peak / Continuous C-Rate** | 1.93 C / 0.60 C | 1.93 C / 0.60 C | $\le 2.70\text{ C}$ burst / $\le 0.90\text{ C}$ cont. | **PASS** |
| **Pack Impedance ($R_{\text{contact}} = 2\text{ m}\Omega$)** | $132.0\text{ m}\Omega$ (Simscape EoD: $95.8\text{ m}\Omega$) | $138.0\text{ m}\Omega$ | Minimize sag & Joule heat | **PASS** |
| **Loaded EoD Voltage at Peak ($17.36\text{ A}$)** | **36.71 V** (Simscape: **38.88 V**) | **36.60 V** | $\ge 36.0\text{ V}$ brownout floor | **PASS** |
| **Worst-Case Uphill Cell $\Delta T_{\text{ss}}$** | **+7.54 °C** (Simscape 30-min: **+1.70 °C**) | **+8.17 °C** | $< 10\text{ °C}$ passive air | **PASS** |
| **Inter-Cell Air Gap ($s_{\text{opt}}$)** | **3.00 mm** ($s_{\min} = 2.80\text{ mm}$) | **3.00 mm** ($s_{\min} = 2.80\text{ mm}$) | Bolt sleeve + TRP + IEC 62368-1 | **PASS** |
| **Single Brick Dimensions ($L \times W \times H$)** | **164.00 × 52.40 × 91.15 mm** | **145.70 × 67.80 × 86.00 mm** | $\le 220\text{ mm}$ FDM print bed | **PASS** |
| **Total Pack Mass (% of 60 kg Robot)** | **2.732 kg** (**4.55%**, $142.3\text{ Wh/kg}$) | **3.012 kg** (**5.02%**, $129.1\text{ Wh/kg}$) | Compact mobile base payload | **PASS** |
| **Clamping Hardware / Brick** | 9× M4 tie-rods + 4× DIN 2093 `8×4.2×0.20` | 14× M4 tie-rods + 4× DIN 2093 `8×4.2×0.20` | $SF_{\text{creep}} \ge 3$, travel $\ge 0.6\text{ mm}$ | **PASS** |

**Why 12S2P Molicel INR21700-P45B beats 18650 options:** It cuts total cell count and solderless mechanical contact joints by **33%** (48 joints vs. 72 joints in 12S3P 30Q), saves **280 g**, delivers higher specific energy (**142.3 Wh/kg** vs. **129.1 Wh/kg**), and maintains **45 A/cell** continuous margin (more than 5× above the $8.68\text{ A/cell}$ peak draw).

---

## 2. Requirements, Boundary Specs & Traceability

### 2.1 Inputs Extracted from Attached MATLAB Live Script PDFs

All downstream battery requirements are derived strictly from the mobile base actuator sizing (`base_sizing_analytical_approach.pdf`) and traction/aux energy model (`battery_sizing_analytical_approach.pdf`):

* **Mobile Base Kinematics & Dynamics:** $m = 60\text{ kg}$, $m_{\text{wheel}} = 0.8\text{ kg}$, $J_m = 2.5\times 10^{-5}\text{ kg}\cdot\text{m}^2$, $R = 0.1\text{ m}$, $c_r = 0.015$, $v_{\max} = 2\text{ m/s}$, $a_{\text{acc}} = a_{\text{dec}} = 1\text{ m/s}^2$, $n_{\text{wheels}} = 2$, $G = 20$, $\eta_g = 0.85$, mechanical $SF = 1.2$, $\omega_{\text{wheel,max}} = 20\text{ rad/s}$, slopes $\alpha \in \{+5^\circ, 0^\circ, -5^\circ\}$.
* **Mission Cycle & Mix:** Symmetric trapezoidal profile `[ACC, CRUISE, DEC, DWELL]` with durations $t_{\text{ph}} = [2, 25, 2, 5]\text{ s}$ ($t_{\text{cycle}} = 34\text{ s}$), mission mix `0.20 Uphill / 0.60 Flat / 0.20 Downhill`, target autonomy $t = 2.0\text{ h}$.
* **Motor, Driver & Auxiliary Electronics:** $K_t = 0.04\text{ N}\cdot\text{m/A}$, $R_{\text{ll}} = 0.6\ \Omega$, $\eta_{\text{drv}} = 0.95$, average electronics load $P_{\text{aux}} = 40\text{ W}$, peak electronics load $P_{\text{aux,max}} = 80\text{ W}$, no regenerative braking credited ($P_{\text{mech}} = \max(T_m, 0)\,\omega_m$), no holding brake (dwell stall copper loss $(T_m / K_t)^2 R_{\text{ll}}$ included).
* **Battery Policy & Derating Chain:** $S = 12$ series Li-ion ($V_{\min} = 36.0\text{ V}$ floor, $V_{\max} = 50.4\text{ V}$ charge ceiling, $V_{\text{nom}} = 44.4\text{ V}$ generic PDF / $43.2\text{ V}$ cell datasheet nominal), $\text{DoD} = 0.80$, $k_{\text{eol}} = 0.80$, $k_{\text{temp}} = 0.90$, $k_{\text{rate}} = 0.95$ ($k_{\text{total}} = 0.5472$), and $\eta_{\text{wiring}} = 0.95$.

### 2.2 Transparent Input Reconciliation (`pdf1_consistent` vs. `pdf2_usedphases` vs. `actuator_runs.mat`)

During inspection of the attached PDFs and local disk, three mechanical torque records existed. All three were verified in `src/loadMissionSpecs.m`:

| Profile Name in MATLAB | `T_down` [ACC, CRUISE, DEC, DWELL] (N·m/wheel) | `P_peak` (W) | `P_cont` (W) | `P_avg` (W) | `I_peak` (A) | `Ah_req` (Ah) | Role in Design |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`pdf1_consistent` (Default)** | `[1.4326, -2.1677, -5.3705, -2.6163]` | **593.79** | **220.73** | **96.96** | **17.36** | **8.40** | Primary baseline (matches `base_sizing` p. 6 & `battery_sizing` `defaults`) |
| `pdf2_usedphases` | `[2.1564, -1.6448, -4.8476, -2.0940]` | 593.79 | 220.73 | 96.35 | 17.36 | 8.35 | Exact reproduction of `battery_sizing` p. 5 (`594/221/96 W`, `8.35 Ah`) |
| `actuator_runs_mat` (on disk) | `[1.3893, -0.5976, -3.8004, -1.0476]` | 316.22 | 127.60 | 69.21 | 9.25 | 6.00 | Lighter Nov-2026 run (`a_acc = 0.5 m/s^2`); kept as optional check only |

Using `pdf1_consistent` keeps the pack safely sized for the full $\pm 5^\circ$, $1\text{ m/s}^2$ attached specification.

---

## 3. Step-by-Step Design Methodology

Following the simplified **4-Stage Roadmap** and the **Battery Systems Engineering V-Model** [26, 28]:

1. **Stage 1 — Load Budget Freeze (`src/loadMissionSpecs.m`):** Compute per-phase motor copper loss $P_{\text{cu}} = (T_m/K_t)^2 R_{\text{ll}}$, mechanical power $P_{\text{mech}}$, worst-case converter input current at $V_{\min}$ ($I_{\text{peak}}$), sustained current ($I_{\text{cont}}$), and **true trapezoidal RMS battery current** ($I_{\text{rms,worst}} = 5.66\text{ A}$) for Joule heating.
2. **Stage 2 — Cell Trade Study & Kirchhoff Parallel Analysis (`src/getCellDatabase.m`, `src/sizePackElectrical.m`):** Evaluate 5 verified cylindrical cells across consistent $(S, P)$ equations, voltage sag, localized contact heat, contact-resistance sweep ($0.3\text{–}5.0\text{ m}\Omega$), and Kirchhoff current redistribution under single-joint degradation.
3. **Stage 3 — Modular Solderless Electro-Mechanical Architecture (`src/designSolderlessMechanics.m`):** Split 12S into **2× 6S$P$ bolted bricks** ($V_{\text{brick,max}} = 25.2\text{ V}$ SELV-safe during bench handling, $\le 164\text{ mm}$ print length), sweep inter-cell gap $s \in [1.5, 6.0]\text{ mm}$ against bolt clearance, passive convection, and TRP limits, size C11000 copper busbars, calculate M4 tie-rod preload + polymer creep safety factor + DIN 2093 Belleville spring travel, and export CAD tables (`src/exportCadParameters.m`).
4. **Stage 4 — Dynamic Simscape Battery Verification & Bench Coupon Plan (`src/buildSimscapePackModel.m`, `models/solderless_pack_sim.slx`):** Cross-verify analytical sizing against a parameterized 3D Simscape Battery model of Molicel INR21700-P45B cells with injected solderless contact/busbar resistances, followed by a 1S2P bench test coupon specification before full-pack fabrication.

---

## 4. First-Principles Math, Engineering & Science Derivations

### 4.1 Consistent Electrical Sizing & Voltage Sag (Stage 2)

Using unified series-parallel notation $(S, P)$ from **Plett** [26, 27] and **Andrea** [28]:

1. **Worst-Case Bus Current at Brownout Floor:** Constant-power motor drives draw maximum current at end-of-discharge $V_{\min} = 36.0\text{ V}$:
   $$I_{\max} = \frac{P_{\text{peak,total}}}{\eta_{\text{wiring}} \, V_{\min}} = \frac{593.79\text{ W}}{0.95 \times 36.0\text{ V}} = 17.36\text{ A}$$
2. **Series & Parallel Counts:** Bounded by $12 \times 4.20\text{ V} = 50.4\text{ V} \le 60\text{ V}$ ES1 limit and $12 \times 3.00\text{ V} = 36.0\text{ V} \ge V_{\min}$:
   $$P_{\text{energy}} = \left\lceil \frac{E_{\text{draw}}}{\text{DoD}\cdot k_{\text{eol}}\cdot k_{\text{temp}}\cdot k_{\text{rate}}\cdot S \cdot V_{\text{cell,nom}} \cdot C_{\text{cell}}} \right\rceil, \qquad P_{\text{current}} = \left\lceil \frac{I_{\max}}{I_{\text{cell,cont}}\cdot k_{\text{temp}}} \right\rceil, \qquad P = \max(P_{\text{energy}}, P_{\text{current}})$$
   For Molicel P45B ($V_{\text{cell,nom}} = 3.6\text{ V}$, $C_{\text{cell}} = 4.5\text{ Ah}$), $P_{\text{energy}} = \lceil 8.634 / 4.5 \rceil = 2$ and $P_{\text{current}} = \lceil 17.36 / (45\times 0.9) \rceil = 1 \implies \mathbf{12\text{S}2\text{P}}$.
3. **Lumped Pack Resistance & Voltage Sag ($R_{\text{int}}$ ECM [27]):**
   $$R_{\text{pack}} = \frac{S}{P}\left(R_{\text{cell,DCIR}} + 2 R_{\text{contact}}\right) + R_{\text{bus,series}} + R_{\text{bms+fuse}}$$
   With $R_{\text{cell}} = 15\text{ m}\Omega$, conservative $R_{\text{contact}} = 2.0\text{ m}\Omega$ per terminal, $R_{\text{bus,series}} = 8.0\text{ m}\Omega$ budget, and $R_{\text{bms+fuse}} = 10.0\text{ m}\Omega$:
   $$R_{\text{pack}} = \frac{12}{2}(15 + 4) + 8 + 10 = 132.0\text{ m}\Omega, \qquad \Delta V_{\text{sag}} = I_{\max} R_{\text{pack}} = 17.36 \times 0.132 = \mathbf{2.29\text{ V}}$$
   At 20% SoC ($V_{\text{cell,EoD,OCV}} = 3.25\text{ V} \implies 39.00\text{ V}$ unloaded), $V_{\text{EoD,sag}} = 39.00 - 2.29 = \mathbf{36.71\text{ V}} > 36.0\text{ V}$ (and well above $V_{\text{motor,needed}} = 22.51\text{ V}$). Notice that when $S=1, P=1$, $R_{\text{pack}}$ collapses identically to $R_{\text{cell}} + 2R_{\text{contact}} + R_{\text{bus}} + R_{\text{bms+fuse}}$ (unit-tested in `tSolderlessPackDesign.m`).

### 4.2 Bernardi Irreversible Joule Heat & Trapezoidal RMS Current

From **Bernardi, Pawlikowski, & Newman (1985)** [1] and **Rao & Newman (1997)** [2], neglecting small entropic reversible heating at moderate discharge rates, total irreversible Joule heating scales with the **RMS current** across the worst single continuous mission (Uphill, `[2, 25, 2, 5]` s):
$$I_{\text{rms,worst}} = \sqrt{\frac{1}{t_{\text{cycle}}}\sum_{k=1}^{4} I_{k,\text{rms}}^2 \, t_k} = 5.66\text{ A}, \qquad \dot{Q}_{\text{total,worst}} = I_{\text{rms,worst}}^2 R_{\text{pack}} = (5.66)^2 (0.132) = \mathbf{4.23\text{ W}}$$
Each P45B cell dissipates only $\dot{Q}_{\text{cell}} = (I_{\text{rms,worst}}/2)^2 (0.015 + 0.004) = \mathbf{0.152\text{ W/cell}}$ (far below the $0.5\text{–}1.0\text{ W/cell}$ passive air threshold).

### 4.3 Kirchhoff Parallel Current-Sharing Imbalance

As shown experimentally and analytically by **Gogoana et al. (2014)** [8], **Bruen & Marco (2016)** [9], **Chang et al. (2022)** [12], and **Lone et al. (2025)** [24], unequal interconnect/contact resistances divert current away from a degraded branch onto healthy neighbors. For $P$ cells sharing a common parallel-stage voltage $\Delta V$:
$$R_i = R_{\text{cell}} + 2 R_{\text{contact},i}, \qquad I_i = \frac{G_i}{\sum_{j=1}^{P} G_j} I_{\text{pack}}, \qquad G_i = \frac{1}{R_i}$$
In `12S2P` P45B ($P=2$, nominal $R_i = 19\text{ m}\Omega$), if one cell's contact degrades from $2\text{ m}\Omega$ to $20\text{ m}\Omega$ ($R_{\text{fault}} = 55\text{ m}\Omega$), the healthy cell's peak current climbs from **8.68 A to 11.47 A (1.32× overload)** while the degraded joint dissipates **0.69 W** peak locally. In `12S3P` 30Q ($P=3$), the healthy overload ratio is softer (**1.14×**) because two healthy cells absorb the diverted current—which is why periodic Kelvin checks and Belleville spring preload retention are essential on $P=2$.

### 4.4 Contact Physics, Bolted Preload, Polymer Creep & Belleville Springs

* **Holm Constriction Resistance & Bolsinger Terminal Limits:** By **Holm (1967)** [29], mechanical contact resistance across microscopic *a*-spots drops with normal clamping force ($R_c \propto F^{-1/2}$ under plastic asperity deformation). **Bolsinger, Zorn, & Birke (2017)** [6] and **Brand et al. (2016)** [5] showed that low-force ($< 25\text{ N}$) point contacts suffer $0.2\text{–}>1\text{ m}\Omega$, whereas flat clamped Cu/Ni contacts reach $\le 0.15\text{ m}\Omega$ in the $100\text{–}300\text{ N}$ band, with 18650 positive terminal caps remaining elastic up to **400 N**. **Taheri et al. (2011)** [3] established a contact-pressure plateau around **0.10–0.15 MPa**. We target **$F_{\text{contact}} = 30\text{ N/cell}$** conservatively (only 7.5% of the 400 N cap elastic limit) while sizing electrical margins at a conservative **$R_{\text{contact}} = 2.0\text{ m}\Omega$** (giving $>10\times$ resistance safety margin once bolted flat Cu/Ni plates bed in).
* **Bolted Joint Preload & Torque (`designSolderlessMechanics.m`):** For one `6S2P` brick (12 cells $\times 30\text{ N} = 360\text{ N}$) across $N_{\text{bolts}} = 9$ M4 A2-70 tie-rods ($A_t = 8.78\text{ mm}^2$, $S_{\text{proof}} = 450\text{ MPa}$):
  $$F_{\text{bolt}} = \frac{360}{9} = 40.0\text{ N/bolt}, \qquad T_{\text{tight}} = K \cdot d \cdot F_{\text{bolt}} = 0.20 \times 0.004 \times 40 = 0.032\text{ N}\cdot\text{m}, \qquad SF_{\text{bolt}} = \frac{450}{40 / 8.78} = 98.8$$
* **Polymer Creep & Belleville Springs (SAND2008-0371 [30], Shigley [31], Solon [32], DIN 2093 [33]):** Under a DIN 9021 M4 fender washer ($\text{OD} = 12.0\text{ mm}$, $A_w = 97.9\text{ mm}^2$), compressive stress on the plate is only $\sigma_{\text{comp}} = 0.41\text{ MPa}$ ($SF_{\text{creep}} = \mathbf{24.5}$ against $10\text{ MPa}$ PETG limit at $\le 50^\circ\text{C}$). Using **4× DIN 2093 Series C `8 × 4.2 × 0.20 mm` Belleville disc springs in series** ($h_0 = 0.25\text{ mm}$, $F_{0.75} \approx 39\text{ N}$) solved via the **Almen-Laszlo** nonlinear load-deflection equation gives **0.785 mm** working spring travel—absorbing $\pm 0.25\text{ mm}$ cell height tolerance and long-term polymer embedment without losing contact force. *(Note from Section 2.5 of `references_verified.md`: because PETG begins cold-flowing above ~50 °C, print plates in **ABS/ASA or UL94 V-0 PC-FR** if ambient temperatures exceed 35 °C, or add brass/aluminum compression limiter sleeves.)*

### 4.5 Inter-Cell Spacing Pareto, Thermal & IEC 62368-1 Clearance

* **Hard Mechanical & Safety Floor ($s_{\min}$):** To pass an M4 tie-rod ($d_{\text{hole}} = 4.4\text{ mm}$) inside an inline square interstitial void with $t_{\text{wall}} = 1.6\text{ mm}$ sleeve wall and $+0.3\text{ mm}$ cell slip-fit ($D_{\text{pocket}} = 21.85\text{ mm}$):
  $$s_{\min,\text{bolt}} = \sqrt{2}\left(\frac{D_{\text{pocket}}}{2} + \frac{d_{\text{hole}}}{2} + t_{\text{wall}}\right) - D_{\max} = \mathbf{0.68\text{ mm}}, \qquad s_{\min,\text{web}} = 2.50 + 0.30 = \mathbf{2.80\text{ mm}}$$
  Thus **3D-print wall + TRP separation ($s_{\min} = 2.80\text{ mm}$) governs** over geometric bolt clearance. This also clears **IEC 62368-1 Table 17** [34] creepage for 50.4 V DC Pollution Degree 2 Material Group IIIb (**1.25 mm** basic / **2.50 mm** reinforced) and aligns with **Lopez et al. (2015)** [13] ($\ge 2\text{ mm}$) and **Read et al. (2024)** [18] ($\ge 3\text{ mm}$ for 21700 sidewall rupture mitigation).
* **Passive Natural Convection Check:** Using the **Churchill-Chu** vertical cylinder correlation + linearized radiation ($\varepsilon = 0.65$) with gap boundary-layer attenuation ($\delta_{\text{bl}} = 3.0\text{ mm}$), at $s_{\text{opt}} = \mathbf{3.00\text{ mm}}$, steady-state temperature rise under continuous worst-case Uphill duty is **$\Delta T_{\text{cell}} = 7.54\ ^\circ\text{C}$** ($T_{\text{cell,ss}} = 32.54\ ^\circ\text{C}$ at $25\ ^\circ\text{C}$ ambient—nearly $28\ ^\circ\text{C}$ below the $60\ ^\circ\text{C}$ cell limit).

---

## 5. Optimization & Trade-Study Results

### 5.1 Five-Cell Electrical Trade Study (`R_contact = 2.0 mOhm`)

| Cell | Config | Cells | $V_{\text{nom}}$ / $V_{\max}$ (V) | $E_{\text{pack}}$ (Wh) | Runtime (h) | $R_{\text{pack}}$ (m$\Omega$) | $\Delta V_{\text{sag}}$ (V) | $V_{\text{EoD,sag}}$ (V) | $\dot{Q}_{\text{cell}}$ (W) | Cell Mass (kg) | Pass? |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Molicel INR21700-P45B** | **12S2P** | **24** | 43.2 / 50.4 | 388.8 | **2.08** | 132 | 2.29 | **36.71** | 0.152 | **1.680** | **PASS** |
| Molicel INR21700-P42A | 12S3P | 36 | 43.2 / 50.4 | 544.3 | 2.92 | 98 | 1.70 | 37.30 | 0.071 | 2.448 | PASS |
| **Samsung INR18650-30Q** | **12S3P** | **36** | 43.2 / 50.4 | 388.8 | **2.08** | 138 | 2.40 | **36.60** | 0.107 | **1.728** | **PASS** |
| Molicel INR18650-P28A | 12S4P | 48 | 43.2 / 50.4 | 483.8 | 2.59 | 90 | 1.56 | 37.44 | 0.048 | 2.208 | PASS |
| Panasonic NCR18650PF | 12S3P | 36 | 43.2 / 50.4 | 375.8 | 2.02 | 174 | 3.02 | **35.98** | 0.139 | 1.728 | **FAIL** ($<36.0\text{ V}$) |

![Cell Trade Study](file:///d:/Projects/MATLAB/solderless_battery_pack/outputs/figures/fig1_cell_trade_study.png)

### 5.2 Contact Resistance Sensitivity & Kirchhoff Imbalance

![Contact Sensitivity and Kirchhoff Imbalance](file:///d:/Projects/MATLAB/solderless_battery_pack/outputs/figures/fig2_contact_and_imbalance.png)

### 5.3 Spacing Pareto & Complete Mass / Margin Budgets

![Spacing Pareto and 6S2P CAD Footprint](file:///d:/Projects/MATLAB/solderless_battery_pack/outputs/figures/fig3_spacing_pareto_and_layout.png)

![Mass Breakdown and Safety Margins](file:///d:/Projects/MATLAB/solderless_battery_pack/outputs/figures/fig4_mass_and_thermal_budget.png)

**Mass Breakdown (`12S2P` Molicel P45B):** Cells `1.680 kg` + Holders & Compression Plates `0.259 kg` + Nickel-Plated C11000 Copper Busbars `0.145 kg` + M4 Fasteners & Belleville Springs `0.228 kg` + 12S BMS/Fuse/Wiring `0.230 kg` + Silicone Pads & FR Wrap `0.189 kg` = **`2.732 kg`** (**4.55%** of 60 kg robot, **142.3 Wh/kg**).

---

## 6. Simscape Battery 3D Layout & Dynamic Electro-Thermal Verification

A physical 3D `simscape.battery.builder.Pack` (`models/SolderlessPackLib.slx`) using MATLAB R2024a's built-in **`Molicel INR_21700_P45B`** ECM parameterization (`AHCell = 4.493 Ah`, `thermal_massCell = 63 J/K`, temperature-dependent OCV/R0/RC tables) was compiled into `models/solderless_pack_sim.slx` (`model_check`: **healthy, 0 errors**) with the exact solderless non-cell resistance injected:
$$R_{\text{non-cell,injected}} = \underbrace{2 \times 12.0\text{ m}\Omega}_{\text{2 bricks } \times \frac{6}{2}(2\times 2\text{ m}\Omega)} + \underbrace{1.95\text{ m}\Omega}_{\text{Cu busbars + XT90-S}} + \underbrace{10.0\text{ m}\Omega}_{\text{BMS + fuse}} = \mathbf{35.95\text{ m}\Omega}$$

![Simscape Battery 3D Layout](file:///d:/Projects/MATLAB/solderless_battery_pack/outputs/figures/fig5_simscape_3d_pack.png)

![Simscape Dynamic Electro-Thermal Verification](file:///d:/Projects/MATLAB/solderless_battery_pack/outputs/figures/fig6_simscape_mission_verification.png)

| Verification Metric | Analytical Design | Simscape Battery (`INR_21700_P45B`) | Physical Explanation of Difference |
| :--- | :--- | :--- | :--- |
| **Uphill Cycle RMS Current** | 5.659 A | **5.659 A** | Exact match ($< 0.004\%$ numerical discretization delta) |
| **30-min Continuous Uphill SoC** | 1.00 $\to$ ~0.71 (projected) | **1.000 $\to$ 0.7085** | Confirms $\ge 2\text{ h}$ mixed-mission autonomy |
| **30-min Uphill Min / Mean Voltage** | $\ge 36.0\text{ V}$ | **45.42 V / 47.67 V** | Abundant bus headroom throughout mission |
| **Cell Temperature Rise ($\Delta T$)** | +7.54 °C (steady-state) | **+1.70 °C** (at 30 min) | Pack thermal time constant $\tau = R_{\text{th}}C_{\text{th}} \approx 1962\text{ s}$ plus lower $R_0(T)$ |
| **20% SoC Unloaded OCV** | 39.00 V (conservative) | **40.54 V** (Molicel OCV table) | Analytical design has $+1.54\text{ V}$ OCV safety margin |
| **20% SoC Peak Pulse Sag ($17.36\text{ A}$)** | 2.29 V ($R_{\text{pack}} = 132\text{ m}\Omega$) | **1.66 V** ($R_{\text{eff}} = 95.8\text{ m}\Omega$) | Built-in P45B $R_0 \approx 9\text{–}12\text{ m}\Omega$ vs. conservative $15\text{ m}\Omega$ DCIR |
| **20% SoC Loaded Min Voltage** | **36.71 V** | **38.88 V** | **+2.88 V** above $36.0\text{ V}$ floor, **+16.37 V** above $22.51\text{ V}$ motor floor |

---

## 7. CAD-Ready Master Dimensions, Bolt Coordinates & Complete BOM

All CAD parameters are exported to `outputs/cad_parameters_12S2P_21700.csv`, `outputs/cad_parameters_12S2P_21700.json`, and `outputs/bolt_and_cell_coords_6S2P_brick.csv` (origin $(0, 0)$ at the geometric center of one `6S2P` brick; $X$ = series axis, $Y$ = parallel axis).

### 7.1 Master CAD Parameters (`12S2P` Molicel P45B, 2× `6S2P` Bricks)

| Parameter | Value | Units | CAD Modeling Instruction |
| :--- | :--- | :--- | :--- |
| `D_cell_max_mm` / `D_pocket_mm` | **21.55 / 21.85** | mm | Extrude pocket diameter `21.85 mm` ($+0.30\text{ mm}$ slip fit) |
| `L_cell_max_mm` | **70.15** | mm | Cell axial datum |
| `s_opt_mm` / `pitch_opt_mm` | **3.00 / 24.55** | mm | Inline square grid pitch $24.55\text{ mm}$ ($s_{\min} = 2.80\text{ mm}$) |
| `L_brick_mm × W_brick_mm × H_brick_mm` | **164.00 × 52.40 × 91.15** | mm | Top/bottom compression plate & holder outer envelope |
| `holder_height_mm` / `plate_thick_mm` | **10.00 / 5.00** | mm | Print 2 spacer rings (`10 mm` tall) + 2 end plates (`5 mm` thick) per brick |
| `silicone_pad_thick_mm` | **1.50** | mm | Compressible Shore 25A silicone foam strip under busbars (each side) |
| `busbar_width_mm × busbar_thick_mm` | **12.00 × 1.00** | mm | Nickel-plated C11000 Cu strips ($J_{\text{peak}} = 1.45\text{ A/mm}^2$) |
| `bolt_hole_mm` / `washer_od_mm` | **4.40 / 12.00** | mm | M4 tie-rod clearance holes + DIN 9021 M4 fender washers |
| `N_bolts_brick` / `F_bolt_N` / `T_tight_Nm` | **9 / 40.0 N / 0.032 N·m** | — | Snug with calibrated torque driver + Nyloc/Loctite over 4× Belleville stack |

### 7.2 Exact `6S2P` Brick Cell & M4 Bolt Coordinates (`bolt_and_cell_coords_6S2P_brick.csv`)

* **Cells (`D_pocket = 21.85 mm`, serpentine polarity):** $Y \in \{-12.275, +12.275\}\text{ mm}$ across $X \in \{-61.375 (\text{S1+}), -36.825 (\text{S2-}), -12.275 (\text{S3+}), +12.275 (\text{S4-}), +36.825 (\text{S5+}), +61.375 (\text{S6-})\}\text{ mm}$.
* **Interior Interstitial M4 Bolts (`D_hole = 4.40 mm`):** 5 bolts along $Y = 0\text{ mm}$ at $X \in \{-49.10, -24.55, 0.00, +24.55, +49.10\}\text{ mm}$.
* **End Perimeter M4 Bolts (`D_hole = 4.40 mm`):** 4 bolts at $X = \pm 77.00\text{ mm}$, $Y = \pm 12.275\text{ mm}$.

### 7.3 Complete Bill of Materials (BOM) — `12S2P` Pack

| Qty    | Component                         | Exact Specification                                                                                                    |
| :----- | :-------------------------------- | :--------------------------------------------------------------------------------------------------------------------- |
| 24     | Cylindrical Cells                 | **Molicel INR21700-P45B** (matched DCIR/OCV batch; 12 per brick)                                                       |
| 4      | 3D-Printed Cell Spacer Frames     | `164.0 × 52.4 × 10.0 mm`, **UL94 V-0 PC-FR or ABS/ASA** (PETG acceptable only $< 50^\circ\text{C}$), 60% gyroid infill |
| 4      | 3D-Printed Compression End Plates | `164.0 × 52.4 × 5.0 mm`, PC-FR / ABS / ASA (with recessed busbar pockets)                                              |
| 10 + 4 | Serpentine & Terminal Busbars     | Nickel-plated **C11000 Cu**, `1.0 mm` thick × `12 mm` lane width (10 inter-stage bridges + 4 terminal collectors)      |
| 18     | M4 Tie-Rods + Nyloc Nuts          | **M4 × 95 mm** stainless steel A2-70 threaded rod/screws + M4 Nyloc nuts                                               |
| 36     | Fender Washers                    | **DIN 9021 M4** (`12 mm OD × 4.3 mm ID × 1.0 mm`, stainless)                                                           |
| 72     | Belleville Disc Springs           | **DIN 2093 Series C `8 × 4.2 × 0.20 mm`** (4 stacked in series `()()` per bolt)                                        |
| 4      | Compliant Foam Backing Pads       | Closed-cell silicone sponge, **Shore 25A, 1.5 mm thick**                                                               |
| 24     | Positive Insulator Rings          | Adhesive **barley / fish paper**, OD `21.5 mm`, ID `10.0 mm`, `0.25 mm` thick                                          |
| 1      | 12S Smart BMS                     | **12S Li-ion 30–40 A cont / 60 A peak**, OV 4.20 V, UV 2.90 V, OT 55 °C, $\ge 3$ NTC probes                            |
| 1      | Main Fuse + Disconnect            | **30 A $\ge 58\text{ V}$ DC** slow-blow MIDI/ANL fuse + **XT90-S** anti-spark connector + **10 AWG** silicone wire     |

---

## 8. Stage-4 Bench Validation Plan (1S2P Coupon First)

Before printing or assembling all 24 cells, build **one 1S2P test coupon** (2 P45B cells, 4 M4 tie-rods, 2 copper busbars, 4× DIN 2093 `8×4.2×0.20` springs per bolt):

1. **48-Hour Polymer Creep & Preload Retention Check:** Torque all 4 bolts to $0.032\text{ N}\cdot\text{m}$, measure Belleville stack compressed height with calipers, leave at $40\text{–}45\ ^\circ\text{C}$ for 48 hours, and verify stack height loss $< 0.05\text{ mm}$.
2. **4-Wire Kelvin Contact Resistance Test:** Drive $10\text{ A}$ DC through the coupon and measure $\Delta V$ across each terminal-to-busbar joint with a millivoltmeter ($R_{\text{contact}} = \Delta V / I$). **Pass criterion:** $< 1.5\text{ m}\Omega$ per joint and $< 15\%$ spread between parallel cells.
3. **Thermal Soak Check:** Discharge continuously at $5.66\text{ A}$ (worst-case uphill RMS) for 20 minutes while logging busbar/cell temperature with NTC/IR camera; **pass criterion:** $\Delta T < 10\ ^\circ\text{C}$ and zero localized joint hotspots.

---

## 9. Verified References (OpenAlex, arXiv, Textbooks, Standards & Datasheets)

All academic papers were retrieved and verified using `literature-search-openalex` ([https://help.openalex.org/](https://help.openalex.org/)) and `literature-search-arxiv` ([https://info.arxiv.org/help/api/index.html](https://info.arxiv.org/help/api/index.html)); always check individual publisher/paper licenses for reuse terms. See [references_verified.md](file:///d:/Projects/MATLAB/solderless_battery_pack/docs/references_verified.md) for the complete 39-entry verified bibliography, including:

* **Thermal & ECM Foundations:** Bernardi, Pawlikowski, & Newman (1985), *J. Electrochem. Soc.*, 132(1), 5–12 ([DOI: 10.1149/1.2113792](https://doi.org/10.1149/1.2113792), [OpenAlex W2023385933](https://openalex.org/W2023385933)); Rao & Newman (1997) ([OpenAlex W2031289746](https://openalex.org/W2031289746)); Plett, *Battery Management Systems, Vol. II* (2015) & UCCS ECE5710/5720; Andrea, *Lithium-Ion Batteries and Applications, Vol. 1 & 2* (2020).
* **Solderless Contact Physics & Parallel Imbalance:** Holm (1967), *Electric Contacts*; Taheri, Hsieh, & Bahrami (2011) ([DOI: 10.1016/j.jpowsour.2011.03.056](https://doi.org/10.1016/j.jpowsour.2011.03.056), [OpenAlex W2160105944](https://openalex.org/W2160105944)); Brand et al. (2016) ([DOI: 10.1016/j.est.2016.09.011](https://doi.org/10.1016/j.est.2016.09.011), [OpenAlex W2528195110](https://openalex.org/W2528195110)); Bolsinger, Zorn, & Birke (2017) ([DOI: 10.1016/j.est.2017.04.001](https://doi.org/10.1016/j.est.2017.04.001), [OpenAlex W2606419372](https://openalex.org/W2606419372)); Gogoana et al. (2014) ([DOI: 10.1016/j.jpowsour.2013.11.101](https://doi.org/10.1016/j.jpowsour.2013.11.101), [OpenAlex W2084680485](https://openalex.org/W2084680485)); Bruen & Marco (2016) ([OpenAlex W2269200853](https://openalex.org/W2269200853)); Chang et al. (2022) ([OpenAlex W4210429160](https://openalex.org/W4210429160)); Lone et al. (2025) ([arXiv:2508.14454v1](https://arxiv.org/abs/2508.14454v1)); Attia et al. (2022) ([arXiv:2201.02891v1](https://arxiv.org/abs/2201.02891v1)).
* **Spacing, Passive Cooling & TRP:** Lopez et al. (2015) ([DOI: 10.1149/2.0921509jes](https://doi.org/10.1149/2.0921509jes), [OpenAlex W1885776340](https://openalex.org/W1885776340)); Lee, Said, & Stoliarov (2020) ([OpenAlex W3016870108](https://openalex.org/W3016870108)); Read et al. (2024a/b) ([OpenAlex W4404648399](https://openalex.org/W4404648399), [OpenAlex W4399779412](https://openalex.org/W4399779412)); Yang et al. (2015) ([OpenAlex W2060019091](https://openalex.org/W2060019091)); Ahmadian-Elmi & Zhao (2024) ([OpenAlex W4391361074](https://openalex.org/W4391361074)); Kovács et al. (2025) ([OpenAlex W4411670020](https://openalex.org/W4411670020)).
* **Fasteners, Standards & Datasheets:** Sandia SAND2008-0371 ([DOI: 10.2172/929124](https://doi.org/10.2172/929124)); Shigley's Ch. 8 & 10.13; Solon Mfg.; DIN 2093 / EN 16983; IEC 62368-1; IEC 62133-2; UN 38.3; Molicel ([P45B](https://www.molicel.com/inr-21700-p45b/)); Samsung SDI ([30Q](https://www.18650batterystore.com/pages/battery-data-sheets)); Panasonic NCR18650PF.
