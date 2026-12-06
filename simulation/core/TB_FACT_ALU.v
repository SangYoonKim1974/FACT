`timescale 1ns / 1ps

/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : TB_FACT_ALU.v
 * Module Name : TB_FACT_ALU
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer A
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Simulator   : ModelSim
 * DUT         : FACT_ALU
 * Status      : DRAFT
 *
 * Verification
 * 1. Production Count Increment
 * 2. Saturation Logic
 * 3. Target Count Validation
 * 4. Current Target Comparison
 * 5. Next Target Comparison
 * 6. Overflow Detection
 * 7. Exhaustive 256 Input Combinations
 * 8. Automatic PASS / FAIL Checking
 *
 * Revision History
 * V1.0 : Initial Self-Checking Testbench
 * ========================================================= */

module TB_FACT_ALU;

    // =====================================================
    // 1. DUT INPUT SIGNALS
    // =====================================================

    reg [3:0] current_count;
    reg [3:0] target_count;

    // =====================================================
    // 2. DUT OUTPUT SIGNALS
    // =====================================================

    wire [3:0] next_count;

    wire target_valid;
    wire target_reached;
    wire next_reached;
    wire overflow;

    // =====================================================
    // 3. EXPECTED RESULT SIGNALS
    // =====================================================

    reg [3:0] expected_next_count;

    reg expected_target_valid;
    reg expected_target_reached;
    reg expected_next_reached;
    reg expected_overflow;

    // =====================================================
    // 4. TEST CONTROL VARIABLES
    // =====================================================

    integer current_index;
    integer target_index;

    integer test_count;
    integer pass_count;
    integer fail_count;

    integer expected_count_integer;

    // =====================================================
    // 5. DUT INSTANCE
    // =====================================================

    FACT_ALU u_fact_alu (

        .current_count  (current_count),
        .target_count   (target_count),

        .next_count     (next_count),
        .target_valid   (target_valid),
        .target_reached (target_reached),
        .next_reached   (next_reached),
        .overflow       (overflow)

    );

    // =====================================================
    // 6. TEST TASK
    // =====================================================

    task check_result;

        input [3:0] test_current;
        input [3:0] test_target;

        begin

            // ---------------------------------------------
            // Apply Test Inputs
            // ---------------------------------------------

            current_count = test_current;
            target_count  = test_target;

            // ---------------------------------------------
            // Calculate Expected Next Count
            // ---------------------------------------------

            expected_count_integer = test_current;
            expected_count_integer =
                expected_count_integer + 1;

            if (expected_count_integer > 15)
                expected_count_integer = 15;

            expected_next_count =
                expected_count_integer[3:0];

            // ---------------------------------------------
            // Calculate Expected Target Valid
            // ---------------------------------------------

            if (test_target == 0)
                expected_target_valid = 1'b0;
            else
                expected_target_valid = 1'b1;

            // ---------------------------------------------
            // Calculate Expected Target Reached
            // ---------------------------------------------

            expected_target_reached = 1'b0;

            if (expected_target_valid)
            begin
                if (test_current >= test_target)
                    expected_target_reached = 1'b1;
            end

            // ---------------------------------------------
            // Calculate Expected Next Reached
            // ---------------------------------------------

            expected_next_reached = 1'b0;

            if (expected_target_valid)
            begin
                if (expected_next_count >= test_target)
                    expected_next_reached = 1'b1;
            end

            // ---------------------------------------------
            // Calculate Expected Overflow
            // ---------------------------------------------

            if (test_current == 15)
                expected_overflow = 1'b1;
            else
                expected_overflow = 1'b0;

            // ---------------------------------------------
            // Wait for Combinational Logic
            // ---------------------------------------------

            #10;

            // ---------------------------------------------
            // Increase Test Counter
            // ---------------------------------------------

            test_count = test_count + 1;

            // ---------------------------------------------
            // Automatic Result Comparison
            // ---------------------------------------------

            if (
                (next_count === expected_next_count) &&
                (target_valid === expected_target_valid) &&
                (target_reached === expected_target_reached) &&
                (next_reached === expected_next_reached) &&
                (overflow === expected_overflow)
            )
            begin

                pass_count = pass_count + 1;

                $display(
                    "[PASS] TC-ALU-%03d CUR=%02d TGT=%02d NEXT=%02d VALID=%b REACHED=%b NEXT_REACHED=%b OVF=%b",
                    test_count,
                    current_count,
                    target_count,
                    next_count,
                    target_valid,
                    target_reached,
                    next_reached,
                    overflow
                );

            end

            else
            begin

                fail_count = fail_count + 1;

                $display(
                    "[FAIL] TC-ALU-%03d",
                    test_count
                );

                $display(
                    "       INPUT    : CUR=%d TGT=%d",
                    current_count,
                    target_count
                );

                $display(
                    "       EXPECTED : NEXT=%d VALID=%b REACHED=%b NEXT_REACHED=%b OVF=%b",
                    expected_next_count,
                    expected_target_valid,
                    expected_target_reached,
                    expected_next_reached,
                    expected_overflow
                );

                $display(
                    "       ACTUAL   : NEXT=%d VALID=%b REACHED=%b NEXT_REACHED=%b OVF=%b",
                    next_count,
                    target_valid,
                    target_reached,
                    next_reached,
                    overflow
                );

            end

        end

    endtask

    // =====================================================
    // 7. MAIN TEST SEQUENCE
    // =====================================================

    initial
    begin

        // ---------------------------------------------
        // Initialize Signals
        // ---------------------------------------------

        current_count = 4'd0;
        target_count  = 4'd0;

        expected_next_count     = 4'd0;
        expected_target_valid   = 1'b0;
        expected_target_reached = 1'b0;
        expected_next_reached   = 1'b0;
        expected_overflow       = 1'b0;

        test_count = 0;
        pass_count = 0;
        fail_count = 0;

        expected_count_integer = 0;

        // ---------------------------------------------
        // Display Test Information
        // ---------------------------------------------

        $display("");
        $display("============================================================");
        $display(" F.A.C.T. FACT_ALU RTL VERIFICATION");
        $display("============================================================");

        $display(" Module     : FACT_ALU");
        $display(" Testbench  : TB_FACT_ALU");
        $display(" Version    : V1.0");
        $display(" Developer  : A");
        $display(" Test Type  : Exhaustive Self-Checking Test");
        $display(" Test Cases : 256");

        $display("============================================================");
        $display("");

        // ---------------------------------------------
        // Exhaustive Test
        // Current Count : 0 ~ 15
        // Target Count  : 0 ~ 15
        // ---------------------------------------------

        for (
            current_index = 0;
            current_index < 16;
            current_index = current_index + 1
        )
        begin

            for (
                target_index = 0;
                target_index < 16;
                target_index = target_index + 1
            )
            begin

                check_result(
                    current_index[3:0],
                    target_index[3:0]
                );

            end

        end

        // ---------------------------------------------
        // Display Test Summary
        // ---------------------------------------------

        $display("");
        $display("============================================================");
        $display(" FACT_ALU TEST SUMMARY");
        $display("============================================================");

        $display(
            " Total Test Cases : %0d",
            test_count
        );

        $display(
            " PASS Count       : %0d",
            pass_count
        );

        $display(
            " FAIL Count       : %0d",
            fail_count
        );

        $display("------------------------------------------------------------");

        // ---------------------------------------------
        // Final Test Result
        // ---------------------------------------------

        if (
            (fail_count == 0) &&
            (pass_count == 256) &&
            (test_count == 256)
        )
        begin

            $display(" FINAL RESULT     : PASS");

        end

        else
        begin

            $display(" FINAL RESULT     : FAIL");

        end

        $display("============================================================");
        $display("");

        // ---------------------------------------------
        // Finish Simulation
        // ---------------------------------------------

        $finish;

    end

    // =====================================================
    // 8. SIMULATION TIMEOUT
    // =====================================================

    initial
    begin

        #10000;

        $display("");
        $display("[ERROR] SIMULATION TIMEOUT");
        $display(" FINAL RESULT : FAIL");

        $finish;

    end

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
