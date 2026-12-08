# =========================================================
# Project     : F.A.C.T.
# Module ID   : A-04
# File Name   : run_FACT_CMD_CTRL.do
# Version     : V1.0
# Date        : 2026.12.08
# Developer   : Developer A
# Tool        : ModelSim ALTERA 10.1d
# Language    : Tcl / DO Script
# Status      : DRAFT
#
# Function
# ---------------------------------------------------------
# 1. Project Root Detection
# 2. RTL Source File Validation
# 3. TestBench File Validation
# 4. Dedicated Work Library Creation
# 5. Verilog HDL Compilation
# 6. TestBench Loading
# 7. Waveform Configuration
# 8. Automatic Simulation
# 9. Transcript File Generation
# 10. Simulation Result Review
# =========================================================


# =========================================================
# 1. ERROR HANDLING
# =========================================================

onerror {abort}


# =========================================================
# 2. DISPLAY PROJECT INFORMATION
# =========================================================

echo ""
echo "=================================================="
echo " F.A.C.T. RTL VERIFICATION"
echo " FACT_CMD_CTRL SIMULATION V1.0"
echo " Developer A"
echo "=================================================="


# =========================================================
# 3. CLOSE PREVIOUS SIMULATION
# =========================================================

catch {quit -sim}


# =========================================================
# 4. PROJECT ROOT DETECTION
# =========================================================

set PROJECT_ROOT ""

set SCRIPT_FILE [info script]

set SEARCH_DIRS [list [pwd]]


if {$SCRIPT_FILE ne ""} {

    set SCRIPT_DIR \
        [file dirname [file normalize $SCRIPT_FILE]]

    lappend SEARCH_DIRS $SCRIPT_DIR

}


foreach START_DIR $SEARCH_DIRS {

    set CURRENT_DIR [file normalize $START_DIR]

    while {1} {

        set RTL_CHECK [file join \
            $CURRENT_DIR \
            rtl \
            system \
            FACT_CMD_CTRL.v]

        set TB_CHECK [file join \
            $CURRENT_DIR \
            simulation \
            system \
            TB_FACT_CMD_CTRL.v]


        if {[file exists $RTL_CHECK] &&
            [file exists $TB_CHECK]} {

            set PROJECT_ROOT $CURRENT_DIR

            break

        }


        set PARENT_DIR [file dirname $CURRENT_DIR]


        if {$PARENT_DIR eq $CURRENT_DIR} {

            break

        }


        set CURRENT_DIR $PARENT_DIR

    }


    if {$PROJECT_ROOT ne ""} {

        break

    }

}


if {$PROJECT_ROOT eq ""} {

    echo ""
    echo "ERROR: F.A.C.T. project root not found."
    echo "Check RTL and TestBench file locations."
    echo ""

    error "Project root detection failed."

}


echo ""
echo "PROJECT ROOT : $PROJECT_ROOT"


# =========================================================
# 5. DEFINE SOURCE AND RESULT PATHS
# =========================================================

set RTL_FILE [file join \
    $PROJECT_ROOT \
    rtl \
    system \
    FACT_CMD_CTRL.v]


set TB_FILE [file join \
    $PROJECT_ROOT \
    simulation \
    system \
    TB_FACT_CMD_CTRL.v]


set SIM_DIR [file join \
    $PROJECT_ROOT \
    simulation \
    system]


set RESULT_DIR [file join \
    $PROJECT_ROOT \
    test_results \
    developer_a \
    FACT_CMD_CTRL \
    simulation]


set LIB_NAME work_FACT_CMD_CTRL


set LIB_DIR [file join \
    $SIM_DIR \
    $LIB_NAME]


set TRANSCRIPT_FILE [file join \
    $RESULT_DIR \
    FACT_CMD_CTRL_Transcript.log]


set WLF_FILE [file join \
    $RESULT_DIR \
    FACT_CMD_CTRL.wlf]


# =========================================================
# 6. SOURCE FILE VALIDATION
# =========================================================

echo ""
echo "=================================================="
echo " SOURCE FILE VALIDATION"
echo "=================================================="


if {![file exists $RTL_FILE]} {

    echo "ERROR: RTL source file not found."
    echo "$RTL_FILE"

    error "Missing RTL source file."

}


if {![file exists $TB_FILE]} {

    echo "ERROR: TestBench source file not found."
    echo "$TB_FILE"

    error "Missing TestBench source file."

}


echo "RTL FILE : $RTL_FILE"
echo "TB FILE  : $TB_FILE"
echo "SOURCE VALIDATION : PASS"


# =========================================================
# 7. CREATE RESULT DIRECTORY
# =========================================================

file mkdir $RESULT_DIR

echo ""
echo "RESULT DIRECTORY : $RESULT_DIR"


# =========================================================
# 8. TRANSCRIPT CONFIGURATION
# =========================================================

transcript off

transcript file $TRANSCRIPT_FILE

transcript on


echo ""
echo "=================================================="
echo " FACT_CMD_CTRL SIMULATION START"
echo "=================================================="

echo "PROJECT ROOT : $PROJECT_ROOT"
echo "RTL FILE     : $RTL_FILE"
echo "TB FILE      : $TB_FILE"
echo "RESULT DIR   : $RESULT_DIR"
echo "TRANSCRIPT   : $TRANSCRIPT_FILE"
echo "WLF FILE     : $WLF_FILE"


# =========================================================
# 9. MOVE TO SIMULATION DIRECTORY
# =========================================================

cd $SIM_DIR


# =========================================================
# 10. CREATE DEDICATED WORK LIBRARY
# =========================================================

echo ""
echo "=================================================="
echo " WORK LIBRARY CONFIGURATION"
echo "=================================================="


if {![file exists $LIB_DIR]} {

    vlib $LIB_DIR

    echo "Created library : $LIB_DIR"

} else {

    echo "Existing library : $LIB_DIR"

}


vmap $LIB_NAME $LIB_DIR


echo "WORK LIBRARY : $LIB_NAME"


# =========================================================
# 11. RTL SOURCE COMPILATION
# =========================================================

echo ""
echo "=================================================="
echo " RTL SOURCE COMPILATION"
echo "=================================================="


vlog -work $LIB_NAME $RTL_FILE


echo "FACT_CMD_CTRL RTL COMPILATION COMPLETED"


# =========================================================
# 12. TESTBENCH COMPILATION
# =========================================================

echo ""
echo "=================================================="
echo " TESTBENCH COMPILATION"
echo "=================================================="


vlog -work $LIB_NAME $TB_FILE


echo "TB_FACT_CMD_CTRL COMPILATION COMPLETED"


# =========================================================
# 13. LOAD TESTBENCH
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
    ${LIB_NAME}.TB_FACT_CMD_CTRL


# =========================================================
# 14. OPEN MODELSIM WINDOWS
# =========================================================

view wave

view structure

view signals


# =========================================================
# 15. CLEAR PREVIOUS WAVEFORM
# =========================================================

catch {delete wave *}


# =========================================================
# 16. DEFINE TESTBENCH PATH
# =========================================================

set TB_PATH sim:/TB_FACT_CMD_CTRL

set DUT_PATH sim:/TB_FACT_CMD_CTRL/DUT


# =========================================================
# 17. ENABLE SIGNAL LOGGING
# =========================================================

log -r ${TB_PATH}/*


# =========================================================
# 18. WAVEFORM - SYSTEM CLOCK AND RESET
# =========================================================

add wave -divider "01. SYSTEM CLOCK AND RESET"

add wave ${TB_PATH}/CLK

add wave ${TB_PATH}/RESETN


# =========================================================
# 19. WAVEFORM - TESTBENCH STATUS
# =========================================================

add wave -divider "02. TESTBENCH STATUS"

add wave -radix unsigned ${TB_PATH}/test_id

add wave -radix unsigned ${TB_PATH}/total_count

add wave -radix unsigned ${TB_PATH}/pass_count

add wave -radix unsigned ${TB_PATH}/fail_count

add wave -radix unsigned ${TB_PATH}/test_failed

add wave ${TB_PATH}/test_done


# =========================================================
# 20. WAVEFORM - LOCAL COMMAND INPUT
# =========================================================

add wave -divider "03. LOCAL COMMAND INPUT"

add wave ${TB_PATH}/local_start

add wave ${TB_PATH}/local_stop

add wave ${TB_PATH}/local_reset

add wave ${TB_PATH}/local_product

add wave ${TB_PATH}/local_error

add wave ${TB_PATH}/local_config


# =========================================================
# 21. WAVEFORM - LOCAL CONFIGURATION DATA
# =========================================================

add wave -divider "04. LOCAL CONFIGURATION DATA"

add wave -radix unsigned ${TB_PATH}/local_target

add wave ${TB_PATH}/local_motor_dir

add wave ${TB_PATH}/local_dir_update_en


# =========================================================
# 22. WAVEFORM - REMOTE COMMAND INPUT
# =========================================================

add wave -divider "05. REMOTE COMMAND INPUT"

add wave ${TB_PATH}/remote_valid

add wave -radix hexadecimal ${TB_PATH}/remote_cmd


# =========================================================
# 23. WAVEFORM - REMOTE CONFIGURATION DATA
# =========================================================

add wave -divider "06. REMOTE CONFIGURATION DATA"

add wave -radix unsigned ${TB_PATH}/remote_target

add wave ${TB_PATH}/remote_motor_dir

add wave ${TB_PATH}/remote_dir_update_en


# =========================================================
# 24. WAVEFORM - REMOTE COMMAND DECODER
# =========================================================

add wave -divider "07. REMOTE COMMAND DECODER"

add wave ${DUT_PATH}/remote_start_req

add wave ${DUT_PATH}/remote_stop_req

add wave ${DUT_PATH}/remote_reset_req

add wave ${DUT_PATH}/remote_product_req

add wave ${DUT_PATH}/remote_error_req

add wave ${DUT_PATH}/remote_config_req

add wave ${DUT_PATH}/remote_invalid_req


# =========================================================
# 25. WAVEFORM - COMMAND REQUEST MERGE
# =========================================================

add wave -divider "08. COMMAND REQUEST MERGE"

add wave ${DUT_PATH}/reset_req

add wave ${DUT_PATH}/error_req

add wave ${DUT_PATH}/stop_req

add wave ${DUT_PATH}/start_req

add wave ${DUT_PATH}/config_req

add wave ${DUT_PATH}/product_req


# =========================================================
# 26. WAVEFORM - COMMAND CONFLICT DETECTION
# =========================================================

add wave -divider "09. COMMAND CONFLICT DETECTION"

add wave -radix binary ${DUT_PATH}/request_vector

add wave -radix unsigned ${DUT_PATH}/request_count


# =========================================================
# 27. WAVEFORM - FSM COMMAND OUTPUT
# =========================================================

add wave -divider "10. FSM COMMAND OUTPUT"

add wave ${TB_PATH}/cmd_reset

add wave ${TB_PATH}/cmd_error

add wave ${TB_PATH}/cmd_stop

add wave ${TB_PATH}/cmd_start

add wave ${TB_PATH}/cmd_product


# =========================================================
# 28. WAVEFORM - CONFIGURATION OUTPUT
# =========================================================

add wave -divider "11. CONFIGURATION OUTPUT"

add wave ${TB_PATH}/cmd_config

add wave -radix unsigned ${TB_PATH}/target_value

add wave ${TB_PATH}/motor_dir_req

add wave ${TB_PATH}/dir_update_en


# =========================================================
# 29. WAVEFORM - COMMAND MONITORING
# =========================================================

add wave -divider "12. COMMAND MONITORING"

add wave ${TB_PATH}/cmd_valid

add wave ${TB_PATH}/cmd_invalid

add wave ${TB_PATH}/cmd_conflict

add wave ${TB_PATH}/cmd_source

add wave -radix hexadecimal ${TB_PATH}/cmd_code


# =========================================================
# 30. WAVEFORM - EXPECTED AND ACTUAL COMMAND
# =========================================================

add wave -divider "13. EXPECTED AND ACTUAL COMMAND"

add wave -radix binary ${TB_PATH}/expected_command

add wave -radix binary ${TB_PATH}/actual_command

add wave ${TB_PATH}/expected_valid

add wave ${TB_PATH}/cmd_valid

add wave ${TB_PATH}/expected_invalid

add wave ${TB_PATH}/cmd_invalid

add wave ${TB_PATH}/expected_conflict

add wave ${TB_PATH}/cmd_conflict

add wave ${TB_PATH}/expected_source

add wave ${TB_PATH}/cmd_source

add wave -radix hexadecimal ${TB_PATH}/expected_code

add wave -radix hexadecimal ${TB_PATH}/cmd_code


# =========================================================
# 31. WAVEFORM - EXPECTED AND ACTUAL CONFIGURATION
# =========================================================

add wave -divider "14. EXPECTED AND ACTUAL CONFIGURATION"

add wave -radix unsigned ${TB_PATH}/expected_target

add wave -radix unsigned ${TB_PATH}/target_value

add wave ${TB_PATH}/expected_motor_dir

add wave ${TB_PATH}/motor_dir_req

add wave ${TB_PATH}/expected_dir_update_en

add wave ${TB_PATH}/dir_update_en


# =========================================================
# 32. WAVEFORM DISPLAY CONFIGURATION
# =========================================================

configure wave -namecolwidth 260

configure wave -valuecolwidth 100

configure wave -justifyvalue left

configure wave -signalnamewidth 1

configure wave -timelineunits ns

configure wave -griddelta 20

configure wave -gridperiod 1

configure wave -rowmargin 4

configure wave -childrowmargin 2


# =========================================================
# 33. RUN SIMULATION
# =========================================================

echo ""
echo "=================================================="
echo " RUN FACT_CMD_CTRL SIMULATION"
echo "=================================================="


run -all


# =========================================================
# 34. WAVEFORM ZOOM
# =========================================================

wave zoom full


# =========================================================
# 35. READ FINAL TESTBENCH RESULT
# =========================================================

set TOTAL_RESULT \
    [examine -radix unsigned ${TB_PATH}/total_count]


set PASS_RESULT \
    [examine -radix unsigned ${TB_PATH}/pass_count]


set FAIL_RESULT \
    [examine -radix unsigned ${TB_PATH}/fail_count]


set DONE_RESULT \
    [examine -radix unsigned ${TB_PATH}/test_done]


# =========================================================
# 36. DISPLAY FINAL SIMULATION RESULT
# =========================================================

echo ""
echo "=================================================="
echo " FACT_CMD_CTRL FINAL SIMULATION RESULT"
echo "=================================================="

echo "TOTAL TEST CASES : $TOTAL_RESULT"

echo "PASS             : $PASS_RESULT"

echo "FAIL             : $FAIL_RESULT"

echo "TEST DONE        : $DONE_RESULT"


if {$DONE_RESULT == 1 &&
    $TOTAL_RESULT == 36 &&
    $PASS_RESULT == 36 &&
    $FAIL_RESULT == 0} {

    echo "PASS RATE        : 100%"
    echo "FINAL RESULT     : ALL PASS"

} else {

    echo "FINAL RESULT     : FAIL"
    echo "Review Transcript and Waveform."

}


echo "=================================================="


# =========================================================
# 37. SAVE WAVEFORM CONFIGURATION
# =========================================================

set WAVE_DO_FILE [file join \
    $RESULT_DIR \
    FACT_CMD_CTRL_Wave.do]


write format wave $WAVE_DO_FILE


# =========================================================
# 38. DISPLAY GENERATED RESULT FILES
# =========================================================

echo ""
echo "=================================================="
echo " GENERATED SIMULATION FILES"
echo "=================================================="

echo "TRANSCRIPT : $TRANSCRIPT_FILE"

echo "WAVEFORM   : $WLF_FILE"

echo "WAVE DO    : $WAVE_DO_FILE"

echo "=================================================="


# =========================================================
# 39. SIMULATION COMPLETION
# =========================================================

echo ""
echo "FACT_CMD_CTRL SIMULATION COMPLETED."
echo "Review the Transcript and Waveform windows."
echo ""


# =========================================================
# END OF FILE
# =========================================================
