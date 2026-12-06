/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : TB_FACT_TIMER.v
 * Module Name : TB_FACT_TIMER
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer B
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Tool        : ModelSim
 * DUT         : FACT_TIMER
 * Status      : DRAFT
 *
 * Function
 * ---------------------------------------------------------
 * 1. System clock generation
 * 2. Hardware reset verification
 * 3. Debounce enable verification
 * 4. Segment scan enable verification
 * 5. Motor step enable verification
 * 6. PIEZO tick enable verification
 * 7. LCD tick enable verification
 * 8. Enable pulse width verification
 * 9. Counter wrap-around verification
 * 10. Runtime reset verification
 * 11. Invalid parameter verification
 * 12. Repeated operation verification
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial self-checking testbench
 * ========================================================= */

`timescale 1ns / 1ps

module TB_FACT_TIMER;

    // =====================================================
    // 1. SIMULATION PARAMETER
    // =====================================================

    localparam integer CLK_FREQ_HZ      = 10000;

    localparam integer DEBOUNCE_TICK_HZ = 1000;
    localparam integer SEG_SCAN_HZ      = 500;
    localparam integer MOTOR_STEP_HZ    = 100;
    localparam integer PIEZO_TICK_HZ    = 2000;
    localparam integer LCD_TICK_HZ      = 5000;

    localparam integer CLK_PERIOD_NS   = 100000;
    localparam integer CLK_HALF_NS     = 50000;

    localparam integer DEBOUNCE_DIV    = 10;
    localparam integer SCAN_DIV        = 20;
    localparam integer MOTOR_DIV       = 100;
    localparam integer PIEZO_DIV       = 5;
    localparam integer LCD_DIV         = 2;

    // =====================================================
    // 2. INPUT SIGNAL
    // =====================================================

    reg CLK;
    reg RESETN;

    // =====================================================
    // 3. NORMAL DUT OUTPUT
    // =====================================================

    wire debounce_en;
    wire scan_en;
    wire motor_step_en;
    wire piezo_tick_en;
    wire lcd_tick_en;

    // =====================================================
    // 4. INVALID PARAMETER DUT OUTPUT
    // =====================================================

    wire invalid_debounce_en;
    wire invalid_scan_en;
    wire invalid_motor_en;
    wire invalid_piezo_en;
    wire invalid_lcd_en;

    // Mixed valid and invalid parameter DUT

    wire mixed_debounce_en;
    wire mixed_scan_en;
    wire mixed_motor_en;
    wire mixed_piezo_en;
    wire mixed_lcd_en;

    // =====================================================
    // 5. TEST RESULT COUNTER
    // =====================================================

    integer total_count;
    integer pass_count;
    integer fail_count;

    integer cycle_count;
    integer i;

    integer debounce_count;
    integer scan_count;
    integer motor_count;
    integer piezo_count;
    integer lcd_count;

    // =====================================================
    // 6. EXPECTED OUTPUT
    // =====================================================

    reg expected_debounce;
    reg expected_scan;
    reg expected_motor;
    reg expected_piezo;
    reg expected_lcd;

    // =====================================================
    // 7. TEST STATUS FLAG
    // =====================================================

    reg debounce_ok;
    reg scan_ok;
    reg motor_ok;
    reg piezo_ok;
    reg lcd_ok;

    reg pulse_width_ok;
    reg wrap_ok;
    reg repeat_ok;
    reg invalid_ok;
    reg restart_ok;

    reg prev_debounce;
    reg prev_scan;
    reg prev_motor;
    reg prev_piezo;
    reg prev_lcd;

    // =====================================================
    // 8. NORMAL DUT INSTANTIATION
    // =====================================================

    FACT_TIMER #(

        .CLK_FREQ_HZ      (CLK_FREQ_HZ),
        .DEBOUNCE_TICK_HZ (DEBOUNCE_TICK_HZ),
        .SEG_SCAN_HZ      (SEG_SCAN_HZ),
        .MOTOR_STEP_HZ    (MOTOR_STEP_HZ),
        .PIEZO_TICK_HZ    (PIEZO_TICK_HZ),
        .LCD_TICK_HZ      (LCD_TICK_HZ)

    ) u_fact_timer (

        .CLK           (CLK),
        .RESETN        (RESETN),

        .debounce_en   (debounce_en),
        .scan_en       (scan_en),
        .motor_step_en (motor_step_en),
        .piezo_tick_en (piezo_tick_en),
        .lcd_tick_en   (lcd_tick_en)

    );

    // =====================================================
    // 9. INVALID CLOCK DUT
    // =====================================================

    FACT_TIMER #(

        .CLK_FREQ_HZ (0)

    ) u_invalid_timer (

        .CLK           (CLK),
        .RESETN        (RESETN),

        .debounce_en   (invalid_debounce_en),
        .scan_en       (invalid_scan_en),
        .motor_step_en (invalid_motor_en),
        .piezo_tick_en (invalid_piezo_en),
        .lcd_tick_en   (invalid_lcd_en)

    );

    // =====================================================
    // 10. MIXED PARAMETER DUT
    // =====================================================

    FACT_TIMER #(

        .CLK_FREQ_HZ      (10000),

        .DEBOUNCE_TICK_HZ (0),
        .SEG_SCAN_HZ      (-1),
        .MOTOR_STEP_HZ    (20000),
        .PIEZO_TICK_HZ    (2000),
        .LCD_TICK_HZ      (10000)

    ) u_mixed_timer (

        .CLK           (CLK),
        .RESETN        (RESETN),

        .debounce_en   (mixed_debounce_en),
        .scan_en       (mixed_scan_en),
        .motor_step_en (mixed_motor_en),
        .piezo_tick_en (mixed_piezo_en),
        .lcd_tick_en   (mixed_lcd_en)

    );

    // =====================================================
    // 11. CLOCK GENERATOR
    // =====================================================

    initial
    begin

        CLK = 1'b0;

    end

    always #(CLK_HALF_NS)
    begin

        CLK = ~CLK;

    end

    // =====================================================
    // 12. TEST RESULT TASK
    // =====================================================

    task check_result;

        input [8*80-1:0] test_name;
        input condition;

        begin

            total_count = total_count + 1;

            if (condition === 1'b1)
            begin

                pass_count = pass_count + 1;

                $display(
                    "[PASS] %0s",
                    test_name
                );

            end

            else
            begin

                fail_count = fail_count + 1;

                $display(
                    "[FAIL] %0s",
                    test_name
                );

            end

        end

    endtask

    // =====================================================
    // 13. RESET CHECK FUNCTION
    // =====================================================

    function all_outputs_zero;

        input d;
        input s;
        input m;
        input p;
        input l;

        begin

            all_outputs_zero =
                ({d, s, m, p, l} === 5'b00000);

        end

    endfunction

    // =====================================================
    // 14. EXPECTED VALUE GENERATOR
    // =====================================================

    task generate_expected;

        input integer current_cycle;

        begin

            expected_debounce =
                ((current_cycle % DEBOUNCE_DIV) == 0);

            expected_scan =
                ((current_cycle % SCAN_DIV) == 0);

            expected_motor =
                ((current_cycle % MOTOR_DIV) == 0);

            expected_piezo =
                ((current_cycle % PIEZO_DIV) == 0);

            expected_lcd =
                ((current_cycle % LCD_DIV) == 0);

        end

    endtask

    // =====================================================
    // 15. INITIAL TEST SEQUENCE
    // =====================================================

    initial
    begin

        // -------------------------------------------------
        // 15.1. Initialization
        // -------------------------------------------------

        RESETN = 1'b0;

        total_count = 0;
        pass_count  = 0;
        fail_count  = 0;

        cycle_count = 0;

        debounce_count = 0;
        scan_count     = 0;
        motor_count    = 0;
        piezo_count    = 0;
        lcd_count      = 0;

        debounce_ok    = 1'b1;
        scan_ok        = 1'b1;
        motor_ok       = 1'b1;
        piezo_ok       = 1'b1;
        lcd_ok         = 1'b1;

        pulse_width_ok = 1'b1;
        wrap_ok        = 1'b1;
        repeat_ok      = 1'b1;
        invalid_ok     = 1'b1;
        restart_ok     = 1'b1;

        prev_debounce  = 1'b0;
        prev_scan      = 1'b0;
        prev_motor     = 1'b0;
        prev_piezo     = 1'b0;
        prev_lcd       = 1'b0;

        expected_debounce = 1'b0;
        expected_scan     = 1'b0;
        expected_motor    = 1'b0;
        expected_piezo    = 1'b0;
        expected_lcd      = 1'b0;

        $display("");
        $display("========================================");
        $display(" F.A.C.T. FACT_TIMER VERIFICATION");
        $display(" Version : V1.0");
        $display(" Developer : B");
        $display("========================================");
        $display("");

        $display("CLK_FREQ_HZ      = %0d", CLK_FREQ_HZ);
        $display("DEBOUNCE_DIV     = %0d", DEBOUNCE_DIV);
        $display("SCAN_DIV         = %0d", SCAN_DIV);
        $display("MOTOR_DIV        = %0d", MOTOR_DIV);
        $display("PIEZO_DIV        = %0d", PIEZO_DIV);
        $display("LCD_DIV          = %0d", LCD_DIV);
        $display("");

        // -------------------------------------------------
        // TC-TIMER-001
        // Hardware Reset
        // -------------------------------------------------

        repeat (3)
            @(posedge CLK);

        #1;

        check_result(

            "TC-TIMER-001 Hardware Reset",

            all_outputs_zero(
                debounce_en,
                scan_en,
                motor_step_en,
                piezo_tick_en,
                lcd_tick_en
            )

        );

        // -------------------------------------------------
        // TC-TIMER-002
        // Reset Release
        // -------------------------------------------------

        @(negedge CLK);

        RESETN = 1'b1;

        @(posedge CLK);

        #1;

        cycle_count = 1;

        generate_expected(cycle_count);

        check_result(

            "TC-TIMER-002 Reset Release",

            all_outputs_zero(
                debounce_en,
                scan_en,
                motor_step_en,
                piezo_tick_en,
                lcd_tick_en
            )

        );

        // -------------------------------------------------
        // 15.2. Main Verification Loop
        // -------------------------------------------------
        // Verify 1000 system clock cycles.
        // -------------------------------------------------

        for (i = 1; i <= 1000; i = i + 1)
        begin

            if (i != 1)
            begin

                @(posedge CLK);

                #1;

                cycle_count = cycle_count + 1;

            end

            generate_expected(cycle_count);

            // ---------------------------------------------
            // Debounce Enable
            // ---------------------------------------------

            if (debounce_en !== expected_debounce)
            begin

                debounce_ok = 1'b0;

                $display(
                    "[ERROR] Debounce mismatch: cycle=%0d",
                    cycle_count
                );

            end

            // ---------------------------------------------
            // Segment Scan Enable
            // ---------------------------------------------

            if (scan_en !== expected_scan)
            begin

                scan_ok = 1'b0;

                $display(
                    "[ERROR] Scan mismatch: cycle=%0d",
                    cycle_count
                );

            end

            // ---------------------------------------------
            // Motor Step Enable
            // ---------------------------------------------

            if (motor_step_en !== expected_motor)
            begin

                motor_ok = 1'b0;

                $display(
                    "[ERROR] Motor mismatch: cycle=%0d",
                    cycle_count
                );

            end

            // ---------------------------------------------
            // PIEZO Enable
            // ---------------------------------------------

            if (piezo_tick_en !== expected_piezo)
            begin

                piezo_ok = 1'b0;

                $display(
                    "[ERROR] PIEZO mismatch: cycle=%0d",
                    cycle_count
                );

            end

            // ---------------------------------------------
            // LCD Enable
            // ---------------------------------------------

            if (lcd_tick_en !== expected_lcd)
            begin

                lcd_ok = 1'b0;

                $display(
                    "[ERROR] LCD mismatch: cycle=%0d",
                    cycle_count
                );

            end

            // ---------------------------------------------
            // Enable Pulse Counter
            // ---------------------------------------------

            if (debounce_en === 1'b1)
                debounce_count = debounce_count + 1;

            if (scan_en === 1'b1)
                scan_count = scan_count + 1;

            if (motor_step_en === 1'b1)
                motor_count = motor_count + 1;

            if (piezo_tick_en === 1'b1)
                piezo_count = piezo_count + 1;

            if (lcd_tick_en === 1'b1)
                lcd_count = lcd_count + 1;

            // ---------------------------------------------
            // Pulse Width Verification
            // ---------------------------------------------
            // All normal DUT dividers are greater than 1.
            // ---------------------------------------------

            if ((prev_debounce && debounce_en) ||
                (prev_scan     && scan_en) ||
                (prev_motor    && motor_step_en) ||
                (prev_piezo    && piezo_tick_en) ||
                (prev_lcd      && lcd_tick_en))
            begin

                pulse_width_ok = 1'b0;

            end

            prev_debounce = debounce_en;
            prev_scan     = scan_en;
            prev_motor    = motor_step_en;
            prev_piezo    = piezo_tick_en;
            prev_lcd      = lcd_tick_en;

            // ---------------------------------------------
            // Counter Wrap-Around Verification
            // ---------------------------------------------

            if ((cycle_count % MOTOR_DIV) == 0)
            begin

                if (motor_step_en !== 1'b1)
                    wrap_ok = 1'b0;

            end

            // ---------------------------------------------
            // Invalid Parameter Verification
            // ---------------------------------------------

            if (!all_outputs_zero(
                    invalid_debounce_en,
                    invalid_scan_en,
                    invalid_motor_en,
                    invalid_piezo_en,
                    invalid_lcd_en
                ))
            begin

                invalid_ok = 1'b0;

            end

            // Invalid individual frequency parameters

            if ({mixed_debounce_en,
                 mixed_scan_en,
                 mixed_motor_en} !== 3'b000)
            begin

                invalid_ok = 1'b0;

            end

            // Valid PIEZO output must remain operational.

            if (mixed_piezo_en !== expected_piezo)
                invalid_ok = 1'b0;

            // Divider = 1: enable must remain high.

            if (mixed_lcd_en !== 1'b1)
                invalid_ok = 1'b0;

        end

        // -------------------------------------------------
        // TC-TIMER-003
        // Debounce Enable
        // -------------------------------------------------

        check_result(

            "TC-TIMER-003 Debounce Enable",

            debounce_ok &&
            (debounce_count == 100)

        );

        // -------------------------------------------------
        // TC-TIMER-004
        // Segment Scan Enable
        // -------------------------------------------------

        check_result(

            "TC-TIMER-004 Segment Scan Enable",

            scan_ok &&
            (scan_count == 50)

        );

        // -------------------------------------------------
        // TC-TIMER-005
        // Motor Step Enable
        // -------------------------------------------------

        check_result(

            "TC-TIMER-005 Motor Step Enable",

            motor_ok &&
            (motor_count == 10)

        );

        // -------------------------------------------------
        // TC-TIMER-006
        // PIEZO Tick Enable
        // -------------------------------------------------

        check_result(

            "TC-TIMER-006 PIEZO Tick Enable",

            piezo_ok &&
            (piezo_count == 200)

        );

        // -------------------------------------------------
        // TC-TIMER-007
        // LCD Tick Enable
        // -------------------------------------------------

        check_result(

            "TC-TIMER-007 LCD Tick Enable",

            lcd_ok &&
            (lcd_count == 500)

        );

        // -------------------------------------------------
        // TC-TIMER-008
        // Enable Pulse Width
        // -------------------------------------------------

        check_result(

            "TC-TIMER-008 Enable Pulse Width",

            pulse_width_ok &&
            debounce_ok &&
            scan_ok &&
            motor_ok &&
            piezo_ok &&
            lcd_ok

        );

        // -------------------------------------------------
        // TC-TIMER-009
        // Counter Wrap-Around
        // -------------------------------------------------

        check_result(

            "TC-TIMER-009 Counter Wrap-Around",

            wrap_ok &&
            debounce_ok &&
            scan_ok &&
            motor_ok &&
            piezo_ok &&
            lcd_ok

        );

        // -------------------------------------------------
        // TC-TIMER-010
        // Runtime Reset
        // -------------------------------------------------
        // Reset between clock edges.
        // -------------------------------------------------

        @(negedge CLK);

        RESETN = 1'b0;

        #1;

        restart_ok = all_outputs_zero(
            debounce_en,
            scan_en,
            motor_step_en,
            piezo_tick_en,
            lcd_tick_en
        );

        repeat (2)
            @(posedge CLK);

        #1;

        if (!all_outputs_zero(
                debounce_en,
                scan_en,
                motor_step_en,
                piezo_tick_en,
                lcd_tick_en
            ))
        begin

            restart_ok = 1'b0;

        end

        // Release reset and verify fresh timing.

        @(negedge CLK);

        RESETN = 1'b1;

        for (i = 1; i <= 200; i = i + 1)
        begin

            @(posedge CLK);

            #1;

            generate_expected(i);

            if ({debounce_en,
                 scan_en,
                 motor_step_en,
                 piezo_tick_en,
                 lcd_tick_en}

                !==

                {expected_debounce,
                 expected_scan,
                 expected_motor,
                 expected_piezo,
                 expected_lcd})
            begin

                restart_ok = 1'b0;

            end

        end

        check_result(

            "TC-TIMER-010 Runtime Reset and Restart",

            restart_ok

        );

        // -------------------------------------------------
        // TC-TIMER-011
        // Invalid Parameter
        // -------------------------------------------------

        check_result(

            "TC-TIMER-011 Invalid Parameter",

            invalid_ok

        );

        // -------------------------------------------------
        // TC-TIMER-012
        // Repeated Operation
        // -------------------------------------------------

        for (i = 201; i <= 1200; i = i + 1)
        begin

            @(posedge CLK);

            #1;

            generate_expected(i);

            if ({debounce_en,
                 scan_en,
                 motor_step_en,
                 piezo_tick_en,
                 lcd_tick_en}

                !==

                {expected_debounce,
                 expected_scan,
                 expected_motor,
                 expected_piezo,
                 expected_lcd})
            begin

                repeat_ok = 1'b0;

            end

        end

        check_result(

            "TC-TIMER-012 Repeated Operation",

            repeat_ok

        );

        // =================================================
        // 16. ENABLE COUNT SUMMARY
        // =================================================

        $display("");
        $display("========================================");
        $display(" ENABLE COUNT SUMMARY");
        $display(" First 1000 Clock Cycles");
        $display("========================================");

        $display(
            "Debounce : Expected=100, Actual=%0d",
            debounce_count
        );

        $display(
            "Scan     : Expected=50, Actual=%0d",
            scan_count
        );

        $display(
            "Motor    : Expected=10, Actual=%0d",
            motor_count
        );

        $display(
            "PIEZO    : Expected=200, Actual=%0d",
            piezo_count
        );

        $display(
            "LCD      : Expected=500, Actual=%0d",
            lcd_count
        );

        // =================================================
        // 17. FINAL TEST RESULT
        // =================================================

        $display("");
        $display("========================================");
        $display(" FACT_TIMER FINAL TEST RESULT");
        $display("========================================");

        $display("Total Test Cases : %0d", total_count);
        $display("PASS Count       : %0d", pass_count);
        $display("FAIL Count       : %0d", fail_count);

        if ((fail_count == 0) &&
            (total_count == 12) &&
            (pass_count == 12))
        begin

            $display("FINAL RESULT     : PASS");

        end

        else
        begin

            $display("FINAL RESULT     : FAIL");

        end

        $display("========================================");
        $display("");

        $finish;

    end

    // =====================================================
    // 18. SIMULATION TIMEOUT
    // =====================================================

    initial
    begin

        #500000000;

        $display("");
        $display("========================================");
        $display("[FAIL] SIMULATION TIMEOUT");
        $display("FINAL RESULT : FAIL");
        $display("========================================");

        $finish;

    end

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
