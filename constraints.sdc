##############
#units
###############

set_units -time 1.0ns

set_units -capacitance 1.0pF

#100 Mhz clk
set CLOCK_PERIOD 10

#clock uncertanity at like 2.5%
set CLK_SETUP_UNCERTAINITY [expr $CLOCL_PERIOD*0.025]
set CLK_HOLD_UNCERTAINITY  [expr $CLOCK_PERIOD*0.025]

#clock sken assumption
set CLK_MINRISE [expr $CLOCK_PERIOD*0.1]
set CLK_MAXRISE [expr $CLOCK_PERIOD*0.2]

#create the clock
create_clock \
-name clk \
-period $CLOCK_PERIOD \
-waveform {0 5} \
[get_ports clk]

#clock uncertainity
set_clock_uncertainty -setup \
$CLK_SETUP_UNCERTAINTY \
[get_clocks clk]

set_clock_uncertainty -hold \
$CLK_HOLD_UNCERTAINTY \
[get_clocks clk]

#clk transistion
set_clock_transition -rise -min \
$CLK_MINRISE \
[get_clocks clk]

set_clock_transition -rise -max \
$CLK_MAXRISE \
[get_clocks clk]

set_clock_transition -fall -min \
$CLK_MINRISE \
[get_clocks clk]

set_clock_transition -fall -max \
$CLK_MAXRISE \
[get_clocks clk]

#input transistion assumption
#basically i want to assume instruction ememory outpus have a 2ns slew


set_input_transition -max 2 \
[get_ports instr_rom*]

set_input_transition -min 0.5 \
[get_ports instr_rom*]

#input delay
#instruciton arive 2ns after clcl edge
set_input_delay \
-clock clk \
-max 2 \
[get_ports instr_rom*]

set_input_delay \
-clock clk \
-min 0.5 \
[get_ports instr_rom*]

#o/p delayy
set_output_delay \
-clock clk \
-max 2 \
[get_ports instr_addr*]

set_output_delay \
-clock clk \
-min 0.5 \
[get_ports instr_addr*]

o/p load 
# Assume 5pF load
set_load 5 \
[get_ports instr_addr*]

# Ignore reset timing
set_false_path \
-from [get_ports reset]


group_path \
-name I2R \
-from [all_inputs] \
-to [all_registers]

group_path \
-name R2R \
-from [all_registers] \
-to [all_registers]

group_path \
-name R2O \
-from [all_registers] \
-to [all_outputs]

group_path \
-name I2O \
-from [all_inputs] \
-to [all_outputs]