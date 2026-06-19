###############################################################################

# Variables

###############################################################################

set DESIGN TOP_Pipe_Stage_HZ

set DATE [clock format [clock seconds] -format "%b%d-%T"]

set _OUTPUTS_PATH output_files
set _REPORTS_PATH report_files
set *LOG_PATH logs*${DATE}

###############################################################################

# Search Paths

###############################################################################

set_db / .init_lib_search_path {./lib}

set_db / .script_search_path {. ./scripts}

set_db / .init_hdl_search_path {. ./rtl}

###############################################################################

# Libraries

###############################################################################

set_db / .library {
./lib/slow.lib
./lib/fast.lib
}

read_libs 
-max_libs {./lib/slow.lib} 
-min_libs {./lib/fast.lib}

###############################################################################

# Read RTL

###############################################################################

read_hdl ./rtl/*.sv

###############################################################################

# Elaborate

###############################################################################

elaborate $DESIGN

check_design -unresolved

###############################################################################

# Read Constraints

###############################################################################

read_sdc ./constraints/riscv.sdc

check_timing_intent

###############################################################################

# Create Output Directories

###############################################################################

if {![file exists $_OUTPUTS_PATH]} {
file mkdir $_OUTPUTS_PATH
}

if {![file exists $_REPORTS_PATH]} {
file mkdir $_REPORTS_PATH
}

###############################################################################

# Generic Synthesis

###############################################################################

set_db / .syn_generic_effort medium

syn_generic

###############################################################################

# Technology Mapping

###############################################################################

set_db / .syn_map_effort high

syn_map

###############################################################################

# Optimization

###############################################################################

set_db / .syn_opt_effort high

syn_opt

###############################################################################

# Reports

###############################################################################

check_design -unresolved \

> $_REPORTS_PATH/check_design.rpt

report_hierarchy \

> $_REPORTS_PATH/hierarchy.rpt

report_summary \

> $_REPORTS_PATH/summary.rpt

report_area \

> $_REPORTS_PATH/area.rpt

report_gates \

> $_REPORTS_PATH/gates.rpt

report_power \

> $_REPORTS_PATH/power.rpt

report_qor \

> $_REPORTS_PATH/qor.rpt

report_timing \

> $_REPORTS_PATH/timing.rpt

report_timing -max_paths 100 \

> $_REPORTS_PATH/top100_timing.rpt

report_dp \

> $_REPORTS_PATH/datapath.rpt

report_clocks \

> $_REPORTS_PATH/clocks.rpt

report_constraints \

> $_REPORTS_PATH/constraints.rpt

report_sequential \

> $_REPORTS_PATH/sequential.rpt

report_messages \

> $_REPORTS_PATH/messages.rpt

time_info \

> $_REPORTS_PATH/runtime.rpt

###############################################################################

# Write Outputs

###############################################################################

write_hdl \

> $_OUTPUTS_PATH/${DESIGN}_netlist.v

write_sdc \

> $_OUTPUTS_PATH/${DESIGN}.sdc

write_sdf 
-version 2.1 
-recrem split 
-setuphold merge_when_paired 
-edges check_edge \

> $_OUTPUTS_PATH/${DESIGN}.sdf

###############################################################################

# Generate LEC Script

###############################################################################

write_do_lec 
-revised_design ${_OUTPUTS_PATH}/${DESIGN}_netlist.v 
-logfile ${_LOG_PATH}/rtl2netlist.lec.log \

> ${_OUTPUTS_PATH}/rtl2netlist.lec.do

###############################################################################

# Finish

###############################################################################

time_info FINAL

puts "=================================="
puts "Synthesis Finished Successfully"
puts "=================================="
