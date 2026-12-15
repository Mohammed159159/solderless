# Simscape Battery & Simulink Models (`models/`)

Dynamic electro-thermal verification models generated for MATLAB R2024a with **Simscape**, **Simscape Battery**, and **Simscape Electrical**.

## Contents

| Artifact | Description |
| :--- | :--- |
| `SolderlessPackLib.slx` / `SolderlessPackLib_lib.slx` | Auto-generated Simscape Battery library built by `src/buildSimscapePackModel.m` using R2024a's `Molicel INR_21700_P45B` parameterization (`AHCell = 4.493 Ah`, `thermal_massCell = 63 J/K`, temperature-dependent OCV/$R_0$/RC tables). |
| `SolderlessPackLib_param.m` / `SolderlessPackLib.mat` | Parameter initialization script & data for the `2 × 6S2P` lumped-module 3D pack (`3.0 mm` inter-cell gap, `10.0 mm` inter-brick gap). |
| `+SolderlessPackLib/` & `+SolderlessPackLibLumpingAdapters/` | Generated Simscape language (`.ssc`) module/assembly source files and thermal/electrical lumping adapters. |
| `solderless_pack_sim.slx` | Top-level Simulink/Simscape testbench (`daessc` solver) with `Controlled Current Source`, `PackVoltageSensor`, `PackCurrentSensor`, external `PassiveConvection` ($A = 0.09236\text{ m}^2$, $h = 8.342\text{ W/(m}^2\cdot\text{K)}$), `AmbientTempSource` ($298.15\text{ K}$), and injected solderless resistance ($35.95\text{ m}\Omega$: $24\text{ m}\Omega$ contacts + $1.95\text{ m}\Omega$ copper busbars + $10\text{ m}\Omega$ BMS/fuse). |

## Verified Simulation Scenarios

1. **Scenario A (30-min Continuous Uphill Duty `[2, 25, 2, 5] s`, $I_{\text{rms}} = 5.659\text{ A}$):** SoC drops `1.000 → 0.7085`, pack voltage stays between `49.61 V` and `45.42 V`, and cell temperature rises `+1.70 °C` (from `25.00 °C` to `26.70 °C`).
2. **Scenario B (2-s Peak Pulse $17.36\text{ A}$ at 20% SoC):** Unloaded OCV `40.54 V` sags by `1.66 V` (`R_eff = 95.8 mΩ`) to `38.88 V` (`+2.88 V` above the `36.0 V` brownout floor).
