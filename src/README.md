# MATLAB Source Modules (`src/`)

Modular MATLAB R2024a (`24.1.0`) functions implementing the analytical sizing, trade study, Kirchhoff parallel imbalance solver, solderless mechanical/thermal design, visualization dashboard, CAD parameter export, and Simscape Battery model generation.

| File | Primary Function / Purpose | Key Outputs |
| :--- | :--- | :--- |
| [`loadMissionSpecs.m`](loadMissionSpecs.m) | Computes per-mission traction copper/mechanical power, no-regen energy, trapezoidal RMS current ($I_{\text{rms,worst}} = 5.66\text{ A}$), peak brownout current ($I_{\max} = 17.36\text{ A}$), and required capacity across `"pdf1_consistent"`, `"pdf2_usedphases"`, and `"actuator_runs_mat"`. | `specs` struct |
| [`getCellDatabase.m`](getCellDatabase.m) | Returns datasheet-verified table of 5 cylindrical candidate cells (`Molicel INR21700-P45B`, `P42A`, `Samsung INR18650-30Q`, `Molicel INR18650-P28A`, `Panasonic NCR18650PF`). | 5-row `table` |
| [`sizePackElectrical.m`](sizePackElectrical.m) | Evaluates unified $(S, P)$ sizing, peak voltage sag, Bernardi/Joule heat, contact-resistance sensitivity ($0.3\text{–}5.0\text{ m}\Omega$), and Kirchhoff parallel current imbalance ($2\text{–}20\text{ m}\Omega$ fault sweep). | `tradeTable`, `detailedResults` |
| [`designSolderlessMechanics.m`](designSolderlessMechanics.m) | Sizes the 2-brick `6S × P` architecture, runs the $1.5\text{–}6.0\text{ mm}$ spacing Pareto sweep, solves Churchill-Chu passive convection, sizes C11000 copper busbars, M4 preload, polymer creep SF, and Almen-Laszlo DIN 2093 Belleville springs. | `mech` struct |
| [`plotDesignDashboard.m`](plotDesignDashboard.m) | Generates 4 high-DPI dark-theme diagnostic figures (`fig1`–`fig4`) in `outputs/figures/`. | Figure file paths |
| [`exportCadParameters.m`](exportCadParameters.m) | Exports CAD parameter tables (`.csv`/`.json`) and `6S2P` brick cell/bolt coordinates (`.csv`) to `outputs/`. | Exported file paths |
| [`buildSimscapePackModel.m`](buildSimscapePackModel.m) | Builds the 3D `simscape.battery.builder.Pack` (`INR_21700_P45B`), compiles `models/SolderlessPackLib`, injects `35.95 mΩ` non-cell contact/busbar/BMS resistance, runs Scenario A & B in `solderless_pack_sim.slx`, and exports `fig5`, `fig6`, and JSON summary. | `simRes` struct |

## Entry Point & Verification

- Master script: [`../run_solderless_pack_design.m`](../run_solderless_pack_design.m)
- Unit test suite: [`../tests/tSolderlessPackDesign.m`](../tests/tSolderlessPackDesign.m) (`7/7` tests passing, `check_matlab_code` = `0` issues).
