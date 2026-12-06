# ==========================================================
# Project     : F.A.C.T.
# File Name   : run_FACT_STEP_MOTOR.do
# Version     : V1.0
# Date        : 2026.12.06
# Developer   : Developer B
# Board       : HBE-Combo III
# Simulator   : ModelSim
# RTL         : FACT_STEP_MOTOR.v
# TestBench   : TB_FACT_STEP_MOTOR.v
# Status      : DRAFT
#
# Function
# ----------------------------------------------------------
# 1. Automatic project root detection
# 2. RTL source file validation
# 3. Testbench source file validation
# 4. Simulation library creation
# 5. RTL compilation
# 6. Testbench compilation
# 7. Simulation initialization
# 8. Waveform configuration
# 9. Automatic simulation execution
# 10. PASS / FAIL result checking
#
# Revision History
# ----------------------------------------------------------
# V1.0 : Initial simulation automation script
# ==========================================================


# ==========================================================
# 1. DISPLAY SIMULATION HEADER
# ==========================================================

puts ""
puts "=================================================="
puts " F.A.C.T. FPGA DEVELOPMENT PROJECT"
puts " FACT_STEP_MOTOR SIMULATION"
puts " Version : V1.0"
puts " Developer : B"
puts "=================================================="
puts ""


# ==========================================================
# 2. PROJECT ROOT DETECTION
# ==========================================================

set PROJECT_ROOT [file normalize [pwd]]

set ROOT_FOUND 0

while {1} {

    if {
        [file isdirectory [file join $PROJECT_ROOT rtl]] &&
        [file isdirectory [file join $PROJECT_ROOT simulation]]
    } {

        set ROOT_FOUND 1

        break

    }

    set PARENT_DIR [file dirname $PROJECT_ROOT]

    if {$PARENT_DIR eq $PROJECT_ROOT} {

        break

    }

    set PROJECT_ROOT $PARENT_DIR

}

if {$ROOT_FOUND == 0} {

    puts ""
    puts "\[ERROR\] FACT project root not found."
    puts "Please start ModelSim from the FACT directory."
    puts ""

    return

}

puts "\[OK\] Project root detected"
puts "PROJECT_ROOT : $PROJECT_ROOT"


# ==========================================================
# 3. SOURCE FILE PATH
# ==========================================================

set RTL_FILE [file join \
    $PROJECT_ROOT rtl peripheral FACT_STEP_MOTOR.v]

set TB_FILE [file join \
    $PROJECT_ROOT simulation peripheral TB_FACT_STEP_MOTOR.v]

puts ""
puts "--------------------------------------------------"
puts " SOURCE FILE INFORMATION"
puts "--------------------------------------------------"

puts "RTL FILE : $RTL_FILE"
puts "TB FILE  : $TB_FILE"


# ==========================================================
# 4. SOURCE FILE VALIDATION
# ==========================================================

if {![file exists $RTL_FILE]} {

    puts "\[ERROR\] RTL source file not found."

    return

}

puts "\[OK\] RTL source file found"

if {![file exists $TB_FILE]} {

    puts "\[ERROR\] Testbench source file not found."

    return

}

puts "\[OK\] Testbench source file found"


# ==========================================================
# 5. SIMULATION WORKING DIRECTORY
# ==========================================================

set SIM_DIR [file join \
    $PROJECT_ROOT simulation peripheral]

cd $SIM_DIR

puts ""
puts "\[OK\] Simulation directory selected"
puts "SIM_DIR : $SIM_DIR"


# ==========================================================
# 6. CLOSE PREVIOUS SIMULATION
# ==========================================================

catch {quit -sim}


# ==========================================================
# 7. CREATE SIMULATION LIBRARY
# ==========================================================

puts ""
puts "--------------------------------------------------"
puts " CREATE SIMULATION LIBRARY"
puts "--------------------------------------------------"

set WORK_DIR [file join $SIM_DIR work]

if {![file isdirectory $WORK_DIR]} {

    if {[catch {vlib $WORK_DIR} ERROR_MSG]} {

        puts "\[ERROR\] Library creation failed."
        puts $ERROR_MSG

        return

    }

}

if {[catch {vmap work $WORK_DIR} ERROR_MSG]} {

    puts "\[ERROR\] Library mapping failed."
    puts $ERROR_MSG

    return

}

puts "\[OK\] Simulation library ready"


# ==========================================================
# 8. RTL COMPILATION
# ==========================================================

puts ""
puts "--------------------------------------------------"
puts " COMPILE FACT_STEP_MOTOR.v"
puts "--------------------------------------------------"

if {[catch {

    vlog -work work $RTL_FILE

} ERROR_MSG]} {

    puts ""
    puts "\[ERROR\] RTL compilation failed."
    puts $ERROR_MSG

    return

}

puts "\[OK\] RTL compilation completed"


# ==========================================================
# 9. TESTBENCH COMPILATION
# ==========================================================

puts ""
puts "--------------------------------------------------"
puts " COMPILE TB_FACT_STEP_MOTOR.v"
puts "--------------------------------------------------"

if {[catch {

    vlog -work work $TB_FILE

} ERROR_MSG]} {

    puts ""
    puts "\[ERROR\] Testbench compilation failed."
    puts $ERROR_MSG

    return

}

puts "\[OK\] Testbench compilation completed"


# ==========================================================
# 10. LOAD SIMULATION
# ==========================================================

puts ""
puts "--------------------------------------------------"
puts " LOAD SIMULATION"
puts "--------------------------------------------------"

if {[catch {

    vsim -t 1ps -onfinish stop \
        -voptargs=+acc work.TB_FACT_STEP_MOTOR

} ERROR_MSG]} {

    puts ""
    puts "\[ERROR\] Simulation loading failed."
    puts $ERROR_MSG

    return

}

puts "\[OK\] Simulation loaded successfully"


# ==========================================================
# 11. OPEN SIMULATION WINDOWS
# ==========================================================

view wave
view structure
view signals

catch {delete wave *}


# ==========================================================
# 12. WAVEFORM : SYSTEM CLOCK AND RESET
# ==========================================================

add wave -divider "01. SYSTEM CLOCK AND RESET"

add wave -color Yellow \
    sim:/TB_FACT_STEP_MOTOR/CLK

add wave -color Red \
    sim:/TB_FACT_STEP_MOTOR/RESETN


# ==========================================================
# 13. WAVEFORM : MOTOR CONTROL INPUT
# ==========================================================

add wave -divider "02. MOTOR CONTROL INPUT"

add wave -color Green \
    sim:/TB_FACT_STEP_MOTOR/motor_enable

add wave -color Cyan \
    sim:/TB_FACT_STEP_MOTOR/motor_step_en

add wave -color Orange \
    sim:/TB_FACT_STEP_MOTOR/motor_dir


# ==========================================================
# 14. WAVEFORM : MOTOR INTERNAL SIGNAL
# ==========================================================

add wave -divider "03. MOTOR INTERNAL SIGNAL"

add wave -radix unsigned \
    sim:/TB_FACT_STEP_MOTOR/DUT/step_index

add wave -radix unsigned \
    sim:/TB_FACT_STEP_MOTOR/DUT/next_step_index

add wave \
    sim:/TB_FACT_STEP_MOTOR/DUT/motor_active


# ==========================================================
# 15. WAVEFORM : MOTOR OUTPUT
# ==========================================================

add wave -divider "04. MOTOR OUTPUT"

add wave -radix binary -color Green \
    sim:/TB_FACT_STEP_MOTOR/MOTOR_DATA

add wave -radix hexadecimal \
    sim:/TB_FACT_STEP_MOTOR/MOTOR_DATA


# ==========================================================
# 16. WAVEFORM : TESTBENCH RESULT
# ==========================================================

add wave -divider "05. TESTBENCH RESULT"

add wave -radix decimal \
    sim:/TB_FACT_STEP_MOTOR/total_count

add wave -radix decimal -color Green \
    sim:/TB_FACT_STEP_MOTOR/pass_count

add wave -radix decimal -color Red \
    sim:/TB_FACT_STEP_MOTOR/fail_count

add wave -radix decimal \
    sim:/TB_FACT_STEP_MOTOR/test_errors


# ==========================================================
# 17. WAVEFORM DISPLAY CONFIGURATION
# ==========================================================

configure wave -namecolwidth 300
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -timelineunits ns

update


# ==========================================================
# 18. RUN SIMULATION
# ==========================================================

puts ""
puts "=================================================="
puts " START FACT_STEP_MOTOR VERIFICATION"
puts "=================================================="
puts ""

if {[catch {

    run -all

} ERROR_MSG]} {

    puts ""
    puts "\[ERROR\] Simulation execution failed."
    puts $ERROR_MSG

    return

}


# ==========================================================
# 19. WAVEFORM ZOOM
# ==========================================================

wave zoom full

update


# ==========================================================
# 20. READ TESTBENCH RESULT
# ==========================================================

set EXPECTED_TESTS 16

if {[catch {

    set TOTAL_COUNT [examine -radix decimal \
        sim:/TB_FACT_STEP_MOTOR/total_count]

    set PASS_COUNT [examine -radix decimal \
        sim:/TB_FACT_STEP_MOTOR/pass_count]

    set FAIL_COUNT [examine -radix decimal \
        sim:/TB_FACT_STEP_MOTOR/fail_count]

} ERROR_MSG]} {

    puts ""
    puts "\[ERROR\] Unable to read testbench results."
    puts $ERROR_MSG

    return

}


# ==========================================================
# 21. DISPLAY FINAL RESULT
# ==========================================================

puts ""
puts "=================================================="
puts " F.A.C.T. SIMULATION RESULT"
puts " Module : FACT_STEP_MOTOR"
puts "=================================================="

puts "Expected Tests : $EXPECTED_TESTS"
puts "Total Tests    : $TOTAL_COUNT"
puts "PASS Count     : $PASS_COUNT"
puts "FAIL Count     : $FAIL_COUNT"

if {
    ($TOTAL_COUNT == $EXPECTED_TESTS) &&
    ($PASS_COUNT == $EXPECTED_TESTS) &&
    ($FAIL_COUNT == 0)
} {

    puts "FINAL RESULT   : PASS"

} else {

    puts "FINAL RESULT   : FAIL"

}

puts "=================================================="
puts ""

puts "Simulation completed."
puts "Please review the waveform and transcript."
puts ""


# ==========================================================
# END OF FILE
# ==========================================================
