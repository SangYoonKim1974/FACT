// =========================================================
// Project     : F.A.C.T.
// Module ID   : B-03
// File Name   : TB_FACT_SEG_CTRL.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer B
// Language    : Verilog HDL (Verilog-2001)
// Tool        : ModelSim ALTERA 10.1d
// DUT         : FACT_SEG_CTRL.v V1.0
// Status      : DRAFT
//
// Function
// ---------------------------------------------------------
// 1. Hardware RESET Verification
// 2. Decimal Display Verification
// 3. Binary to BCD Verification
// 4. Leading Zero Verification
// 5. Dynamic Scan Verification
// 6. Display Enable Verification
// 7. Logical RESET Verification
// 8. Frame Buffer Verification
// 9. Output Polarity Verification
// 10. Inter-Digit Blanking Verification
// 11. Exhaustive Count Verification (0 ~ 255)
// 12. Repeated RESET Verification
// 13. Automatic PASS / FAIL Reporting
//
// Total Test Cases : 35
// =========================================================

`timescale 1ns / 1ps


module TB_FACT_SEG_CTRL;


    // =====================================================
    // 1. SIMULATION PARAMETER
    // =====================================================

    parameter CLK_PERIOD = 20;

    parameter SCAN_INTERVAL_CLKS = 10;

    parameter TOTAL_TEST_CASES = 35;

    parameter WATCHDOG_TIME_NS = 10000000;


    // =====================================================
    // 2. DUT INPUT SIGNAL
    // =====================================================

    reg CLK;

    reg RESETN;

    reg cmd_reset;

    reg scan_tick_en;

    reg display_en;

    reg [7:0] count_data;


    // =====================================================
    // 3. DUT OUTPUT SIGNAL
    // =====================================================

    // DUT 1 : Active-Low / Leading Zero Blank

    wire [7:0] SEG;

    wire [5:0] DIGIT;


    // DUT 2 : Active-High / Leading Zero Blank

    wire [7:0] SEG_AH;

    wire [5:0] DIGIT_AH;


    // DUT 3 : Active-Low / Leading Zero Display

    wire [7:0] SEG_LZ;

    wire [5:0] DIGIT_LZ;


    // =====================================================
    // 4. TEST CONTROL SIGNAL
    // =====================================================

    integer test_count;

    integer pass_count;

    integer fail_count;

    integer check_count;

    integer check_pass_count;

    integer check_fail_count;

    integer case_fail_start;

    integer current_test_id;

    integer i;

    integer j;

    integer reset_index;

    integer monitor_error_count;

    integer monitor_error_start;

    reg test_done;

    reg monitor_en;

    reg [255:0] current_test_name;

    reg [2:0] saved_scan_index;

    reg [11:0] saved_bcd;

    reg [11:0] expected_bcd;


    // =====================================================
    // 5. DUT INSTANCE
    // =====================================================

    // -----------------------------------------------------
    // 5.1 Default DUT
    // -----------------------------------------------------

    FACT_SEG_CTRL
    #(
        .SEG_ACTIVE_LOW     (1'b1),
        .DIGIT_ACTIVE_LOW   (1'b1),
        .LEADING_ZERO_BLANK (1'b1)
    )
    DUT
    (
        .CLK          (CLK),
        .RESETN       (RESETN),
        .cmd_reset    (cmd_reset),
        .scan_tick_en (scan_tick_en),
        .display_en   (display_en),
        .count_data   (count_data),
        .SEG          (SEG),
        .DIGIT        (DIGIT)
    );


    // -----------------------------------------------------
    // 5.2 Active-High DUT
    // -----------------------------------------------------

    FACT_SEG_CTRL
    #(
        .SEG_ACTIVE_LOW     (1'b0),
        .DIGIT_ACTIVE_LOW   (1'b0),
        .LEADING_ZERO_BLANK (1'b1)
    )
    DUT_AH
    (
        .CLK          (CLK),
        .RESETN       (RESETN),
        .cmd_reset    (cmd_reset),
        .scan_tick_en (scan_tick_en),
        .display_en   (display_en),
        .count_data   (count_data),
        .SEG          (SEG_AH),
        .DIGIT        (DIGIT_AH)
    );


    // -----------------------------------------------------
    // 5.3 Leading Zero Display DUT
    // -----------------------------------------------------

    FACT_SEG_CTRL
    #(
        .SEG_ACTIVE_LOW     (1'b1),
        .DIGIT_ACTIVE_LOW   (1'b1),
        .LEADING_ZERO_BLANK (1'b0)
    )
    DUT_LZ
    (
        .CLK          (CLK),
        .RESETN       (RESETN),
        .cmd_reset    (cmd_reset),
        .scan_tick_en (scan_tick_en),
        .display_en   (display_en),
        .count_data   (count_data),
        .SEG          (SEG_LZ),
        .DIGIT        (DIGIT_LZ)
    );


    // =====================================================
    // 6. SYSTEM CLOCK GENERATION
    // =====================================================

    initial
    begin

        CLK = 1'b0;

        forever
            #(CLK_PERIOD / 2)
            CLK = ~CLK;

    end


    // =====================================================
    // 7. REFERENCE BCD FUNCTION
    // =====================================================
    //
    // Independent reference model using division
    // and modulo operators.
    //
    // DUT uses Double Dabble conversion.
    // =====================================================

    function [11:0] reference_bcd;

        input [7:0] value;

        reg [3:0] hundreds;

        reg [3:0] tens;

        reg [3:0] ones;

        begin

            hundreds = value / 100;

            tens = (value / 10) % 10;

            ones = value % 10;

            reference_bcd =
                {hundreds, tens, ones};

        end

    endfunction


    // =====================================================
    // 8. REFERENCE SEGMENT FUNCTION
    // =====================================================
    //
    // Active-Low Segment Pattern
    //
    // Bit Order : dp g f e d c b a
    // =====================================================

    function [7:0] reference_segment;

        input [3:0] value;

        begin

            case (value)

                4'd0: reference_segment = 8'hC0;

                4'd1: reference_segment = 8'hF9;

                4'd2: reference_segment = 8'hA4;

                4'd3: reference_segment = 8'hB0;

                4'd4: reference_segment = 8'h99;

                4'd5: reference_segment = 8'h92;

                4'd6: reference_segment = 8'h82;

                4'd7: reference_segment = 8'hF8;

                4'd8: reference_segment = 8'h80;

                4'd9: reference_segment = 8'h90;

                default:
                    reference_segment = 8'hFF;

            endcase

        end

    endfunction


    // =====================================================
    // 9. ONE-HOT OR ZERO CHECK FUNCTION
    // =====================================================

    function onehot_or_zero;

        input [5:0] value;

        begin

            case (value)

                6'b000000,
                6'b000001,
                6'b000010,
                6'b000100,
                6'b001000,
                6'b010000,
                6'b100000:

                    onehot_or_zero = 1'b1;

                default:

                    onehot_or_zero = 1'b0;

            endcase

        end

    endfunction


    // =====================================================
    // 10. TEST START TASK
    // =====================================================

    task begin_test;

        input integer test_id;

        input [255:0] test_name;

        begin

            test_count = test_count + 1;

            current_test_id = test_id;

            current_test_name = test_name;

            case_fail_start = check_fail_count;

            $display("");

            $display(
                "--------------------------------------------------"
            );

            $display(
                "[TC-%02d] %0s",
                test_id,
                test_name
            );

            $display(
                "--------------------------------------------------"
            );

        end

    endtask


    // =====================================================
    // 11. CHECK RESULT TASK
    // =====================================================

    task check_result;

        input condition;

        input [511:0] description;

        begin

            check_count = check_count + 1;

            if (condition === 1'b1)
            begin

                check_pass_count =
                    check_pass_count + 1;

            end

            else
            begin

                check_fail_count =
                    check_fail_count + 1;

                $display(
                    "[CHECK FAIL] TC-%02d : %0s",
                    current_test_id,
                    description
                );

                $display(
                    " Time=%0t Count=%0d Index=%0d",
                    $time,
                    count_data,
                    DUT.scan_index
                );

                $display(
                    " SEG=%02h DIGIT=%06b BCD=%03h",
                    SEG,
                    DIGIT,
                    DUT.display_bcd
                );

            end

        end

    endtask


    // =====================================================
    // 12. TEST END TASK
    // =====================================================

    task end_test;

        begin

            if (check_fail_count == case_fail_start)
            begin

                pass_count = pass_count + 1;

                $display(
                    "[PASS] TC-%02d : %0s",
                    current_test_id,
                    current_test_name
                );

            end

            else
            begin

                fail_count = fail_count + 1;

                $display(
                    "[FAIL] TC-%02d : %0s",
                    current_test_id,
                    current_test_name
                );

            end

        end

    endtask


    // =====================================================
    // 13. WAIT CLOCK TASK
    // =====================================================
    //
    // Wait until nonblocking assignments are completed.
    // =====================================================

    task wait_clocks;

        input integer clock_count;

        integer k;

        begin

            for (k = 0;
                 k < clock_count;
                 k = k + 1)
            begin

                @(posedge CLK);

                #1;

            end

        end

    endtask


    // =====================================================
    // 14. SCAN TICK GENERATION TASK
    // =====================================================
    //
    // One clock enable pulse.
    //
    // Accelerated scan interval:
    // 10 clocks = 200 ns.
    // =====================================================

    task pulse_scan_tick;

        begin

            @(negedge CLK);

            scan_tick_en = 1'b1;

            @(negedge CLK);

            scan_tick_en = 1'b0;

            wait_clocks(SCAN_INTERVAL_CLKS - 1);

        end

    endtask


    // =====================================================
    // 15. HARDWARE RESET TASK
    // =====================================================

    task apply_hardware_reset;

        begin

            @(negedge CLK);

            RESETN = 1'b0;

            scan_tick_en = 1'b0;

            cmd_reset = 1'b0;

            wait_clocks(3);

        end

    endtask


    // =====================================================
    // 16. HARDWARE RESET RELEASE TASK
    // =====================================================

    task release_hardware_reset;

        begin

            @(negedge CLK);

            RESETN = 1'b1;

            wait_clocks(4);

        end

    endtask


    // =====================================================
    // 17. DISPLAY RESTART TASK
    // =====================================================
    //
    // Disable and enable display to capture new count.
    // Scan starts from digit zero.
    // =====================================================

    task restart_display;

        input [7:0] value;

        begin

            @(negedge CLK);

            display_en = 1'b0;

            count_data = value;

            scan_tick_en = 1'b0;

            wait_clocks(2);

            @(negedge CLK);

            display_en = 1'b1;

            wait_clocks(4);

        end

    endtask


    // =====================================================
    // 18. CHECK ALL OUTPUTS OFF TASK
    // =====================================================

    task check_all_off;

        begin

            check_result(
                SEG === 8'hFF,
                "Default SEG must be OFF"
            );

            check_result(
                DIGIT === 6'b111111,
                "Default DIGIT must be OFF"
            );

            check_result(
                SEG_AH === 8'h00,
                "Active-high SEG must be OFF"
            );

            check_result(
                DIGIT_AH === 6'b000000,
                "Active-high DIGIT must be OFF"
            );

            check_result(
                SEG_LZ === 8'hFF,
                "Leading-zero SEG must be OFF"
            );

            check_result(
                DIGIT_LZ === 6'b111111,
                "Leading-zero DIGIT must be OFF"
            );

        end

    endtask


    // =====================================================
    // 19. CHECK SINGLE DIGIT TASK
    // =====================================================

    task check_digit;

        input [7:0] value;

        input integer digit_index;

        input leading_zero_blank;

        input [7:0] actual_seg;

        input [5:0] actual_digit;

        reg [3:0] decimal_digit;

        reg digit_blank;

        reg [7:0] expected_seg;

        reg [5:0] expected_digit;

        begin

            decimal_digit = 4'd0;

            digit_blank = 1'b0;

            case (digit_index)

                0:
                begin

                    decimal_digit = value % 10;

                end

                1:
                begin

                    decimal_digit =
                        (value / 10) % 10;

                    if (leading_zero_blank &&
                        (value < 10))

                        digit_blank = 1'b1;

                end

                2:
                begin

                    decimal_digit = value / 100;

                    if (leading_zero_blank &&
                        (value < 100))

                        digit_blank = 1'b1;

                end

                default:
                begin

                    digit_blank = 1'b1;

                end

            endcase


            if (digit_blank)
            begin

                expected_seg = 8'hFF;

                expected_digit = 6'b111111;

            end

            else
            begin

                expected_seg =
                    reference_segment(decimal_digit);

                expected_digit =
                    ~(6'b000001 << digit_index);

            end


            check_result(
                actual_seg === expected_seg,
                "Segment pattern comparison"
            );

            check_result(
                actual_digit === expected_digit,
                "Digit selection comparison"
            );


            if ((actual_seg !== expected_seg) ||
                (actual_digit !== expected_digit))
            begin

                $display(
                    " Count=%0d DigitIndex=%0d",
                    value,
                    digit_index
                );

                $display(
                    " Expected SEG=%02h DIGIT=%06b",
                    expected_seg,
                    expected_digit
                );

                $display(
                    " Actual   SEG=%02h DIGIT=%06b",
                    actual_seg,
                    actual_digit
                );

            end

        end

    endtask


    // =====================================================
    // 20. CHECK COMPLETE DISPLAY FRAME TASK
    // =====================================================
    //
    // Scan starts from DIGIT_0.
    // Verify all six digit positions.
    // =====================================================

    task check_display_frame;

        input [7:0] value;

        integer digit_index;

        begin

            for (digit_index = 0;
                 digit_index < 6;
                 digit_index = digit_index + 1)
            begin

                check_result(
                    DUT.scan_index === digit_index[2:0],
                    "Scan index comparison"
                );

                check_digit(
                    value,
                    digit_index,
                    1'b1,
                    SEG,
                    DIGIT
                );

                if (digit_index < 5)
                    pulse_scan_tick;

            end

        end

    endtask


    // =====================================================
    // 21. COUNT DISPLAY VERIFICATION TASK
    // =====================================================

    task verify_count;

        input [7:0] value;

        begin

            restart_display(value);

            check_result(
                DUT.count_bcd === reference_bcd(value),
                "Binary to BCD conversion"
            );

            check_result(
                DUT.display_bcd === reference_bcd(value),
                "Frame buffer BCD comparison"
            );

            check_display_frame(value);

        end

    endtask


    // =====================================================
    // 22. AUTOMATIC OUTPUT MONITOR
    // =====================================================
    //
    // Sample outputs after the active clock edge.
    //
    // 1. One-hot or zero digit selection
    // 2. Decimal point always OFF
    // 3. Active-high / Active-low equivalence
    //
    // Monitor errors are included in the final result.
    // =====================================================

    always @(posedge CLK)
    begin

        #2;

        if (monitor_en)
        begin

            if (onehot_or_zero(~DIGIT) !== 1'b1)
            begin

                monitor_error_count =
                    monitor_error_count + 1;

                $display(
                    "[MONITOR FAIL] Invalid DIGIT=%06b Time=%0t",
                    DIGIT,
                    $time
                );

            end


            if (onehot_or_zero(DIGIT_AH) !== 1'b1)
            begin

                monitor_error_count =
                    monitor_error_count + 1;

                $display(
                    "[MONITOR FAIL] Invalid Active-High DIGIT"
                );

            end


            if (onehot_or_zero(~DIGIT_LZ) !== 1'b1)
            begin

                monitor_error_count =
                    monitor_error_count + 1;

                $display(
                    "[MONITOR FAIL] Invalid Leading-Zero DIGIT"
                );

            end


            if ((SEG[7] !== 1'b1) ||
                (SEG_AH[7] !== 1'b0) ||
                (SEG_LZ[7] !== 1'b1))
            begin

                monitor_error_count =
                    monitor_error_count + 1;

                $display(
                    "[MONITOR FAIL] Decimal Point is not OFF"
                );

            end


            if ((SEG_AH !== ~SEG) ||
                (DIGIT_AH !== ~DIGIT))
            begin

                monitor_error_count =
                    monitor_error_count + 1;

                $display(
                    "[MONITOR FAIL] Output Polarity Mismatch"
                );

            end

        end

    end


    // =====================================================
    // 23. MAIN TEST SEQUENCE
    // =====================================================

    initial
    begin

        // -------------------------------------------------
        // 23.1 Initialization
        // -------------------------------------------------

        RESETN = 1'b0;

        cmd_reset = 1'b0;

        scan_tick_en = 1'b0;

        display_en = 1'b1;

        count_data = 8'd0;

        test_count = 0;

        pass_count = 0;

        fail_count = 0;

        check_count = 0;

        check_pass_count = 0;

        check_fail_count = 0;

        case_fail_start = 0;

        current_test_id = 0;

        current_test_name = 0;

        monitor_error_count = 0;

        monitor_error_start = 0;

        monitor_en = 1'b0;

        test_done = 1'b0;

        saved_scan_index = 3'd0;

        saved_bcd = 12'd0;

        expected_bcd = 12'd0;


        $display("");

        $display(
            "=================================================="
        );

        $display(
            " F.A.C.T. RTL VERIFICATION"
        );

        $display(
            " FACT_SEG_CTRL TESTBENCH V1.0"
        );

        $display(
            " Developer B"
        );

        $display(
            "=================================================="
        );

        $display(
            " Clock Period       : %0d ns",
            CLK_PERIOD
        );

        $display(
            " Scan Interval      : %0d clocks",
            SCAN_INTERVAL_CLKS
        );

        $display(
            " Planned Test Cases : %0d",
            TOTAL_TEST_CASES
        );


        wait_clocks(3);

        monitor_en = 1'b1;


        // =================================================
        // TC-01 : HARDWARE RESET
        // =================================================

        begin_test(1, "Hardware RESET");

        check_all_off;

        check_result(
            DUT.scan_index === 3'd0,
            "Reset scan index"
        );

        check_result(
            DUT.display_bcd === 12'd0,
            "Reset display BCD"
        );

        check_result(
            DUT.blank_count === 2'd2,
            "Reset blanking counter"
        );

        end_test;


        // =================================================
        // TC-02 : HARDWARE RESET RELEASE
        // =================================================

        begin_test(2, "Hardware RESET Release");

        release_hardware_reset;

        check_digit(
            8'd0,
            0,
            1'b1,
            SEG,
            DIGIT
        );

        check_result(
            DUT.scan_index === 3'd0,
            "Scan starts at digit zero"
        );

        end_test;


        // =================================================
        // TC-03 ~ TC-12 : DECIMAL DIGIT 0 ~ 9
        // =================================================

        begin_test(3, "Count 0");

        verify_count(8'd0);

        end_test;


        begin_test(4, "Count 1");

        verify_count(8'd1);

        end_test;


        begin_test(5, "Count 2");

        verify_count(8'd2);

        end_test;


        begin_test(6, "Count 3");

        verify_count(8'd3);

        end_test;


        begin_test(7, "Count 4");

        verify_count(8'd4);

        end_test;


        begin_test(8, "Count 5");

        verify_count(8'd5);

        end_test;


        begin_test(9, "Count 6");

        verify_count(8'd6);

        end_test;


        begin_test(10, "Count 7");

        verify_count(8'd7);

        end_test;


        begin_test(11, "Count 8");

        verify_count(8'd8);

        end_test;


        begin_test(12, "Count 9");

        verify_count(8'd9);

        end_test;


        // =================================================
        // TC-13 ~ TC-20 : MULTI-DIGIT DISPLAY
        // =================================================

        begin_test(13, "Count 10");

        verify_count(8'd10);

        end_test;


        begin_test(14, "Count 25");

        verify_count(8'd25);

        end_test;


        begin_test(15, "Count 99");

        verify_count(8'd99);

        end_test;


        begin_test(16, "Count 100");

        verify_count(8'd100);

        end_test;


        begin_test(17, "Count 101");

        verify_count(8'd101);

        end_test;


        begin_test(18, "Count 128");

        verify_count(8'd128);

        end_test;


        begin_test(19, "Count 200");

        verify_count(8'd200);

        end_test;


        begin_test(20, "Count 255");

        verify_count(8'd255);

        end_test;


        // =================================================
        // TC-21 : LEADING ZERO SUPPRESSION
        // =================================================

        begin_test(21, "Leading Zero Suppression");

        verify_count(8'd0);

        verify_count(8'd5);

        verify_count(8'd25);

        verify_count(8'd100);

        end_test;


        // =================================================
        // TC-22 : SCAN SEQUENCE
        // =================================================

        begin_test(22, "Scan Sequence");

        restart_display(8'd123);

        for (i = 0; i < 6; i = i + 1)
        begin

            check_result(
                DUT.scan_index === i[2:0],
                "Sequential scan index"
            );

            pulse_scan_tick;

        end

        check_result(
            DUT.scan_index === 3'd0,
            "Scan index wrap-around"
        );

        end_test;


        // =================================================
        // TC-23 : SCAN TICK DISABLE
        // =================================================

        begin_test(23, "Scan Tick Disable");

        restart_display(8'd123);

        pulse_scan_tick;

        saved_scan_index = DUT.scan_index;

        saved_bcd = DUT.display_bcd;

        @(negedge CLK);

        count_data = 8'd200;

        scan_tick_en = 1'b0;

        wait_clocks(20);

        check_result(
            DUT.scan_index === saved_scan_index,
            "Scan index must remain unchanged"
        );

        check_result(
            DUT.display_bcd === saved_bcd,
            "Frame buffer must remain unchanged"
        );

        check_digit(
            8'd123,
            1,
            1'b1,
            SEG,
            DIGIT
        );

        end_test;


        // =================================================
        // TC-24 : DISPLAY DISABLE
        // =================================================

        begin_test(24, "Display Disable");

        @(negedge CLK);

        display_en = 1'b0;

        #1;

        check_all_off;

        wait_clocks(4);

        check_result(
            DUT.scan_index === 3'd0,
            "Disabled scan index"
        );

        pulse_scan_tick;

        check_all_off;

        check_result(
            DUT.scan_index === 3'd0,
            "Scan tick ignored while disabled"
        );

        end_test;


        // =================================================
        // TC-25 : DISPLAY ENABLE
        // =================================================

        begin_test(25, "Display Enable");

        @(negedge CLK);

        count_data = 8'd128;

        display_en = 1'b1;

        wait_clocks(4);

        check_result(
            DUT.display_bcd === 12'h128,
            "Display buffer recovery"
        );

        check_display_frame(8'd128);

        end_test;


        // =================================================
        // TC-26 : LOGICAL RESET
        // =================================================

        begin_test(26, "Logical RESET");

        restart_display(8'd255);

        pulse_scan_tick;

        @(negedge CLK);

        cmd_reset = 1'b1;

        #1;

        check_all_off;

        wait_clocks(3);

        check_result(
            DUT.scan_index === 3'd0,
            "Logical reset scan index"
        );

        check_result(
            DUT.display_bcd === 12'd0,
            "Logical reset display buffer"
        );

        // Keep external count at 255 to verify that
        // logical reset does not modify the input data.

        check_result(
            count_data === 8'd255,
            "External count remains unchanged"
        );

        @(negedge CLK);

        cmd_reset = 1'b0;

        wait_clocks(4);

        check_digit(
            8'd0,
            0,
            1'b1,
            SEG,
            DIGIT
        );

        // New frame captures current external count.

        repeat (6)
            pulse_scan_tick;

        check_result(
            DUT.display_bcd === 12'h255,
            "Current count captured after new frame"
        );

        check_display_frame(8'd255);

        end_test;


        // =================================================
        // TC-27 : RUNTIME HARDWARE RESET
        // =================================================

        begin_test(27, "Runtime Hardware RESET");

        restart_display(8'd200);

        pulse_scan_tick;

        pulse_scan_tick;

        apply_hardware_reset;

        check_all_off;

        check_result(
            DUT.display_bcd === 12'd0,
            "Runtime reset BCD"
        );

        check_result(
            DUT.scan_index === 3'd0,
            "Runtime reset scan index"
        );

        release_hardware_reset;

        check_display_frame(8'd200);

        end_test;


        // =================================================
        // TC-28 : FRAME DATA UPDATE
        // =================================================

        begin_test(28, "Frame Data Update");

        restart_display(8'd99);

        check_digit(
            8'd99,
            0,
            1'b1,
            SEG,
            DIGIT
        );

        // Change count in the middle of the frame.

        @(negedge CLK);

        count_data = 8'd100;

        wait_clocks(2);

        check_result(
            DUT.count_bcd === 12'h100,
            "New combinational BCD value"
        );

        check_result(
            DUT.display_bcd === 12'h099,
            "Old frame must be preserved"
        );

        check_digit(
            8'd99,
            0,
            1'b1,
            SEG,
            DIGIT
        );

        for (i = 1; i < 6; i = i + 1)
        begin

            pulse_scan_tick;

            check_result(
                DUT.display_bcd === 12'h099,
                "Frame buffer unchanged before wrap"
            );

            check_digit(
                8'd99,
                i,
                1'b1,
                SEG,
                DIGIT
            );

        end

        pulse_scan_tick;

        check_result(
            DUT.scan_index === 3'd0,
            "New frame starts at digit zero"
        );

        check_result(
            DUT.display_bcd === 12'h100,
            "New frame captures count 100"
        );

        check_display_frame(8'd100);

        end_test;


        // =================================================
        // TC-29 : OUTPUT POLARITY
        // =================================================

        begin_test(29, "Output Polarity");

        restart_display(8'd128);

        for (i = 0; i < 6; i = i + 1)
        begin

            check_result(
                SEG_AH === ~SEG,
                "Segment polarity inversion"
            );

            check_result(
                DIGIT_AH === ~DIGIT,
                "Digit polarity inversion"
            );

            check_digit(
                8'd128,
                i,
                1'b1,
                ~SEG_AH,
                ~DIGIT_AH
            );

            pulse_scan_tick;

        end

        end_test;


        // =================================================
        // TC-30 : INTER-DIGIT BLANKING
        // =================================================

        begin_test(30, "Inter-Digit Blanking");

        restart_display(8'd123);

        check_digit(
            8'd123,
            0,
            1'b1,
            SEG,
            DIGIT
        );

        // Start scan transition.

        @(negedge CLK);

        scan_tick_en = 1'b1;

        @(posedge CLK);

        #1;

        check_result(
            DUT.scan_index === 3'd1,
            "Next digit index"
        );

        check_result(
            DUT.blank_count === 2'd2,
            "Blanking stage 2"
        );

        check_result(
            DIGIT === 6'b111111,
            "All digits OFF during stage 2"
        );

        check_result(
            SEG === reference_segment(4'd3),
            "Previous segment held at transition"
        );

        @(negedge CLK);

        scan_tick_en = 1'b0;

        @(posedge CLK);

        #1;

        check_result(
            DUT.blank_count === 2'd1,
            "Blanking stage 1"
        );

        check_result(
            DIGIT === 6'b111111,
            "All digits OFF during stage 1"
        );

        check_result(
            SEG === reference_segment(4'd2),
            "New segment updated during blanking"
        );

        @(posedge CLK);

        #1;

        check_result(
            DUT.blank_count === 2'd0,
            "Blanking completed"
        );

        check_digit(
            8'd123,
            1,
            1'b1,
            SEG,
            DIGIT
        );

        end_test;


        // =================================================
        // TC-31 : EXHAUSTIVE BCD TEST
        // =================================================

        begin_test(31, "Exhaustive BCD 0 to 255");

        @(negedge CLK);

        display_en = 1'b0;

        for (i = 0; i < 256; i = i + 1)
        begin

            @(negedge CLK);

            count_data = i[7:0];

            expected_bcd =
                reference_bcd(i[7:0]);

            #1;

            check_result(
                DUT.count_bcd === expected_bcd,
                "Exhaustive BCD conversion"
            );

            if (DUT.count_bcd !== expected_bcd)
            begin

                $display(
                    " Input=%0d Expected=%03h Actual=%03h",
                    i,
                    expected_bcd,
                    DUT.count_bcd
                );

            end

        end

        $display(
            " BCD input values verified : 256"
        );

        end_test;


        // =================================================
        // TC-32 : EXHAUSTIVE DISPLAY TEST
        // =================================================

        begin_test(32, "Exhaustive Display 0 to 255");

        for (i = 0; i < 256; i = i + 1)
        begin

            verify_count(i[7:0]);

        end

        $display(
            " Display input values verified : 256"
        );

        $display(
            " Digit positions verified      : 1536"
        );

        end_test;


        // =================================================
        // TC-33 : LEADING ZERO DISABLE
        // =================================================

        begin_test(33, "Leading Zero Disable");

        restart_display(8'd5);

        for (i = 0; i < 6; i = i + 1)
        begin

            check_digit(
                8'd5,
                i,
                1'b0,
                SEG_LZ,
                DIGIT_LZ
            );

            pulse_scan_tick;

        end

        restart_display(8'd0);

        for (i = 0; i < 6; i = i + 1)
        begin

            check_digit(
                8'd0,
                i,
                1'b0,
                SEG_LZ,
                DIGIT_LZ
            );

            pulse_scan_tick;

        end

        restart_display(8'd25);

        for (i = 0; i < 6; i = i + 1)
        begin

            check_digit(
                8'd25,
                i,
                1'b0,
                SEG_LZ,
                DIGIT_LZ
            );

            pulse_scan_tick;

        end

        end_test;


        // =================================================
        // TC-34 : REPEATED RESET
        // =================================================

        begin_test(34, "Repeated RESET");

        for (reset_index = 0;
             reset_index < 5;
             reset_index = reset_index + 1)
        begin

            restart_display(8'd123);

            pulse_scan_tick;

            apply_hardware_reset;

            check_all_off;

            check_result(
                DUT.display_bcd === 12'd0,
                "Repeated reset display BCD"
            );

            check_result(
                DUT.scan_index === 3'd0,
                "Repeated reset scan index"
            );

            release_hardware_reset;

            check_display_frame(8'd123);

            $display(
                " RESET cycle %0d completed",
                reset_index + 1
            );

        end

        end_test;


        // =================================================
        // TC-35 : DECIMAL POINT AND ONE-HOT
        // =================================================

        begin_test(35, "Decimal Point and One-Hot");

        monitor_error_start =
            monitor_error_count;

        restart_display(8'd255);

        for (j = 0; j < 18; j = j + 1)
        begin

            check_result(
                onehot_or_zero(~DIGIT),
                "Default digit one-hot or zero"
            );

            check_result(
                onehot_or_zero(DIGIT_AH),
                "Active-high digit one-hot or zero"
            );

            check_result(
                onehot_or_zero(~DIGIT_LZ),
                "Leading-zero digit one-hot or zero"
            );

            check_result(
                SEG[7] === 1'b1,
                "Default decimal point OFF"
            );

            check_result(
                SEG_AH[7] === 1'b0,
                "Active-high decimal point OFF"
            );

            check_result(
                SEG_LZ[7] === 1'b1,
                "Leading-zero decimal point OFF"
            );

            pulse_scan_tick;

        end

        wait_clocks(2);

        #2;

        check_result(
            monitor_error_count ==
            monitor_error_start,
            "No new automatic monitor errors"
        );

        check_result(
            monitor_error_count == 0,
            "No monitor errors during entire test"
        );

        end_test;


        // =================================================
        // 24. FINAL TEST SUMMARY
        // =================================================

        @(negedge CLK);

        monitor_en = 1'b0;

        test_done = 1'b1;


        $display("");

        $display(
            "=================================================="
        );

        $display(
            " FACT_SEG_CTRL FINAL VERIFICATION RESULT"
        );

        $display(
            "=================================================="
        );

        $display(
            " Planned Test Cases : %0d",
            TOTAL_TEST_CASES
        );

        $display(
            " Executed Tests     : %0d",
            test_count
        );

        $display(
            " PASS               : %0d",
            pass_count
        );

        $display(
            " FAIL               : %0d",
            fail_count
        );

        $display(
            " Total Checks       : %0d",
            check_count
        );

        $display(
            " Check PASS         : %0d",
            check_pass_count
        );

        $display(
            " Check FAIL         : %0d",
            check_fail_count
        );

        $display(
            " Monitor Errors     : %0d",
            monitor_error_count
        );

        $display(
            " Simulation Time    : %0t",
            $time
        );

        $display(
            "--------------------------------------------------"
        );


        if ((test_count == TOTAL_TEST_CASES) &&
            (pass_count == TOTAL_TEST_CASES) &&
            (fail_count == 0) &&
            (check_fail_count == 0) &&
            (monitor_error_count == 0))
        begin

            $display(
                " FINAL RESULT       : ALL TESTS PASSED"
            );

        end

        else
        begin

            $display(
                " FINAL RESULT       : TEST FAILED"
            );

        end


        $display(
            "=================================================="
        );

        $finish;

    end


    // =====================================================
    // 25. SIMULATION WATCHDOG
    // =====================================================

    initial
    begin

        #(WATCHDOG_TIME_NS);

        if (test_done !== 1'b1)
        begin

            $display("");

            $display(
                "=================================================="
            );

            $display(
                " [ERROR] SIMULATION WATCHDOG TIMEOUT"
            );

            $display(
                " FINAL RESULT : TEST FAILED"
            );

            $display(
                "=================================================="
            );

            $finish;

        end

    end


endmodule


// =========================================================
// End of File
// TB_FACT_SEG_CTRL.v
// Version : V1.0
// =========================================================
