# =========================================================
# Project     : F.A.C.T.
# File Name   : run_FACT_ALU.do
# Version     : V1.0
# Date        : 2026.12.06
# Developer   : Developer A
# Simulator   : ModelSim
# DUT         : FACT_ALU
# Testbench   : TB_FACT_ALU
# Status      : DRAFT
#
# Function
# 1. Work Library Creation
# 2. RTL Compilation
# 3. Testbench Compilation
# 4. Simulation Loading
# 5. Waveform Configuration
# 6. Automatic Simulation Execution
# 7. Verification Result Checking
#
# Revision History
# V1.0 : Initial Simulation Script
# =========================================================

# =========================================================
# 1. ERROR HANDLING
# =========================================================

onerror {abort}

# =========================================================
# 2. PROJECT DIRECTORY
# =========================================================

set PROJECT_ROOT \
    "C:/Users/s1347/STM32F411_Projects/FACT"

cd "$PROJECT_ROOT/simulation/core"

# =========================================================
# 3. DISPLAY SIMULATION INFORMATION
# =========================================================

echo "============================================================"
echo " F.A.C.T. FACT_ALU SIMULATION"
echo "============================================================"

echo " Project    : F.A.C.T."
echo " Module     : FACT_ALU"
echo " Testbench  : TB_FACT_ALU"
echo " Version    : V1.0"
echo " Developer  : A"
echo " Test Cases : 256"

echo "============================================================"

# =========================================================
# 4. CLOSE PREVIOUS SIMULATION
# =========================================================

catch {quit -sim}

# =========================================================
# 5. WORK LIBRARY
# =========================================================

if {![file isdirectory work]} {
    vlib work
}

vmap work work

# =========================================================
# 6. RTL COMPILATION
# =========================================================

echo "------------------------------------------------------------"
echo " RTL COMPILATION"
echo "------------------------------------------------------------"

vlog "$PROJECT_ROOT/rtl/core/FACT_ALU.v"

# =========================================================
# 7. TESTBENCH COMPILATION
# =========================================================

echo "------------------------------------------------------------"
echo " TESTBENCH COMPILATION"
echo "------------------------------------------------------------"

vlog "$PROJECT_ROOT/simulation/core/TB_FACT_ALU.v"

# =========================================================
# 8. LOAD SIMULATION
# =========================================================

vsim -onfinish stop -voptargs=+acc work.TB_FACT_ALU

# =========================================================
# 9. WAVEFORM INITIALIZATION
# =========================================================

view wave

catch {delete wave *}

# =========================================================
# 10. DUT INPUT SIGNALS
# =========================================================

add wave -divider "DUT INPUT SIGNALS"

add wave -radix unsigned \
    sim:/TB_FACT_ALU/current_count

add wave -radix unsigned \
    sim:/TB_FACT_ALU/target_count

# =========================================================
# 11. DUT OUTPUT SIGNALS
# =========================================================

add wave -divider "DUT OUTPUT SIGNALS"

add wave -radix unsigned \
    sim:/TB_FACT_ALU/next_count

add wave -radix binary \
    sim:/TB_FACT_ALU/target_valid

add wave -radix binary \
    sim:/TB_FACT_ALU/target_reached

add wave -radix binary \
    sim:/TB_FACT_ALU/next_reached

add wave -radix binary \
    sim:/TB_FACT_ALU/overflow

# =========================================================
# 12. EXPECTED RESULT SIGNALS
# =========================================================

add wave -divider "EXPECTED RESULT SIGNALS"

add wave -radix unsigned \
    sim:/TB_FACT_ALU/expected_next_count

add wave -radix binary \
    sim:/TB_FACT_ALU/expected_target_valid

add wave -radix binary \
    sim:/TB_FACT_ALU/expected_target_reached

add wave -radix binary \
    sim:/TB_FACT_ALU/expected_next_reached

add wave -radix binary \
    sim:/TB_FACT_ALU/expected_overflow

# =========================================================
# 13. TEST RESULT SIGNALS
# =========================================================

add wave -divider "TEST RESULT"

add wave -radix unsigned \
    sim:/TB_FACT_ALU/test_count

add wave -radix unsigned \
    sim:/TB_FACT_ALU/pass_count

add wave -radix unsigned \
    sim:/TB_FACT_ALU/fail_count

# =========================================================
# 14. WAVEFORM CONFIGURATION
# =========================================================

configure wave -namecolwidth 280
configure wave -valuecolwidth 100
configure wave -timelineunits ns

# =========================================================
# 15. RUN SIMULATION
# =========================================================

echo "------------------------------------------------------------"
echo " SIMULATION START"
echo "------------------------------------------------------------"

run -all

# =========================================================
# 16. WAVEFORM ZOOM
# =========================================================

wave zoom full

# =========================================================
# 17. VERIFICATION RESULT
# =========================================================

set TOTAL [examine -radix unsigned \
    sim:/TB_FACT_ALU/test_count]

set PASS [examine -radix unsigned \
    sim:/TB_FACT_ALU/pass_count]

set FAIL [examine -radix unsigned \
    sim:/TB_FACT_ALU/fail_count]

echo "============================================================"
echo " FACT_ALU AUTOMATIC VERIFICATION RESULT"
echo "============================================================"

echo " Total Test Cases : $TOTAL"
echo " PASS Count       : $PASS"
echo " FAIL Count       : $FAIL"

if {$TOTAL == 256 && $PASS == 256 && $FAIL == 0} {

    echo " FINAL RESULT     : PASS"

} else {

    echo " FINAL RESULT     : FAIL"

}

echo "============================================================"

# =========================================================
# END OF FILE
# =========================================================
