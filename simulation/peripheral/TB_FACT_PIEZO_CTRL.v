`timescale 1ns / 1ps

/* =========================================================
 * Project     : F.A.C.T.
 * Description : PIEZO Controller Self-checking Testbench
 * File Name   : TB_FACT_PIEZO_CTRL.v
 * Module Name : TB_FACT_PIEZO_CTRL
 * Version     : V1.0
 * Date        : 2026.12.07
 * Author      : Developer B
 * Board       : HBE-Combo III
 * Language    : Verilog-2001
 * Tool        : ModelSim
 * Status      : DRAFT
 *
 * Function
 * ---------------------------------------------------------
 * 1. Hardware reset verification
 * 2. Logical reset verification
 * 3. DONE alarm verification
 * 4. ERROR alarm verification
 * 5. Tone frequency verification
 * 6. Sound duration verification
 * 7. ERROR repetition verification
 * 8. Event priority verification
 * 9. Invalid parameter verification
 * 10. Self-checking PASS / FAIL reporting
 *
 * Reference
 * ---------------------------------------------------------
 * FACT_09_RTL_Interface_Definition.md
 * FACT_10_RTL_Design_Standard.md
 * FACT_11_RTL_Verification_Plan.md
 * FACT_PIEZO_CTRL.v
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial self-checking testbench
 * ========================================================= */

module TB_FACT_PIEZO_CTRL;

    // =====================================================
    // 1. TESTBENCH PARAMETER
    // =====================================================

    parameter integer CLK_PERIOD = 20;

    parameter integer PIEZO_TICK_HZ = 10000;

    parameter integer DONE_TONE_HZ = 1000;
    parameter integer DONE_DURATION_MS = 500;

    parameter integer ERROR_TONE_HZ = 500;
    parameter integer ERROR_ON_MS = 200;
    parameter integer ERROR_OFF_MS = 200;
    parameter integer ERROR_REPEAT_COUNT = 3;

    parameter PIEZO_IDLE_LEVEL = 1'b0;


    // =====================================================
    // 2. EXPECTED TIMING DEFINITION
    // =====================================================

    localparam integer DONE_HALF_TICKS =
        PIEZO_TICK_HZ / (2 * DONE_TONE_HZ);

    localparam integer ERROR_HALF_TICKS =
        PIEZO_TICK_HZ / (2 * ERROR_TONE_HZ);

    localparam integer DONE_DURATION_TICKS =
        PIEZO_TICK_HZ * DONE_DURATION_MS / 1000;

    localparam integer ERROR_ON_TICKS =
        PIEZO_TICK_HZ * ERROR_ON_MS / 1000;

    localparam integer ERROR_OFF_TICKS =
        PIEZO_TICK_HZ * ERROR_OFF_MS / 1000;

    localparam integer ERROR_TOTAL_TICKS =
        ERROR_REPEAT_COUNT *
        (ERROR_ON_TICKS + ERROR_OFF_TICKS);


    // =====================================================
    // 3. EXPECTED FSM STATE
    // =====================================================

    localparam [1:0] S_IDLE      = 2'b00;
    localparam [1:0] S_DONE      = 2'b01;
    localparam [1:0] S_ERROR_ON  = 2'b10;
    localparam [1:0] S_ERROR_OFF = 2'b11;


    // =====================================================
    // 4. DUT SIGNAL
    // =====================================================

    reg CLK;
    reg RESETN;

    reg cmd_reset;
    reg piezo_tick_en;

    reg done_pulse;
    reg error_pulse;

    wire PIEZO;
    wire invalid_piezo;


    // =====================================================
    // 5. TEST RESULT VARIABLE
    // =====================================================

    integer pass_count;
    integer fail_count;

    integer test_count;
    integer i;
    integer j;

    reg test_ok;


    // =====================================================
    // 6. DUT INSTANCE
    // =====================================================

    FACT_PIEZO_CTRL #(

        .PIEZO_TICK_HZ      (PIEZO_TICK_HZ),

        .DONE_TONE_HZ       (DONE_TONE_HZ),
        .DONE_DURATION_MS   (DONE_DURATION_MS),

        .ERROR_TONE_HZ      (ERROR_TONE_HZ),
        .ERROR_ON_MS        (ERROR_ON_MS),
        .ERROR_OFF_MS       (ERROR_OFF_MS),
        .ERROR_REPEAT_COUNT (ERROR_REPEAT_COUNT),

        .PIEZO_IDLE_LEVEL   (PIEZO_IDLE_LEVEL)

    ) u_dut (

        .CLK           (CLK),
        .RESETN        (RESETN),

        .cmd_reset     (cmd_reset),
        .piezo_tick_en (piezo_tick_en),

        .done_pulse    (done_pulse),
        .error_pulse   (error_pulse),

        .PIEZO         (PIEZO)

    );


    // =====================================================
    // 7. INVALID PARAMETER DUT
    // =====================================================

    FACT_PIEZO_CTRL #(

        .PIEZO_TICK_HZ (0),

        .PIEZO_IDLE_LEVEL (PIEZO_IDLE_LEVEL)

    ) u_invalid_dut (

        .CLK           (CLK),
        .RESETN        (RESETN),

        .cmd_reset     (cmd_reset),
        .piezo_tick_en (piezo_tick_en),

        .done_pulse    (done_pulse),
        .error_pulse   (error_pulse),

        .PIEZO         (invalid_piezo)

    );


    // =====================================================
    // 8. SYSTEM CLOCK GENERATION
    // =====================================================

    initial
    begin

        CLK = 1'b0;

        forever #(CLK_PERIOD / 2)
            CLK = ~CLK;

    end


    // =====================================================
    // 9. TEST RESULT REPORT TASK
    // =====================================================

    task report_result;

        input [8*80-1:0] test_name;
        input result;

        begin

            test_count = test_count + 1;

            if (result === 1'b1)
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
    // 10. WAIT CLOCK TASK
    // =====================================================

    task wait_clocks;

        input integer count;

        integer k;

        begin

            for (k = 0; k < count; k = k + 1)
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
            cmd_reset     = 1'b0;

            piezo_tick_en = 1'b0;

            done_pulse    = 1'b0;
            error_pulse   = 1'b0;

            wait_clocks(4);

            @(negedge CLK);

            RESETN = 1'b1;

            wait_clocks(2);

        end

    endtask


    // =====================================================
    // 12. EVENT GENERATION TASK
    // =====================================================

    task send_event;

        input done_value;
        input error_value;

        begin

            @(negedge CLK);

            done_pulse  = done_value;
            error_pulse = error_value;

            @(posedge CLK);
            #1;

            @(negedge CLK);

            done_pulse  = 1'b0;
            error_pulse = 1'b0;

            @(posedge CLK);
            #1;

        end

    endtask


    // =====================================================
    // 13. ACCELERATED PIEZO TICK TASK
    // =====================================================

    task send_tick;

        begin

            @(negedge CLK);

            piezo_tick_en = 1'b1;

            @(posedge CLK);
            #1;

            @(negedge CLK);

            piezo_tick_en = 1'b0;

            wait_clocks(3);

        end

    endtask


    // =====================================================
    // 14. MULTIPLE TICK TASK
    // =====================================================

    task send_ticks;

        input integer count;

        integer k;

        begin

            for (k = 0; k < count; k = k + 1)
            begin

                send_tick;

            end

        end

    endtask


    // =====================================================
    // 15. CHECK SILENCE TASK
    // =====================================================

    task check_silence;

        input integer count;

        output result;

        integer k;

        begin

            result = 1'b1;

            for (k = 0; k < count; k = k + 1)
            begin

                send_tick;

                if (PIEZO !== PIEZO_IDLE_LEVEL)
                    result = 1'b0;

                if (u_dut.sound_state !== S_IDLE)
                    result = 1'b0;

            end

        end

    endtask


    // =====================================================
    // 16. DONE PATTERN CHECK TASK
    // =====================================================

    task check_done_pattern;

        output result;

        integer k;

        reg expected_piezo;

        begin

            result = 1'b1;

            expected_piezo = PIEZO_IDLE_LEVEL;

            if (u_dut.sound_state !== S_DONE)
                result = 1'b0;

            for (
                k = 1;
                k <= DONE_DURATION_TICKS;
                k = k + 1
            )
            begin

                send_tick;

                if (k == DONE_DURATION_TICKS)
                begin

                    expected_piezo = PIEZO_IDLE_LEVEL;

                    if (u_dut.sound_state !== S_IDLE)
                        result = 1'b0;

                end

                else
                begin

                    if ((k % DONE_HALF_TICKS) == 0)
                        expected_piezo = ~expected_piezo;

                    if (u_dut.sound_state !== S_DONE)
                        result = 1'b0;

                end

                if (PIEZO !== expected_piezo)
                begin

                    if (result === 1'b1)
                    begin

                        $display(
                            "  DONE mismatch at tick %0d",
                            k
                        );

                    end

                    result = 1'b0;

                end

            end

        end

    endtask


    // =====================================================
    // 17. ERROR PATTERN CHECK TASK
    // =====================================================

    task check_error_pattern;

        output result;

        integer repeat_index;
        integer k;

        reg expected_piezo;

        begin

            result = 1'b1;

            for (
                repeat_index = 0;
                repeat_index < ERROR_REPEAT_COUNT;
                repeat_index = repeat_index + 1
            )
            begin

                // -----------------------------------------
                // ERROR ON PERIOD
                // -----------------------------------------

                expected_piezo = PIEZO_IDLE_LEVEL;

                if (u_dut.sound_state !== S_ERROR_ON)
                    result = 1'b0;

                for (
                    k = 1;
                    k <= ERROR_ON_TICKS;
                    k = k + 1
                )
                begin

                    send_tick;

                    if (k == ERROR_ON_TICKS)
                    begin

                        expected_piezo =
                            PIEZO_IDLE_LEVEL;

                        if (
                            u_dut.sound_state !==
                            S_ERROR_OFF
                        )
                            result = 1'b0;

                    end

                    else
                    begin

                        if (
                            (k % ERROR_HALF_TICKS) == 0
                        )
                            expected_piezo =
                                ~expected_piezo;

                        if (
                            u_dut.sound_state !==
                            S_ERROR_ON
                        )
                            result = 1'b0;

                    end

                    if (PIEZO !== expected_piezo)
                        result = 1'b0;

                end


                // -----------------------------------------
                // ERROR OFF PERIOD
                // -----------------------------------------

                for (
                    k = 1;
                    k <= ERROR_OFF_TICKS;
                    k = k + 1
                )
                begin

                    send_tick;

                    if (PIEZO !== PIEZO_IDLE_LEVEL)
                        result = 1'b0;

                    if (k < ERROR_OFF_TICKS)
                    begin

                        if (
                            u_dut.sound_state !==
                            S_ERROR_OFF
                        )
                            result = 1'b0;

                    end

                    else
                    begin

                        if (
                            repeat_index ==
                            ERROR_REPEAT_COUNT - 1
                        )
                        begin

                            if (
                                u_dut.sound_state !==
                                S_IDLE
                            )
                                result = 1'b0;

                        end

                        else
                        begin

                            if (
                                u_dut.sound_state !==
                                S_ERROR_ON
                            )
                                result = 1'b0;

                        end

                    end

                end

                $display(
                    "  ERROR repetition %0d checked",
                    repeat_index + 1
                );

            end

        end

    endtask


    // =====================================================
    // 18. SIMULATION WATCHDOG
    // =====================================================

    initial
    begin

        #100000000;

        $display("");
        $display("[FAIL] SIMULATION TIMEOUT");

        $display(
            "Completed tests : %0d",
            test_count
        );

        $display(
            "PASS            : %0d",
            pass_count
        );

        $display(
            "FAIL            : %0d",
            fail_count
        );

        $finish;

    end


    // =====================================================
    // 19. MAIN TEST SEQUENCE
    // =====================================================

    initial
    begin

        // -------------------------------------------------
        // 19.1. INITIALIZATION
        // -------------------------------------------------

        RESETN        = 1'b0;

        cmd_reset     = 1'b0;
        piezo_tick_en = 1'b0;

        done_pulse    = 1'b0;
        error_pulse   = 1'b0;

        pass_count    = 0;
        fail_count    = 0;
        test_count    = 0;

        test_ok       = 1'b0;


        $display("");
        $display("========================================");
        $display(" F.A.C.T. V1.0");
        $display(" FACT_PIEZO_CTRL TESTBENCH");
        $display(" Developer B");
        $display("========================================");

        $display(
            "System Clock Period : %0d ns",
            CLK_PERIOD
        );

        $display(
            "DONE Half Ticks     : %0d",
            DONE_HALF_TICKS
        );

        $display(
            "DONE Duration Ticks : %0d",
            DONE_DURATION_TICKS
        );

        $display(
            "ERROR Half Ticks    : %0d",
            ERROR_HALF_TICKS
        );

        $display(
            "ERROR ON Ticks      : %0d",
            ERROR_ON_TICKS
        );

        $display(
            "ERROR OFF Ticks     : %0d",
            ERROR_OFF_TICKS
        );

        $display(
            "ERROR Repeat Count  : %0d",
            ERROR_REPEAT_COUNT
        );

        $display(
            "ERROR Total Ticks   : %0d",
            ERROR_TOTAL_TICKS
        );

        $display("========================================");
        $display("");


        // =================================================
        // TC-PIEZO-001 : HARDWARE RESET
        // =================================================

        wait_clocks(4);

        report_result(
            "TC-PIEZO-001 Hardware RESET",
            (PIEZO === PIEZO_IDLE_LEVEL) &&
            (u_dut.sound_state === S_IDLE) &&
            (u_dut.tone_cnt === 0) &&
            (u_dut.duration_cnt === 0) &&
            (u_dut.repeat_cnt === 0)
        );

        apply_reset;


        // =================================================
        // TC-PIEZO-002 : IDLE SILENCE
        // =================================================

        check_silence(20, test_ok);

        report_result(
            "TC-PIEZO-002 IDLE Silence",
            test_ok
        );


        // =================================================
        // TC-PIEZO-003 : RUN NO EVENT
        // =================================================

        apply_reset;

        check_silence(50, test_ok);

        report_result(
            "TC-PIEZO-003 RUN No Event",
            test_ok
        );


        // =================================================
        // TC-PIEZO-004 : STOP NO EVENT
        // =================================================

        apply_reset;

        check_silence(50, test_ok);

        report_result(
            "TC-PIEZO-004 STOP No Event",
            test_ok
        );


        // =================================================
        // TC-PIEZO-005 : DONE EVENT
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b0);

        test_ok =
            (u_dut.sound_state === S_DONE);

        send_ticks(DONE_HALF_TICKS);

        if (PIEZO !== ~PIEZO_IDLE_LEVEL)
            test_ok = 1'b0;

        report_result(
            "TC-PIEZO-005 DONE Event",
            test_ok
        );


        // =================================================
        // TC-PIEZO-006 : ERROR EVENT
        // =================================================

        apply_reset;

        send_event(1'b0, 1'b1);

        test_ok =
            (u_dut.sound_state === S_ERROR_ON);

        send_ticks(ERROR_HALF_TICKS);

        if (PIEZO !== ~PIEZO_IDLE_LEVEL)
            test_ok = 1'b0;

        report_result(
            "TC-PIEZO-006 ERROR Event",
            test_ok
        );


        // =================================================
        // TC-PIEZO-007 : HELD DONE INPUT
        // =================================================

        apply_reset;

        @(negedge CLK);

        done_pulse = 1'b1;

        wait_clocks(2);

        check_done_pattern(test_ok);

        for (i = 0; i < 20; i = i + 1)
        begin

            send_tick;

            if (u_dut.sound_state !== S_IDLE)
                test_ok = 1'b0;

            if (PIEZO !== PIEZO_IDLE_LEVEL)
                test_ok = 1'b0;

        end

        report_result(
            "TC-PIEZO-007 Held DONE Input",
            test_ok
        );

        @(negedge CLK);

        done_pulse = 1'b0;


        // =================================================
        // TC-PIEZO-008 : HELD ERROR INPUT
        // =================================================

        apply_reset;

        @(negedge CLK);

        error_pulse = 1'b1;

        wait_clocks(2);

        check_error_pattern(test_ok);

        for (i = 0; i < 20; i = i + 1)
        begin

            send_tick;

            if (u_dut.sound_state !== S_IDLE)
                test_ok = 1'b0;

            if (PIEZO !== PIEZO_IDLE_LEVEL)
                test_ok = 1'b0;

        end

        report_result(
            "TC-PIEZO-008 Held ERROR Input",
            test_ok
        );

        @(negedge CLK);

        error_pulse = 1'b0;


        // =================================================
        // TC-PIEZO-009 : SIMULTANEOUS EVENTS
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b1);

        check_error_pattern(test_ok);

        report_result(
            "TC-PIEZO-009 ERROR Priority",
            test_ok
        );


        // =================================================
        // TC-PIEZO-010 : RESET DURING SOUND
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b0);

        send_ticks(DONE_HALF_TICKS);

        test_ok =
            (PIEZO === ~PIEZO_IDLE_LEVEL);

        // Assert reset between clock edges.

        #2;

        RESETN = 1'b0;

        #1;

        if (PIEZO !== PIEZO_IDLE_LEVEL)
            test_ok = 1'b0;

        if (u_dut.sound_state !== S_IDLE)
            test_ok = 1'b0;

        report_result(
            "TC-PIEZO-010 RESET During Sound",
            test_ok
        );


        // =================================================
        // TC-PIEZO-011 : SOUND DURATION
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b0);

        test_ok = 1'b1;

        for (
            i = 1;
            i < DONE_DURATION_TICKS;
            i = i + 1
        )
        begin

            send_tick;

            if (u_dut.sound_state !== S_DONE)
                test_ok = 1'b0;

        end

        send_tick;

        if (u_dut.sound_state !== S_IDLE)
            test_ok = 1'b0;

        if (PIEZO !== PIEZO_IDLE_LEVEL)
            test_ok = 1'b0;

        send_event(1'b0, 1'b1);

        for (
            i = 1;
            i < ERROR_TOTAL_TICKS;
            i = i + 1
        )
        begin

            send_tick;

            if (u_dut.sound_state === S_IDLE)
                test_ok = 1'b0;

        end

        send_tick;

        if (u_dut.sound_state !== S_IDLE)
            test_ok = 1'b0;

        if (PIEZO !== PIEZO_IDLE_LEVEL)
            test_ok = 1'b0;

        report_result(
            "TC-PIEZO-011 Sound Duration",
            test_ok
        );


        // =================================================
        // TC-PIEZO-012 : SOUND FREQUENCY
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b0);

        check_done_pattern(test_ok);

        apply_reset;

        send_event(1'b0, 1'b1);

        begin : frequency_check

            reg error_pattern_ok;

            check_error_pattern(error_pattern_ok);

            test_ok = test_ok && error_pattern_ok;

        end

        report_result(
            "TC-PIEZO-012 Sound Frequency",
            test_ok
        );


        // =================================================
        // TC-PIEZO-013 : LOGICAL RESET
        // =================================================

        apply_reset;

        send_event(1'b0, 1'b1);

        send_ticks(ERROR_HALF_TICKS);

        test_ok =
            (PIEZO === ~PIEZO_IDLE_LEVEL);

        @(negedge CLK);

        cmd_reset = 1'b1;

        @(posedge CLK);
        #1;

        if (PIEZO !== PIEZO_IDLE_LEVEL)
            test_ok = 1'b0;

        if (u_dut.sound_state !== S_IDLE)
            test_ok = 1'b0;

        if (u_dut.duration_cnt !== 0)
            test_ok = 1'b0;

        if (u_dut.tone_cnt !== 0)
            test_ok = 1'b0;

        if (u_dut.repeat_cnt !== 0)
            test_ok = 1'b0;

        @(negedge CLK);

        cmd_reset = 1'b0;

        wait_clocks(2);

        if (u_dut.sound_state !== S_IDLE)
            test_ok = 1'b0;

        report_result(
            "TC-PIEZO-013 Logical RESET",
            test_ok
        );


        // =================================================
        // TC-PIEZO-014 : ERROR REPEAT COUNT
        // =================================================

        apply_reset;

        send_event(1'b0, 1'b1);

        begin : repeat_check

            integer observed_repeats;

            reg [1:0] previous_state;

            observed_repeats = 0;

            previous_state = u_dut.sound_state;

            test_ok =
                (previous_state === S_ERROR_ON);

            for (
                i = 0;
                i < ERROR_TOTAL_TICKS;
                i = i + 1
            )
            begin

                send_tick;

                if (
                    (previous_state === S_ERROR_ON) &&
                    (u_dut.sound_state === S_ERROR_OFF)
                )
                    observed_repeats =
                        observed_repeats + 1;

                previous_state = u_dut.sound_state;

            end

            if (
                observed_repeats != ERROR_REPEAT_COUNT
            )
                test_ok = 1'b0;

            if (u_dut.sound_state !== S_IDLE)
                test_ok = 1'b0;

            $display(
                "  Observed ERROR repetitions : %0d",
                observed_repeats
            );

        end

        report_result(
            "TC-PIEZO-014 ERROR Repeat Count",
            test_ok
        );


        // =================================================
        // TC-PIEZO-015 : ERROR ON/OFF TIMING
        // =================================================

        apply_reset;

        send_event(1'b0, 1'b1);

        check_error_pattern(test_ok);

        report_result(
            "TC-PIEZO-015 ERROR ON/OFF Timing",
            test_ok
        );


        // =================================================
        // TC-PIEZO-016 : ERROR DURING DONE
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b0);

        send_ticks(DONE_HALF_TICKS);

        test_ok =
            (u_dut.sound_state === S_DONE);

        send_event(1'b0, 1'b1);

        if (u_dut.sound_state !== S_ERROR_ON)
            test_ok = 1'b0;

        if (u_dut.duration_cnt !== 0)
            test_ok = 1'b0;

        if (u_dut.tone_cnt !== 0)
            test_ok = 1'b0;

        if (PIEZO !== PIEZO_IDLE_LEVEL)
            test_ok = 1'b0;

        begin : preemption_check

            reg error_pattern_ok;

            check_error_pattern(error_pattern_ok);

            test_ok = test_ok && error_pattern_ok;

        end

        report_result(
            "TC-PIEZO-016 ERROR During DONE",
            test_ok
        );


        // =================================================
        // TC-PIEZO-017 : DONE DURING ERROR
        // =================================================

        apply_reset;

        send_event(1'b0, 1'b1);

        send_event(1'b1, 1'b0);

        test_ok =
            (u_dut.sound_state === S_ERROR_ON);

        begin : ignore_done_check

            reg error_pattern_ok;

            check_error_pattern(error_pattern_ok);

            test_ok = test_ok && error_pattern_ok;

        end

        for (i = 0; i < 20; i = i + 1)
        begin

            send_tick;

            if (u_dut.sound_state !== S_IDLE)
                test_ok = 1'b0;

            if (PIEZO !== PIEZO_IDLE_LEVEL)
                test_ok = 1'b0;

        end

        report_result(
            "TC-PIEZO-017 DONE During ERROR",
            test_ok
        );


        // =================================================
        // TC-PIEZO-018 : EVENT WITHOUT TICK
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b0);

        wait_clocks(20);

        test_ok =
            (u_dut.sound_state === S_DONE) &&
            (u_dut.duration_cnt === 0) &&
            (u_dut.tone_cnt === 0) &&
            (PIEZO === PIEZO_IDLE_LEVEL);

        send_ticks(DONE_HALF_TICKS);

        if (PIEZO !== ~PIEZO_IDLE_LEVEL)
            test_ok = 1'b0;

        report_result(
            "TC-PIEZO-018 Event Without Tick",
            test_ok
        );


        // =================================================
        // TC-PIEZO-019 : INVALID PARAMETER
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b0);

        test_ok =
            (invalid_piezo === PIEZO_IDLE_LEVEL);

        for (i = 0; i < 30; i = i + 1)
        begin

            send_tick;

            if (invalid_piezo !== PIEZO_IDLE_LEVEL)
                test_ok = 1'b0;

        end

        send_event(1'b0, 1'b1);

        for (i = 0; i < 30; i = i + 1)
        begin

            send_tick;

            if (invalid_piezo !== PIEZO_IDLE_LEVEL)
                test_ok = 1'b0;

        end

        report_result(
            "TC-PIEZO-019 Invalid Parameter",
            test_ok
        );


        // =================================================
        // TC-PIEZO-020 : NEW EVENT AFTER COMPLETION
        // =================================================

        apply_reset;

        send_event(1'b1, 1'b0);

        check_done_pattern(test_ok);

        send_event(1'b1, 1'b0);

        begin : new_done_check

            reg second_done_ok;

            check_done_pattern(second_done_ok);

            test_ok = test_ok && second_done_ok;

        end

        send_event(1'b0, 1'b1);

        begin : new_error_check

            reg error_pattern_ok;

            check_error_pattern(error_pattern_ok);

            test_ok = test_ok && error_pattern_ok;

        end

        report_result(
            "TC-PIEZO-020 New Event After Completion",
            test_ok
        );


        // =================================================
        // 20. FINAL TEST SUMMARY
        // =================================================

        $display("");
        $display("========================================");
        $display(" FACT_PIEZO_CTRL TEST SUMMARY");
        $display("========================================");

        $display(
            " TOTAL TEST CASES : %0d",
            test_count
        );

        $display(
            " PASS             : %0d",
            pass_count
        );

        $display(
            " FAIL             : %0d",
            fail_count
        );

        if (
            (fail_count == 0) &&
            (test_count == 20)
        )
        begin

            $display(
                " FINAL RESULT     : PASS"
            );

        end

        else
        begin

            $display(
                " FINAL RESULT     : FAIL"
            );

        end

        $display("========================================");
        $display("");

        $finish;

    end

endmodule
