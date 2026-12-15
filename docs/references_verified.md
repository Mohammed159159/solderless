# Verified Literature, Standards, and Datasheet References

**Project:** Solderless Li-Ion Battery Pack for 60 kg Mobile Robot Base  
**Verification Date:** 2026-12-15  
**Skills & Sources Used:** `literature-search-openalex` (OpenAlex API), `literature-search-arxiv` (arXiv API), and `search_web` (manufacturer datasheets, engineering standards, and technical handbooks).

---

## Section 1: Verified Cell Datasheet Table

All values below are compiled from manufacturer datasheets and distributor datasheet archives verified during this session. Note that ACIR (1 kHz) and DCIR (pulse) values depend on SOC, temperature, and measurement protocol; both datasheet ceiling limits and typical measured values are recorded where reported.

| Parameter | Molicel INR21700-P45B | Molicel INR21700-P42A | Samsung INR18650-30Q | Molicel INR18650-P28A | Panasonic NCR18650PF |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Form Factor** | 21700 | 21700 | 18650 | 18650 | 18650 |
| **Nominal / Typical Capacity** | 4.50 Ah (16.2 Wh) | 4.20 Ah (15.5 Wh) | 3.00 Ah | 2.80 Ah (10.3 Wh) | 2.90 Ah (typ, 25 °C) |
| **Minimum / Rated Capacity** | 4.30 Ah (15.5 Wh) | 4.00 Ah (14.7 Wh) | 2.95 Ah (0.2C, 2.5 V) | 2.60 Ah (9.56 Wh; 2.70 Ah in later revs) | 2.75 Ah min (25 °C) / 2.70 Ah rated (20 °C) |
| **Nominal Voltage** | 3.6 V | 3.6 V | 3.6 V | 3.6 V | 3.6 V |
| **Max Charge Voltage** | 4.20 V | 4.20 V | 4.20 V (±0.05 V) | 4.20 V | 4.20 V |
| **Discharge Cut-off Voltage** | 2.50 V | 2.50 V | 2.50 V | 2.50 V | 2.50 V |
| **Max Continuous Discharge Current** | 45 A (80 °C surface cut-off) | 45 A | 15 A (at 25 °C) | 35 A | 10 A |
| **ACIR (1 kHz)** | ~7 mΩ (typ, 30% SOC) | ~10 mΩ (typ) | ≤ 26 mΩ (typ ~13–14 mΩ) | ≤ 20 mΩ | < 35 mΩ spec (typ ~10–21 mΩ) |
| **DCIR (Pulse)** | ~13–15 mΩ (typ, 50% SOC) | ~16 mΩ (10 A / 1 s) | ≤ 30 mΩ (typ ~20 mΩ) | ~20 mΩ (10 A / 1 s) | ~21–43 mΩ (SOC/pulse dependent) |
| **Max Diameter** | 21.55 mm | 21.70 mm (v1.7; 21.55 mm in later rev) | 18.40 mm (18.33 ± 0.07 mm) | 18.60 mm | 18.50 mm (with sleeve; 18.15 mm bare) |
| **Max Height / Length** | 70.15 mm | 70.20 mm (v1.7; 70.15 mm in later rev) | 65.00 mm (64.85 ± 0.15 mm) | 65.20 mm | 65.30 mm (with sleeve; 65.10 mm bare) |
| **Mass** | 70.0 g max (69 g in some vendor docs) | 70.0 g max (~67 g typ) | 48.0 g max (~45.6–45.9 g typ) | ~46.0 g typ / 48.0 g max | 48.0 g max (~46.5–47.5 g typ) |
| **Operating Discharge Temp Range** | −40 °C to +60 °C | −40 °C to +60 °C | −20 °C to +75 °C (surface; re-discharge ≤ 60 °C) | −40 °C to +60 °C (reduced V below −20 °C) | −20 °C to +60 °C |
| **Primary Source URLs** | [Molicel INR-21700-P45B](https://www.molicel.com/inr-21700-p45b/) | [Molicel Official Site](https://www.molicel.com/) (Datasheet v1.7 / `INR21700P42A-V4-80092.pdf`) | [18650 Battery Store Datasheets](https://www.18650batterystore.com/pages/battery-data-sheets), [Alldatasheet INR18650-30Q](https://www.alldatasheet.com/datasheet-pdf/pdf/1131828/SAMSUNG/INR18650-30Q.html) | [Molicel Official Site](https://www.molicel.com/) (Product Data Sheet v1.3) | Panasonic/Sanyo NCR18650PF Technical Datasheet (via Panasonic Industrial & distributor archives) |

---

## Section 2: Verified Quantitative Engineering Thresholds

### 2.1 Mechanical Contact Force vs. Electrical Contact Resistance (ECR) & Cell Terminal Limits

| Quantity / Design Parameter | Verified Threshold / Range | Engineering Significance | Reference |
| :--- | :--- | :--- | :--- |
| **18650 Positive Terminal Elastic Limit** | **≤ 400 N** | Tested 25 N to 400 N on Panasonic NCR18650B; positive terminal cap deforms elastically up to ~400 N without structural damage. | Bolsinger et al. (2017), [DOI: 10.1016/j.est.2017.04.001](https://doi.org/10.1016/j.est.2017.04.001) |
| **Clamped / Press Contact Resistance (Optimized)** | **~0.05 mΩ (50 µΩ)** | Achieved at high clamping force (up to ~300–400 N), matching or improving upon welded joints. | Bolsinger et al. (2017); Brand et al. (2016), [DOI: 10.1016/j.est.2016.09.011](https://doi.org/10.1016/j.est.2016.09.011) |
| **Copper vs. Nickel-Plated vs. Coil Spring ECR** | Cu: **0.03–0.08 mΩ**<br>Ni-plated: **0.05–0.15 mΩ**<br>Coil spring (< 25 N): **0.2 to >1 mΩ** | Low-force (< 25 N) point-contact coil springs suffer high constriction resistance and unstable Joule heating; optimal zone is **100–300 N**. | Bolsinger et al. (2017); Holm (1967) |
| **Contact Pressure Plateau (Busbar Joints)** | **0.10 MPa** (brass) to **0.15 MPa** (copper) | ECR decreases sharply with pressure up to ~0.15 MPa and plateaus up to 0.30 MPa; unmitigated ECR can cause up to **20%** energy loss (reducible to ~6%). | Taheri, Hsieh, & Bahrami (2011), [DOI: 10.1016/j.jpowsour.2011.03.056](https://doi.org/10.1016/j.jpowsour.2011.03.056) |
| **Parallel Resistance Mismatch Impact on Cycle Life** | **20% ΔR → ~40% cycle life loss** | Unequal cell/interconnect branch resistance causes uneven current sharing, localized heating, and asymmetric aging. | Gogoana et al. (2013/2014), [DOI: 10.1016/j.jpowsour.2013.11.101](https://doi.org/10.1016/j.jpowsour.2013.11.101) |

### 2.2 Cylindrical Cell Spacing for Cooling & Thermal Runaway Propagation (TRP)

| Metric | Verified Threshold / Finding | Application Guidance | Reference |
| :--- | :--- | :--- | :--- |
| **Minimum Air Gap for Forced/Natural Air Cooling** | **2 mm – 4 mm** | Gaps < 1 mm trap core heat; 2–3 mm enables airflow with acceptable pressure drop; > 4 mm yields diminishing cooling returns vs. energy density. Natural convection alone is limited to **≤ 0.5C**. | Yang et al. (2015); Huang et al. (2017); Ahmadian-Elmi & Zhao (2024) |
| **18650 Spacing Effect on TRP** | **≥ 2 mm** (tested 1, 2, 4 mm) | 2 mm inter-cell spacing dropped adjacent peak cell temp from **125 °C to 104 °C** and significantly reduced cascading TRP probability. | Lopez, Jeevarajan, & Mukherjee (2015), [DOI: 10.1149/2.0921509jes](https://doi.org/10.1149/2.0921509jes) |
| **Dense 18650 Array Passive Mitigation** | **5 mm gap** + interstitial barrier | Tested 5 mm gaps and double-layer stainless steel / intumescent / ceramic fiber board barriers in 12–15 cell arrays. | Lee, Said, & Stoliarov (2020), [DOI: 10.1149/1945-7111/ab8978](https://doi.org/10.1149/1945-7111/ab8978) |
| **21700 Sidewall Rupture Peak Temp** | **919 °C** (sidewall) vs. **653 °C** (top cap) | 21700 cells exhibit higher core-to-surface thermal gradients and severe sidewall rupture risk; **≥ 3 mm** spacing and/or flame-retardant barriers advised. | Read et al. (2024), [DOI: 10.1016/j.est.2024.112491](https://doi.org/10.1016/j.est.2024.112491) |

### 2.3 Electrical Safety: IEC 62368-1, IEC 62133-2, and UN 38.3 at 50.4 V DC Nominal (≤ 60 V DC)

* **Voltage Classification (14S NMC Pack):** $14 \times 3.6\text{ V} = 50.4\text{ V}$ nominal, **$58.8\text{ V DC}$** max charge ($14 \times 4.20\text{ V}$), remaining just below the **60 V DC** ES1 (IEC 62368-1) / ELV safety boundary.
* **IEC 62368-1 Creepage (Clause 5.4.3, Table 17, Pollution Degree 2, 50–63 V working voltage):**
  * **Basic / Supplementary Insulation:**
    * Material Group I ($\text{CTI} \ge 600$): **0.60 mm** (50 V) to **0.63 mm** (63 V)
    * Material Group II ($400 \le \text{CTI} < 600$): **0.85 mm** (50 V) to **0.90 mm** (63 V)
    * Material Group IIIa / IIIb ($100 \le \text{CTI} < 400$, default for uncertified polymers/FR-4): **1.20 mm** (50 V) to **1.25 mm** (63 V)
  * **Reinforced Insulation:** $2 \times \text{Basic}$ → **2.40 mm to 2.50 mm** (Material Group IIIb).
* **IEC 62368-1 Clearance (Clause 5.4.2, Table 10 / Table 14):**
  * Isolated secondary ES1 circuit (≤ 60 V DC, PD2): **0.20 mm** (Procedure 1 working voltage) up to **0.50 mm** (Procedure 2, OVC II 1500 Vpk transient floor).
  * **Governing Rule:** Creepage must never be less than Clearance ($\text{Creepage} \ge \text{Clearance}$); for Group IIIb at 50.4–58.8 V DC, **creepage (1.25 mm basic / 2.5 mm reinforced) governs**.
* **IEC 62133-2 (Clause 5.2) & UN 38.3:**
  * IEC 62133-2 requires adequate internal clearance/creepage between busbars/conductors and **≥ 5 MΩ insulation resistance at 500 V DC** between positive terminal and exposed metal; labs cross-reference IEC 60664-1 (often treating battery internals as PD2 or PD3 if dust/condensation/electrolyte weeping is possible).
  * UN 38.3 Tests T.1–T.5 (Altitude, Thermal, Vibration, Shock, External Short Circuit) and T.7 (Overcharge) require mechanical retention so clearances cannot collapse under shock/vibration.

### 2.4 DIN 2093 / DIN EN 16983 Group 1 Belleville Disc Springs for M4 ($D_i = 4.2\text{ mm}$)

> **Standard vs. Catalog Note:** In DIN 2093 (superseded by EN 16983) Group 1 ($t < 1.25\text{ mm}$, cold-formed, radiused edges, spring steel $E = 206{,}000\text{ MPa}$), the **core standard M4 pairing** is **$8 \times 4.2\text{ mm}$** (whereas $D_e = 10\text{ mm}$ is standard with $D_i = 5.2\text{ mm}$ for M5 and $D_e = 12.5\text{ mm}$ with $D_i = 6.2\text{ mm}$ for M6). Sizes **$10 \times 4.2 \times 0.5\text{ mm}$** and **$12 \times 4.2 \times 0.6\text{ mm}$** are widely stocked DIN 2093-conforming Group 1 catalog extensions for M4 bolts needing higher preload or wider bearing area.

| Designation ($D_e \times D_i \times t$, mm) | Standard Status | Free Height $l_0$ (mm) | Cone Height $h_0 = l_0 - t$ (mm) | Force at 75% Deflection ($0.75\,h_0$) | Flat Force ($1.00\,h_0$) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **$8 \times 4.2 \times 0.2$** (Series C) | DIN 2093 Standard (M4) | 0.45 mm | 0.25 mm | ~39 N | — |
| **$8 \times 4.2 \times 0.3$** (Series B) | DIN 2093 Standard (M4) | 0.55 mm | 0.25 mm | ~118 N | — |
| **$8 \times 4.2 \times 0.4$** (Series A) | DIN 2093 Standard (M4) | 0.60 mm | 0.20 mm | ~210 N | ~269 N |
| **$10 \times 4.2 \times 0.4$** | DIN 2093 Group 1 Catalog (M4) | 0.70 mm | 0.30 mm | — | — |
| **$10 \times 4.2 \times 0.5$** | DIN 2093 Group 1 Catalog (M4) | 0.75 mm | 0.25 mm | ~294 N ($s = 0.1875\text{ mm}$) | — |
| **$12 \times 4.2 \times 0.6$** | DIN 2093 Group 1 Catalog (M4) | 1.00 mm | 0.40 mm | ~560 N ($s = 0.30\text{ mm}$) | — |

### 2.5 Polymer Thermal Limits ($T_g$, HDT) & Bolted-Joint Compressive Creep Guidance

| Polymer | Glass Transition $T_g$ | HDT @ 1.8 MPa | HDT @ 0.45 MPa | Max Continuous Service Temp | Bolted-Joint Preload Limit & Creep Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **PETG** | 75–85 °C | 60–70 °C | 65–75 °C | ~55–60 °C | **≤ 50 °C**; severe cold-flow/compressive creep and preload relaxation near 60 °C. Do NOT place directly in primary bolted clamp path without metal sleeves/compression limiters. |
| **ABS** | 100–110 °C | 85–95 °C | 95–100 °C | ~75–80 °C | **~70 °C**; moderate room-temp creep resistance, accelerates above 70 °C. |
| **ASA** | 100–105 °C | 85–95 °C | 95–100 °C | ~75–80 °C | **~70 °C**; similar thermal/creep envelope to ABS with improved UV stability. |
| **Polycarbonate (PC)** | 145–150 °C | 125–135 °C | 135–140 °C | ~115–120 °C | **~100–110 °C**; lowest compressive creep of the four; still requires wide washers/metal inserts + Belleville springs for long-term clamp retention. |

*Design Rule:* Maintain at least a **30–40 °C margin below $T_g$** for sustained compressive bolted loads, and isolate structural clamp paths with metallic compression limiters/bushings or Belleville springs (per SAND2008-0371 & Solon Manufacturing embedment/relaxation practice).

---

## Section 3: Numbered Bibliography

### 3.1 OpenAlex-Verified Peer-Reviewed Literature

1. **Bernardi, D. M., Pawlikowski, E. M., & Newman, J. (1985).** "A General Energy Balance for Battery Systems." *Journal of The Electrochemical Society*, 132(1), 5–12. DOI: [10.1149/1.2113792](https://doi.org/10.1149/1.2113792) | OpenAlex: [W2023385933](https://openalex.org/W2023385933)
2. **Rao, L., & Newman, J. (1997).** "Heat-Generation Rate and General Energy Balance for Insertion Battery Systems." *Journal of The Electrochemical Society*, 144(8), 2697–2704. DOI: [10.1149/1.1837884](https://doi.org/10.1149/1.1837884) | OpenAlex: [W2031289746](https://openalex.org/W2031289746)
3. **Taheri, P., Hsieh, S., & Bahrami, M. (2011).** "Investigating electrical contact resistance losses in lithium-ion battery assemblies for hybrid and electric vehicles." *Journal of Power Sources*, 196(15), 6525–6533. DOI: [10.1016/j.jpowsour.2011.03.056](https://doi.org/10.1016/j.jpowsour.2011.03.056) | OpenAlex: [W2160105944](https://openalex.org/W2160105944)
4. **Brand, M. J., Schmidt, P. A., Zaeh, M. F., & Jossen, A. (2015).** "Welding techniques for battery cells and resulting electrical contact resistances." *Journal of Energy Storage*, 1, 7–14. DOI: [10.1016/j.est.2015.04.001](https://doi.org/10.1016/j.est.2015.04.001) | OpenAlex: [W212519258](https://openalex.org/W212519258)
5. **Brand, M. J., Berg, P., Kolp, E. I., Bach, T., Schmidt, P., & Jossen, A. (2016).** "Detachable electrical connection of battery cells by press contacts." *Journal of Energy Storage*, 8, 69–77. DOI: [10.1016/j.est.2016.09.011](https://doi.org/10.1016/j.est.2016.09.011) | OpenAlex: [W2528195110](https://openalex.org/W2528195110)
6. **Bolsinger, C., Zorn, M., & Birke, K. P. (2017).** "Electrical contact resistance measurements of clamped battery cell connectors for cylindrical 18650 battery cells." *Journal of Energy Storage*, 12, 29–36. DOI: [10.1016/j.est.2017.04.001](https://doi.org/10.1016/j.est.2017.04.001) | OpenAlex: [W2606419372](https://openalex.org/W2606419372)
7. **Brand, M. J., Gillich, E. I., Berg, P., Bach, T., Schmidt, P., & Jossen, A. (2017).** "Electrical resistances of soldered battery cell connections." *Journal of Energy Storage*, 12, 45–54. DOI: [10.1016/j.est.2017.03.019](https://doi.org/10.1016/j.est.2017.03.019) | OpenAlex: [W2607288575](https://openalex.org/W2607288575)
8. **Gogoana, R., Pinson, M. B., Bazant, M. Z., & Sarma, S. E. (2014).** "Internal resistance matching for parallel-connected lithium-ion cells and impacts on battery pack cycle life." *Journal of Power Sources*, 252, 8–13 (published online 2013). DOI: [10.1016/j.jpowsour.2013.11.101](https://doi.org/10.1016/j.jpowsour.2013.11.101) | OpenAlex: [W2084680485](https://openalex.org/W2084680485)
9. **Bruen, T., & Marco, J. (2016).** "Modelling and experimental evaluation of parallel connected lithium ion cells for an electric vehicle battery system." *Journal of Power Sources*, 310, 91–101. DOI: [10.1016/j.jpowsour.2016.01.001](https://doi.org/10.1016/j.jpowsour.2016.01.001) | OpenAlex: [W2269200853](https://openalex.org/W2269200853)
10. **Song, Z., Yang, X., Yang, N., Delgado, F. P., Hofmann, H. F., & Sun, J. (2020).** "A study of cell-to-cell variation of capacity in parallel-connected lithium-ion battery cells." *eTransportation*, 7, 100091. DOI: [10.1016/j.etran.2020.100091](https://doi.org/10.1016/j.etran.2020.100091) | OpenAlex: [W3108279751](https://openalex.org/W3108279751)
11. **Jocher, P., Steinhardt, M., Ludwig, S., Schindler, M. W., Martin, J. J., & Jossen, A. (2021).** "A novel measurement technique for parallel-connected lithium-ion cells with controllable interconnection resistance." *Journal of Power Sources*, 503, 230030. DOI: [10.1016/j.jpowsour.2021.230030](https://doi.org/10.1016/j.jpowsour.2021.230030) | OpenAlex: [W3164460870](https://openalex.org/W3164460870)
12. **Chang, L., Ma, C., Luan, C., Sun, Z., Wang, C., & Li, H. (2022).** "Influence of the Assembly Method on the Cell Current Distribution of Series–Parallel Battery Packs Based on Connector Resistance." *Frontiers in Energy Research*, 10, 804303. DOI: [10.3389/fenrg.2022.804303](https://doi.org/10.3389/fenrg.2022.804303) | OpenAlex: [W4210429160](https://openalex.org/W4210429160)
13. **Lopez, C. F., Jeevarajan, J. A., & Mukherjee, P. P. (2015).** "Experimental Analysis of Thermal Runaway and Propagation in Lithium-Ion Battery Modules." *Journal of The Electrochemical Society*, 162(9), A1905–A1915. DOI: [10.1149/2.0921509jes](https://doi.org/10.1149/2.0921509jes) | OpenAlex: [W1885776340](https://openalex.org/W1885776340)
14. **Zhong, G., Li, H., Wang, C., Xu, K., & Wang, Q. (2018).** "Experimental Analysis of Thermal Runaway Propagation Risk within 18650 Lithium-Ion Battery Modules." *Journal of The Electrochemical Society*, 165(9), A1925–A1934. DOI: [10.1149/2.0461809jes](https://doi.org/10.1149/2.0461809jes) | OpenAlex: [W2810188110](https://openalex.org/W2810188110)
15. **Lee, C., Said, A. O., & Stoliarov, S. I. (2020).** "Passive Mitigation of Thermal Runaway Propagation in Dense 18650 Lithium Ion Cell Assemblies." *Journal of The Electrochemical Society*, 167(9), 090524. DOI: [10.1149/1945-7111/ab8978](https://doi.org/10.1149/1945-7111/ab8978) | OpenAlex: [W3016870108](https://openalex.org/W3016870108)
16. **Belt, J. R., & Sorensen, A. (2023).** "Thermal and Electrochemical Analysis of Thermal Runaway Propagation of Samsung Cylindrical Cells in Lithium-ion Battery Modules." *Journal of The Electrochemical Society*, 170(1), 010515. DOI: [10.1149/1945-7111/aca939](https://doi.org/10.1149/1945-7111/aca939) | OpenAlex: [W4311700797](https://openalex.org/W4311700797)
17. **Read, E., Jones, S. J., & Marco, J. (2024).** "The effect of sidewall rupture on the propensity for thermal runaway propagation in a small lithium-ion battery module." *Journal of Power Sources Advances*, 30, 100162. DOI: [10.1016/j.powera.2024.100162](https://doi.org/10.1016/j.powera.2024.100162) | OpenAlex: [W4404648399](https://openalex.org/W4404648399)
18. **Read, E., Mathew, J., Charmer, S., Dowson, M., Lorincz, D., & Örökös-Tóth, I. (2024).** "Performance of interstitial thermal barrier materials on containing sidewall rupture and thermal runaway propagation in a lithium-ion battery module." *Journal of Energy Storage*, 95, 112491. DOI: [10.1016/j.est.2024.112491](https://doi.org/10.1016/j.est.2024.112491) | OpenAlex: [W4399779412](https://openalex.org/W4399779412)
19. **Yang, N., Zhang, X., Li, G., & Dong, H. (2015).** "Assessment of the forced air-cooling performance for cylindrical lithium-ion battery packs: A comparative analysis between aligned and staggered cell arrangements." *Applied Thermal Engineering*, 80, 55–65. DOI: [10.1016/j.applthermaleng.2015.01.049](https://doi.org/10.1016/j.applthermaleng.2015.01.049) | OpenAlex: [W2060019091](https://openalex.org/W2060019091)
20. **Huang, Y., Lu, Y., Huang, R. N., Chen, J., Chen, F., & Liu, Z. (2017).** "Study on the thermal interaction and heat dissipation of cylindrical Lithium-Ion Battery cells." *Energy Procedia*, 142, 4029–4036. DOI: [10.1016/j.egypro.2017.12.321](https://doi.org/10.1016/j.egypro.2017.12.321) | OpenAlex: [W2785422994](https://openalex.org/W2785422994)
21. **Ahmadian-Elmi, M., & Zhao, P. F. (2024).** "Review of Thermal Management Strategies for Cylindrical Lithium-Ion Battery Packs." *Batteries*, 10(2), 50. DOI: [10.3390/batteries10020050](https://doi.org/10.3390/batteries10020050) | OpenAlex: [W4391361074](https://openalex.org/W4391361074)
22. **Kovács, G., Szürke, S. K., & Fischer, S. (2025).** "Investigation of Convective and Radiative Heat Transfer of 21700 Lithium-Ion Battery Cells." *Batteries*, 11(7), 246. DOI: [10.3390/batteries11070246](https://doi.org/10.3390/batteries11070246) | OpenAlex: [W4411670020](https://openalex.org/W4411670020)
23. **Zwicker, M., Moghadam, M., Zhang, W., & Nielsen, C. V. (2020).** "Automotive battery pack manufacturing – a review of battery to tab joining." *Journal of Advanced Joining Processes*, 1, 100017. DOI: [10.1016/j.jajp.2020.100017](https://doi.org/10.1016/j.jajp.2020.100017) | OpenAlex: [W3020218019](https://openalex.org/W3020218019)

### 3.2 arXiv Preprints

24. **Lone, J. A., Atlan, N., Fasolato, S., Raimondo, D. M., & Drummond, R. (2025).** "Reformulating Parallel-Connected Lithium-Ion Battery Pack Dynamics with Interconnection Resistances as Ordinary Differential Equations." arXiv: [2508.14454v1](https://arxiv.org/abs/2508.14454v1)
25. **Attia, P. M., Bills, A., Brosa Planella, F., Dechent, P., dos Reis, G., Dubarry, M., et al. (2022).** "'Knees' in lithium-ion battery aging trajectories." arXiv: [2201.02891v1](https://arxiv.org/abs/2201.02891v1) | Published DOI: [10.1149/1945-7111/ac6d13](https://doi.org/10.1149/1945-7111/ac6d13)

### 3.3 Textbooks & Authoritative Technical Reports

26. **Plett, G. L. (2015).** *Battery Management Systems, Volume II: Equivalent-Circuit Methods*. Artech House. Print ISBN-13: `978-1-63081-027-6`; eBook ISBN-13: `978-1-63081-028-3`.
27. **Plett, G. L.** University of Colorado Colorado Springs Course Notes: ECE 4710/5710 (*Modeling, Simulation, and Identification of Battery Dynamics*, [http://mocha-java.uccs.edu/ECE5710/index.html](http://mocha-java.uccs.edu/ECE5710/index.html)) and ECE 5720 (*Battery Management and Control*, [http://mocha-java.uccs.edu/ECE5720/index.html](http://mocha-java.uccs.edu/ECE5720/index.html)).
28. **Andrea, D. (2020).** *Lithium-Ion Batteries and Applications: A Practical and Comprehensive Guide to Lithium-Ion Batteries and Arrays, from Toys to Towns*, Volume 1 (*Batteries*, ISBN-13: `978-1-63081-767-1`) and Volume 2 (*Applications*, ISBN-13: `978-1-63081-769-5`). Artech House.
29. **Holm, R. (1967).** *Electric Contacts: Theory and Application* (4th ed.). Springer-Verlag Berlin Heidelberg. Hardcover ISBN-13: `978-3-540-03875-7`; Softcover ISBN-13: `978-3-642-05708-3`.
30. **Brown, K. H., Morrow, C. W., Durbin, S., & Baca, A. (2008).** *Guideline for Bolted Joint Design and Analysis: Version 1.0*. Sandia National Laboratories Technical Report SAND2008-0371. DOI: [10.2172/929124](https://doi.org/10.2172/929124) | OSTI: [https://www.osti.gov/biblio/929124](https://www.osti.gov/biblio/929124)
31. **Budynas, R. G., & Nisbett, J. K.** *Shigley's Mechanical Engineering Design* (10th ed. ISBN-13: `978-0073398204`; 11th ed. ISBN-13: `978-1260569995`). McGraw-Hill. Chapter 8 (*Screws, Fasteners, and the Design of Nonpermanent Joints*) & Chapter 10, Section 10.13 (*Belleville Springs*).
32. **Solon Manufacturing Co.** Technical engineering documentation on bolted joint preload retention, embedment relaxation, and Belleville disc springs ([https://www.solonmfg.com/](https://www.solonmfg.com/)).

### 3.4 Engineering Standards & Cell Datasheets

33. **DIN 2093 / DIN EN 16983:** *Disc springs — Quality specifications, dimensions and calculation* (Group 1 cold-formed disc springs, $t < 1.25\text{ mm}$).
34. **IEC 62368-1:** *Audio/video, information and communication technology equipment — Part 1: Safety requirements* (Clause 5.4, Table 10/14 clearances, Table 17 creepage distances, ES1 60 V DC threshold).
35. **IEC 62133-2:** *Secondary cells and batteries containing alkaline or other non-acid electrolytes — Safety requirements for portable sealed secondary lithium cells, and for batteries made from them, for use in portable applications* (Clause 5.2 insulation, clearance/creepage, ≥ 5 MΩ at 500 V DC; cross-references IEC 60664-1).
36. **UN 38.3:** *UN Manual of Tests and Criteria, Section 38.3 — Lithium Metal and Lithium Ion Batteries* (Tests T.1–T.5, T.7 mechanical/thermal/short-circuit safety).
37. **Molicel (E-One Moli Energy Corp.):** Product Data Sheets for INR21700-P45B ([https://www.molicel.com/inr-21700-p45b/](https://www.molicel.com/inr-21700-p45b/)), INR21700-P42A, and INR18650-P28A ([https://www.molicel.com/](https://www.molicel.com/)).
38. **Samsung SDI Co., Ltd.:** Product Specification for INR18650-30Q ([https://www.18650batterystore.com/pages/battery-data-sheets](https://www.18650batterystore.com/pages/battery-data-sheets); [https://www.alldatasheet.com/datasheet-pdf/pdf/1131828/SAMSUNG/INR18650-30Q.html](https://www.alldatasheet.com/datasheet-pdf/pdf/1131828/SAMSUNG/INR18650-30Q.html)).
39. **Panasonic / Sanyo:** Technical Specification / Product Datasheet for NCR18650PF.
