# ==========================================================
# Project     : F.A.C.T.
# Description : FACT_PIEZO_CTRL ModelSim Simulation Script
# File Name   : run_FACT_PIEZO_CTRL.do
# Version     : V1.0
# Date        : 2026.12.07
# Author      : Developer B
# Board       : HBE-Combo III
# Tool        : ModelSim
# Status      : DRAFT
#
# Function
# ----------------------------------------------------------
# 1. Create ModelSim work library
# 2. Compile FACT_PIEZO_CTRL RTL
# 3. Compile FACT_PIEZO_CTRL Testbench
# 4. Load simulation
# 5. Configure waveform signals
# 6. Run self-checking testbench
# 7. Save simulation transcript
#
# Reference
# ----------------------------------------------------------
# FACT_09_RTL_Interface_Definition.md
# FACT_10_RTL_Design_Standard.md
# FACT_11_RTL_Verification_Plan.md
# FACT_PIEZO_CTRL.v
# TB_FACT_PIEZO_CTRL.v
#
# Revision History
# ----------------------------------------------------------
# V1.0 : Initial ModelSim simulation script
# ==========================================================


# ==========================================================
# 1. ERROR HANDLING
# ==========================================================

onerror {abort}


# ==========================================================
# 2. CLOSE PREVIOUS SIMULATION
# ==========================================================

catch {quit -sim}


# ==========================================================
# 3. PATH DEFINITION
# ==========================================================

set SCRIPT_DIR [file dirname [file normalize [info script]]]

set PROJECT_ROOT [file normalize \
    [file join $SCRIPT_DIR ../..]]

set RTL_DIR [file join \
    $PROJECT_ROOT rtl peripheral]

set SIM_DIR [file join \
    $PROJECT_ROOT simulation peripheral]

set RESULT_DIR [file join \
    $PROJECT_ROOT test_results developer_b]

set WORK_DIR [file join \
    $SIM_DIR work_piezo]

set RTL_FILE [file join \
    $RTL_DIR FACT_PIEZO_CTRL.v]

set TB_FILE [file join \
    $SIM_DIR TB_FACT_PIEZO_CTRL.v]


# ==========================================================
# 4. CHECK SOURCE FILES
# ==========================================================

if {![file exists $RTL_FILE]} {

    error "RTL file not found: $RTL_FILE"

}

if {![file exists $TB_FILE]} {

    error "Testbench file not found: $TB_FILE"

}


# ==========================================================
# 5. CREATE RESULT DIRECTORY
# ==========================================================

file mkdir $RESULT_DIR


# ==========================================================
# 6. TRANSCRIPT CONFIGURATION
# ==========================================================

transcript file [file join \
    $RESULT_DIR FACT_PIEZO_CTRL_ModelSim.log]

transcript on


# ==========================================================
# 7. DISPLAY PROJECT INFORMATION
# ==========================================================

puts ""
puts "=========================================="
puts " F.A.C.T. V1.0"
puts " FACT_PIEZO_CTRL SIMULATION"
puts " Developer B"
puts "=========================================="

puts "Project Root : $PROJECT_ROOT"
puts "RTL File     : $RTL_FILE"
puts "TB File      : $TB_FILE"
puts "Result Dir   : $RESULT_DIR"

puts "=========================================="
puts ""


# ==========================================================
# 8. CREATE WORK LIBRARY
# ==========================================================

if {![file exists $WORK_DIR]} {

    vlib $WORK_DIR

}

vmap work $WORK_DIR


# ==========================================================
# 9. COMPILE RTL SOURCE
# ==========================================================

puts ""
puts "Compiling FACT_PIEZO_CTRL.v"
puts ""

vlog -work work $RTL_FILE


# ==========================================================
# 10. COMPILE TESTBENCH
# ==========================================================

puts ""
puts "Compiling TB_FACT_PIEZO_CTRL.v"
puts ""

vlog -work work $TB_FILE


# ==========================================================
# 11. LOAD SIMULATION
# ==========================================================

puts ""
puts "Loading TB_FACT_PIEZO_CTRL"
puts ""

vsim -t 1ps \
    -voptargs=+acc \
    work.TB_FACT_PIEZO_CTRL


# ==========================================================
# 12. FINISH BEHAVIOR
# ==========================================================

onfinish stop


# ==========================================================
# 13. WAVEFORM INITIALIZATION
# ==========================================================

view wave

catch {delete wave *}


# ==========================================================
# 14. SYSTEM SIGNAL
# ==========================================================

add wave -divider "SYSTEM CLOCK AND RESET"

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/CLK

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/RESETN

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/cmd_reset


# ==========================================================
# 15. EVENT INPUT SIGNAL
# ==========================================================

add wave -divider "EVENT INPUT"

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/done_pulse

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/error_pulse

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/piezo_tick_en


# ==========================================================
# 16. EVENT EDGE DETECTION
# ==========================================================

add wave -divider "EVENT EDGE DETECTION"

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/done_pulse_d

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/error_pulse_d

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/done_event

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/error_event

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/error_active


# ==========================================================
# 17. INTERNAL FSM
# ==========================================================

add wave -divider "PIEZO SOUND FSM"

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/sound_state


# ==========================================================
# 18. INTERNAL COUNTER
# ==========================================================

add wave -divider "PIEZO TIMING COUNTER"

add wave -radix unsigned \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/tone_cnt

add wave -radix unsigned \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/duration_cnt

add wave -radix unsigned \
    sim:/TB_FACT_PIEZO_CTRL/u_dut/repeat_cnt


# ==========================================================
# 19. PIEZO OUTPUT
# ==========================================================

add wave -divider "PIEZO OUTPUT"

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/PIEZO

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/invalid_piezo


# ==========================================================
# 20. TEST RESULT
# ==========================================================

add wave -divider "TEST RESULT"

add wave -radix unsigned \
    sim:/TB_FACT_PIEZO_CTRL/test_count

add wave -radix unsigned \
    sim:/TB_FACT_PIEZO_CTRL/pass_count

add wave -radix unsigned \
    sim:/TB_FACT_PIEZO_CTRL/fail_count

add wave -radix binary \
    sim:/TB_FACT_PIEZO_CTRL/test_ok


# ==========================================================
# 21. WAVEFORM DISPLAY CONFIGURATION
# ==========================================================

configure wave -namecolwidth 280

configure wave -valuecolwidth 100

configure wave -timelineunits us

configure wave -signalnamewidth 1


# ==========================================================
# 22. RUN SIMULATION
# ==========================================================

puts ""
puts "=========================================="
puts " START FACT_PIEZO_CTRL SIMULATION"
puts "=========================================="
puts ""

run -all


# ==========================================================
# 23. FINAL WAVEFORM DISPLAY
# ==========================================================

wave zoom full


# ==========================================================
# 24. FINAL MESSAGE
# ==========================================================

puts ""
puts "=========================================="
puts " FACT_PIEZO_CTRL SIMULATION FINISHED"
puts "=========================================="

puts "Check FINAL RESULT in Transcript."

puts "Transcript Log:"
puts [file join \
    $RESULT_DIR FACT_PIEZO_CTRL_ModelSim.log]

puts "=========================================="
puts ""
