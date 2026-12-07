#==============================================================================
# Project     : F.A.C.T. V1.0
# File Name   : run_FACT_FSM.do
# Description : FACT_FSM ModelSim Simulation Script
# Developer   : Developer A
# Version     : V1.0
# Date        : 2026.12.07
#==============================================================================

transcript on

#------------------------------------------------------------------------------
# 01. Create Work Library
#------------------------------------------------------------------------------

if {![file exists work]} {
    vlib work
}

vmap work work

#------------------------------------------------------------------------------
# 02. Compile RTL
#------------------------------------------------------------------------------

vlog -work work ../../rtl/system/FACT_FSM.v

#------------------------------------------------------------------------------
# 03. Compile Testbench
#------------------------------------------------------------------------------

vlog -work work TB_FACT_FSM.v

#------------------------------------------------------------------------------
# 04. Load Simulation
#------------------------------------------------------------------------------

vsim -onfinish stop -voptargs=+acc work.TB_FACT_FSM

#------------------------------------------------------------------------------
# 05. Waveform Configuration
#------------------------------------------------------------------------------

add wave -divider "01. Clock and Reset"

add wave sim:/TB_FACT_FSM/CLK
add wave sim:/TB_FACT_FSM/RESETN

add wave -divider "02. Command Inputs"

add wave sim:/TB_FACT_FSM/cmd_start
add wave sim:/TB_FACT_FSM/cmd_stop
add wave sim:/TB_FACT_FSM/cmd_reset
add wave sim:/TB_FACT_FSM/cmd_product
add wave sim:/TB_FACT_FSM/cmd_error

add wave -divider "03. ALU Status"

add wave sim:/TB_FACT_FSM/target_valid
add wave sim:/TB_FACT_FSM/target_reached
add wave sim:/TB_FACT_FSM/next_reached

add wave -divider "04. FSM State"

add wave -radix unsigned sim:/TB_FACT_FSM/system_state
add wave -radix unsigned sim:/TB_FACT_FSM/DUT/next_state

add wave -divider "05. Control Outputs"

add wave sim:/TB_FACT_FSM/motor_enable
add wave sim:/TB_FACT_FSM/count_update_en
add wave sim:/TB_FACT_FSM/config_en

add wave -divider "06. Event Pulses"

add wave sim:/TB_FACT_FSM/done_pulse
add wave sim:/TB_FACT_FSM/error_pulse

add wave -divider "07. Test Result"

add wave -radix decimal sim:/TB_FACT_FSM/model_count
add wave -radix decimal sim:/TB_FACT_FSM/total_count
add wave -radix decimal sim:/TB_FACT_FSM/pass_count
add wave -radix decimal sim:/TB_FACT_FSM/fail_count

#------------------------------------------------------------------------------
# 06. Run Simulation
#------------------------------------------------------------------------------

run -all

wave zoom full

#==============================================================================
# End of File
#==============================================================================
