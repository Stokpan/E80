# E80 Computer - Timing constraints for the generic Cyclone IV EP4CE6E22 board
# EDA: Quartus Lite (tested on versions from 13.1 to 25.1)
# FPGA: Cyclone IV E (EP4CE6E22C8)

# 50 MHz primary clock
create_clock -name BoardCLK [get_ports {BoardCLK}] -period 20

# Let Quartus automatically derive clocks (specific clock assignments are no
# longer possible because GHDL synthesis renames them)
derive_clocks -period 500

# Let Quartus automatically apply uncertainty assignments
derive_clock_uncertainty