# =========================================================
# Project     : F.A.C.T.
# Module ID   : B-01
# File Name   : run_FACT_INPUT_CTRL.do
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
# 2. Project Information
# 3. Close Previous Simulation
# 4. Project Root Detection
# 5. RTL Source Validation
# 6. TestBench Source Validation
# 7. Simulation Result Directory Creation
# 8. Transcript Log Configuration
# 9. Work Library Creation
# 10. Verilog HDL Compilation
# 11. TestBench Loading
# 12. Waveform Configuration
# 13. Automatic Simulation
# 14. Verification Result Review
# 15. Simulation Result Summary
# =========================================================


# =========================================================
# 1. ERROR HANDLING
# =========================================================

onerror {abort}

onbreak {resume}


# =========================================================
# 2. DISPLAY PROJECT INFORMATION
# =========================================================

echo ""
echo "=================================================="
echo " F.A.C.T. RTL VERIFICATION"
echo " FACT_INPUT_CTRL SIMULATION V1.0"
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
# Search upward from the current working directory.
#
# Required files:
#
# rtl/peripheral/FACT_INPUT_CTRL.v
# simulation/peripheral/TB_FACT_INPUT_CTRL.v
#
# This avoids dependency on [info script].
# =========================================================

set SEARCH_DIR [file normalize [pwd]]

set PROJECT_ROOT ""

set ROOT_FOUND 0


while {1} {

    set RTL_CHECK \
        [file join \
            $SEARCH_DIR \
            rtl \
            peripheral \
            FACT_INPUT_CTRL.v]

    set TB_CHECK \
        [file join \
            $SEARCH_DIR \
            simulation \
            peripheral \
            TB_FACT_INPUT_CTRL.v]


    if {
        [file exists $RTL_CHECK] &&
        [file exists $TB_CHECK]
    } {

        set PROJECT_ROOT $SEARCH_DIR

        set ROOT_FOUND 1

        break

    }


    set PARENT_DIR [file dirname $SEARCH_DIR]


    if {$PARENT_DIR eq $SEARCH_DIR} {

        break

    }


    set SEARCH_DIR $PARENT_DIR

}


if {$ROOT_FOUND == 0} {

    echo ""
    echo {[ERROR] FACT Project Root Not Found.}

    echo "Current Directory : [pwd]"

    echo "Required RTL :"
    echo "rtl/peripheral/FACT_INPUT_CTRL.v"

    echo "Required TestBench :"
    echo "simulation/peripheral/TB_FACT_INPUT_CTRL.v"

    echo ""
    echo "Change directory to the FACT project root."

    error "FACT project root detection failed."

}


echo ""
echo {[PASS] FACT Project Root Detected.}

echo "Project Root : $PROJECT_ROOT"


# =========================================================
# 5. DIRECTORY CONFIGURATION
# =========================================================

set RTL_DIR \
    [file join \
        $PROJECT_ROOT \
        rtl \
        peripheral]


set TB_DIR \
    [file join \
        $PROJECT_ROOT \
        simulation \
        peripheral]


set WORK_DIR \
    [file join \
        $TB_DIR \
        work_input_ctrl]


set RESULT_DIR \
    [file join \
        $PROJECT_ROOT \
        test_results \
        developer_b \
        FACT_INPUT_CTRL \
        simulation]


set RTL_FILE \
    [file join \
        $RTL_DIR \
        FACT_INPUT_CTRL.v]


set TB_FILE \
    [file join \
        $TB_DIR \
        TB_FACT_INPUT_CTRL.v]


set LOG_FILE \
    [file join \
        $RESULT_DIR \
        FACT_INPUT_CTRL_ModelSim.log]


set WLF_FILE \
    [file join \
        $TB_DIR \
        FACT_INPUT_CTRL.wlf]


echo ""
echo "=================================================="
echo " DIRECTORY INFORMATION"
echo "=================================================="

echo "Project Root : $PROJECT_ROOT"

echo "RTL Path     : $RTL_DIR"

echo "TB Path      : $TB_DIR"

echo "Work Library : $WORK_DIR"

echo "Result Path  : $RESULT_DIR"


# =========================================================
# 6. RTL SOURCE VALIDATION
# =========================================================

if {![file exists $RTL_FILE]} {

    echo {[ERROR] RTL Source File Not Found.}

    echo "RTL File : $RTL_FILE"

    error "FACT_INPUT_CTRL.v not found."

}


echo ""
echo {[PASS] RTL Source File Found.}

echo "RTL File : $RTL_FILE"


# =========================================================
# 7. TESTBENCH SOURCE VALIDATION
# =========================================================

if {![file exists $TB_FILE]} {

    echo {[ERROR] TestBench File Not Found.}

    echo "TestBench File : $TB_FILE"

    error "TB_FACT_INPUT_CTRL.v not found."

}


echo ""
echo {[PASS] TestBench Source File Found.}

echo "TestBench File : $TB_FILE"


# =========================================================
# 8. SIMULATION RESULT DIRECTORY CREATION
# =========================================================

if {![file exists $RESULT_DIR]} {

    file mkdir $RESULT_DIR

}


echo ""
echo {[PASS] Simulation Result Directory Ready.}

echo "Result Directory : $RESULT_DIR"


# =========================================================
# 9. TRANSCRIPT LOG CONFIGURATION
# =========================================================

catch {transcript off}

transcript file $LOG_FILE

transcript on


echo ""
echo "=================================================="
echo " FACT_INPUT_CTRL SIMULATION LOG"
echo "=================================================="

echo "Project Root : $PROJECT_ROOT"

echo "RTL File     : $RTL_FILE"

echo "TestBench    : $TB_FILE"

echo "Log File     : $LOG_FILE"

echo "Wave File    : $WLF_FILE"

echo "Start Time   : [clock format [clock seconds]]"


# =========================================================
# 10. WORK LIBRARY CREATION
# =========================================================
#
# Dedicated work library for FACT_INPUT_CTRL.
#
# Existing TIMER, SEG, STEP_MOTOR and PIEZO
# work libraries are not deleted.
# =========================================================

echo ""
echo "=================================================="
echo " WORK LIBRARY CONFIGURATION"
echo "=================================================="


if {![file exists $WORK_DIR]} {

    vlib $WORK_DIR

}


vmap work_input_ctrl $WORK_DIR


echo {[PASS] Work Library Ready.}

echo "Work Library : $WORK_DIR"


# =========================================================
# 11. VERILOG HDL COMPILATION
# =========================================================

echo ""
echo "=================================================="
echo " RTL COMPILATION"
echo "=================================================="


vlog -work work_input_ctrl $RTL_FILE


echo {[PASS] FACT_INPUT_CTRL.v Compilation Completed.}


echo ""
echo "=================================================="
echo " TESTBENCH COMPILATION"
echo "=================================================="


vlog -work work_input_ctrl $TB_FILE


echo {[PASS] TB_FACT_INPUT_CTRL.v Compilation Completed.}


# =========================================================
# 12. TESTBENCH LOADING
# =========================================================

echo ""
echo "=================================================="
echo " TESTBENCH LOADING"
echo "=================================================="


vsim \
    -t 1ps \
    -onfinish stop \
    -voptargs=+acc \
    -wlf $WLF_FILE \
    work_input_ctrl.TB_FACT_INPUT_CTRL


echo {[PASS] TestBench Loading Completed.}


# =========================================================
# 13. WAVEFORM CONFIGURATION
# =========================================================

echo ""
echo "=================================================="
echo " WAVEFORM CONFIGURATION"
echo "=================================================="


view wave

view structure

view signals


delete wave *


# ---------------------------------------------------------
# 13.1 SYSTEM SIGNAL
# ---------------------------------------------------------

add wave -divider "01. SYSTEM SIGNAL"

add wave \
    sim:/TB_FACT_INPUT_CTRL/CLK

add wave \
    sim:/TB_FACT_INPUT_CTRL/RESETN

add wave \
    sim:/TB_FACT_INPUT_CTRL/debounce_tick_en

add wave \
    sim:/TB_FACT_INPUT_CTRL/tick_enable

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/tick_counter


# ---------------------------------------------------------
# 13.2 RAW INPUT SIGNAL
# ---------------------------------------------------------

add wave -divider "02. RAW INPUT SIGNAL"

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/SW

add wave \
    -radix binary \
    sim:/TB_FACT_INPUT_CTRL/SW

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/BUS_SW

add wave \
    -radix binary \
    sim:/TB_FACT_INPUT_CTRL/BUS_SW


# ---------------------------------------------------------
# 13.3 RESET SYNCHRONIZATION
# ---------------------------------------------------------

add wave -divider "03. RESET SYNCHRONIZATION"

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/reset_sync

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/resetn_internal

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/sync_valid

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/inputs_synchronized


# ---------------------------------------------------------
# 13.4 BUTTON SYNCHRONIZATION
# ---------------------------------------------------------

add wave -divider "04. BUTTON SYNCHRONIZATION"

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/DUT/sw_active

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/DUT/sw_meta

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/DUT/sw_sync

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/DUT/button_stable


# ---------------------------------------------------------
# 13.5 BUTTON OUTPUT
# ---------------------------------------------------------

add wave -divider "05. BUTTON OUTPUT"

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/button_level

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/button_press_pulse

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/button_release_pulse

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/DUT/button_armed


# ---------------------------------------------------------
# 13.6 BUS SYNCHRONIZATION
# ---------------------------------------------------------

add wave -divider "06. BUS SYNCHRONIZATION"

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/DUT/bus_sw_meta

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/DUT/bus_sw_sync

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/DUT/bus_candidate

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/bus_candidate_valid

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/DUT/bus_debounce_count

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/bus_valid


# ---------------------------------------------------------
# 13.7 BUS OUTPUT
# ---------------------------------------------------------

add wave -divider "07. BUS OUTPUT"

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/bus_data

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/bus_data

add wave \
    sim:/TB_FACT_INPUT_CTRL/bus_change_pulse


# ---------------------------------------------------------
# 13.8 COMMAND REQUEST
# ---------------------------------------------------------

add wave -divider "08. COMMAND REQUEST"

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/config_request

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/count_request

add wave \
    sim:/TB_FACT_INPUT_CTRL/DUT/reset_request


# ---------------------------------------------------------
# 13.9 COMMAND OUTPUT
# ---------------------------------------------------------

add wave -divider "09. COMMAND OUTPUT"

add wave \
    sim:/TB_FACT_INPUT_CTRL/cmd_config

add wave \
    sim:/TB_FACT_INPUT_CTRL/cmd_count

add wave \
    sim:/TB_FACT_INPUT_CTRL/cmd_reset


# ---------------------------------------------------------
# 13.10 INPUT STATUS
# ---------------------------------------------------------

add wave -divider "10. INPUT STATUS"

add wave \
    sim:/TB_FACT_INPUT_CTRL/input_ready

add wave \
    sim:/TB_FACT_INPUT_CTRL/button_conflict


# ---------------------------------------------------------
# 13.11 ACTIVE-LOW DUT OUTPUT
# ---------------------------------------------------------

add wave -divider "11. ACTIVE-LOW DUT OUTPUT"

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/al_button_level

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/al_button_press_pulse

add wave \
    -radix hexadecimal \
    sim:/TB_FACT_INPUT_CTRL/al_button_release_pulse

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/al_bus_data

add wave \
    sim:/TB_FACT_INPUT_CTRL/al_bus_change_pulse

add wave \
    sim:/TB_FACT_INPUT_CTRL/al_cmd_config

add wave \
    sim:/TB_FACT_INPUT_CTRL/al_cmd_count

add wave \
    sim:/TB_FACT_INPUT_CTRL/al_cmd_reset

add wave \
    sim:/TB_FACT_INPUT_CTRL/al_input_ready

add wave \
    sim:/TB_FACT_INPUT_CTRL/al_button_conflict


# ---------------------------------------------------------
# 13.12 EVENT COUNTER
# ---------------------------------------------------------

add wave -divider "12. EVENT COUNTER"

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/config_event_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/count_event_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/reset_event_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/bus_event_count


# ---------------------------------------------------------
# 13.13 VERIFICATION COUNTER
# ---------------------------------------------------------

add wave -divider "13. VERIFICATION COUNTER"

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/current_test_id

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/test_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/pass_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/fail_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/check_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/check_pass_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/check_fail_count


# ---------------------------------------------------------
# 13.14 ERROR COUNTER
# ---------------------------------------------------------

add wave -divider "14. ERROR COUNTER"

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/onehot_error_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/pulse_width_error_count

add wave \
    -radix unsigned \
    sim:/TB_FACT_INPUT_CTRL/polarity_error_count

add wave \
    -radix decimal \
    sim:/TB_FACT_INPUT_CTRL/simulation_done


# ---------------------------------------------------------
# 13.15 WAVEFORM DISPLAY OPTION
# ---------------------------------------------------------

configure wave -namecolwidth 300

configure wave -valuecolwidth 120

configure wave -justifyvalue left

configure wave -signalnamewidth 1

configure wave -timelineunits us

configure wave -rowmargin 4

configure wave -childrowmargin 2


echo {[PASS] Waveform Configuration Completed.}


# =========================================================
# 14. AUTOMATIC SIMULATION
# =========================================================

echo ""
echo "=================================================="
echo " AUTOMATIC SIMULATION START"
echo "=================================================="


run -all


echo ""
echo "=================================================="
echo " SIMULATION EXECUTION COMPLETED"
echo "=================================================="


# =========================================================
# 15. WAVEFORM ZOOM
# =========================================================

wave zoom full

update


# =========================================================
# 16. READ VERIFICATION RESULT
# =========================================================

set TOTAL_TC \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/test_count]


set PASS_TC \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/pass_count]


set FAIL_TC \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/fail_count]


set TOTAL_CHECK \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/check_count]


set PASS_CHECK \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/check_pass_count]


set FAIL_CHECK \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/check_fail_count]


set ONEHOT_ERROR \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/onehot_error_count]


set PULSE_ERROR \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/pulse_width_error_count]


set POLARITY_ERROR \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/polarity_error_count]


set SIM_DONE \
    [examine -radix decimal \
        sim:/TB_FACT_INPUT_CTRL/simulation_done]


# =========================================================
# 17. FINAL VERIFICATION SUMMARY
# =========================================================

echo ""
echo "=================================================="
echo " FACT_INPUT_CTRL FINAL VERIFICATION RESULT"
echo "=================================================="

echo "Total Test Cases    : $TOTAL_TC"

echo "PASS Test Cases     : $PASS_TC"

echo "FAIL Test Cases     : $FAIL_TC"

echo "Total Checks        : $TOTAL_CHECK"

echo "PASS Checks         : $PASS_CHECK"

echo "FAIL Checks         : $FAIL_CHECK"

echo "One-Hot Errors      : $ONEHOT_ERROR"

echo "Pulse Width Errors  : $PULSE_ERROR"

echo "Polarity Errors     : $POLARITY_ERROR"

echo "Simulation Status   : $SIM_DONE"

echo "--------------------------------------------------"


if {
    ($TOTAL_TC == 40) &&
    ($PASS_TC == 40) &&
    ($FAIL_TC == 0) &&
    ($FAIL_CHECK == 0) &&
    ($ONEHOT_ERROR == 0) &&
    ($PULSE_ERROR == 0) &&
    ($POLARITY_ERROR == 0) &&
    ($SIM_DONE == 1)
} {

    echo " FINAL RESULT : PASS"

    echo " ALL 40 TEST CASES PASSED"

} else {

    echo " FINAL RESULT : FAIL"

    echo " REVIEW FAILED TEST CASES"

}


echo "=================================================="

echo "Log File  : $LOG_FILE"

echo "Wave File : $WLF_FILE"

echo "End Time  : [clock format [clock seconds]]"

echo "=================================================="


# =========================================================
# 18. TRANSCRIPT LOG COMPLETION
# =========================================================

transcript off


# =========================================================
# End of File
# run_FACT_INPUT_CTRL.do
# Version : V1.0
# =========================================================
