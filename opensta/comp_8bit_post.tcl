# -----------------------------------------------------------
# POST-LAYOUT STA for comp_8bit (same constraints as adder_4bit.tcl)
# Netlist + SPEF generated from the Magic extraction by pex2sta.py
# -----------------------------------------------------------

read_liberty $env(PDK_ROOT)/$env(PDK)/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog comp_8bit_post.v
link_design comp_8bit

# Load parasitics (post-layout)
read_spef comp_8bit.spef

# -----------------------------------------------------------
# CONSTRAINTS (same settings as adder_4bit.tcl)
# -----------------------------------------------------------
create_clock -name clk -period 10.0

set inputs [get_ports {A0 A1 A2 A3 A4 A5 A6 A7 B0 B1 B2 B3 B4 B5 B6 B7}]
set outputs [get_ports {EQ LT GT}]

set_input_delay  -max 0.0   -clock clk $inputs
set_input_delay  -min 0.0   -clock clk $inputs
set_output_delay -max 0.2   -clock clk $outputs
set_output_delay -min -0.02 -clock clk $outputs

set_driving_cell -cell sky130_fd_sc_hd__inv_2 -pin Y $inputs
set_load 0.01 $outputs

# Activity: top-level port names match the RTL/gate VCD
read_vcd -scope comp_8bit_tb/dut ../iverilog/comp_8bit.vcd

# -----------------------------------------------------------
# ANALYSIS
# -----------------------------------------------------------
report_units

# Must say every net is annotated (0 unannotated) for the SPEF to count
report_parasitic_annotation

report_checks -path_delay max -fields {slew cap input fanout} -format full_clock_expanded
report_checks -path_delay min -fields {slew cap input fanout} -format full_clock_expanded

report_tns
report_wns

report_power

exit
