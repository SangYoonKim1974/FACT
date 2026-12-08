# =========================================================
# Project     : F.A.C.T.
# Module ID   : A-05
# File Name   : run_FACT_UART_RX.do
# Version     : V1.0
# Date        : 2026.12.08
# Developer   : Developer A
# Tool        : ModelSim ALTERA 10.1d
# Language    : Tcl / DO Script
# Status      : DRAFT
#
# Function
# ---------------------------------------------------------
# 1. Error Handling
# 2. Project Information
# 3. Previous Simulation Close
# 4. Project Root Detection
# 5. RTL Source Validation
# 6. TestBench Validation
# 7. Result Directory Creation
# 8. Dedicated Work Library Creation
# 9. Verilog HDL Compilation
# 10. TestBench Loading
# 11. Waveform Configuration
# 12. Transcript Saving
# 13. Automatic Simulation
# 14. Verification Result Review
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
echo " FACT_UART_RX SIMULATION V1.0"
echo " Developer A"
echo " Module ID : A-05"
echo "=================================================="


# =========================================================
# 3. CLOSE PREVIOUS SIMULATION
# =========================================================

catch {quit -sim}

catch {transcript off}


# =========================================================
# 4. PROJECT ROOT DETECTION
# =========================================================
#
# Search the current directory and its parent directories.
#
# Project Root condition:
#
# rtl/communication/FACT_UART_RX.v exists
#
# =========================================================

set search_dir [file normalize [pwd]]

set project_root ""

for {set i 0} {$i < 10} {incr i} {

    set candidate_rtl [file join \
        $search_dir \
        rtl \
        communication \
        FACT_UART_RX.v]

    if {[file exists $candidate_rtl]} {

        set project_root $search_dir

        break

    }

    set parent_dir [file dirname $search_dir]

    if {$parent_dir eq $search_dir} {

        break

    }

    set search_dir $parent_dir

}


if {$project_root eq ""} {

    echo "=================================================="
    echo " ERROR : F.A.C.T. Project Root Not Found"
    echo "=================================================="

    error "Project root detection failed"

}


echo "Project Root : $project_root"


# =========================================================
# 5. FILE PATH CONFIGURATION
# =========================================================

set rtl_file [file join \
    $project_root \
    rtl \
    communication \
    FACT_UART_RX.v]


set sim_dir [file join \
    $project_root \
    simulation \
    communication]


set tb_file [file join \
    $sim_dir \
    TB_FACT_UART_RX.v]


set result_dir [file join \
    $project_root \
    test_results \
    developer_a \
    FACT_UART_RX \
    simulation]


set work_lib "work_FACT_UART_RX"


set work_dir [file join \
    $sim_dir \
    $work_lib]


set transcript_file [file join \
    $result_dir \
    FACT_UART_RX_Transcript.txt]


set wlf_file [file join \
    $result_dir \
    FACT_UART_RX.wlf]


# =========================================================
# 6. RTL SOURCE FILE VALIDATION
# =========================================================

if {![file exists $rtl_file]} {

    echo "ERROR : RTL Source File Not Found"

    echo $rtl_file

    error "FACT_UART_RX.v not found"

}


echo "RTL Source : $rtl_file"


# =========================================================
# 7. TESTBENCH FILE VALIDATION
# =========================================================

if {![file exists $tb_file]} {

    echo "ERROR : TestBench File Not Found"

    echo $tb_file

    error "TB_FACT_UART_RX.v not found"

}


echo "TestBench  : $tb_file"


# =========================================================
# 8. RESULT DIRECTORY CREATION
# =========================================================

if {![file exists $result_dir]} {

    file mkdir $result_dir

}


echo "Result Directory : $result_dir"


# =========================================================
# 9. CHANGE SIMULATION DIRECTORY
# =========================================================

cd $sim_dir

echo "Simulation Directory : [pwd]"


# =========================================================
# 10. TRANSCRIPT CONFIGURATION
# =========================================================

transcript file $transcript_file

transcript on


echo "=================================================="
echo " FACT_UART_RX SIMULATION START"
echo "=================================================="

echo "Project Root : $project_root"
echo "RTL File     : $rtl_file"
echo "TestBench    : $tb_file"
echo "Work Library : $work_lib"
echo "Transcript   : $transcript_file"
echo "Wave Database: $wlf_file"


# =========================================================
# 11. DEDICATED WORK LIBRARY CREATION
# =========================================================
#
# Remove only the FACT_UART_RX simulation library.
#
# Other module work libraries are not modified.
# =========================================================

if {[file exists $work_dir]} {

    echo "Removing previous FACT_UART_RX work library"

    file delete -force $work_dir

}


vlib $work_dir

vmap $work_lib $work_dir


echo "Work Library Created : $work_lib"


# =========================================================
# 12. VERILOG HDL COMPILATION
# =========================================================

echo "=================================================="
echo " STEP 01 : RTL COMPILATION"
echo "=================================================="


vlog -work $work_lib $rtl_file


echo "=================================================="
echo " STEP 02 : TESTBENCH COMPILATION"
echo "=================================================="


vlog -work $work_lib $tb_file


echo "=================================================="
echo " COMPILATION COMPLETED"
echo "=================================================="


# =========================================================
# 13. TESTBENCH LOADING
# =========================================================

echo "=================================================="
echo " STEP 03 : TESTBENCH LOADING"
echo "=================================================="


vsim \
    -t 1ps \
    -onfinish stop \
    -voptargs=+acc \
    -wlf $wlf_file \
    ${work_lib}.TB_FACT_UART_RX


# =========================================================
# 14. WAVEFORM WINDOW CONFIGURATION
# =========================================================

view wave

view structure

view signals


delete wave *


# =========================================================
# 15. WAVEFORM SIGNAL GROUPS
# =========================================================


# ---------------------------------------------------------
# GROUP 01 : SYSTEM
# ---------------------------------------------------------

add wave -divider "01 SYSTEM"

add wave -radix binary \
    sim:/TB_FACT_UART_RX/CLK

add wave -radix binary \
    sim:/TB_FACT_UART_RX/RESETN


# ---------------------------------------------------------
# GROUP 02 : UART SERIAL INPUT
# ---------------------------------------------------------

add wave -divider "02 UART SERIAL INPUT"

add wave -radix binary \
    sim:/TB_FACT_UART_RX/UART_RX


# ---------------------------------------------------------
# GROUP 03 : UART SYNCHRONIZER
# ---------------------------------------------------------

add wave -divider "03 UART SYNCHRONIZER"

add wave -radix binary \
    sim:/TB_FACT_UART_RX/DUT/rx_sync1

add wave -radix binary \
    sim:/TB_FACT_UART_RX/DUT/rx_sync2


# ---------------------------------------------------------
# GROUP 04 : UART RX FSM
# ---------------------------------------------------------

add wave -divider "04 UART RX FSM"

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/DUT/rx_state

add wave -radix binary \
    sim:/TB_FACT_UART_RX/rx_busy


# ---------------------------------------------------------
# GROUP 05 : BAUD RATE TIMING
# ---------------------------------------------------------

add wave -divider "05 BAUD RATE TIMING"

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/DUT/baud_count

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/DUT/bit_index


# ---------------------------------------------------------
# GROUP 06 : RECEIVE DATA
# ---------------------------------------------------------

add wave -divider "06 RECEIVE DATA"

add wave -radix hexadecimal \
    sim:/TB_FACT_UART_RX/DUT/rx_shift_reg

add wave -radix hexadecimal \
    sim:/TB_FACT_UART_RX/rx_data

add wave -radix hexadecimal \
    sim:/TB_FACT_UART_RX/expected_data

add wave -radix hexadecimal \
    sim:/TB_FACT_UART_RX/last_received_data


# ---------------------------------------------------------
# GROUP 07 : UART OUTPUT STATUS
# ---------------------------------------------------------

add wave -divider "07 UART OUTPUT STATUS"

add wave -radix binary \
    sim:/TB_FACT_UART_RX/rx_valid

add wave -radix binary \
    sim:/TB_FACT_UART_RX/rx_busy

add wave -radix binary \
    sim:/TB_FACT_UART_RX/rx_error


# ---------------------------------------------------------
# GROUP 08 : TEST CASE INFORMATION
# ---------------------------------------------------------

add wave -divider "08 TEST CASE INFORMATION"

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/test_id

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/test_count

add wave -radix binary \
    sim:/TB_FACT_UART_RX/test_pass


# ---------------------------------------------------------
# GROUP 09 : VERIFICATION RESULT
# ---------------------------------------------------------

add wave -divider "09 VERIFICATION RESULT"

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/pass_count

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/fail_count


# ---------------------------------------------------------
# GROUP 10 : UART EVENT MONITOR
# ---------------------------------------------------------

add wave -divider "10 UART EVENT MONITOR"

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/valid_count

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/error_count

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/busy_seen_count


# ---------------------------------------------------------
# GROUP 11 : PULSE WIDTH AND ERROR MONITOR
# ---------------------------------------------------------

add wave -divider "11 PULSE WIDTH AND ERROR MONITOR"

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/valid_width_errors

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/error_width_errors

add wave -radix unsigned \
    sim:/TB_FACT_UART_RX/simultaneous_errors


# =========================================================
# 16. WAVEFORM DISPLAY SETTINGS
# =========================================================

configure wave -namecolwidth 280

configure wave -valuecolwidth 100

configure wave -timelineunits us

configure wave -signalnamewidth 1

configure wave -justifyvalue left

configure wave -rowmargin 4

configure wave -childrowmargin 2


# =========================================================
# 17. SIGNAL LOGGING
# =========================================================

log -r sim:/TB_FACT_UART_RX/*


# =========================================================
# 18. AUTOMATIC SIMULATION
# =========================================================

echo "=================================================="
echo " STEP 04 : AUTOMATIC SIMULATION"
echo "=================================================="

run -all


# =========================================================
# 19. WAVEFORM ZOOM FULL
# =========================================================

wave zoom full

update


# =========================================================
# 20. READ VERIFICATION RESULTS
# =========================================================

set total_tests [examine -radix decimal \
    sim:/TB_FACT_UART_RX/test_count]

set passed_tests [examine -radix decimal \
    sim:/TB_FACT_UART_RX/pass_count]

set failed_tests [examine -radix decimal \
    sim:/TB_FACT_UART_RX/fail_count]

set valid_width_fail [examine -radix decimal \
    sim:/TB_FACT_UART_RX/valid_width_errors]

set error_width_fail [examine -radix decimal \
    sim:/TB_FACT_UART_RX/error_width_errors]

set simultaneous_fail [examine -radix decimal \
    sim:/TB_FACT_UART_RX/simultaneous_errors]


# =========================================================
# 21. FINAL RESULT DISPLAY
# =========================================================

echo "=================================================="
echo " FACT_UART_RX MODELSIM RESULT"
echo "=================================================="

echo " Expected Test Cases : 40"
echo " Executed Test Cases : $total_tests"
echo " PASS Count          : $passed_tests"
echo " FAIL Count          : $failed_tests"
echo " Valid Width Errors  : $valid_width_fail"
echo " Error Width Errors  : $error_width_fail"
echo " Simultaneous Errors : $simultaneous_fail"

echo "=================================================="


if {
    ($total_tests == 40) &&
    ($passed_tests == 40) &&
    ($failed_tests == 0) &&
    ($valid_width_fail == 0) &&
    ($error_width_fail == 0) &&
    ($simultaneous_fail == 0)
} {

    echo " FINAL RESULT : PASS"
    echo " ALL 40 TEST CASES PASSED"

} else {

    echo " FINAL RESULT : FAIL"
    echo " REVIEW FAILED TEST CASES"

}


echo "=================================================="

echo "Transcript File : $transcript_file"

echo "Wave Database   : $wlf_file"

echo "=================================================="
echo " SIMULATION COMPLETED"
echo "=================================================="


# =========================================================
# 22. TRANSCRIPT SAVE
# =========================================================

transcript off


# =========================================================
# END OF FILE
# =========================================================
