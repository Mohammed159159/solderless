# SolidWorks 2026 CAD Package (`cad/`)

Complete native **SolidWorks 2026** (`revision 34.4.1`) 3D CAD models, assemblies, neutral `.STEP` handoffs, 3D-print `.STL` meshes, 2D manufacturing `.PDF` drawings, and multi-view renders for the **12S2P Molicel INR21700-P45B** modular solderless battery pack.

<p align="center">
  <img src="renders/brick_6s2p_iso.png" alt="6S2P Brick Isometric" width="48%" />
  <img src="renders/pack_12s2p_front.png" alt="12S2P Full Pack Top-Front View" width="48%" />
</p>

## Directory Map

| Folder | Contents |
| :--- | :--- |
| `parts/` | 15 native `.SLDPRT` files with assigned engineering materials & appearances (`PC-FR`, `Copper`, `AISI 304`, `Spring Steel`, `6061 Alloy`, `Silicone Foam Shore 25A`, `Barley Paper`, `Nylon PA66`, `Molicel 21700 Cell`). |
| `assemblies/` | `CellUnit_21700.SLDASM`, `FastenerStack_M4.SLDASM`, `Brick_6S2P.SLDASM` (`166.0 × 68.0 × 97.0 mm`, `1.249 kg`), and `BatteryPack_12S2P.SLDASM` (`240.0 × 158.0 × 103.5 mm`, `3.144 kg`). All verified **`0` interferences**. |
| `exports/` | Neutral `Brick_6S2P.STEP`, `BatteryPack_12S2P.STEP`, and fine-resolution print `.STL` files (`Spacer_Frame_6S2P.STL`, `Compression_Plate_6S2P.STL`, `Pack_Base_Tray_12S2P.STL`). |
| `drawings/` | Dimensioned 4-view European projection `.PDF` manufacturing drawings for `Spacer_Frame_6S2P`, `Compression_Plate_6S2P`, and `Busbar_Serpentine_2P`. |
| `renders/` | Multi-view high-resolution `.PNG` renders (`spacer_frame_iso`, `brick_6s2p_{iso,front,top,right}`, `pack_12s2p_{iso,top,front,right,rear_iso}`). |

## Fabrication & Assembly Notes

- **3D Printing:** Print `Spacer_Frame_6S2P.STL`, `Compression_Plate_6S2P.STL`, and `Pack_Base_Tray_12S2P.STL` in **UL94 V-0 PC-FR** (or ABS/ASA; avoid PETG above `50 °C` ambient without metallic compression sleeves) at `60%` gyroid infill.
- **Copper Busbars:** Laser-cut or waterjet `1.0 mm` C11000 electrolytic copper and **nickel-plate** before assembly.
- **Preload Stack (per M4 × 97 mm Tie-Rod):** Fender washer (DIN 9021 `12 mm OD`) on plate → **4× DIN 2093 `8 × 4.2 × 0.20 mm` Belleville disc springs in series `()()`** → M4 Nyloc nut torqued to `~0.032 N·m` (`40 N`/bolt, `~0.79 mm` working deflection).
- **Tray Layout:** `Brick_6S2P-2` is rotated `180°` around Z so both bricks' balance tabs face the central `4.0 mm` clearance wiring corridor, while power lugs face outward and nut-relief trenches (`±84.5 mm`) clear all bottom DIN 9021 washers cleanly.
