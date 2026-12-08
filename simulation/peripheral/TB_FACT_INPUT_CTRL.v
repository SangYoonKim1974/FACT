// =========================================================
// Project     : F.A.C.T.
// Module ID   : B-01
// File Name   : TB_FACT_INPUT_CTRL.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer B
// Tool        : ModelSim ALTERA 10.1d
// Language    : Verilog HDL (Verilog-2001)
// Status      : DRAFT
//
// DUT
// ---------------------------------------------------------
// FACT_INPUT_CTRL.v
//
// Verification
// ---------------------------------------------------------
// 1. Hardware RESET
// 2. Input Synchronization
// 3. Button Debounce
// 4. BUS Switch Debounce
// 5. Button Press / Release Pulse
// 6. CONFIG / COUNT / RESET Command
// 7. Long Press Protection
// 8. Command Priority
// 9. Multiple Button Conflict
// 10. BUS Data Change Detection
// 11. Exhaustive BUS Data Verification
// 12. Startup Button Protection
// 13. Input Polarity
// 14. Command One-Hot Verification
// 15. Automatic PASS / FAIL Summary
//
// Total Test Cases : 40
// =========================================================

`timescale 1ns / 1ps


module TB_FACT_INPUT_CTRL;


    // =====================================================
    // 1. SIMULATION PARAMETER
    // =====================================================

    parameter CLK_PERIOD = 20;

    parameter TICK_CLOCK_COUNT = 10;

    parameter DEBOUNCE_TICK_HZ = 1000;

    parameter BUTTON_DEBOUNCE_MS = 20;

    parameter BUS_DEBOUNCE_MS = 20;

    parameter DEBOUNCE_SAMPLES = 20;

    parameter STABLE_CYCLES = 250;

    parameter SHORT_CYCLES = 50;

    parameter LONG_CYCLES = 2000;

    parameter TOTAL_TEST_CASES = 40;


    // =====================================================
    // 2. DUT INPUT SIGNAL
    // =====================================================

    reg CLK;

    reg RESETN;

    reg debounce_tick_en;

    reg tick_enable;

    reg [15:0] SW;

    reg [7:0] BUS_SW;


    // =====================================================
    // 3. DUT OUTPUT SIGNAL
    // =====================================================

    wire [15:0] button_level;

    wire [15:0] button_press_pulse;

    wire [15:0] button_release_pulse;

    wire [7:0] bus_data;

    wire bus_change_pulse;

    wire cmd_config;

    wire cmd_count;

    wire cmd_reset;

    wire input_ready;

    wire button_conflict;


    // =====================================================
    // 4. ACTIVE-LOW DUT OUTPUT
    // =====================================================

    wire [15:0] al_button_level;

    wire [15:0] al_button_press_pulse;

    wire [15:0] al_button_release_pulse;

    wire [7:0] al_bus_data;

    wire al_bus_change_pulse;

    wire al_cmd_config;

    wire al_cmd_count;

    wire al_cmd_reset;

    wire al_input_ready;

    wire al_button_conflict;


    // =====================================================
    // 5. VERIFICATION COUNTER
    // =====================================================

    integer test_count;

    integer pass_count;

    integer fail_count;

    integer check_count;

    integer check_pass_count;

    integer check_fail_count;

    integer current_test_id;

    integer current_test_fail;

    integer simulation_done;

    integer i;

    integer j;


    // =====================================================
    // 6. EVENT COUNTER
    // =====================================================

    integer config_event_count;

    integer count_event_count;

    integer reset_event_count;

    integer bus_event_count;

    integer press_event_count [0:15];

    integer release_event_count [0:15];

    integer monitor_index;

    integer onehot_error_count;

    integer pulse_width_error_count;

    integer polarity_error_count;


    // =====================================================
    // 7. PREVIOUS OUTPUT
    // =====================================================

    reg prev_cmd_config;

    reg prev_cmd_count;

    reg prev_cmd_reset;

    reg prev_bus_change_pulse;

    reg [15:0] prev_press_pulse;

    reg [15:0] prev_release_pulse;


    // =====================================================
    // 8. EXPECTED DATA
    // =====================================================

    reg [7:0] expected_bus_data;

    reg [15:0] expected_button;


    // =====================================================
    // 9. DUT INSTANCE : ACTIVE-HIGH
    // =====================================================

    FACT_INPUT_CTRL
    #(
        .DEBOUNCE_TICK_HZ     (DEBOUNCE_TICK_HZ),
        .BUTTON_DEBOUNCE_MS   (BUTTON_DEBOUNCE_MS),
        .BUS_DEBOUNCE_MS      (BUS_DEBOUNCE_MS),

        .BUTTON_ACTIVE_LOW    (1'b0),
        .BUS_SW_ACTIVE_LOW    (1'b0),

        .CONFIG_BUTTON_INDEX  (0),
        .COUNT_BUTTON_INDEX   (1),
        .RESET_BUTTON_INDEX   (2)
    )
    DUT
    (
        .CLK                  (CLK),
        .RESETN               (RESETN),
        .debounce_tick_en     (debounce_tick_en),

        .SW                   (SW),
        .BUS_SW               (BUS_SW),

        .button_level         (button_level),
        .button_press_pulse   (button_press_pulse),
        .button_release_pulse (button_release_pulse),

        .bus_data             (bus_data),
        .bus_change_pulse     (bus_change_pulse),

        .cmd_config           (cmd_config),
        .cmd_count            (cmd_count),
        .cmd_reset            (cmd_reset),

        .input_ready          (input_ready),
        .button_conflict      (button_conflict)
    );


    // =====================================================
    // 10. DUT INSTANCE : ACTIVE-LOW
    // =====================================================
    //
    // Inverted physical inputs must produce the same
    // logical outputs as the Active-High DUT.
    // =====================================================

    FACT_INPUT_CTRL
    #(
        .DEBOUNCE_TICK_HZ     (DEBOUNCE_TICK_HZ),
        .BUTTON_DEBOUNCE_MS   (BUTTON_DEBOUNCE_MS),
        .BUS_DEBOUNCE_MS      (BUS_DEBOUNCE_MS),

        .BUTTON_ACTIVE_LOW    (1'b1),
        .BUS_SW_ACTIVE_LOW    (1'b1),

        .CONFIG_BUTTON_INDEX  (0),
        .COUNT_BUTTON_INDEX   (1),
        .RESET_BUTTON_INDEX   (2)
    )
    DUT_ACTIVE_LOW
    (
        .CLK                  (CLK),
        .RESETN               (RESETN),
        .debounce_tick_en     (debounce_tick_en),

        .SW                   (~SW),
        .BUS_SW               (~BUS_SW),

        .button_level         (al_button_level),
        .button_press_pulse   (al_button_press_pulse),
        .button_release_pulse (al_button_release_pulse),

        .bus_data             (al_bus_data),
        .bus_change_pulse     (al_bus_change_pulse),

        .cmd_config           (al_cmd_config),
        .cmd_count            (al_cmd_count),
        .cmd_reset            (al_cmd_reset),

        .input_ready          (al_input_ready),
        .button_conflict      (al_button_conflict)
    );


    // =====================================================
    // 11. SYSTEM CLOCK GENERATION
    // =====================================================

    initial
    begin

        CLK = 1'b0;

        forever
            #(CLK_PERIOD / 2) CLK = ~CLK;

    end


    // =====================================================
    // 12. ACCELERATED DEBOUNCE TICK GENERATION
    // =====================================================
    //
    // One-clock enable pulse every 10 system clocks.
    //
    // Simulation tick period = 200 ns
    // =====================================================

    integer tick_counter;


    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            tick_counter <= 0;

            debounce_tick_en <= 1'b0;

        end

        else if (!tick_enable)
        begin

            tick_counter <= 0;

            debounce_tick_en <= 1'b0;

        end

        else if
        (
            tick_counter >= (TICK_CLOCK_COUNT - 1)
        )
        begin

            tick_counter <= 0;

            debounce_tick_en <= 1'b1;

        end

        else
        begin

            tick_counter <= tick_counter + 1;

            debounce_tick_en <= 1'b0;

        end

    end


    // =====================================================
    // 13. EVENT MONITOR
    // =====================================================
    //
    // Sample after nonblocking assignments.
    //
    // Event counters are cumulative and are not cleared
    // automatically by Hardware RESET.
    // =====================================================

    always @(posedge CLK)
    begin

        #1;

        if (!RESETN)
        begin

            prev_cmd_config = 1'b0;

            prev_cmd_count = 1'b0;

            prev_cmd_reset = 1'b0;

            prev_bus_change_pulse = 1'b0;

            prev_press_pulse = 16'd0;

            prev_release_pulse = 16'd0;

        end

        else
        begin

            // ---------------------------------------------
            // 13.1 Command Event Count
            // ---------------------------------------------

            if (cmd_config === 1'b1)
                config_event_count =
                    config_event_count + 1;

            if (cmd_count === 1'b1)
                count_event_count =
                    count_event_count + 1;

            if (cmd_reset === 1'b1)
                reset_event_count =
                    reset_event_count + 1;


            // ---------------------------------------------
            // 13.2 BUS Change Event Count
            // ---------------------------------------------

            if (bus_change_pulse === 1'b1)
                bus_event_count =
                    bus_event_count + 1;


            // ---------------------------------------------
            // 13.3 Button Event Count
            // ---------------------------------------------

            for (monitor_index = 0;
                 monitor_index < 16;
                 monitor_index = monitor_index + 1)
            begin

                if
                (
                    button_press_pulse[monitor_index]
                    === 1'b1
                )
                    press_event_count[monitor_index] =
                        press_event_count[monitor_index]
                        + 1;


                if
                (
                    button_release_pulse[monitor_index]
                    === 1'b1
                )
                    release_event_count[monitor_index] =
                        release_event_count[monitor_index]
                        + 1;

            end


            // ---------------------------------------------
            // 13.4 Command One-Hot Check
            // ---------------------------------------------

            case ({cmd_reset, cmd_config, cmd_count})

                3'b000,
                3'b001,
                3'b010,
                3'b100:
                begin
                end

                default:
                begin

                    onehot_error_count =
                        onehot_error_count + 1;

                end

            endcase


            // ---------------------------------------------
            // 13.5 Pulse Width Check
            // ---------------------------------------------

            if
            (
                (cmd_config && prev_cmd_config) ||

                (cmd_count && prev_cmd_count) ||

                (cmd_reset && prev_cmd_reset) ||

                (bus_change_pulse &&
                 prev_bus_change_pulse) ||

                (|(button_press_pulse &
                   prev_press_pulse)) ||

                (|(button_release_pulse &
                   prev_release_pulse))
            )
            begin

                pulse_width_error_count =
                    pulse_width_error_count + 1;

            end


            // ---------------------------------------------
            // 13.6 Active-High / Active-Low Comparison
            // ---------------------------------------------

            if
            (
                (button_level
                    !== al_button_level) ||

                (button_press_pulse
                    !== al_button_press_pulse) ||

                (button_release_pulse
                    !== al_button_release_pulse) ||

                (bus_data
                    !== al_bus_data) ||

                (bus_change_pulse
                    !== al_bus_change_pulse) ||

                (cmd_config
                    !== al_cmd_config) ||

                (cmd_count
                    !== al_cmd_count) ||

                (cmd_reset
                    !== al_cmd_reset) ||

                (input_ready
                    !== al_input_ready) ||

                (button_conflict
                    !== al_button_conflict)
            )
            begin

                polarity_error_count =
                    polarity_error_count + 1;

            end


            // ---------------------------------------------
            // 13.7 Save Previous Output
            // ---------------------------------------------

            prev_cmd_config = cmd_config;

            prev_cmd_count = cmd_count;

            prev_cmd_reset = cmd_reset;

            prev_bus_change_pulse =
                bus_change_pulse;

            prev_press_pulse =
                button_press_pulse;

            prev_release_pulse =
                button_release_pulse;

        end

    end


    // =====================================================
    // 14. TASK : WAIT CLOCK CYCLES
    // =====================================================

    task wait_cycles;

        input integer cycles;

        integer k;

        begin

            for (k = 0; k < cycles; k = k + 1)
            begin

                @(negedge CLK);

            end

        end

    endtask


    // =====================================================
    // 15. TASK : CLEAR EVENT COUNTERS
    // =====================================================

    task clear_events;

        integer k;

        begin

            @(negedge CLK);

            config_event_count = 0;

            count_event_count = 0;

            reset_event_count = 0;

            bus_event_count = 0;

            for (k = 0; k < 16; k = k + 1)
            begin

                press_event_count[k] = 0;

                release_event_count[k] = 0;

            end

        end

    endtask


    // =====================================================
    // 16. TASK : BEGIN TEST CASE
    // =====================================================

    task begin_test;

        input integer test_id;

        input [8*100-1:0] test_name;

        begin

            current_test_id = test_id;

            current_test_fail = 0;

            test_count = test_count + 1;

            $display("");

            $display(
                "--------------------------------------------------"
            );

            $display(
                "TC-%02d : %0s",
                test_id,
                test_name
            );

            $display(
                "--------------------------------------------------"
            );

        end

    endtask


    // =====================================================
    // 17. TASK : CHECK VALUE
    // =====================================================

    task check_value;

        input [8*100-1:0] check_name;

        input [31:0] actual_value;

        input [31:0] expected_value;

        begin

            check_count = check_count + 1;

            if (actual_value === expected_value)
            begin

                check_pass_count =
                    check_pass_count + 1;

                $display(
                    "[PASS] %0s : Expected=%0d Actual=%0d",
                    check_name,
                    expected_value,
                    actual_value
                );

            end

            else
            begin

                check_fail_count =
                    check_fail_count + 1;

                current_test_fail =
                    current_test_fail + 1;

                $display(
                    "[FAIL] %0s : Expected=%0d Actual=%0d",
                    check_name,
                    expected_value,
                    actual_value
                );

            end

        end

    endtask


    // =====================================================
    // 18. TASK : END TEST CASE
    // =====================================================

    task end_test;

        begin

            if (current_test_fail == 0)
            begin

                pass_count = pass_count + 1;

                $display(
                    "[TC PASS] TC-%02d",
                    current_test_id
                );

            end

            else
            begin

                fail_count = fail_count + 1;

                $display(
                    "[TC FAIL] TC-%02d : Errors=%0d",
                    current_test_id,
                    current_test_fail
                );

            end

        end

    endtask


    // =====================================================
    // 19. TASK : HARDWARE RESET
    // =====================================================

    task hardware_reset;

        begin

            @(negedge CLK);

            RESETN = 1'b0;

            wait_cycles(10);

            RESETN = 1'b1;

            wait_cycles(STABLE_CYCLES);

        end

    endtask


    // =====================================================
    // 20. TASK : NORMAL INPUT INITIALIZATION
    // =====================================================

    task prepare_idle;

        begin

            @(negedge CLK);

            tick_enable = 1'b1;

            SW = 16'd0;

            BUS_SW = 8'd0;

            hardware_reset;

            clear_events;

        end

    endtask


    // =====================================================
    // 21. TASK : PRESS BUTTON
    // =====================================================

    task press_button;

        input [15:0] button_mask;

        input integer hold_cycles;

        begin

            @(negedge CLK);

            SW = button_mask;

            wait_cycles(hold_cycles);

        end

    endtask


    // =====================================================
    // 22. TASK : RELEASE BUTTON
    // =====================================================

    task release_button;

        begin

            @(negedge CLK);

            SW = 16'd0;

            wait_cycles(STABLE_CYCLES);

        end

    endtask


    // =====================================================
    // 23. TASK : BUTTON CLICK
    // =====================================================

    task click_button;

        input [15:0] button_mask;

        begin

            press_button(
                button_mask,
                STABLE_CYCLES
            );

            release_button;

        end

    endtask


    // =====================================================
    // 24. TASK : SET BUS DATA
    // =====================================================

    task set_bus;

        input [7:0] value;

        begin

            @(negedge CLK);

            BUS_SW = value;

            wait_cycles(STABLE_CYCLES);

        end

    endtask


    // =====================================================
    // 25. TASK : CHECK COMMAND EVENT
    // =====================================================

    task check_commands;

        input integer expected_config;

        input integer expected_count;

        input integer expected_reset;

        begin

            check_value(
                "CONFIG Event Count",
                config_event_count,
                expected_config
            );

            check_value(
                "COUNT Event Count",
                count_event_count,
                expected_count
            );

            check_value(
                "RESET Event Count",
                reset_event_count,
                expected_reset
            );

        end

    endtask


    // =====================================================
    // 26. MAIN TEST SEQUENCE
    // =====================================================

    initial
    begin

        // -------------------------------------------------
        // 26.1 Initial Value
        // -------------------------------------------------

        RESETN = 1'b0;

        tick_enable = 1'b1;

        SW = 16'd0;

        BUS_SW = 8'd0;

        test_count = 0;

        pass_count = 0;

        fail_count = 0;

        check_count = 0;

        check_pass_count = 0;

        check_fail_count = 0;

        current_test_id = 0;

        current_test_fail = 0;

        simulation_done = 0;

        config_event_count = 0;

        count_event_count = 0;

        reset_event_count = 0;

        bus_event_count = 0;

        onehot_error_count = 0;

        pulse_width_error_count = 0;

        polarity_error_count = 0;

        prev_cmd_config = 1'b0;

        prev_cmd_count = 1'b0;

        prev_cmd_reset = 1'b0;

        prev_bus_change_pulse = 1'b0;

        prev_press_pulse = 16'd0;

        prev_release_pulse = 16'd0;

        expected_bus_data = 8'd0;

        expected_button = 16'd0;


        for (i = 0; i < 16; i = i + 1)
        begin

            press_event_count[i] = 0;

            release_event_count[i] = 0;

        end


        // -------------------------------------------------
        // 26.2 Display Simulation Information
        // -------------------------------------------------

        $display("");

        $display(
            "=================================================="
        );

        $display(" F.A.C.T. RTL VERIFICATION");

        $display(" FACT_INPUT_CTRL TESTBENCH V1.0");

        $display(" Developer B");

        $display(
            "=================================================="
        );

        $display(
            "System Clock Period : %0d ns",
            CLK_PERIOD
        );

        $display(
            "Simulation Tick     : %0d ns",
            CLK_PERIOD * TICK_CLOCK_COUNT
        );

        $display(
            "Debounce Samples    : %0d",
            DEBOUNCE_SAMPLES
        );

        $display(
            "Total Test Cases    : %0d",
            TOTAL_TEST_CASES
        );


        // =================================================
        // TC-01 : HARDWARE RESET
        // =================================================

        begin_test(1, "Hardware RESET");

        wait_cycles(10);

        check_value(
            "Button Level",
            button_level,
            0
        );

        check_value(
            "Button Press Pulse",
            button_press_pulse,
            0
        );

        check_value(
            "Button Release Pulse",
            button_release_pulse,
            0
        );

        check_value(
            "BUS Data",
            bus_data,
            0
        );

        check_value(
            "BUS Change Pulse",
            bus_change_pulse,
            0
        );

        check_value(
            "Command Outputs",
            {cmd_reset, cmd_config, cmd_count},
            0
        );

        check_value(
            "Input Ready",
            input_ready,
            0
        );

        check_value(
            "Button Conflict",
            button_conflict,
            0
        );

        end_test;


        // =================================================
        // TC-02 : HARDWARE RESET RELEASE
        // =================================================

        begin_test(2, "Hardware RESET Release");

        @(negedge CLK);

        RESETN = 1'b1;

        wait_cycles(5);

        check_value(
            "Input Ready Before Debounce",
            input_ready,
            0
        );

        check_commands(0, 0, 0);

        end_test;


        // =================================================
        // TC-03 : INPUT READY
        // =================================================

        begin_test(3, "Input Ready");

        wait_cycles(STABLE_CYCLES);

        check_value(
            "Input Ready After Stabilization",
            input_ready,
            1
        );

        check_value(
            "Initial BUS Data",
            bus_data,
            0
        );

        check_value(
            "Initial BUS Change Event",
            bus_event_count,
            0
        );

        check_commands(0, 0, 0);

        end_test;


        // =================================================
        // TC-04 : BUTTON SYNCHRONIZATION
        // =================================================

        begin_test(4, "Button Synchronization");

        prepare_idle;

        @(negedge CLK);

        SW = 16'h0001;

        wait_cycles(1);

        check_value(
            "Button Synchronizer Stage 1",
            DUT.sw_meta,
            16'h0001
        );

        check_value(
            "Button Synchronizer Stage 2 First Clock",
            DUT.sw_sync,
            0
        );

        wait_cycles(1);

        check_value(
            "Button Synchronizer Stage 2 Second Clock",
            DUT.sw_sync,
            16'h0001
        );

        check_value(
            "Button Level Before Debounce",
            button_level,
            0
        );

        wait_cycles(STABLE_CYCLES);

        check_value(
            "Stable Button Level",
            button_level,
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-05 : BUS SYNCHRONIZATION
        // =================================================

        begin_test(5, "BUS Synchronization");

        prepare_idle;

        @(negedge CLK);

        BUS_SW = 8'hA5;

        wait_cycles(1);

        check_value(
            "BUS Synchronizer Stage 1",
            DUT.bus_sw_meta,
            8'hA5
        );

        check_value(
            "BUS Synchronizer Stage 2 First Clock",
            DUT.bus_sw_sync,
            0
        );

        wait_cycles(1);

        check_value(
            "BUS Synchronizer Stage 2 Second Clock",
            DUT.bus_sw_sync,
            8'hA5
        );

        check_value(
            "BUS Data Before Debounce",
            bus_data,
            0
        );

        wait_cycles(STABLE_CYCLES);

        check_value(
            "Stable BUS Data",
            bus_data,
            8'hA5
        );

        end_test;


        // =================================================
        // TC-06 : CONFIG COMMAND
        // =================================================

        begin_test(6, "CONFIG Command");

        prepare_idle;

        click_button(16'h0001);

        check_commands(1, 0, 0);

        end_test;


        // =================================================
        // TC-07 : COUNT COMMAND
        // =================================================

        begin_test(7, "COUNT Command");

        prepare_idle;

        click_button(16'h0002);

        check_commands(0, 1, 0);

        end_test;


        // =================================================
        // TC-08 : RESET COMMAND
        // =================================================

        begin_test(8, "RESET Command");

        prepare_idle;

        click_button(16'h0004);

        check_commands(0, 0, 1);

        end_test;


        // =================================================
        // TC-09 : BUTTON PRESS PULSE
        // =================================================

        begin_test(9, "Button Press Pulse");

        prepare_idle;

        press_button(
            16'h0001,
            STABLE_CYCLES
        );

        check_value(
            "Button Press Event Count",
            press_event_count[0],
            1
        );

        check_value(
            "Button Level During Hold",
            button_level,
            1
        );

        check_value(
            "Press Pulse Returned to Zero",
            button_press_pulse,
            0
        );

        check_value(
            "Pulse Width Errors",
            pulse_width_error_count,
            0
        );

        release_button;

        end_test;


        // =================================================
        // TC-10 : BUTTON RELEASE PULSE
        // =================================================

        begin_test(10, "Button Release Pulse");

        prepare_idle;

        click_button(16'h0001);

        check_value(
            "Button Release Event Count",
            release_event_count[0],
            1
        );

        check_value(
            "Released Button Level",
            button_level,
            0
        );

        check_value(
            "Release Pulse Returned to Zero",
            button_release_pulse,
            0
        );

        check_value(
            "Pulse Width Errors",
            pulse_width_error_count,
            0
        );

        end_test;


        // =================================================
        // TC-11 : SHORT BUTTON INPUT
        // =================================================

        begin_test(11, "Short Button Input");

        prepare_idle;

        press_button(
            16'h0002,
            SHORT_CYCLES
        );

        release_button;

        check_commands(0, 0, 0);

        check_value(
            "Short Press Event",
            press_event_count[1],
            0
        );

        check_value(
            "Short Release Event",
            release_event_count[1],
            0
        );

        end_test;


        // =================================================
        // TC-12 : PRESS BOUNCING
        // =================================================

        begin_test(12, "Press Bouncing");

        prepare_idle;

        for (i = 0; i < 5; i = i + 1)
        begin

            press_button(
                16'h0001,
                SHORT_CYCLES
            );

            @(negedge CLK);

            SW = 16'd0;

            wait_cycles(SHORT_CYCLES);

        end

        check_commands(0, 0, 0);

        press_button(
            16'h0001,
            STABLE_CYCLES
        );

        check_commands(1, 0, 0);

        check_value(
            "Debounced Press Event",
            press_event_count[0],
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-13 : RELEASE BOUNCING
        // =================================================

        begin_test(13, "Release Bouncing");

        prepare_idle;

        press_button(
            16'h0002,
            STABLE_CYCLES
        );

        for (i = 0; i < 5; i = i + 1)
        begin

            @(negedge CLK);

            SW = 16'd0;

            wait_cycles(SHORT_CYCLES);

            press_button(
                16'h0002,
                SHORT_CYCLES
            );

        end

        check_value(
            "Release Events During Bounce",
            release_event_count[1],
            0
        );

        release_button;

        check_value(
            "Final Release Event",
            release_event_count[1],
            1
        );

        check_commands(0, 1, 0);

        end_test;


        // =================================================
        // TC-14 : CONFIG LONG PRESS
        // =================================================

        begin_test(14, "CONFIG Long Press");

        prepare_idle;

        press_button(
            16'h0001,
            LONG_CYCLES
        );

        check_commands(1, 0, 0);

        check_value(
            "CONFIG Press Event",
            press_event_count[0],
            1
        );

        release_button;

        check_commands(1, 0, 0);

        end_test;


        // =================================================
        // TC-15 : COUNT LONG PRESS
        // =================================================

        begin_test(15, "COUNT Long Press");

        prepare_idle;

        press_button(
            16'h0002,
            LONG_CYCLES
        );

        check_commands(0, 1, 0);

        check_value(
            "COUNT Press Event",
            press_event_count[1],
            1
        );

        release_button;

        check_commands(0, 1, 0);

        end_test;


        // =================================================
        // TC-16 : RESET LONG PRESS
        // =================================================

        begin_test(16, "RESET Long Press");

        prepare_idle;

        press_button(
            16'h0004,
            LONG_CYCLES
        );

        check_commands(0, 0, 1);

        check_value(
            "RESET Press Event",
            press_event_count[2],
            1
        );

        release_button;

        check_commands(0, 0, 1);

        end_test;


        // =================================================
        // TC-17 : REPEATED CONFIG
        // =================================================

        begin_test(17, "Repeated CONFIG");

        prepare_idle;

        for (i = 0; i < 5; i = i + 1)
        begin

            click_button(16'h0001);

        end

        check_commands(5, 0, 0);

        check_value(
            "CONFIG Press Events",
            press_event_count[0],
            5
        );

        check_value(
            "CONFIG Release Events",
            release_event_count[0],
            5
        );

        end_test;


        // =================================================
        // TC-18 : REPEATED COUNT
        // =================================================

        begin_test(18, "Repeated COUNT");

        prepare_idle;

        for (i = 0; i < 5; i = i + 1)
        begin

            click_button(16'h0002);

        end

        check_commands(0, 5, 0);

        check_value(
            "COUNT Press Events",
            press_event_count[1],
            5
        );

        check_value(
            "COUNT Release Events",
            release_event_count[1],
            5
        );

        end_test;


        // =================================================
        // TC-19 : REPEATED RESET
        // =================================================

        begin_test(19, "Repeated RESET");

        prepare_idle;

        for (i = 0; i < 5; i = i + 1)
        begin

            click_button(16'h0004);

        end

        check_commands(0, 0, 5);

        check_value(
            "RESET Press Events",
            press_event_count[2],
            5
        );

        check_value(
            "RESET Release Events",
            release_event_count[2],
            5
        );

        end_test;


        // =================================================
        // TC-20 : CONFIG + COUNT
        // =================================================

        begin_test(20, "CONFIG + COUNT Priority");

        prepare_idle;

        press_button(
            16'h0003,
            STABLE_CYCLES
        );

        check_commands(1, 0, 0);

        check_value(
            "Button Conflict",
            button_conflict,
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-21 : CONFIG + RESET
        // =================================================

        begin_test(21, "CONFIG + RESET Priority");

        prepare_idle;

        press_button(
            16'h0005,
            STABLE_CYCLES
        );

        check_commands(0, 0, 1);

        check_value(
            "Button Conflict",
            button_conflict,
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-22 : COUNT + RESET
        // =================================================

        begin_test(22, "COUNT + RESET Priority");

        prepare_idle;

        press_button(
            16'h0006,
            STABLE_CYCLES
        );

        check_commands(0, 0, 1);

        check_value(
            "Button Conflict",
            button_conflict,
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-23 : ALL COMMAND BUTTONS
        // =================================================

        begin_test(23, "All Command Buttons");

        prepare_idle;

        press_button(
            16'h0007,
            STABLE_CYCLES
        );

        check_commands(0, 0, 1);

        check_value(
            "Button Conflict",
            button_conflict,
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-24 : RESET HOLD + COUNT
        // =================================================

        begin_test(24, "RESET Hold + COUNT");

        prepare_idle;

        press_button(
            16'h0004,
            STABLE_CYCLES
        );

        press_button(
            16'h0006,
            STABLE_CYCLES
        );

        check_commands(0, 0, 1);

        check_value(
            "COUNT Raw Press Event",
            press_event_count[1],
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-25 : CONFIG HOLD + COUNT
        // =================================================

        begin_test(25, "CONFIG Hold + COUNT");

        prepare_idle;

        press_button(
            16'h0001,
            STABLE_CYCLES
        );

        press_button(
            16'h0003,
            STABLE_CYCLES
        );

        check_commands(1, 0, 0);

        check_value(
            "COUNT Raw Press Event",
            press_event_count[1],
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-26 : BLOCKED COMMAND RECOVERY
        // =================================================

        begin_test(26, "Blocked Command Recovery");

        prepare_idle;

        press_button(
            16'h0004,
            STABLE_CYCLES
        );

        press_button(
            16'h0006,
            STABLE_CYCLES
        );

        // Release RESET while COUNT remains held.

        press_button(
            16'h0002,
            STABLE_CYCLES
        );

        check_commands(0, 0, 1);

        wait_cycles(LONG_CYCLES);

        check_commands(0, 0, 1);

        // A fresh COUNT press must be accepted.

        release_button;

        click_button(16'h0002);

        check_commands(0, 1, 1);

        end_test;


        // =================================================
        // TC-27 : BUTTON CONFLICT
        // =================================================

        begin_test(27, "Button Conflict");

        prepare_idle;

        for (i = 0; i < 8; i = i + 1)
        begin

            expected_button = i;

            press_button(
                expected_button,
                STABLE_CYCLES
            );

            if
            (
                (i == 3) ||
                (i == 5) ||
                (i == 6) ||
                (i == 7)
            )
            begin

                check_value(
                    "Multiple Command Button Conflict",
                    button_conflict,
                    1
                );

            end

            else
            begin

                check_value(
                    "No Button Conflict",
                    button_conflict,
                    0
                );

            end

            release_button;

        end

        end_test;


        // =================================================
        // TC-28 : BUS DATA MINIMUM
        // =================================================

        begin_test(28, "BUS Data Minimum");

        prepare_idle;

        set_bus(8'd0);

        check_value(
            "BUS Minimum Data",
            bus_data,
            0
        );

        check_value(
            "No BUS Change Event",
            bus_event_count,
            0
        );

        end_test;


        // =================================================
        // TC-29 : BUS DATA MAXIMUM
        // =================================================

        begin_test(29, "BUS Data Maximum");

        prepare_idle;

        set_bus(8'd255);

        check_value(
            "BUS Maximum Data",
            bus_data,
            255
        );

        check_value(
            "BUS Change Event",
            bus_event_count,
            1
        );

        end_test;


        // =================================================
        // TC-30 : BUS BIT WEIGHT
        // =================================================

        begin_test(30, "BUS Bit Weight");

        prepare_idle;

        for (i = 0; i < 8; i = i + 1)
        begin

            expected_bus_data = 8'h01 << i;

            set_bus(expected_bus_data);

            check_value(
                "BUS Individual Bit Weight",
                bus_data,
                expected_bus_data
            );

        end

        check_value(
            "BUS Bit Change Events",
            bus_event_count,
            8
        );

        end_test;


        // =================================================
        // TC-31 : BUS DEBOUNCE
        // =================================================

        begin_test(31, "BUS Debounce");

        prepare_idle;

        set_bus(8'd99);

        clear_events;

        @(negedge CLK);

        BUS_SW = 8'd98;

        wait_cycles(SHORT_CYCLES);

        check_value(
            "Unstable BUS Value 98 Ignored",
            bus_data,
            99
        );

        @(negedge CLK);

        BUS_SW = 8'd96;

        wait_cycles(SHORT_CYCLES);

        check_value(
            "Unstable BUS Value 96 Ignored",
            bus_data,
            99
        );

        check_value(
            "No Premature BUS Event",
            bus_event_count,
            0
        );

        set_bus(8'd100);

        check_value(
            "Stable BUS Value Accepted",
            bus_data,
            100
        );

        check_value(
            "Stable BUS Change Event",
            bus_event_count,
            1
        );

        end_test;


        // =================================================
        // TC-32 : BUS CHANGE PULSE
        // =================================================

        begin_test(32, "BUS Change Pulse");

        prepare_idle;

        set_bus(8'd123);

        check_value(
            "First BUS Change Event",
            bus_event_count,
            1
        );

        wait_cycles(LONG_CYCLES);

        check_value(
            "No Repeated BUS Change Event",
            bus_event_count,
            1
        );

        set_bus(8'd123);

        check_value(
            "Same BUS Data No Event",
            bus_event_count,
            1
        );

        set_bus(8'd200);

        check_value(
            "Second BUS Change Event",
            bus_event_count,
            2
        );

        check_value(
            "BUS Pulse Returned to Zero",
            bus_change_pulse,
            0
        );

        check_value(
            "Pulse Width Errors",
            pulse_width_error_count,
            0
        );

        end_test;


        // =================================================
        // TC-33 : EXHAUSTIVE BUS DATA
        // =================================================

        begin_test(33, "Exhaustive BUS Data 0 to 255");

        prepare_idle;

        for (i = 0; i < 256; i = i + 1)
        begin

            expected_bus_data = i;

            set_bus(expected_bus_data);

            check_value(
                "Exhaustive BUS Data",
                bus_data,
                expected_bus_data
            );

        end

        check_value(
            "Exhaustive BUS Change Events",
            bus_event_count,
            255
        );

        check_commands(0, 0, 0);

        end_test;


        // =================================================
        // TC-34 : GENERAL BUTTON INPUT
        // =================================================

        begin_test(34, "General Button SW4 to SW16");

        prepare_idle;

        for (i = 3; i < 16; i = i + 1)
        begin

            expected_button = 16'h0001 << i;

            press_button(
                expected_button,
                STABLE_CYCLES
            );

            check_value(
                "General Button Level",
                button_level,
                expected_button
            );

            check_value(
                "General Button Press Event",
                press_event_count[i],
                1
            );

            release_button;

            check_value(
                "General Button Release Event",
                release_event_count[i],
                1
            );

            check_value(
                "General Button Released",
                button_level,
                0
            );

        end

        check_commands(0, 0, 0);

        check_value(
            "No Command Button Conflict",
            button_conflict,
            0
        );

        end_test;


        // =================================================
        // TC-35 : DEBOUNCE TICK DISABLE
        // =================================================

        begin_test(35, "Debounce Tick Disable");

        prepare_idle;

        @(negedge CLK);

        tick_enable = 1'b0;

        wait_cycles(20);

        SW = 16'h0002;

        BUS_SW = 8'd200;

        wait_cycles(LONG_CYCLES);

        check_value(
            "Button Level Without Tick",
            button_level,
            0
        );

        check_value(
            "BUS Data Without Tick",
            bus_data,
            0
        );

        check_commands(0, 0, 0);

        check_value(
            "BUS Change Without Tick",
            bus_event_count,
            0
        );

        @(negedge CLK);

        tick_enable = 1'b1;

        wait_cycles(STABLE_CYCLES);

        check_value(
            "Button Level After Tick Recovery",
            button_level,
            2
        );

        check_value(
            "BUS Data After Tick Recovery",
            bus_data,
            200
        );

        check_commands(0, 1, 0);

        check_value(
            "BUS Event After Tick Recovery",
            bus_event_count,
            1
        );

        release_button;

        end_test;


        // =================================================
        // TC-36 : RUNTIME HARDWARE RESET
        // =================================================

        begin_test(36, "Runtime Hardware RESET");

        prepare_idle;

        set_bus(8'd123);

        press_button(
            16'h0001,
            STABLE_CYCLES
        );

        check_commands(1, 0, 0);

        @(negedge CLK);

        RESETN = 1'b0;

        wait_cycles(10);

        check_value(
            "Runtime Reset Button Level",
            button_level,
            0
        );

        check_value(
            "Runtime Reset BUS Data",
            bus_data,
            0
        );

        check_value(
            "Runtime Reset Commands",
            {cmd_reset, cmd_config, cmd_count},
            0
        );

        check_value(
            "Runtime Reset Input Ready",
            input_ready,
            0
        );

        SW = 16'd0;

        BUS_SW = 8'd0;

        RESETN = 1'b1;

        wait_cycles(STABLE_CYCLES);

        check_value(
            "Input Ready After Runtime Reset",
            input_ready,
            1
        );

        check_commands(1, 0, 0);

        end_test;


        // =================================================
        // TC-37 : STARTUP BUTTON PROTECTION
        // =================================================

        begin_test(37, "Startup Button Protection");

        for (i = 0; i < 3; i = i + 1)
        begin

            prepare_idle;

            @(negedge CLK);

            RESETN = 1'b0;

            SW = 16'h0001 << i;

            wait_cycles(10);

            RESETN = 1'b1;

            wait_cycles(STABLE_CYCLES);

            check_value(
                "Input Ready With Held Startup Button",
                input_ready,
                0
            );

            check_commands(0, 0, 0);

            wait_cycles(LONG_CYCLES);

            check_commands(0, 0, 0);

            release_button;

            check_value(
                "Input Ready After Button Release",
                input_ready,
                1
            );

            check_commands(0, 0, 0);

            click_button(16'h0001 << i);

            case (i)

                0: check_commands(1, 0, 0);

                1: check_commands(0, 1, 0);

                2: check_commands(0, 0, 1);

            endcase

        end

        end_test;


        // =================================================
        // TC-38 : REPEATED HARDWARE RESET
        // =================================================

        begin_test(38, "Repeated Hardware RESET");

        prepare_idle;

        for (i = 0; i < 5; i = i + 1)
        begin

            @(negedge CLK);

            RESETN = 1'b0;

            wait_cycles(10);

            check_value(
                "Repeated Reset Input Ready",
                input_ready,
                0
            );

            check_value(
                "Repeated Reset Command Outputs",
                {cmd_reset, cmd_config, cmd_count},
                0
            );

            RESETN = 1'b1;

            wait_cycles(STABLE_CYCLES);

            check_value(
                "Repeated Reset Recovery",
                input_ready,
                1
            );

            click_button(16'h0002);

            check_value(
                "COUNT After Reset Recovery",
                count_event_count,
                i + 1
            );

        end

        check_commands(0, 5, 0);

        end_test;


        // =================================================
        // TC-39 : INPUT POLARITY
        // =================================================

        begin_test(39, "Active-High / Active-Low Polarity");

        prepare_idle;

        set_bus(8'hA5);

        check_value(
            "Active-Low BUS Data",
            al_bus_data,
            8'hA5
        );

        check_value(
            "Active-Low Input Ready",
            al_input_ready,
            1
        );

        press_button(
            16'h0001,
            STABLE_CYCLES
        );

        check_value(
            "Active-Low CONFIG Button Level",
            al_button_level,
            1
        );

        release_button;

        click_button(16'h0002);

        click_button(16'h0004);

        check_commands(1, 1, 1);

        check_value(
            "Active-High / Active-Low Mismatch",
            polarity_error_count,
            0
        );

        end_test;


        // =================================================
        // TC-40 : COMMAND ONE-HOT
        // =================================================

        begin_test(40, "Command One-Hot Verification");

        prepare_idle;

        for (i = 0; i < 8; i = i + 1)
        begin

            clear_events;

            click_button(i);

            case (i)

                0: check_commands(0, 0, 0);

                1: check_commands(1, 0, 0);

                2: check_commands(0, 1, 0);

                3: check_commands(1, 0, 0);

                4: check_commands(0, 0, 1);

                5: check_commands(0, 0, 1);

                6: check_commands(0, 0, 1);

                7: check_commands(0, 0, 1);

            endcase

        end

        check_value(
            "Command One-Hot Errors",
            onehot_error_count,
            0
        );

        check_value(
            "Pulse Width Errors",
            pulse_width_error_count,
            0
        );

        check_value(
            "Input Polarity Errors",
            polarity_error_count,
            0
        );

        end_test;


        // =================================================
        // 27. FINAL VERIFICATION SUMMARY
        // =================================================

        $display("");

        $display(
            "=================================================="
        );

        $display(" FACT_INPUT_CTRL VERIFICATION SUMMARY");

        $display(
            "=================================================="
        );

        $display(
            "Total Test Cases      : %0d",
            test_count
        );

        $display(
            "PASS Test Cases       : %0d",
            pass_count
        );

        $display(
            "FAIL Test Cases       : %0d",
            fail_count
        );

        $display(
            "Total Checks          : %0d",
            check_count
        );

        $display(
            "PASS Checks           : %0d",
            check_pass_count
        );

        $display(
            "FAIL Checks           : %0d",
            check_fail_count
        );

        $display(
            "One-Hot Errors        : %0d",
            onehot_error_count
        );

        $display(
            "Pulse Width Errors    : %0d",
            pulse_width_error_count
        );

        $display(
            "Polarity Errors       : %0d",
            polarity_error_count
        );

        $display(
            "Simulation Time       : %0t",
            $time
        );

        $display(
            "--------------------------------------------------"
        );


        if
        (
            (test_count == TOTAL_TEST_CASES) &&

            (pass_count == TOTAL_TEST_CASES) &&

            (fail_count == 0) &&

            (check_fail_count == 0) &&

            (onehot_error_count == 0) &&

            (pulse_width_error_count == 0) &&

            (polarity_error_count == 0)
        )
        begin

            simulation_done = 1;

            $display(" FINAL RESULT : ALL TESTS PASSED");

        end

        else
        begin

            simulation_done = -1;

            $display(" FINAL RESULT : VERIFICATION FAILED");

        end

        $display(
            "=================================================="
        );

        $finish;

    end


    // =====================================================
    // 28. SIMULATION WATCHDOG
    // =====================================================
    //
    // Maximum simulation time : 100 ms
    // =====================================================

    initial
    begin

        #100000000;

        if (simulation_done == 0)
        begin

            simulation_done = -1;

            $display("");

            $display(
                "[FAIL] SIMULATION WATCHDOG TIMEOUT"
            );

            $finish;

        end

    end


endmodule


// =========================================================
// End of File
// TB_FACT_INPUT_CTRL.v
// Version : V1.0
// =========================================================
