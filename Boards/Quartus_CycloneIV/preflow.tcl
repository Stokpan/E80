# E80 Computer - Quartus Pre-flow script
# Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>
# Runs before compilation, to convert the VHDL-2008 project sources to a single
# VHDL-93 netlist (E80Quartus.vhdl) using GHDL, because Quartus Prime Lite
# doesn't fully support VHDL-2008.
# If GHDL fails, the compilation stops, and Sc1 is opened with the GHDL error
# log and the first VHDL project file it points to as well.

# Path of the toolchain's GHDL, relative to this project folder; nativename
# needed (at least) in Windows to apply the correct path
set ghdl [file nativename ../../GHDL/bin/ghdl]
# GHDL's messages go to ghdl.log; start it empty
set log ghdl.log
close [open $log w]
# Run the three GHDL steps as in Boards\Yosys_GateMateA1\synth.bat
if {[catch {
	exec $ghdl -i --std=08 {..\..\VHDL\*.vhdl} Board.vhdl >>& $log
	exec $ghdl -m --std=08 -Wno-hide Interface >>& $log
	# To avoid Quartus warnings, the synthesis step includes -dm2 to prevent
	# converting constant tables to ROMs (search GHDL for Flag_Debug_Nomemory)
	# --out=raw-vhdl-ieee writes shifts with the ieee packages, instead of the
	# GHDL 6.1 shift functions which fail in Quartus.
	exec $ghdl --synth --std=08 --out=raw-vhdl-ieee -dm2 -o=E80Quartus.vhdl Interface >>& $log
}]} {
	# Start Sc1 through vbscript to allow Quartus to finish while Sc1 is open
	exec wscript sc1.vbs
	post_message -type error "GHDL synthesis was unsuccessful; see its log in Sc1"
	# End the script with an error, to stop before Analysis & Synthesis
	qexit -error
}
