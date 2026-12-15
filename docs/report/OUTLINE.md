# LaTeX Engineering Report Outline & Shared Citekey Contract

**Target Root:** `d:\Projects\MATLAB\solderless_battery_pack\docs\report\`  
**Document Class:** `report` (11pt, A4, `natbib`, `booktabs`, `amsmath`, `siunitx`, `subcaption`, `hyperref`, `cleveref`)  
**Graphics Search Paths in `main.tex`:** `\graphicspath{{../../outputs/figures/}{../../cad/renders/}}`  
*(All `\includegraphics` commands MUST use bare filenames without directory prefixes!)*

---

## 1. Canonical BibTeX Citekey Registry (`references.bib`)

All 41 verified entries from `docs/references_verified.md` MUST use these exact citekeys:

### 1.1 OpenAlex-Verified Peer-Reviewed Literature (23)
1. `bernardi1985` — Bernardi, Pawlikowski, & Newman (1985), *J. Electrochem. Soc.* 132(1), 5–12, DOI `10.1149/1.2113792`
2. `rao1997` — Rao & Newman (1997), *J. Electrochem. Soc.* 144(8), 2697–2704, DOI `10.1149/1.1837884`
3. `taheri2011` — Taheri, Hsieh, & Bahrami (2011), *J. Power Sources* 196(15), 6525–6533, DOI `10.1016/j.jpowsour.2011.03.056`
4. `brand2015` — Brand, Schmidt, Zaeh, & Jossen (2015), *J. Energy Storage* 1, 7–14, DOI `10.1016/j.est.2015.04.001`
5. `brand2016` — Brand et al. (2016), *J. Energy Storage* 8, 69–77, DOI `10.1016/j.est.2016.09.011`
6. `bolsinger2017` — Bolsinger, Zorn, & Birke (2017), *J. Energy Storage* 12, 29–36, DOI `10.1016/j.est.2017.04.001`
7. `brand2017` — Brand et al. (2017), *J. Energy Storage* 12, 45–54, DOI `10.1016/j.est.2017.03.019`
8. `gogoana2014` — Gogoana, Pinson, Bazant, & Sarma (2014), *J. Power Sources* 252, 8–13, DOI `10.1016/j.jpowsour.2013.11.101`
9. `bruen2016` — Bruen & Marco (2016), *J. Power Sources* 310, 91–101, DOI `10.1016/j.jpowsour.2016.01.001`
10. `song2020` — Song et al. (2020), *eTransportation* 7, 100091, DOI `10.1016/j.etran.2020.100091`
11. `jocher2021` — Jocher et al. (2021), *J. Power Sources* 503, 230030, DOI `10.1016/j.jpowsour.2021.230030`
12. `chang2022` — Chang et al. (2022), *Frontiers in Energy Research* 10, 804303, DOI `10.3389/fenrg.2022.804303`
13. `lopez2015` — Lopez, Jeevarajan, & Mukherjee (2015), *J. Electrochem. Soc.* 162(9), A1905–A1915, DOI `10.1149/2.0921509jes`
14. `zhong2018` — Zhong et al. (2018), *J. Electrochem. Soc.* 165(9), A1925–A1934, DOI `10.1149/2.0461809jes`
15. `lee2020` — Lee, Said, & Stoliarov (2020), *J. Electrochem. Soc.* 167(9), 090524, DOI `10.1149/1945-7111/ab8978`
16. `belt2023` — Belt & Sorensen (2023), *J. Electrochem. Soc.* 170(1), 010515, DOI `10.1149/1945-7111/aca939`
17. `read2024a` — Read, Jones, & Marco (2024), *J. Power Sources Advances* 30, 100162, DOI `10.1016/j.powera.2024.100162`
18. `read2024b` — Read et al. (2024), *J. Energy Storage* 95, 112491, DOI `10.1016/j.est.2024.112491`
19. `yang2015` — Yang, Zhang, Li, & Dong (2015), *Applied Thermal Engineering* 80, 55–65, DOI `10.1016/j.applthermaleng.2015.01.049`
20. `huang2017` — Huang et al. (2017), *Energy Procedia* 142, 4029–4036, DOI `10.1016/j.egypro.2017.12.321`
21. `ahmadian2024` — Ahmadian-Elmi & Zhao (2024), *Batteries* 10(2), 50, DOI `10.3390/batteries10020050`
22. `kovacs2025` — Kovács, Szürke, & Fischer (2025), *Batteries* 11(7), 246, DOI `10.3390/batteries11070246`
23. `zwicker2020` — Zwicker et al. (2020), *J. Adv. Joining Processes* 1, 100017, DOI `10.1016/j.jajp.2020.100017`

### 1.2 arXiv Preprints (2)
24. `lone2025` — Lone et al. (2025), arXiv:2508.14454v1
25. `attia2022` — Attia et al. (2022), arXiv:2201.02891v1, DOI `10.1149/1945-7111/ac6d13`

### 1.3 Textbooks & Authoritative Technical Reports (7)
26. `plett2015` — Plett (2015), *Battery Management Systems, Vol. II: Equivalent-Circuit Methods*, Artech House
27. `plett_notes` — Plett, UCCS ECE 4710/5710 & ECE 5720 Course Notes
28. `andrea2020` — Andrea (2020), *Lithium-Ion Batteries and Applications, Vol. 1 & 2*, Artech House
29. `holm1967` — Holm (1967), *Electric Contacts: Theory and Application* (4th ed.), Springer
30. `sandia2008` — Brown et al. (2008), *Guideline for Bolted Joint Design and Analysis: Version 1.0*, SAND2008-0371, DOI `10.2172/929124`
31. `shigley` — Budynas & Nisbett, *Shigley's Mechanical Engineering Design* (Ch. 8 & Sec. 10.13)
32. `solon_belleville` — Solon Manufacturing Co., Bolted Joint Preload Retention & Belleville Disc Springs

### 1.4 Standards & Manufacturer Datasheets (9)
33. `din2093` — DIN 2093 / DIN EN 16983: *Disc springs — Quality specifications, dimensions and calculation*
34. `iec62368` — IEC 62368-1: *Safety requirements* (Clause 5.4, Tables 10/14/17, ES1 60 V DC)
35. `iec62133` — IEC 62133-2: *Secondary lithium cells and batteries — Safety requirements* (Clause 5.2)
36. `un383` — UN Manual of Tests and Criteria, Section 38.3 (Tests T.1–T.5, T.7)
37. `molicel_p45b` — Molicel INR21700-P45B Product Data Sheet
38. `molicel_p42a` — Molicel INR21700-P42A Product Data Sheet
39. `samsung_30q` — Samsung SDI INR18650-30Q Product Specification
40. `molicel_p28a` — Molicel INR18650-P28A Product Data Sheet
41. `panasonic_pf` — Panasonic / Sanyo NCR18650PF Technical Datasheet

---

## 2. Chapter & Section Structure

- **`sections/01_introduction_and_requirements.tex`** (Sub-Agent A):
  - `\chapter{Introduction and Design Methodology}` (`\label{ch:intro}`)
    - Executive summary & headline architecture (`12S2P` Molicel P45B in `2 × 6S2P` modular bricks)
    - Resolution of analytical-note inconsistencies (lumping, mismatched academic correlations, inverted design order)
    - Systems Engineering V-Model & 4-Stage Roadmap (`\label{sec:vmodel}`)
  - `\chapter{Mobile Base Mission Profile and Load Budget}` (`\label{ch:requirements}`)
    - Actuator sizing boundary inputs (`m = 60 kg`, slopes `\pm 5 deg`, trapezoidal `[2, 25, 2, 5] s`)
    - Motor/driver/auxiliary model & transparent reconciliation (`pdf1_consistent` vs `pdf2_usedphases` vs `actuator_runs_mat`)
    - Worked Stage-1 derivations (`P_peak = 593.79 W`, `P_cont = 220.73 W`, `P_avg = 96.96 W`, `I_peak = 17.36 A`, `I_cont = 5.23 A`, true trapezoidal `I_rms_worst = 5.66 A`, `Ah_req = 8.40 Ah`, `V_motor_needed = 22.51 V`) referencing `src/loadMissionSpecs.m`

- **`sections/02_electrical_sizing_and_trade_study.tex`** (Sub-Agent B):
  - `\chapter{Electrical Sizing, Cell Trade Study, and Current-Sharing Analysis}` (`\label{ch:electrical}`)
    - Unified `(S, P)` textbook equations & `S=1, P=1` sanity collapse (`\label{sec:elec_eqs}`)
    - Verified 5-cell datasheet database referencing `src/getCellDatabase.m`
    - Stage-2 trade study results (`src/sizePackElectrical.m`), `12S2P` P45B vs `12S3P` 30Q & `NCR18650PF` sag failure; Figure `fig1_cell_trade_study.png` (`\label{fig:cell_trade}`)
    - Contact resistance sweep (`0.3–5.0 mOhm`), Bernardi Joule heating (`\label{sec:joule_heat}`), and Kirchhoff parallel imbalance derivation & table (`\label{sec:kirchhoff}`); Figure `fig2_contact_and_imbalance.png` (`\label{fig:imbalance}`)

- **`sections/03_mechanical_thermal_and_safety_design.tex`** (Sub-Agent B):
  - `\chapter{Solderless Electro-Mechanical, Thermal, and Safety Design}` (`\label{ch:mechanical}`)
    - 2-brick modular `6S2P` architecture (`25.2 V` SELV, `<= 220 mm` print bed, zero-crossover serpentine)
    - Contact physics (Holm, Bolsinger, Taheri), M4 A2-70 tie-rod preload & torque (`30 N/cell`, `40 N/bolt`, `0.032 N*m`), polymer $T_g$/HDT/creep (`SF_creep = 24.5`), and Almen-Laszlo DIN 2093 `8x4.2x0.20` 4× series Belleville stack (`0.785 mm` travel)
    - Nickel-plated C11000 copper busbars (`12 x 1.0 mm`, `1.95 mOhm`, `J_peak = 1.45 A/mm^2`) & fusing
    - Spacing Pareto (`s_min = 2.80 mm`, `s_opt = 3.00 mm`), IEC 62368-1 creepage/clearance (`1.25/2.50 mm`), TRP mitigation, and Churchill-Chu passive convection + radiation (`DeltaT_cell = 7.54 C`); Figure `fig3_spacing_pareto_and_layout.png` (`\label{fig:spacing_pareto}`)
    - Mass budget (`2.732 kg`, `142.3 Wh/kg`, `4.55%` of 60 kg), BMS/barley paper/silicone foam safety baseline; Figure `fig4_mass_and_thermal_budget.png` (`\label{fig:mass_margins}`)

- **`sections/04_matlab_simscape_verification.tex`** (Sub-Agent C):
  - `\chapter{MATLAB Architecture and Dynamic Simscape Battery Verification}` (`\label{ch:simscape}`)
    - Modular MATLAB R2024a architecture & traceability table (referencing every `.m` file in `src/`, `run_solderless_pack_design.m`, and `tests/tSolderlessPackDesign.m` — no code listings, 7/7 tests passing, 0 `check_matlab_code` issues)
    - Physical 3D Simscape Battery model (`src/buildSimscapePackModel.m`, `models/SolderlessPackLib.slx`, `Molicel INR_21700_P45B`, injected `35.95 mOhm` non-cell resistance, `R_th_ext = 1.298 K/W`); Figure `fig5_simscape_3d_pack.png` (`\label{fig:simscape_3d}`)
    - Simulink testbench (`models/solderless_pack_sim.slx`, `model_check = healthy`); Figure `fig7_simulink_model_diagram.png` (`\label{fig:simulink_diagram}`)
    - Scenario A (30-min Uphill duty: SoC `1.00 -> 0.7085`, `V_min = 45.42 V`, `DeltaT = +1.70 C`) & Scenario B (2-s `17.36 A` pulse at 20% SoC: `DeltaV_sag = 1.66 V`, `V_min = 38.88 V`); Analytical vs Simscape comparison table; Figure `fig6_simscape_mission_verification.png` (`\label{fig:simscape_verif}`)

- **`sections/05_solidworks_cad_and_manufacturing.tex`** (Sub-Agent D):
  - `\chapter{SolidWorks 3D CAD Design, Interference Verification, and BOM}` (`\label{ch:cad}`)
    - Coordinate convention, Z-stack-up (`-5.50` to `+91.50 mm`), part inventory (all 15 `.SLDPRT` files + `CellUnit_21700.SLDASM` + `FastenerStack_M4.SLDASM`); Figure `spacer_frame_iso.png` (`\label{fig:spacer_cad}`)
    - `Brick_6S2P.SLDASM` (`166.0 x 68.0 x 97.0 mm`, `1.249 kg`, `0` clashes) with 4-view subfigure (`brick_6s2p_{iso,front,top,right}.png`, `\label{fig:brick_cad}`)
    - `BatteryPack_12S2P.SLDASM` (`240.0 x 158.0 x 103.5 mm`, `3.144 kg`, `0` clashes after resolving `4.50 mm^3` corner fender-washer trench interference by widening `NutTrench1/2` to `\pm 84.5 mm`) with 5-view renders (`pack_12s2p_{iso,top,front,right,rear_iso}.png`, `\label{fig:pack_cad}`)
    - Master CAD parameters table, exact `6S2P` cell & M4 bolt coordinates table, complete BOM, and manufacturing exports (`.STEP`, `.STL`, `.PDF` drawings)

- **`sections/06_bench_validation_and_conclusion.tex`** (Sub-Agent D):
  - `\chapter{Bench Validation Protocol and Engineering Conclusions}` (`\label{ch:validation}`)
    - Stage-4 `1S2P` coupon validation plan (48-h creep retention, 4-wire Kelvin `< 1.5 mOhm` / `< 15%` spread, 20-min `5.66 A` thermal soak)
    - BMS fault injection & IEC 62133-2 / UN 38.3 compliance checklist
    - Engineering conclusions & future enclosure/harness enhancements

---

## 3. Rules for All Section Authors
1. **No raw MATLAB code blocks.** Reference files with `\texttt{src/...}` or `\texttt{models/...}` and describe inputs, physics, algorithms, and outputs.
2. **Only cite keys from Section 1.** Do NOT invent citekeys.
3. **Only reference figures/tables/chapters with exact labels defined in this outline** (or internal labels prefixed with your section tag, e.g. `tab:elec_trade`, `eq:rpack`).
4. **Pure LaTeX hygiene:** Escape `%`, `_`, `&`, `#` in text; use `siunitx` (`\qty{...}{...}` or `\SI{...}{...}` — actually use standard `$...$` or `\,\si{...}` / `\SI{...}{...}` compatible with `siunitx` v2 & v3, or plain `\text{...}` inside math so it compiles identically on any TeXLive/MiKTeX/Overleaf version!). Let's standardize on standard LaTeX math + `siunitx` `\SI` / `\si` or clean math units (`\,\text{mm}`, `\,\text{m}\Omega`) so zero `siunitx` v2 vs v3 `\qty` breakages can occur!
5. **No `\chapter` wrappers missing** — each section file starts directly with `\chapter{...}` as listed above.
