# =========================================================
# Project     : F.A.C.T.
# File Name   : run_FACT_REG.do
# Version     : V1.0
# Date        : 2026.12.06
# Developer   : Developer A
# Tool        : ModelSim
# Language    : Tcl / DO Script
# Status      : DRAFT
#
# Function
# ---------------------------------------------------------
# 1. Automatic Project Root Detection
# 2. RTL Source File Validation
# 3. TestBench File Validation
# 4. Work Library Creation
# 5. Verilog HDL Compilation
# 6. TestBench Loading
# 7. Waveform Configuration
# 8. Automatic Simulation
# 9. Simulation Result Review
#
# Revision History
# ---------------------------------------------------------
# V1.0 : Initial FACT_REG Simulation Script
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
echo " FACT_REG SIMULATION V1.0"
echo " Developer A"
echo "=================================================="


# =========================================================
# 3. CLOSE PREVIOUS SIMULATION
# =========================================================

catch {quit -sim}


# =========================================================
# 4. PROJECT ROOT DETECTION
# =========================================================
# Expected directory structure:
#
# FACT/
#   rtl/core/FACT_REG.v
#   simulation/core/TB_FACT_REG.v
#   simulation/core/run_FACT_REG.do
#
# Run this script from the FACT root or simulation/core.
# =========================================================

set PROJECT_ROOT [file normalize [pwd]]

while {1} {

    if {[file exists \
        [file join $PROJECT_ROOT rtl core FACT_REG.v]]} {

        break
    }

    set PARENT_DIR [file dirname $PROJECT_ROOT]

    if {$PARENT_DIR eq $PROJECT_ROOT} {

        error "FACT project root could not be found."
    }

    set PROJECT_ROOT $PARENT_DIR
}

echo "PROJECT ROOT : $PROJECT_ROOT"


# =========================================================
# 5. SOURCE FILE PATH
# =========================================================

set RTL_FILE [file join \
    $PROJECT_ROOT rtl core FACT_REG.v]

set TB_FILE [file join \
    $PROJECT_ROOT simulation core TB_FACT_REG.v]

set SIM_DIR [file join \
    $PROJECT_ROOT simulation core]

set WORK_DIR [file join \
    $SIM_DIR work_FACT_REG]

echo "RTL FILE : $RTL_FILE"
echo "TB FILE  : $TB_FILE"
echo "WORK DIR : $WORK_DIR"


# =========================================================
# 6. SOURCE FILE VALIDATION
# =========================================================

echo "=================================================="
echo " STEP 1. SOURCE FILE VALIDATION"
echo "=================================================="

if {![file exists $RTL_FILE]} {

    error "FACT_REG.v not found."
}

echo "[OK] FACT_REG.v"

if {![file exists $TB_FILE]} {

    error "TB_FACT_REG.v not found."
}

echo "[OK] TB_FACT_REG.v"


# =========================================================
# 7. SET SIMULATION DIRECTORY
# =========================================================

cd $SIM_DIR

echo "CURRENT DIRECTORY : [pwd]"


# =========================================================
# 8. CREATE WORK LIBRARY
# =========================================================

echo "=================================================="
echo " STEP 2. WORK LIBRARY CREATION"
echo "=================================================="

if {![file exists $WORK_DIR]} {

    vlib $WORK_DIR
}

vmap work $WORK_DIR

echo "[OK] Work library configured."


# =========================================================
# 9. COMPILE RTL SOURCE
# =========================================================

echo "=================================================="
echo " STEP 3. RTL COMPILATION"
echo "=================================================="

vlog -work work $RTL_FILE

echo "[OK] FACT_REG compilation completed."


# =========================================================
# 10. COMPILE TESTBENCH
# =========================================================

echo "=================================================="
echo " STEP 4. TESTBENCH COMPILATION"
echo "=================================================="

vlog -work work $TB_FILE

echo "[OK] TB_FACT_REG compilation completed."


# =========================================================
# 11. LOAD SIMULATION
# =========================================================

echo "=================================================="
echo " STEP 5. LOAD SIMULATION"
echo "=================================================="

vsim -t 1ps -voptargs=+acc work.TB_FACT_REG

echo "[OK] TB_FACT_REG loaded."


# =========================================================
# 12. OPEN SIMULATION WINDOWS
# =========================================================

view wave
view structure
view signals


# =========================================================
# 13. CLEAR PREVIOUS WAVEFORM
# =========================================================

catch {delete wave *}


# =========================================================
# 14. WAVEFORM DISPLAY
# =========================================================

echo "=================================================="
echo " STEP 6. WAVEFORM CONFIGURATION"
echo "=================================================="

add wave -divider "FACT_REG TESTBENCH"

add wave -r sim:/TB_FACT_REG/*

configure wave -namecolwidth 250
configure wave -valuecolwidth 100

echo "[OK] Waveform configuration completed."


# =========================================================
# 15. SIMULATION EXECUTION
# =========================================================

echo "=================================================="
echo " STEP 7. SIMULATION EXECUTION"
echo "=================================================="

# Keep ModelSim open when the TestBench calls $finish.

onfinish stop

run -all


# =========================================================
# 16. WAVEFORM ZOOM
# =========================================================

wave zoom full


# =========================================================
# 17. SIMULATION RESULT REVIEW
# =========================================================

echo "=================================================="
echo " FACT_REG SIMULATION EXECUTION ENDED"
echo "=================================================="

echo "Review the TestBench PASS / FAIL summary."
echo "Review the waveform and simulation messages."
echo "Simulation execution does not guarantee PASS."

echo "=================================================="
echo " END OF FACT_REG SIMULATION SCRIPT"
echo "=================================================="


# =========================================================
# END OF FILE
# =========================================================
