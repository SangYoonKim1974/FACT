# =========================================================
# Project     : F.A.C.T.
# Module ID   : B-03
# File Name   : run_FACT_SEG_CTRL.do
# Version     : V1.0
# Date        : 2026.12.08
# Developer   : Developer B
# Tool        : ModelSim ALTERA 10.1d
# Language    : Tcl / DO Script
# Status      : DRAFT
#
# Function
# ---------------------------------------------------------
# 1. Error Handling
# 2. Project Root Detection
# 3. RTL Source File Validation
# 4. TestBench File Validation
# 5. Verification Result Directory Creation
# 6. Dedicated Work Library Creation
# 7. Verilog HDL Compilation
# 8. TestBench Loading
# 9. Waveform Configuration
# 10. Automatic Simulation
# 11. Simulation Result Review
# 12. Transcript Log Generation
# =========================================================


# =========================================================
# 1. ERROR HANDLING
# =========================================================

onerror {abort}


# =========================================================
# 2. DISPLAY PROJECT INFORMATION
# =========================================================

echo "=================================================="
echo " F.A.C.T. RTL VERIFICATION"
echo " FACT_SEG_CTRL SIMULATION V1.0"
echo " Module ID : B-03"
echo " Developer B"
echo "=================================================="


# =========================================================
# 3. CLOSE PREVIOUS SIMULATION
# =========================================================

catch {quit -sim}


# =========================================================
# 4. PROJECT ROOT DETECTION
# =========================================================
#
# Search upward from current working directory.
#
# Required files:
#
# rtl/peripheral/FACT_SEG_CTRL.v
# simulation/peripheral/TB_FACT_SEG_CTRL.v
#
# =========================================================

set START_DIR [file normalize [pwd]]

set SEARCH_DIR $START_DIR

set PROJECT_ROOT ""

echo ""
echo "--------------------------------------------------"
echo " PROJECT ROOT DETECTION"
echo "--------------------------------------------------"

echo "Start Directory : $START_DIR"


while {1} {

    set CHECK_RTL \
        [file join $SEARCH_DIR rtl peripheral FACT_SEG_CTRL.v]

    set CHECK_TB \
        [file join $SEARCH_DIR simulation peripheral TB_FACT_SEG_CTRL.v]


    if {[file exists $CHECK_RTL] &&
        [file exists $CHECK_TB]} {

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

    echo ""
    echo "=================================================="
    echo " [ERROR] F.A.C.T. PROJECT ROOT NOT FOUND"
    echo "=================================================="
    echo "Required files:"
    echo " rtl/peripheral/FACT_SEG_CTRL.v"
    echo " simulation/peripheral/TB_FACT_SEG_CTRL.v"
    echo ""
    echo "Change directory to the FACT project root."
    echo "Example:"
    echo " cd C:/Users/user/STM32F411_Projects/FACT"
    echo "=================================================="

    error "FACT project root detection failed"

}


echo "Project Root    : $PROJECT_ROOT"


# =========================================================
# 5. DIRECTORY AND FILE DEFINITION
# =========================================================

set RTL_DIR \
    [file join $PROJECT_ROOT rtl peripheral]

set TB_DIR \
    [file join $PROJECT_ROOT simulation peripheral]

set SCRIPT_DIR $TB_DIR

set WORK_DIR \
    [file join $SCRIPT_DIR work_seg_ctrl]


set RTL_FILE \
    [file join $RTL_DIR FACT_SEG_CTRL.v]

set TB_FILE \
    [file join $TB_DIR TB_FACT_SEG_CTRL.v]


set RESULT_ROOT \
    [file join $PROJECT_ROOT test_results developer_b FACT_SEG_CTRL]

set RESULT_SIM_DIR \
    [file join $RESULT_ROOT simulation]

set RESULT_HW_DIR \
    [file join $RESULT_ROOT hardware]


set LOG_FILE \
    [file join $RESULT_SIM_DIR FACT_SEG_CTRL_ModelSim.log]

set WLF_FILE \
    [file join $RESULT_SIM_DIR FACT_SEG_CTRL.wlf]


# =========================================================
# 6. VERIFICATION RESULT DIRECTORY CREATION
# =========================================================

file mkdir $RESULT_SIM_DIR

file mkdir $RESULT_HW_DIR


# =========================================================
# 7. TRANSCRIPT LOG CONFIGURATION
# =========================================================
#
# Previous log with the same name may be replaced.
# =========================================================

transcript off

transcript file $LOG_FILE

transcript on


echo ""
echo "=================================================="
echo " FACT_SEG_CTRL VERIFICATION SESSION"
echo "=================================================="

echo "Project Root : $PROJECT_ROOT"
echo "RTL File     : $RTL_FILE"
echo "TB File      : $TB_FILE"
echo "Work Library : $WORK_DIR"
echo "Result Dir   : $RESULT_SIM_DIR"
echo "Log File     : $LOG_FILE"
echo "Wave File    : $WLF_FILE"

echo "=================================================="


# =========================================================
# 8. SOURCE FILE VALIDATION
# =========================================================

echo ""
echo "--------------------------------------------------"
echo " SOURCE FILE VALIDATION"
echo "--------------------------------------------------"


if {![file exists $RTL_FILE]} {

    echo "[ERROR] RTL source file not found."

    echo $RTL_FILE

    error "FACT_SEG_CTRL RTL file missing"

}


if {![file exists $TB_FILE]} {

    echo "[ERROR] TestBench file not found."

    echo $TB_FILE

    error "TB_FACT_SEG_CTRL file missing"

}


echo "[PASS] RTL source file exists."

echo "[PASS] TestBench file exists."


# =========================================================
# 9. WORK LIBRARY CREATION
# =========================================================
#
# Use a dedicated library.
#
# Do not delete existing work directories.
# =========================================================

echo ""
echo "--------------------------------------------------"
echo " WORK LIBRARY CREATION"
echo "--------------------------------------------------"


cd $SCRIPT_DIR


if {![file exists $WORK_DIR]} {

    vlib $WORK_DIR

    echo "[PASS] New work library created."

} else {

    echo "[INFO] Existing work library will be reused."

}


vmap work_seg_ctrl $WORK_DIR


echo "[PASS] Work library mapped."

echo "Library Name : work_seg_ctrl"

echo "Library Path : $WORK_DIR"


# =========================================================
# 10. VERILOG HDL COMPILATION
# =========================================================

echo ""
echo "--------------------------------------------------"
echo " RTL COMPILATION"
echo "--------------------------------------------------"


vlog -work work_seg_ctrl $RTL_FILE


echo "[PASS] FACT_SEG_CTRL.v compilation completed."


echo ""
echo "--------------------------------------------------"
echo " TESTBENCH COMPILATION"
echo "--------------------------------------------------"


vlog -work work_seg_ctrl $TB_FILE


echo "[PASS] TB_FACT_SEG_CTRL.v compilation completed."


# =========================================================
# 11. LOAD TESTBENCH
# =========================================================

echo ""
echo "--------------------------------------------------"
echo " LOAD TESTBENCH"
echo "--------------------------------------------------"


vsim -t 1ps \
     -voptargs=+acc \
     -wlf $WLF_FILE \
     work_seg_ctrl.TB_FACT_SEG_CTRL


echo "[PASS] TestBench loaded."


# =========================================================
# 12. WAVEFORM INITIALIZATION
# =========================================================

view wave

view structure

view signals

view transcript


catch {delete wave *}


# =========================================================
# 13. WAVEFORM CONFIGURATION
# =========================================================

echo ""
echo "--------------------------------------------------"
echo " WAVEFORM CONFIGURATION"
echo "--------------------------------------------------"


# ---------------------------------------------------------
# 13.1 SYSTEM SIGNAL
# ---------------------------------------------------------

add wave -divider "01. SYSTEM SIGNAL"

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/CLK

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/RESETN

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/cmd_reset


# ---------------------------------------------------------
# 13.2 DISPLAY CONTROL
# ---------------------------------------------------------

add wave -divider "02. DISPLAY CONTROL"

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/display_en

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/scan_tick_en

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/count_data


# ---------------------------------------------------------
# 13.3 BINARY TO BCD CONVERSION
# ---------------------------------------------------------

add wave -divider "03. BINARY TO BCD"

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/DUT/count_data

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/DUT/count_bcd

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/DUT/display_bcd

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/DUT/selected_bcd


# ---------------------------------------------------------
# 13.4 DYNAMIC SCAN CONTROL
# ---------------------------------------------------------

add wave -divider "04. DYNAMIC SCAN CONTROL"

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/DUT/scan_index

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/DUT/blank_count

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/DUT/display_en_d


# ---------------------------------------------------------
# 13.5 SEGMENT DECODER
# ---------------------------------------------------------

add wave -divider "05. SEGMENT DECODER"

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/DUT/seg_decoded

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/DUT/seg_pattern

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/DUT/digit_decoded


# ---------------------------------------------------------
# 13.6 INTERNAL OUTPUT
# ---------------------------------------------------------

add wave -divider "06. INTERNAL OUTPUT"

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/DUT/seg_internal

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/DUT/digit_internal


# ---------------------------------------------------------
# 13.7 ACTIVE-LOW OUTPUT
# ---------------------------------------------------------

add wave -divider "07. ACTIVE-LOW OUTPUT"

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/SEG

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/DIGIT


# ---------------------------------------------------------
# 13.8 ACTIVE-HIGH OUTPUT
# ---------------------------------------------------------

add wave -divider "08. ACTIVE-HIGH OUTPUT"

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/SEG_AH

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/DIGIT_AH


# ---------------------------------------------------------
# 13.9 LEADING ZERO DISPLAY
# ---------------------------------------------------------

add wave -divider "09. LEADING ZERO DISPLAY"

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/SEG_LZ

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/DIGIT_LZ


# ---------------------------------------------------------
# 13.10 TEST CONTROL
# ---------------------------------------------------------

add wave -divider "10. TEST CONTROL"

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/current_test_id

add wave -radix ascii \
    sim:/TB_FACT_SEG_CTRL/current_test_name

add wave -radix hexadecimal \
    sim:/TB_FACT_SEG_CTRL/expected_bcd

add wave -radix binary \
    sim:/TB_FACT_SEG_CTRL/test_done


# ---------------------------------------------------------
# 13.11 TEST RESULT
# ---------------------------------------------------------

add wave -divider "11. TEST RESULT"

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/test_count

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/pass_count

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/fail_count

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/check_count

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/check_pass_count

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/check_fail_count

add wave -radix unsigned \
    sim:/TB_FACT_SEG_CTRL/monitor_error_count


# =========================================================
# 14. WAVEFORM DISPLAY OPTION
# =========================================================

configure wave -namecolwidth 280

configure wave -valuecolwidth 120

configure wave -justifyvalue left

configure wave -signalnamewidth 1

configure wave -timelineunits ns

configure wave -rowmargin 4


echo "[PASS] Waveform configuration completed."


# =========================================================
# 15. AUTOMATIC SIMULATION
# =========================================================

echo ""
echo "=================================================="
echo " START FACT_SEG_CTRL SIMULATION"
echo "=================================================="


# Keep ModelSim open after Verilog $finish.

onfinish stop


run -all


# =========================================================
# 16. WAVEFORM RESULT DISPLAY
# =========================================================

wave zoom full

update


# =========================================================
# 17. READ FINAL TEST RESULT
# =========================================================

set PLANNED_TESTS 35

set EXECUTED_TESTS \
    [examine -radix decimal sim:/TB_FACT_SEG_CTRL/test_count]

set PASS_TESTS \
    [examine -radix decimal sim:/TB_FACT_SEG_CTRL/pass_count]

set FAIL_TESTS \
    [examine -radix decimal sim:/TB_FACT_SEG_CTRL/fail_count]

set TOTAL_CHECKS \
    [examine -radix decimal sim:/TB_FACT_SEG_CTRL/check_count]

set PASS_CHECKS \
    [examine -radix decimal sim:/TB_FACT_SEG_CTRL/check_pass_count]

set FAIL_CHECKS \
    [examine -radix decimal sim:/TB_FACT_SEG_CTRL/check_fail_count]

set MONITOR_ERRORS \
    [examine -radix decimal sim:/TB_FACT_SEG_CTRL/monitor_error_count]

set TEST_DONE \
    [examine -radix binary sim:/TB_FACT_SEG_CTRL/test_done]


# =========================================================
# 18. FINAL SIMULATION RESULT
# =========================================================

echo ""
echo "=================================================="
echo " FACT_SEG_CTRL DO SCRIPT FINAL RESULT"
echo "=================================================="

echo "Planned Test Cases : $PLANNED_TESTS"

echo "Executed Tests     : $EXECUTED_TESTS"

echo "PASS               : $PASS_TESTS"

echo "FAIL               : $FAIL_TESTS"

echo "Total Checks       : $TOTAL_CHECKS"

echo "Check PASS         : $PASS_CHECKS"

echo "Check FAIL         : $FAIL_CHECKS"

echo "Monitor Errors     : $MONITOR_ERRORS"

echo "Test Done          : $TEST_DONE"

echo "--------------------------------------------------"


if {$EXECUTED_TESTS == $PLANNED_TESTS &&
    $PASS_TESTS == $PLANNED_TESTS &&
    $FAIL_TESTS == 0 &&
    $FAIL_CHECKS == 0 &&
    $MONITOR_ERRORS == 0 &&
    $TEST_DONE eq "1"} {

    echo "FINAL RESULT       : ALL TESTS PASSED"

} else {

    echo "FINAL RESULT       : TEST FAILED"

}


echo "=================================================="

echo ""

echo "Verification Result Directory:"

echo $RESULT_SIM_DIR

echo ""

echo "Transcript Log:"

echo $LOG_FILE

echo ""

echo "Waveform Database:"

echo $WLF_FILE

echo ""

echo "ModelSim session remains open for waveform review."

echo "=================================================="


# =========================================================
# 19. FLUSH TRANSCRIPT LOG
# =========================================================

transcript off

transcript on


# =========================================================
# End of File
# run_FACT_SEG_CTRL.do
# Version : V1.0
# =========================================================
