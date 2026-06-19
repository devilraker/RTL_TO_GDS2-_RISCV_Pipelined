set_units -time 1ns
set_units -capacitance 1pF

set CLOCK_PERIOD 10

create_clock \
-name clk \
-period $CLOCK_PERIOD \
-waveform {0 5} \
[get_ports clk]

set CLK_SETUP_UNCERTAINTY [expr $CLOCK_PERIOD*0.025]
set CLK_HOLD_UNCERTAINTY [expr $CLOCK_PERIOD*0.025]

set_clock_uncertainty -setup $CLK_SETUP_UNCERTAINTY [get_clocks clk]
set_clock_uncertainty -hold $CLK_HOLD_UNCERTAINTY [get_clocks clk]

set_false_path -from [get_ports reset]

group_path -name I2R -from [all_inputs] -to [all_registers]
group_path -name R2R -from [all_registers] -to [all_registers]
group_path -name R2O -from [all_registers] -to [all_outputs]
group_path -name I2O -from [all_inputs] -to [all_outputs]