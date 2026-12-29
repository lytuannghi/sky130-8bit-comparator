# Architecture, Layout & Sign-Off Notes

## 1. Signed Two's Complement Trick (Zero Extra Gates)

For two 8-bit two's complement numbers $A, B \in [-128, +127]$:

$$A = -A_7 \cdot 2^7 + \sum_{i=0}^{6} A_i \cdot 2^i, \qquad B = -B_7 \cdot 2^7 + \sum_{i=0}^{6} B_i \cdot 2^i$$

Because the sign bit $A_7, B_7$ carries a negative weight ($-128$), comparing signed $(A, B)$ is mathematically identical to performing an **unsigned** comparison with the MSB pair swapped (`A7` ↔ `B7`). In `xschem/comp_8bit.v`:

- Instance `x1` (`comp_2bit` for bits `[7:6]`) connects `.A1(B7), .B1(A7), .A0(A6), .B0(B6)`.
- Instances `x2` (`[5:4]`), `x4` (`[3:2]`), and `x6` (`[1:0]`) pass `(A, B)` normally.
- This eliminates sign-conversion logic completely (**0 additional standard cells**).

## 2. Hierarchical Design & NLDM Pin Ordering

- **Leaf Macro (`comp_2bit`):** Computes 2-bit propagate (`P`, equality) and generate (`G`, greater-than) signals using `_1` drive-strength `sky130_fd_sc_hd` gates (`inv_1`, `nand2_1`, `nor2_1`, `o21ai_1`).
- **Top-Level Prefix Tree (`comp_8bit`):** Combines the four `(G, P)` pairs through `a21oi_1`, `nand2_1`, `o21ai_1`, `nor2_1`, and `nor2b_1` gates to produce mutually exclusive one-hot outputs `GT`, `LT`, and `EQ`.
- **NLDM Pin Ordering:** Critical late-arriving inputs are assigned to faster inner/outer cell pins where applicable to tighten worst-case slew and arrival times (`0.69 ns` pre-layout).

## 3. Physical Layout Strategy (`magic/comp_8bit.mag`)

- **Die Footprint:** `15.255 µm × 11.360 µm` (`173.30 µm²`, aspect ratio `W:H = 1.34`).
- **Row Utilization:** ~93% compact standard-cell abutment.
- **Routing Layers:** Strictly `met1` and `met2` (`li1` internal to standard cells), minimizing via stacks and routing congestion.
- **Well/Substrate Taps:** 3 shared `sky130_fd_sc_hd__tapvpwrvgnd_1` cells across power rails to satisfy latch-up spacing rules with **0 DRC errors**.
- **Top Parasitic Signal Nets (`opensta/pex2sta.log`):**
  - Total signal-net wire capacitance across 56 signal nets: **`65.92 fF`**.
  - Heaviest nets: `x6/G` (`2.785 fF`), `x2/G` (`2.785 fF`), `B4` (`2.617 fF`), `B0` (`2.614 fF`), `B2` (`2.611 fF`), `B6` (`2.608 fF`).

## 4. Pre-Layout vs. Post-Layout Comparison

| Stage | Critical Path | Delay | Max Freq (`+0.20 ns` ext.) | Power |
| :--- | :--- | :---: | :---: | :---: |
| **OpenSTA Pre-Layout** | `B3 → EQ` | `0.69 ns` | `1123.6 MHz` | `5.67 µW` @ 100 MHz |
| **OpenSTA Post-SPEF** | `B0 → EQ` | `0.78 ns` | `1020.4 MHz` | `6.67 µW` @ 100 MHz |
| **Ngspice Post-Layout (`.rcx.spice`)** | `tpd_rise_a0all` | `0.874 ns` | `931.1 MHz` | `15.19 µW` (transient switching window `50–130 ns`, 1.8 V) |

### Ngspice Post-Layout Transient Measurements (`ngspice/comp_8bit_post.log`)

- `tpd_fall_b3 = 0.567 ns`, `tpd_rise_b3 = 0.824 ns`
- `tpd_fall_a7 = 0.599 ns`, `tpd_rise_a7 = 0.863 ns`
- `tpd_fall_a0all = 0.604 ns`, `tpd_rise_a0all = 0.874 ns` (**`tpd_max`**)
- `tpd_fall_b0 = 0.521 ns`, `tpd_rise_b0 = 0.784 ns`
- Output static rails verified cleanly: `0 V` (`nV–µV`) / `1.800 V` across all tested corner vectors (`GT`, `LT`, `EQ`).
- Note: Transient average current `i_avg = -8.44 µA` (`p_total = 15.19 µW`) spans the active `50–130 ns` switching stimulus window (`8` transitions in `80 ns`, roughly `100 MHz` transition rate with full rail-to-rail RC charging).
