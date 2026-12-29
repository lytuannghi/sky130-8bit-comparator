# DRC + kich thuoc layout + xuat GDS cho comp_8bit
# Chay trong thu muc magic/:  magic -dnull -noconsole drc_gds.tcl | tee drc.log
load comp_8bit
select top cell
drc check
drc catchup
set n 0
foreach {why boxes} [drc listall why] { incr n [llength $boxes] }
puts "DRC_ERRORS = $n"
if {$n > 0} { puts "DRC_DETAIL = [drc listall why]" }
select top cell
set b [box values]
set s [cif scale out]
set w [expr {([lindex $b 2]-[lindex $b 0])*$s}]
set h [expr {([lindex $b 3]-[lindex $b 1])*$s}]
puts [format "SIZE W = %.3f um, H = %.3f um, AREA = %.2f um2, W:H = %.2f" $w $h [expr {$w*$h}] [expr {$w/$h}]]
gds write comp_8bit.gds
puts "GDS written: comp_8bit.gds"
quit -noprompt
