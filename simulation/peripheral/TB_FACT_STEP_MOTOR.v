`timescale 1ns / 1ps

/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : TB_FACT_STEP_MOTOR.v
 * Module Name : TB_FACT_STEP_MOTOR
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer B
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Simulator   : ModelSim
 * DUT         : FACT_STEP_MOTOR
 * Status      : DRAFT
 *
 * Function
 * ---------------------------------------------------------
 * 1. Hardware reset verification
 * 2. Motor enable verification
 * 3. CW half-step sequence verification
 * 4. CCW half-step sequence verification
 * 5. Forward and reverse wrap-around
 * 6. Motor stop verification
 * 7. Stop priority verification
 * 8. Step position retention verification
 * 9. Motor restart verification
 * 10. Direction change verification
 * 11. Runtime reset verification
 * 12. Repeated operation verification
 * 13. Disabled step input verification
 * 14. Automatic PASS / FAIL comparison
 * 15. Simulation result summary
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial self-checking testbench
 * ========================================================= */

module TB_FACT_STEP_MOTOR;

    // =====================================================
    // 1. TESTBENCH PARAMETER
    // =====================================================

    parameter integer CLK_PERIOD = 20;

    localparam DIR_CW  = 1'b0;
    localparam DIR_CCW = 1'b1;

    localparam [3:0] MOTOR_OFF = 4'b0000;

    // =====================================================
    // 2. DUT INPUT SIGNAL
    // =====================================================

    reg CLK;
    reg RESETN;

    reg motor_step_en;
    reg motor_enable;
    reg motor_dir;

    // =====================================================
    // 3. DUT OUTPUT SIGNAL
    // =====================================================

    wire [3:0] MOTOR_DATA;

    // =====================================================
    // 4. TEST CONTROL VARIABLE
    // =====================================================

    integer total_count;
    integer pass_count;
    integer fail_count;

    integer test_errors;

    integer i;
    integer j;

    reg [3:0] cw_pattern [0:7];
    reg [3:0] ccw_pattern [0:7];

    // =====================================================
    // 5. DUT INSTANTIATION
    // =====================================================

    FACT_STEP_MOTOR #(

        .MOTOR_OFF_PATTERN (MOTOR_OFF)

    ) DUT (

        .CLK           (CLK),
        .RESETN        (RESETN),

        .motor_step_en (motor_step_en),
        .motor_enable  (motor_enable),
        .motor_dir     (motor_dir),

        .MOTOR_DATA    (MOTOR_DATA)

    );

    // =====================================================
    // 6. CLOCK GENERATOR
    // =====================================================
    //
    // Clock Period : 20 ns
    // Frequency    : 50 MHz
    //
    // =====================================================

    initial
    begin

        CLK = 1'b0;

    end

    always #(CLK_PERIOD / 2)
    begin

        CLK = ~CLK;

    end

    // =====================================================
    // 7. TEST START TASK
    // =====================================================

    task begin_test;

        input integer test_id;

        begin

            test_errors = 0;

            $display("");
            $display("----------------------------------------");
            $display("TC-MOTOR-%03d START", test_id);
            $display("----------------------------------------");

        end

    endtask

    // =====================================================
    // 8. OUTPUT COMPARISON TASK
    // =====================================================

    task check_output;

        input [3:0] expected;

        begin

            if (MOTOR_DATA === expected)
            begin

                $display(
                    "[OK] Expected=%b Actual=%b Time=%0t",
                    expected,
                    MOTOR_DATA,
                    $time
                );

            end

            else
            begin

                test_errors = test_errors + 1;

                $display(
                    "[ERROR] Expected=%b Actual=%b Time=%0t",
                    expected,
                    MOTOR_DATA,
                    $time
                );

            end

        end

    endtask

    // =====================================================
    // 9. TEST RESULT TASK
    // =====================================================

    task end_test;

        input integer test_id;

        begin

            total_count = total_count + 1;

            if (test_errors == 0)
            begin

                pass_count = pass_count + 1;

                $display(
                    "[PASS] TC-MOTOR-%03d",
                    test_id
                );

            end

            else
            begin

                fail_count = fail_count + 1;

                $display(
                    "[FAIL] TC-MOTOR-%03d Errors=%0d",
                    test_id,
                    test_errors
                );

            end

        end

    endtask

    // =====================================================
    // 10. CLOCK WAIT TASK
    // =====================================================

    task wait_clock;

        input integer cycles;

        integer k;

        begin

            for (k = 0; k < cycles; k = k + 1)
            begin

                @(posedge CLK);
                #1;

            end

        end

    endtask

    // =====================================================
    // 11. HARDWARE RESET TASK
    // =====================================================

    task apply_reset;

        begin

            @(negedge CLK);

            RESETN        = 1'b0;
            motor_enable  = 1'b0;
            motor_step_en = 1'b0;
            motor_dir     = DIR_CW;

            wait_clock(3);

            @(negedge CLK);

            RESETN = 1'b1;

            wait_clock(1);

        end

    endtask

    // =====================================================
    // 12. MOTOR START TASK
    // =====================================================

    task start_motor;

        input direction;

        begin

            @(negedge CLK);

            motor_dir     = direction;
            motor_enable  = 1'b1;
            motor_step_en = 1'b0;

            wait_clock(1);

        end

    endtask

    // =====================================================
    // 13. MOTOR STOP TASK
    // =====================================================

    task stop_motor;

        begin

            @(negedge CLK);

            motor_enable  = 1'b0;
            motor_step_en = 1'b0;

            wait_clock(1);

        end

    endtask

    // =====================================================
    // 14. SINGLE STEP TASK
    // =====================================================

    task single_step;

        begin

            @(negedge CLK);

            motor_step_en = 1'b1;

            wait_clock(1);

            @(negedge CLK);

            motor_step_en = 1'b0;

        end

    endtask

    // =====================================================
    // 15. MAIN TEST SEQUENCE
    // =====================================================

    initial
    begin

        // -------------------------------------------------
        // 15.1. INITIALIZATION
        // -------------------------------------------------

        RESETN        = 1'b1;
        motor_enable  = 1'b0;
        motor_step_en = 1'b0;
        motor_dir     = DIR_CW;

        total_count = 0;
        pass_count  = 0;
        fail_count  = 0;

        test_errors = 0;

        // -------------------------------------------------
        // 15.2. EXPECTED CW PATTERN
        // -------------------------------------------------

        cw_pattern[0] = 4'b1100;
        cw_pattern[1] = 4'b0100;
        cw_pattern[2] = 4'b0110;
        cw_pattern[3] = 4'b0010;
        cw_pattern[4] = 4'b0011;
        cw_pattern[5] = 4'b0001;
        cw_pattern[6] = 4'b1001;
        cw_pattern[7] = 4'b1000;

        // -------------------------------------------------
        // 15.3. EXPECTED CCW PATTERN
        // -------------------------------------------------

        ccw_pattern[0] = 4'b1100;
        ccw_pattern[1] = 4'b1000;
        ccw_pattern[2] = 4'b1001;
        ccw_pattern[3] = 4'b0001;
        ccw_pattern[4] = 4'b0011;
        ccw_pattern[5] = 4'b0010;
        ccw_pattern[6] = 4'b0110;
        ccw_pattern[7] = 4'b0100;

        $display("");
        $display("========================================");
        $display(" F.A.C.T. STEP MOTOR VERIFICATION");
        $display(" TB_FACT_STEP_MOTOR V1.0");
        $display("========================================");

        // =================================================
        // TC-MOTOR-001 : HARDWARE RESET
        // =================================================

        begin_test(1);

        @(negedge CLK);

        RESETN = 1'b0;

        #1;

        check_output(MOTOR_OFF);

        wait_clock(3);

        check_output(MOTOR_OFF);

        end_test(1);

        // =================================================
        // TC-MOTOR-002 : RESET RELEASE
        // =================================================

        begin_test(2);

        @(negedge CLK);

        RESETN = 1'b1;

        wait_clock(5);

        check_output(MOTOR_OFF);

        end_test(2);

        // =================================================
        // TC-MOTOR-003 : MOTOR ENABLE
        // =================================================

        begin_test(3);

        apply_reset;

        start_motor(DIR_CW);

        check_output(4'b1100);

        end_test(3);

        // =================================================
        // TC-MOTOR-004 : CW SEQUENCE
        // =================================================

        begin_test(4);

        apply_reset;

        start_motor(DIR_CW);

        check_output(cw_pattern[0]);

        for (i = 1; i < 8; i = i + 1)
        begin

            single_step;

            check_output(cw_pattern[i]);

        end

        end_test(4);

        // =================================================
        // TC-MOTOR-005 : CCW SEQUENCE
        // =================================================

        begin_test(5);

        apply_reset;

        start_motor(DIR_CCW);

        check_output(ccw_pattern[0]);

        for (i = 1; i < 8; i = i + 1)
        begin

            single_step;

            check_output(ccw_pattern[i]);

        end

        end_test(5);

        // =================================================
        // TC-MOTOR-006 : CW WRAP-AROUND
        // =================================================

        begin_test(6);

        apply_reset;

        start_motor(DIR_CW);

        for (i = 0; i < 7; i = i + 1)
        begin

            single_step;

        end

        check_output(4'b1000);

        single_step;

        check_output(4'b1100);

        end_test(6);

        // =================================================
        // TC-MOTOR-007 : CCW WRAP-AROUND
        // =================================================

        begin_test(7);

        apply_reset;

        start_motor(DIR_CCW);

        check_output(4'b1100);

        single_step;

        check_output(4'b1000);

        end_test(7);

        // =================================================
        // TC-MOTOR-008 : STEP ENABLE LOW
        // =================================================

        begin_test(8);

        apply_reset;

        start_motor(DIR_CW);

        single_step;

        check_output(4'b0100);

        wait_clock(20);

        check_output(4'b0100);

        end_test(8);

        // =================================================
        // TC-MOTOR-009 : MOTOR STOP
        // =================================================

        begin_test(9);

        apply_reset;

        start_motor(DIR_CW);

        single_step;

        check_output(4'b0100);

        stop_motor;

        check_output(MOTOR_OFF);

        wait_clock(10);

        check_output(MOTOR_OFF);

        end_test(9);

        // =================================================
        // TC-MOTOR-010 : STOP PRIORITY
        // =================================================

        begin_test(10);

        apply_reset;

        start_motor(DIR_CW);

        single_step;

        check_output(4'b0100);

        @(negedge CLK);

        motor_enable  = 1'b0;
        motor_step_en = 1'b1;

        wait_clock(1);

        check_output(MOTOR_OFF);

        @(negedge CLK);

        motor_step_en = 1'b0;

        start_motor(DIR_CW);

        check_output(4'b0100);

        end_test(10);

        // =================================================
        // TC-MOTOR-011 : STOP POSITION RETENTION
        // =================================================

        begin_test(11);

        apply_reset;

        start_motor(DIR_CW);

        single_step;
        single_step;
        single_step;

        check_output(4'b0010);

        stop_motor;

        check_output(MOTOR_OFF);

        wait_clock(10);

        if (DUT.step_index !== 3'd3)
        begin

            test_errors = test_errors + 1;

            $display(
                "[ERROR] Step index not retained"
            );

        end

        else
        begin

            $display(
                "[OK] Step index retained: %0d",
                DUT.step_index
            );

        end

        end_test(11);

        // =================================================
        // TC-MOTOR-012 : MOTOR RESTART
        // =================================================

        begin_test(12);

        apply_reset;

        start_motor(DIR_CW);

        single_step;
        single_step;
        single_step;

        check_output(4'b0010);

        stop_motor;

        check_output(MOTOR_OFF);

        start_motor(DIR_CW);

        check_output(4'b0010);

        single_step;

        check_output(4'b0011);

        end_test(12);

        // =================================================
        // TC-MOTOR-013 : DIRECTION CHANGE
        // =================================================

        begin_test(13);

        apply_reset;

        start_motor(DIR_CW);

        single_step;
        single_step;
        single_step;

        check_output(4'b0010);

        @(negedge CLK);

        motor_dir = DIR_CCW;

        wait_clock(1);

        check_output(4'b0010);

        single_step;

        check_output(4'b0110);

        single_step;

        check_output(4'b0100);

        single_step;

        check_output(4'b1100);

        end_test(13);

        // =================================================
        // TC-MOTOR-014 : RUNTIME RESET
        // =================================================

        begin_test(14);

        apply_reset;

        start_motor(DIR_CW);

        single_step;
        single_step;

        check_output(4'b0110);

        // Assert reset between clock edges.
        #2;

        RESETN = 1'b0;

        #1;

        check_output(MOTOR_OFF);

        if (DUT.step_index !== 3'd0)
        begin

            test_errors = test_errors + 1;

            $display(
                "[ERROR] Step index reset failed"
            );

        end

        else
        begin

            $display(
                "[OK] Step index reset completed"
            );

        end

        @(negedge CLK);

        motor_enable  = 1'b0;
        motor_step_en = 1'b0;

        wait_clock(2);

        @(negedge CLK);

        RESETN = 1'b1;

        wait_clock(1);

        check_output(MOTOR_OFF);

        end_test(14);

        // =================================================
        // TC-MOTOR-015 : REPEATED OPERATION
        // =================================================

        begin_test(15);

        apply_reset;

        start_motor(DIR_CW);

        check_output(cw_pattern[0]);

        // Three complete electrical cycles in CW.

        for (j = 0; j < 3; j = j + 1)
        begin

            for (i = 1; i <= 8; i = i + 1)
            begin

                single_step;

                check_output(cw_pattern[i % 8]);

            end

        end

        stop_motor;

        check_output(MOTOR_OFF);

        start_motor(DIR_CCW);

        check_output(ccw_pattern[0]);

        // Three complete electrical cycles in CCW.

        for (j = 0; j < 3; j = j + 1)
        begin

            for (i = 1; i <= 8; i = i + 1)
            begin

                single_step;

                check_output(ccw_pattern[i % 8]);

            end

        end

        stop_motor;

        check_output(MOTOR_OFF);

        end_test(15);

        // =================================================
        // TC-MOTOR-016 : DISABLED STEP INPUT
        // =================================================

        begin_test(16);

        apply_reset;

        for (i = 0; i < 10; i = i + 1)
        begin

            single_step;

            check_output(MOTOR_OFF);

        end

        if (DUT.step_index !== 3'd0)
        begin

            test_errors = test_errors + 1;

            $display(
                "[ERROR] Step advanced while disabled"
            );

        end

        else
        begin

            $display(
                "[OK] Disabled step input ignored"
            );

        end

        start_motor(DIR_CW);

        check_output(4'b1100);

        stop_motor;

        check_output(MOTOR_OFF);

        end_test(16);

        // =================================================
        // 16. FINAL TEST SUMMARY
        // =================================================

        $display("");
        $display("========================================");
        $display(" F.A.C.T. VERIFICATION SUMMARY");
        $display(" Module : FACT_STEP_MOTOR");
        $display("========================================");

        $display(
            "Total Test Cases : %0d",
            total_count
        );

        $display(
            "PASS Count       : %0d",
            pass_count
        );

        $display(
            "FAIL Count       : %0d",
            fail_count
        );

        if ((fail_count == 0) &&
            (total_count == 16))
        begin

            $display("FINAL RESULT     : PASS");

        end

        else
        begin

            $display("FINAL RESULT     : FAIL");

        end

        $display("========================================");

        #100;

        $finish;

    end

    // =====================================================
    // 17. SIMULATION TIMEOUT
    // =====================================================

    initial
    begin

        #100000;

        $display("");
        $display("[ERROR] SIMULATION TIMEOUT");
        $display("FINAL RESULT : FAIL");

        $finish;

    end

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
