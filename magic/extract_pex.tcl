# Magic: hierarchical extraction WITH parasitic capacitance
# Run inside the magic/ folder:  magic -dnull -noconsole extract_pex.tcl
load comp_8bit
extract all
ext2spice hierarchy on
ext2spice scale off
ext2spice cthresh 0
ext2spice format ngspice
ext2spice -o comp_8bit_pex.spice
quit -noprompt
