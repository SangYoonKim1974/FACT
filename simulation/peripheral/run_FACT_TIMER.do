# ==========================================================
# Project     : F.A.C.T.
# File Name   : run_FACT_TIMER.do
# Version     : V1.0
# Date        : 2026.12.06
# Developer   : Developer B
# Board       : HBE-Combo III
# Tool        : ModelSim
# Language    : Tcl
# DUT         : FACT_TIMER
# TestBench   : TB_FACT_TIMER
# Status      : DRAFT
#
# Function
# ----------------------------------------------------------
# 1. Detect script directory
# 2. Detect FACT project root
# 3. Check RTL and testbench files
# 4. Create ModelSim work library
# 5. Compile RTL source
# 6. Compile testbench source
# 7. Load simulation
# 8. Configure waveform
# 9. Execute all test cases
# 10. Display simulation results
#
# Revision History
# ----------------------------------------------------------
# V1.0 : Initial simulation automation script
# ==========================================================


# ==========================================================
# 1. ERROR HANDLING
# ==========================================================

onerror {abort}


# ==========================================================
# 2. DISPLAY HEADER
# ==========================================================

puts ""
puts "=================================================="
puts " F.A.C.T. FACT_TIMER SIMULATION"
puts " Version   : V1.0"
puts " Developer : B"
puts " Tool      : ModelSim"
puts "=================================================="
puts ""


# ==========================================================
# 3. PROJECT PATH CONFIGURATION
# ==========================================================

set SEARCH_DIR [file normalize [pwd]]

set PROJECT_ROOT ""

while {1} {

    set CHECK_RTL [file join \
        $SEARCH_DIR rtl peripheral FACT_TIMER.v]

    set CHECK_TB [file join \
        $SEARCH_DIR simulation peripheral TB_FACT_TIMER.v]

    if {[file isfile $CHECK_RTL] &&
        [file isfile $CHECK_TB]} {

        set PROJECT_ROOT $SEARCH_DIR

        break
    }

    set PARENT_DIR [file dirname $SEARCH_DIR]

    if {$PARENT_DIR eq $SEARCH_DIR} {
        break
    }

    set SEARCH_DIR $PARENT_DIR
}

if {$PROJECT_ROOT eq ""} {

    error "FACT project root not found. Check current directory."

}

set RTL_DIR [file join \
    $PROJECT_ROOT rtl peripheral]

set TB_DIR [file join \
    $PROJECT_ROOT simulation peripheral]

set SCRIPT_DIR $TB_DIR

set WORK_DIR [file join \
    $SCRIPT_DIR work_timer]


# ==========================================================
# 4. SOURCE FILE CONFIGURATION
# ==========================================================

set RTL_FILE [file join \
    $RTL_DIR FACT_TIMER.v]

set TB_FILE [file join \
    $TB_DIR TB_FACT_TIMER.v]


# ==========================================================
# 5. DISPLAY PROJECT PATH
# ==========================================================

puts "--------------------------------------------------"
puts " PROJECT PATH INFORMATION"
puts "--------------------------------------------------"

puts "SCRIPT_DIR   : $SCRIPT_DIR"
puts "PROJECT_ROOT : $PROJECT_ROOT"
puts "RTL_DIR      : $RTL_DIR"
puts "TB_DIR       : $TB_DIR"
puts "WORK_DIR     : $WORK_DIR"

puts ""


# ==========================================================
# 6. SOURCE FILE CHECK
# ==========================================================

puts "--------------------------------------------------"
puts " SOURCE FILE CHECK"
puts "--------------------------------------------------"

if {![file exists $RTL_FILE]} {

    error "FACT_TIMER.v not found: $RTL_FILE"

}

puts "[format {PASS : %s} $RTL_FILE]"


if {![file exists $TB_FILE]} {

    error "TB_FACT_TIMER.v not found: $TB_FILE"

}

puts "[format {PASS : %s} $TB_FILE]"

puts ""


# ==========================================================
# 7. CLOSE PREVIOUS SIMULATION
# ==========================================================

catch {quit -sim}


# ==========================================================
# 8. CREATE WORK LIBRARY
# ==========================================================

puts "--------------------------------------------------"
puts " CREATE WORK LIBRARY"
puts "--------------------------------------------------"

if {![file isdirectory $WORK_DIR]} {

    vlib $WORK_DIR

    puts "Work library created."

} else {

    puts "Existing work library detected."

}

vmap work $WORK_DIR

puts ""


# ==========================================================
# 9. COMPILE RTL SOURCE
# ==========================================================

puts "--------------------------------------------------"
puts " COMPILE FACT_TIMER.v"
puts "--------------------------------------------------"

vlog -work work $RTL_FILE

puts "RTL compilation command completed."

puts ""


# ==========================================================
# 10. COMPILE TESTBENCH SOURCE
# ==========================================================

puts "--------------------------------------------------"
puts " COMPILE TB_FACT_TIMER.v"
puts "--------------------------------------------------"

vlog -work work $TB_FILE

puts "Testbench compilation command completed."

puts ""


# ==========================================================
# 11. LOAD SIMULATION
# ==========================================================

puts "--------------------------------------------------"
puts " LOAD TB_FACT_TIMER"
puts "--------------------------------------------------"

vsim -onfinish stop -voptargs=+acc work.TB_FACT_TIMER

puts ""


# ==========================================================
# 12. OPEN SIMULATION WINDOWS
# ==========================================================

view wave
view structure
view signals


# ==========================================================
# 13. WAVEFORM CONFIGURATION
# ==========================================================

puts "--------------------------------------------------"
puts " CONFIGURE WAVEFORM"
puts "--------------------------------------------------"

catch {delete wave *}


# ----------------------------------------------------------
# 13.1. SYSTEM CLOCK AND RESET
# ----------------------------------------------------------

add wave -divider "SYSTEM CLOCK AND RESET"

add wave -radix binary \
    sim:/TB_FACT_TIMER/CLK

add wave -radix binary \
    sim:/TB_FACT_TIMER/RESETN


# ----------------------------------------------------------
# 13.2. NORMAL TIMER OUTPUT
# ----------------------------------------------------------

add wave -divider "NORMAL TIMER OUTPUT"

add wave -radix binary \
    sim:/TB_FACT_TIMER/debounce_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/scan_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/motor_step_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/piezo_tick_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/lcd_tick_en


# ----------------------------------------------------------
# 13.3. INTERNAL TIMER COUNTER
# ----------------------------------------------------------

add wave -divider "INTERNAL TIMER COUNTER"

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/u_fact_timer/debounce_cnt

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/u_fact_timer/scan_cnt

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/u_fact_timer/motor_cnt

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/u_fact_timer/piezo_cnt

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/u_fact_timer/lcd_cnt


# ----------------------------------------------------------
# 13.4. EXPECTED OUTPUT
# ----------------------------------------------------------

add wave -divider "EXPECTED OUTPUT"

add wave -radix binary \
    sim:/TB_FACT_TIMER/expected_debounce

add wave -radix binary \
    sim:/TB_FACT_TIMER/expected_scan

add wave -radix binary \
    sim:/TB_FACT_TIMER/expected_motor

add wave -radix binary \
    sim:/TB_FACT_TIMER/expected_piezo

add wave -radix binary \
    sim:/TB_FACT_TIMER/expected_lcd


# ----------------------------------------------------------
# 13.5. INVALID CLOCK PARAMETER OUTPUT
# ----------------------------------------------------------

add wave -divider "INVALID CLOCK PARAMETER"

add wave -radix binary \
    sim:/TB_FACT_TIMER/invalid_debounce_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/invalid_scan_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/invalid_motor_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/invalid_piezo_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/invalid_lcd_en


# ----------------------------------------------------------
# 13.6. MIXED PARAMETER OUTPUT
# ----------------------------------------------------------

add wave -divider "MIXED PARAMETER OUTPUT"

add wave -radix binary \
    sim:/TB_FACT_TIMER/mixed_debounce_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/mixed_scan_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/mixed_motor_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/mixed_piezo_en

add wave -radix binary \
    sim:/TB_FACT_TIMER/mixed_lcd_en


# ----------------------------------------------------------
# 13.7. ENABLE COUNT
# ----------------------------------------------------------

add wave -divider "ENABLE COUNT"

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/cycle_count

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/debounce_count

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/scan_count

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/motor_count

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/piezo_count

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/lcd_count


# ----------------------------------------------------------
# 13.8. TEST STATUS FLAG
# ----------------------------------------------------------

add wave -divider "TEST STATUS FLAG"

add wave -radix binary \
    sim:/TB_FACT_TIMER/debounce_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/scan_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/motor_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/piezo_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/lcd_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/pulse_width_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/wrap_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/invalid_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/restart_ok

add wave -radix binary \
    sim:/TB_FACT_TIMER/repeat_ok


# ----------------------------------------------------------
# 13.9. FINAL TEST RESULT
# ----------------------------------------------------------

add wave -divider "FINAL TEST RESULT"

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/total_count

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/pass_count

add wave -radix unsigned \
    sim:/TB_FACT_TIMER/fail_count


# ==========================================================
# 14. WAVEFORM DISPLAY OPTION
# ==========================================================

configure wave -namecolwidth 280
configure wave -valuecolwidth 100
configure wave -timelineunits ms

puts ""


# ==========================================================
# 15. RUN SIMULATION
# ==========================================================

puts "=================================================="
puts " START FACT_TIMER SIMULATION"
puts "=================================================="

puts ""

run -all


# ==========================================================
# 16. WAVEFORM ZOOM
# ==========================================================

wave zoom full


# ==========================================================
# 17. CHECK FINAL TEST COUNTERS
# ==========================================================

set TOTAL [examine -radix unsigned \
    sim:/TB_FACT_TIMER/total_count]

set PASS [examine -radix unsigned \
    sim:/TB_FACT_TIMER/pass_count]

set FAIL [examine -radix unsigned \
    sim:/TB_FACT_TIMER/fail_count]

puts ""
puts "=================================================="
puts " AUTOMATED SIMULATION SUMMARY"
puts "=================================================="

puts "Total Test Cases : $TOTAL"
puts "PASS Count       : $PASS"
puts "FAIL Count       : $FAIL"

if {($TOTAL == 12) && ($PASS == 12) && ($FAIL == 0)} {

    puts "FINAL RESULT     : PASS"

} else {

    puts "FINAL RESULT     : FAIL"

    error "FACT_TIMER verification failed."

}

puts "=================================================="
puts ""


# ==========================================================
# 18. SIMULATION COMPLETE
# ==========================================================

puts "Simulation completed."
puts "Check the Transcript and Waveform windows."
puts ""


# ==========================================================
# END OF FILE
# ==========================================================
