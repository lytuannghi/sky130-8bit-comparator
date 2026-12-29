# SkyWater 130nm 8-Bit Signed Two's Complement Comparator

Full-custom hierarchical schematic-to-GDSII digital macro implementing an **8-bit signed two's complement comparator** (`A > B`, `A < B`, `A == B`) using the open-source **SkyWater 130nm (`sky130_fd_sc_hd`)** standard cell library and open-source EDA toolchain (`Xschem`, `Icarus Verilog`, `Magic`, `Netgen`, `OpenSTA`, and `Ngspice`).

Designed, laid out, extracted, and signed off by **Lý Tuấn Nghi** (`lytuannghi`).

---

## Visual Overview

| Top-Level Architecture (`comp_8bit`) | Leaf Schematic (`comp_2bit`, Xschem) |
| :---: | :---: |
| ![comp_8bit Top-Level Schematic](docs/figures/schematic_top.png) | ![comp_2bit Xschem Schematic](docs/figures/schematic_comp2bit.png) |

| Full-Custom GDSII Layout (`173.30 µm²`, `met1`/`met2`) | Magic 8.3 Verification (`DRC = 0`) |
| :---: | :---: |
| ![GDSII Layout](docs/figures/layout_gds.png) | ![Magic DRC=0](docs/figures/magic_layout_drc0.png) |

![Ngspice Post-Layout Transient Waveform](docs/figures/ngspice_post_waveform.png)

---

## Architecture Comparison

| Feature | Conventional Magnitude + Sign-Conversion | This Design (OR-Based Full-Tree + MSB Swap) |
| :--- | :--- | :--- |
| **Signed Two's Complement Handling** | Extra sign/XOR logic or mux stage on MSB | Zero-cost input swap (`A[7] ↔ B[7]`) at `x1` (**0 extra cells**) |
| **Logic Depth & Tree Structure** | Ripple-style cascade (`O(N)` carry stages) | Balanced 2-bit → 4-bit → 8-bit prefix tree (`O(log N)`) |
| **Standard Cell Efficiency** | Higher gate count & routing congestion | **40** `_1` drive-strength cells (+ 3 shared tap cells), `met1`/`met2` only |
| **Verified Critical-Path Timing (TT 25 °C, 1.8 V)** | — | `0.69 ns` pre-layout / `0.78 ns` post-SPEF / `0.874 ns` Ngspice post-layout |

---

## Key Sign-Off Results (`sky130_fd_sc_hd__tt_025C_1v80`, TT 25 °C / 1.8 V)

| Metric | Result | Evidence Log |
| :--- | :--- | :--- |
| **Architecture** | OR-based full-tree comparator, sign bit via `A[7]`/`B[7]` swap (0 extra cells) | `xschem/comp_8bit.{sch,v}` |
| **Standard Cell Count** | **40** `_1` cells (4× `comp_2bit` + 8 top-level cells; 58 nets) | `netgen/comp_8bit.log` |
| **Functional Verification** | **65,536 / 65,536 (100%)** exhaustive signed input vectors **PASS** | `iverilog/comp_8bit_tb.log` |
| **Magic DRC** | **0 errors** (`15.255 × 11.360 µm = 173.30 µm²`, `W:H = 1.34`, ~93% util, `met1`/`met2` only) | `magic/drc.log` |
| **Netgen LVS** | **`Circuits match uniquely!`** (40/40 cells, 58/58 nets) | `netgen/comp_8bit.log` |
| **OpenSTA Pre-Layout** | `0.69 ns` max arrival → **1123.6 MHz** (`0.20 ns` output ext. delay; `WNS = TNS = 0`) | `opensta/comp_8bit.log` |
| **OpenSTA Post-SPEF** | `0.78 ns` max arrival → **1020.4 MHz** (`65.92 fF` total signal wire cap; `WNS = TNS = 0`) | `opensta/comp_8bit_post.log` |
| **Ngspice Post-Layout (`.rcx.spice`)** | `0.874 ns` worst-case `tpd_max` → **931.1 MHz** (with `0.20 ns` output margin) | `ngspice/comp_8bit_post.log` |
| **Dynamic + Leakage Power @ 100 MHz** | `5.67 µW` (pre-layout) → `6.67 µW` (post-SPEF; `104 pW` leakage) | `opensta/comp_8bit{,_post}.log` |

> *Note:* Maximum operating frequencies are computed for the combinational macro with the `0.20 ns` output external delay constraint defined in `opensta/comp_8bit*.tcl` (i.e., $F_{\max} = \frac{1}{t_{\text{arrival}} + 0.20\text{ ns}}$). No input/output flip-flops are included inside the macro.

---

## Cell Breakdown (from `netgen/comp_8bit.log`)

| `sky130_fd_sc_hd` Cell | Count |
| :--- | :---: |
| `sky130_fd_sc_hd__nor2_1` | 14 |
| `sky130_fd_sc_hd__nand2_1` | 10 |
| `sky130_fd_sc_hd__inv_1` | 8 |
| `sky130_fd_sc_hd__o21ai_1` | 5 |
| `sky130_fd_sc_hd__a21oi_1` | 2 |
| `sky130_fd_sc_hd__nor2b_1` | 1 |
| **Total Logic Cells** | **40** (+ 3 shared `tapvpwrvgnd_1` well-tap cells in layout) |

---

## Repository Structure

```text
sky130-8bit-comparator/
├── README.md
├── .gitignore
├── docs/
│   └── DESIGN_AND_SIGNOFF.md      # Two's complement math, NLDM pin ordering, floorplan & RC analysis
├── xschem/                        # Hierarchical schematics, symbols, exported SPICE & Verilog netlists
│   ├── comp_2bit.{sch,sym}
│   └── comp_8bit.{sch,sym,spice,v}
├── iverilog/                      # Exhaustive 65,536-vector & corner testbenches + run script & logs
├── magic/                         # Physical layout (.mag), GDSII (comp_8bit.gds), PEX/RCX netlists & DRC log
├── netgen/                        # LVS script, wrapper & Netgen sign-off report
├── opensta/                       # Pre/post-SPEF timing scripts, pex2sta.py converter & STA reports
└── ngspice/                       # Pre/post-layout SPICE transient testbenches & measurement logs
```

---

## Reproducing the Open-Source EDA Flow

All tools expect `PDK_ROOT=/usr/local/share/pdk` (or your local `sky130A` PDK path):

1. **Exhaustive Gate-Level Simulation (`Icarus Verilog`):**
   ```bash
   cd iverilog && ./run
   ```
   Verifies all `2^16 = 65,536` signed `(A, B)` pairs (`[-128, +127] × [-128, +127]`) and writes `comp_8bit_tb.log` (regenerates `.vcd` waveforms, excluded from git).
2. **DRC & GDSII Generation (`Magic 8.3`):**
   ```bash
   cd magic && magic -dnull -noconsole -rcfile .magicrc drc_gds.tcl
   ```
3. **Parasitic Extraction (`Magic PEX / RCX`):**
   ```bash
   cd magic && magic -dnull -noconsole -rcfile .magicrc extract_pex.tcl
   ```
4. **LVS (`Netgen`):**
   ```bash
   cd netgen && ./lvs
   ```
5. **SPEF Conversion & Static Timing Analysis (`OpenSTA`):**
   ```bash
   cd opensta
   python3 pex2sta.py
   sta comp_8bit.tcl
   sta comp_8bit_post.tcl
   ```
6. **Transistor-Level Transient Simulation (`Ngspice`):**
   ```bash
   cd ngspice
   ngspice -b comp_8bit_pre_tb.spice -o comp_8bit_pre.log
   ngspice -b comp_8bit_post_tb.spice -o comp_8bit_post.log
   ```

---

## Credits

- Open-source **SkyWater 130nm PDK** (`sky130_fd_sc_hd`) standard cells.
- OR-based full-tree comparator topology adapted from **Ntouskas et al. (2019)**, extended to signed two's complement comparison via MSB input swapping.
