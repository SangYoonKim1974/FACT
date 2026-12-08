`timescale 1ns / 1ps

// =========================================================
// Project     : F.A.C.T.
// Module ID   : A-04
// File Name   : TB_FACT_CMD_CTRL.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer A
// Tool        : ModelSim ALTERA 10.1d
// Language    : Verilog HDL-2001
// Status      : DRAFT
//
// Description
// ---------------------------------------------------------
// 1. Hardware Reset Verification
// 2. Local Command Verification
// 3. Remote Command Verification
// 4. Invalid Command Verification
// 5. Command Priority Verification
// 6. Command Conflict Verification
// 7. Configuration Data Verification
// 8. Command Pulse Verification
// 9. Continuous Command Verification
// 10. Automatic PASS / FAIL Evaluation
//
// Total Test Cases : 36
// Clock Frequency  : 50 MHz
// Clock Period     : 20 ns
// =========================================================


module TB_FACT_CMD_CTRL;


    // =====================================================
    // 1. COMMAND CODE DEFINITION
    // =====================================================

    localparam [7:0] CMD_NONE    = 8'h00;
    localparam [7:0] CMD_START   = 8'h01;
    localparam [7:0] CMD_STOP    = 8'h02;
    localparam [7:0] CMD_RESET   = 8'h03;
    localparam [7:0] CMD_PRODUCT = 8'h04;
    localparam [7:0] CMD_ERROR   = 8'h05;
    localparam [7:0] CMD_CONFIG  = 8'h06;


    // =====================================================
    // 2. COMMAND OUTPUT MASK
    // =====================================================
    //
    // Bit 5 : RESET
    // Bit 4 : ERROR
    // Bit 3 : STOP
    // Bit 2 : START
    // Bit 1 : CONFIG
    // Bit 0 : PRODUCT
    // =====================================================

    localparam [5:0] MASK_NONE    = 6'b000000;
    localparam [5:0] MASK_RESET   = 6'b100000;
    localparam [5:0] MASK_ERROR   = 6'b010000;
    localparam [5:0] MASK_STOP    = 6'b001000;
    localparam [5:0] MASK_START   = 6'b000100;
    localparam [5:0] MASK_CONFIG  = 6'b000010;
    localparam [5:0] MASK_PRODUCT = 6'b000001;


    // =====================================================
    // 3. SYSTEM CLOCK AND RESET
    // =====================================================

    reg CLK;
    reg RESETN;


    // =====================================================
    // 4. LOCAL COMMAND INPUT
    // =====================================================

    reg local_start;
    reg local_stop;
    reg local_reset;
    reg local_product;
    reg local_error;
    reg local_config;

    reg [3:0] local_target;
    reg       local_motor_dir;
    reg       local_dir_update_en;


    // =====================================================
    // 5. REMOTE COMMAND INPUT
    // =====================================================

    reg       remote_valid;
    reg [7:0] remote_cmd;

    reg [3:0] remote_target;
    reg       remote_motor_dir;
    reg       remote_dir_update_en;


    // =====================================================
    // 6. FSM COMMAND OUTPUT
    // =====================================================

    wire cmd_start;
    wire cmd_stop;
    wire cmd_reset;
    wire cmd_product;
    wire cmd_error;


    // =====================================================
    // 7. CONFIGURATION OUTPUT
    // =====================================================

    wire       cmd_config;

    wire [3:0] target_value;
    wire       motor_dir_req;
    wire       dir_update_en;


    // =====================================================
    // 8. COMMAND MONITORING OUTPUT
    // =====================================================

    wire       cmd_valid;
    wire       cmd_invalid;
    wire       cmd_conflict;
    wire       cmd_source;
    wire [7:0] cmd_code;


    // =====================================================
    // 9. TESTBENCH MONITORING SIGNALS
    // =====================================================

    wire [5:0] actual_command;

    integer test_id;
    integer total_count;
    integer pass_count;
    integer fail_count;

    integer test_failed;

    reg test_done;

    reg [5:0] expected_command;

    reg       expected_valid;
    reg       expected_invalid;
    reg       expected_conflict;
    reg       expected_source;

    reg [7:0] expected_code;

    reg [3:0] expected_target;
    reg       expected_motor_dir;
    reg       expected_dir_update_en;


    assign actual_command = {

        cmd_reset,
        cmd_error,
        cmd_stop,
        cmd_start,
        cmd_config,
        cmd_product

    };


    // =====================================================
    // 10. DUT INSTANTIATION
    // =====================================================

    FACT_CMD_CTRL #(

        .CMD_NONE    (CMD_NONE),
        .CMD_START   (CMD_START),
        .CMD_STOP    (CMD_STOP),
        .CMD_RESET   (CMD_RESET),
        .CMD_PRODUCT (CMD_PRODUCT),
        .CMD_ERROR   (CMD_ERROR),
        .CMD_CONFIG  (CMD_CONFIG)

    ) DUT (

        .CLK                  (CLK),
        .RESETN               (RESETN),

        .local_start          (local_start),
        .local_stop           (local_stop),
        .local_reset          (local_reset),
        .local_product        (local_product),
        .local_error          (local_error),
        .local_config         (local_config),

        .local_target         (local_target),
        .local_motor_dir      (local_motor_dir),
        .local_dir_update_en  (local_dir_update_en),

        .remote_valid         (remote_valid),
        .remote_cmd           (remote_cmd),

        .remote_target        (remote_target),
        .remote_motor_dir     (remote_motor_dir),
        .remote_dir_update_en (remote_dir_update_en),

        .cmd_start            (cmd_start),
        .cmd_stop             (cmd_stop),
        .cmd_reset            (cmd_reset),
        .cmd_product          (cmd_product),
        .cmd_error            (cmd_error),

        .cmd_config           (cmd_config),

        .target_value         (target_value),
        .motor_dir_req        (motor_dir_req),
        .dir_update_en        (dir_update_en),

        .cmd_valid            (cmd_valid),
        .cmd_invalid          (cmd_invalid),
        .cmd_conflict         (cmd_conflict),
        .cmd_source           (cmd_source),
        .cmd_code             (cmd_code)

    );


    // =====================================================
    // 11. SYSTEM CLOCK GENERATION
    // =====================================================
    //
    // 50 MHz = 20 ns
    // Half Period = 10 ns
    // =====================================================

    initial
    begin

        CLK = 1'b0;

    end


    always #10 CLK = ~CLK;


    // =====================================================
    // 12. CLEAR INPUT TASK
    // =====================================================

    task clear_inputs;

        begin

            local_start          = 1'b0;
            local_stop           = 1'b0;
            local_reset          = 1'b0;
            local_product        = 1'b0;
            local_error          = 1'b0;
            local_config         = 1'b0;

            local_target         = 4'd0;
            local_motor_dir      = 1'b0;
            local_dir_update_en  = 1'b0;

            remote_valid         = 1'b0;
            remote_cmd           = CMD_NONE;

            remote_target        = 4'd0;
            remote_motor_dir     = 1'b0;
            remote_dir_update_en = 1'b0;

        end

    endtask


    // =====================================================
    // 13. PREPARE INPUT TASK
    // =====================================================
    //
    // Change stimulus at the falling clock edge.
    // This avoids a race with the DUT rising edge.
    // =====================================================

    task prepare_inputs;

        begin

            @(negedge CLK);

            clear_inputs;

        end

    endtask


    // =====================================================
    // 14. LOCAL COMMAND TASK
    // =====================================================

    task set_local_command;

        input [5:0] command_mask;

        begin

            local_reset   = command_mask[5];
            local_error   = command_mask[4];
            local_stop    = command_mask[3];
            local_start   = command_mask[2];
            local_config  = command_mask[1];
            local_product = command_mask[0];

        end

    endtask


    // =====================================================
    // 15. REMOTE COMMAND TASK
    // =====================================================

    task set_remote_command;

        input [7:0] command_code;

        begin

            remote_valid = 1'b1;
            remote_cmd   = command_code;

        end

    endtask


    // =====================================================
    // 16. START TEST TASK
    // =====================================================

    task begin_test;

        input integer id;

        input [8*100-1:0] description;

        begin

            test_id     = id;
            test_failed = 0;

            total_count = total_count + 1;

            $display("");
            $display(
                "--------------------------------------------------"
            );

            $display(
                "[CMD-T%02d] %0s",
                test_id,
                description
            );

            $display(
                "--------------------------------------------------"
            );

        end

    endtask


    // =====================================================
    // 17. CHECK OUTPUT TASK
    // =====================================================
    //
    // All outputs are checked using case inequality.
    // X and Z values are treated as mismatches.
    //
    // This task may be called multiple times in one test.
    // =====================================================

    task check_outputs;

        input [5:0] exp_command;

        input       exp_valid;
        input       exp_invalid;
        input       exp_conflict;
        input       exp_source;

        input [7:0] exp_code;

        input [3:0] exp_target;
        input       exp_motor_dir;
        input       exp_dir_update;


        begin

            expected_command       = exp_command;

            expected_valid         = exp_valid;
            expected_invalid       = exp_invalid;
            expected_conflict      = exp_conflict;
            expected_source        = exp_source;

            expected_code          = exp_code;

            expected_target        = exp_target;
            expected_motor_dir     = exp_motor_dir;
            expected_dir_update_en = exp_dir_update;


            // ---------------------------------------------
            // Command Output Check
            // ---------------------------------------------

            if (actual_command !== exp_command)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: command expected=%b actual=%b",
                    exp_command,
                    actual_command
                );

            end


            // ---------------------------------------------
            // Command Valid Check
            // ---------------------------------------------

            if (cmd_valid !== exp_valid)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: cmd_valid expected=%b actual=%b",
                    exp_valid,
                    cmd_valid
                );

            end


            // ---------------------------------------------
            // Invalid Command Check
            // ---------------------------------------------

            if (cmd_invalid !== exp_invalid)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: cmd_invalid expected=%b actual=%b",
                    exp_invalid,
                    cmd_invalid
                );

            end


            // ---------------------------------------------
            // Command Conflict Check
            // ---------------------------------------------

            if (cmd_conflict !== exp_conflict)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: cmd_conflict expected=%b actual=%b",
                    exp_conflict,
                    cmd_conflict
                );

            end


            // ---------------------------------------------
            // Command Source Check
            // ---------------------------------------------

            if (cmd_source !== exp_source)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: cmd_source expected=%b actual=%b",
                    exp_source,
                    cmd_source
                );

            end


            // ---------------------------------------------
            // Command Code Check
            // ---------------------------------------------

            if (cmd_code !== exp_code)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: cmd_code expected=%h actual=%h",
                    exp_code,
                    cmd_code
                );

            end


            // ---------------------------------------------
            // Target Value Check
            // ---------------------------------------------

            if (target_value !== exp_target)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: target_value expected=%d actual=%d",
                    exp_target,
                    target_value
                );

            end


            // ---------------------------------------------
            // Motor Direction Check
            // ---------------------------------------------

            if (motor_dir_req !== exp_motor_dir)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: motor_dir_req expected=%b actual=%b",
                    exp_motor_dir,
                    motor_dir_req
                );

            end


            // ---------------------------------------------
            // Direction Update Permission Check
            // ---------------------------------------------

            if (dir_update_en !== exp_dir_update)
            begin

                test_failed = 1;

                $display(
                    "  ERROR: dir_update_en expected=%b actual=%b",
                    exp_dir_update,
                    dir_update_en
                );

            end


            // ---------------------------------------------
            // Actual Output Display
            // ---------------------------------------------

            $display(
                "  TIME          : %0t",
                $time
            );

            $display(
                "  COMMAND       : %b",
                actual_command
            );

            $display(
                "  CODE          : 0x%02h",
                cmd_code
            );

            $display(
                "  VALID         : %b",
                cmd_valid
            );

            $display(
                "  INVALID       : %b",
                cmd_invalid
            );

            $display(
                "  CONFLICT      : %b",
                cmd_conflict
            );

            $display(
                "  SOURCE        : %b",
                cmd_source
            );

            $display(
                "  TARGET        : %0d",
                target_value
            );

            $display(
                "  MOTOR DIR     : %b",
                motor_dir_req
            );

            $display(
                "  DIR UPDATE EN : %b",
                dir_update_en
            );

        end

    endtask


    // =====================================================
    // 18. CLOCK AND CHECK TASK
    // =====================================================
    //
    // Wait for the rising edge and allow NBA updates.
    // =====================================================

    task clock_and_check;

        input [5:0] exp_command;

        input       exp_valid;
        input       exp_invalid;
        input       exp_conflict;
        input       exp_source;

        input [7:0] exp_code;

        input [3:0] exp_target;
        input       exp_motor_dir;
        input       exp_dir_update;


        begin

            @(posedge CLK);

            #1;

            check_outputs(

                exp_command,

                exp_valid,
                exp_invalid,
                exp_conflict,
                exp_source,

                exp_code,

                exp_target,
                exp_motor_dir,
                exp_dir_update

            );

        end

    endtask


    // =====================================================
    // 19. END TEST TASK
    // =====================================================

    task end_test;

        begin

            if (test_failed == 0)
            begin

                pass_count = pass_count + 1;

                $display(
                    "[PASS] CMD-T%02d",
                    test_id
                );

            end

            else
            begin

                fail_count = fail_count + 1;

                $display(
                    "[FAIL] CMD-T%02d",
                    test_id
                );

            end

        end

    endtask


    // =====================================================
    // 20. MAIN TEST SEQUENCE
    // =====================================================

    initial
    begin

        $timeformat(-9, 0, " ns", 10);

        test_id     = 0;
        total_count = 0;
        pass_count  = 0;
        fail_count  = 0;

        test_failed = 0;
        test_done   = 1'b0;

        expected_command       = MASK_NONE;

        expected_valid         = 1'b0;
        expected_invalid       = 1'b0;
        expected_conflict      = 1'b0;
        expected_source        = 1'b0;

        expected_code          = CMD_NONE;

        expected_target        = 4'd0;
        expected_motor_dir     = 1'b0;
        expected_dir_update_en = 1'b0;

        RESETN = 1'b1;

        clear_inputs;


        $display("");
        $display(
            "=================================================="
        );

        $display(
            " F.A.C.T. RTL VERIFICATION"
        );

        $display(
            " FACT_CMD_CTRL TESTBENCH V1.0"
        );

        $display(
            " Developer A"
        );

        $display(
            " Clock Frequency : 50 MHz"
        );

        $display(
            " Total Test Cases: 36"
        );

        $display(
            "=================================================="
        );


        // =================================================
        // CMD-T01 : HARDWARE RESET
        // =================================================

        begin_test(1, "Hardware Reset");

        #2;

        RESETN = 1'b0;

        #1;

        check_outputs(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd0, 0, 0

        );

        clock_and_check(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T02 : RESET RELEASE
        // =================================================

        begin_test(2, "Reset Release");

        prepare_inputs;

        RESETN = 1'b1;

        clock_and_check(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T03 : LOCAL START
        // =================================================

        begin_test(3, "Local START Command");

        prepare_inputs;

        set_local_command(MASK_START);

        clock_and_check(

            MASK_START,
            1, 0, 0, 0,
            CMD_START,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T04 : LOCAL STOP
        // =================================================

        begin_test(4, "Local STOP Command");

        prepare_inputs;

        set_local_command(MASK_STOP);

        clock_and_check(

            MASK_STOP,
            1, 0, 0, 0,
            CMD_STOP,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T05 : LOCAL RESET
        // =================================================

        begin_test(5, "Local RESET Command");

        prepare_inputs;

        set_local_command(MASK_RESET);

        clock_and_check(

            MASK_RESET,
            1, 0, 0, 0,
            CMD_RESET,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T06 : LOCAL PRODUCT
        // =================================================

        begin_test(6, "Local PRODUCT Command");

        prepare_inputs;

        set_local_command(MASK_PRODUCT);

        clock_and_check(

            MASK_PRODUCT,
            1, 0, 0, 0,
            CMD_PRODUCT,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T07 : LOCAL ERROR
        // =================================================

        begin_test(7, "Local ERROR Command");

        prepare_inputs;

        set_local_command(MASK_ERROR);

        clock_and_check(

            MASK_ERROR,
            1, 0, 0, 0,
            CMD_ERROR,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T08 : LOCAL CONFIG
        // =================================================

        begin_test(8, "Local CONFIG Command");

        prepare_inputs;

        set_local_command(MASK_CONFIG);

        local_target        = 4'd10;
        local_motor_dir     = 1'b1;
        local_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 0,
            CMD_CONFIG,
            4'd10, 1, 1

        );

        end_test;


        // =================================================
        // CMD-T09 : REMOTE START
        // =================================================

        begin_test(9, "Remote START Command");

        prepare_inputs;

        set_remote_command(CMD_START);

        clock_and_check(

            MASK_START,
            1, 0, 0, 1,
            CMD_START,
            4'd10, 1, 0

        );

        end_test;


        // =================================================
        // CMD-T10 : REMOTE STOP
        // =================================================

        begin_test(10, "Remote STOP Command");

        prepare_inputs;

        set_remote_command(CMD_STOP);

        clock_and_check(

            MASK_STOP,
            1, 0, 0, 1,
            CMD_STOP,
            4'd10, 1, 0

        );

        end_test;


        // =================================================
        // CMD-T11 : REMOTE RESET
        // =================================================

        begin_test(11, "Remote RESET Command");

        prepare_inputs;

        set_remote_command(CMD_RESET);

        clock_and_check(

            MASK_RESET,
            1, 0, 0, 1,
            CMD_RESET,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T12 : REMOTE PRODUCT
        // =================================================

        begin_test(12, "Remote PRODUCT Command");

        prepare_inputs;

        set_remote_command(CMD_PRODUCT);

        clock_and_check(

            MASK_PRODUCT,
            1, 0, 0, 1,
            CMD_PRODUCT,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T13 : REMOTE ERROR
        // =================================================

        begin_test(13, "Remote ERROR Command");

        prepare_inputs;

        set_remote_command(CMD_ERROR);

        clock_and_check(

            MASK_ERROR,
            1, 0, 0, 1,
            CMD_ERROR,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T14 : REMOTE CONFIG
        // =================================================

        begin_test(14, "Remote CONFIG Command");

        prepare_inputs;

        set_remote_command(CMD_CONFIG);

        remote_target        = 4'd12;
        remote_motor_dir     = 1'b0;
        remote_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 1,
            CMD_CONFIG,
            4'd12, 0, 1

        );

        end_test;


        // =================================================
        // CMD-T15 : INVALID REMOTE COMMAND
        // =================================================

        begin_test(15, "Invalid Remote Command 0xFF");

        prepare_inputs;

        set_remote_command(8'hFF);

        clock_and_check(

            MASK_NONE,
            0, 1, 0, 0,
            CMD_NONE,
            4'd12, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T16 : REMOTE VALID DISABLED
        // =================================================

        begin_test(16, "Remote Valid Disabled");

        prepare_inputs;

        remote_valid = 1'b0;
        remote_cmd   = CMD_START;

        clock_and_check(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd12, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T17 : STOP OVER START
        // =================================================

        begin_test(17, "Priority STOP over START");

        prepare_inputs;

        set_local_command(MASK_START);

        set_remote_command(CMD_STOP);

        clock_and_check(

            MASK_STOP,
            1, 0, 1, 1,
            CMD_STOP,
            4'd12, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T18 : ERROR OVER STOP
        // =================================================

        begin_test(18, "Priority ERROR over STOP");

        prepare_inputs;

        set_local_command(MASK_STOP);

        set_remote_command(CMD_ERROR);

        clock_and_check(

            MASK_ERROR,
            1, 0, 1, 1,
            CMD_ERROR,
            4'd12, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T19 : RESET OVER ERROR
        // =================================================

        begin_test(19, "Priority RESET over ERROR");

        prepare_inputs;

        set_local_command(MASK_ERROR);

        set_remote_command(CMD_RESET);

        clock_and_check(

            MASK_RESET,
            1, 0, 1, 1,
            CMD_RESET,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T20 : START OVER CONFIG
        // =================================================

        begin_test(20, "Priority START over CONFIG");

        prepare_inputs;

        set_local_command(

            MASK_START | MASK_CONFIG

        );

        local_target        = 4'd9;
        local_motor_dir     = 1'b1;
        local_dir_update_en = 1'b1;

        clock_and_check(

            MASK_START,
            1, 0, 1, 0,
            CMD_START,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T21 : CONFIG OVER PRODUCT
        // =================================================

        begin_test(21, "Priority CONFIG over PRODUCT");

        prepare_inputs;

        set_local_command(

            MASK_CONFIG | MASK_PRODUCT

        );

        local_target        = 4'd7;
        local_motor_dir     = 1'b1;
        local_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 1, 0,
            CMD_CONFIG,
            4'd7, 1, 1

        );

        end_test;


        // =================================================
        // CMD-T22 : LOCAL CONFIG OVER REMOTE CONFIG
        // =================================================

        begin_test(22, "Local CONFIG over Remote CONFIG");

        prepare_inputs;

        set_local_command(MASK_CONFIG);

        local_target        = 4'd5;
        local_motor_dir     = 1'b0;
        local_dir_update_en = 1'b0;

        set_remote_command(CMD_CONFIG);

        remote_target        = 4'd14;
        remote_motor_dir     = 1'b1;
        remote_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 1, 0,
            CMD_CONFIG,
            4'd5, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T23 : IDENTICAL COMMAND CONFLICT
        // =================================================

        begin_test(23, "Identical Local and Remote START");

        prepare_inputs;

        set_local_command(MASK_START);

        set_remote_command(CMD_START);

        clock_and_check(

            MASK_START,
            1, 0, 1, 0,
            CMD_START,
            4'd5, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T24 : ONE CLOCK COMMAND PULSE
        // =================================================

        begin_test(24, "One Clock Command Pulse");

        // Idle before a new command.

        prepare_inputs;

        clock_and_check(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd5, 0, 0

        );


        // Generate one START event.

        prepare_inputs;

        set_local_command(MASK_START);

        clock_and_check(

            MASK_START,
            1, 0, 0, 0,
            CMD_START,
            4'd5, 0, 0

        );


        // Remove command input.

        prepare_inputs;

        clock_and_check(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd5, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T25 : BACK-TO-BACK COMMANDS
        // =================================================

        begin_test(25, "Back-to-Back Commands");

        // Clock 1 : START

        prepare_inputs;

        set_local_command(MASK_START);

        clock_and_check(

            MASK_START,
            1, 0, 0, 0,
            CMD_START,
            4'd5, 0, 0

        );


        // Clock 2 : Remote PRODUCT

        prepare_inputs;

        set_remote_command(CMD_PRODUCT);

        clock_and_check(

            MASK_PRODUCT,
            1, 0, 0, 1,
            CMD_PRODUCT,
            4'd5, 0, 0

        );


        // Clock 3 : STOP

        prepare_inputs;

        set_local_command(MASK_STOP);

        clock_and_check(

            MASK_STOP,
            1, 0, 0, 0,
            CMD_STOP,
            4'd5, 0, 0

        );


        // Clock 4 : Idle

        prepare_inputs;

        clock_and_check(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd5, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T26 : MAXIMUM TARGET VALUE
        // =================================================

        begin_test(26, "CONFIG Maximum Target Value");

        prepare_inputs;

        set_local_command(MASK_CONFIG);

        local_target        = 4'd15;
        local_motor_dir     = 1'b1;
        local_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 0,
            CMD_CONFIG,
            4'd15, 1, 1

        );

        end_test;


        // =================================================
        // CMD-T27 : MINIMUM TARGET VALUE
        // =================================================

        begin_test(27, "CONFIG Minimum Target Value");

        prepare_inputs;

        set_remote_command(CMD_CONFIG);

        remote_target        = 4'd0;
        remote_motor_dir     = 1'b0;
        remote_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 1,
            CMD_CONFIG,
            4'd0, 0, 1

        );

        end_test;


        // =================================================
        // CMD-T28 : DIRECTION UPDATE ENABLE
        // =================================================

        begin_test(28, "Direction Update Enabled");

        prepare_inputs;

        set_local_command(MASK_CONFIG);

        local_target        = 4'd6;
        local_motor_dir     = 1'b1;
        local_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 0,
            CMD_CONFIG,
            4'd6, 1, 1

        );

        end_test;


        // =================================================
        // CMD-T29 : DIRECTION UPDATE DISABLE
        // =================================================
        //
        // CMD_CTRL forwards the requested direction.
        // FACT_REG is responsible for retaining its stored
        // motor direction when dir_update_en is zero.
        // =================================================

        begin_test(29, "Direction Update Disabled");

        prepare_inputs;

        set_local_command(MASK_CONFIG);

        local_target        = 4'd8;
        local_motor_dir     = 1'b0;
        local_dir_update_en = 1'b0;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 0,
            CMD_CONFIG,
            4'd8, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T30 : ASYNCHRONOUS RESET DURING COMMAND
        // =================================================

        begin_test(30, "Hardware Reset During Command");

        prepare_inputs;

        set_local_command(MASK_CONFIG);

        local_target        = 4'd13;
        local_motor_dir     = 1'b1;
        local_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 0,
            CMD_CONFIG,
            4'd13, 1, 1

        );


        // Assert RESET between rising and falling edges.
        // Verify outputs before the next clock edge.

        #2;

        RESETN = 1'b0;

        #1;

        check_outputs(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd0, 0, 0

        );


        // Confirm reset remains effective while input
        // command is still asserted.

        clock_and_check(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd0, 0, 0

        );


        // Release reset with all inputs cleared.

        prepare_inputs;

        RESETN = 1'b1;

        clock_and_check(

            MASK_NONE,
            0, 0, 0, 0,
            CMD_NONE,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T31 : ALL LOCAL COMMANDS + REMOTE CONFIG
        // =================================================

        begin_test(31, "All Local Commands and Remote CONFIG");

        prepare_inputs;

        set_local_command(6'b111111);

        local_target        = 4'd15;
        local_motor_dir     = 1'b1;
        local_dir_update_en = 1'b1;

        set_remote_command(CMD_CONFIG);

        remote_target        = 4'd15;
        remote_motor_dir     = 1'b1;
        remote_dir_update_en = 1'b1;

        clock_and_check(

            MASK_RESET,
            1, 0, 1, 0,
            CMD_RESET,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T32 : IDLE CONDITION
        // =================================================

        begin_test(32, "Idle Condition");

        prepare_inputs;

        repeat (5)
        begin

            clock_and_check(

                MASK_NONE,
                0, 0, 0, 0,
                CMD_NONE,
                4'd0, 0, 0

            );

        end

        end_test;


        // =================================================
        // CMD-T33 : INVALID REMOTE + VALID LOCAL
        // =================================================

        begin_test(33, "Invalid Remote and Valid Local");

        prepare_inputs;

        set_local_command(MASK_START);

        set_remote_command(8'hFF);

        clock_and_check(

            MASK_START,
            1, 1, 0, 0,
            CMD_START,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T34 : CONFIG FOLLOWED BY LOGICAL RESET
        // =================================================

        begin_test(34, "CONFIG followed by Logical RESET");

        prepare_inputs;

        set_local_command(MASK_CONFIG);

        local_target        = 4'd11;
        local_motor_dir     = 1'b1;
        local_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 0,
            CMD_CONFIG,
            4'd11, 1, 1

        );


        prepare_inputs;

        set_local_command(MASK_RESET);

        clock_and_check(

            MASK_RESET,
            1, 0, 0, 0,
            CMD_RESET,
            4'd0, 0, 0

        );

        end_test;


        // =================================================
        // CMD-T35 : CONFIGURATION DATA RETENTION
        // =================================================

        begin_test(35, "Configuration Data Retention");

        prepare_inputs;

        set_remote_command(CMD_CONFIG);

        remote_target        = 4'd9;
        remote_motor_dir     = 1'b1;
        remote_dir_update_en = 1'b1;

        clock_and_check(

            MASK_CONFIG,
            1, 0, 0, 1,
            CMD_CONFIG,
            4'd9, 1, 1

        );


        // Remove CONFIG command.
        // Change input payload without valid command.

        prepare_inputs;

        local_target         = 4'd2;
        local_motor_dir      = 1'b0;
        local_dir_update_en  = 1'b1;

        remote_target        = 4'd3;
        remote_motor_dir     = 1'b0;
        remote_dir_update_en = 1'b1;

        repeat (3)
        begin

            clock_and_check(

                MASK_NONE,
                0, 0, 0, 0,
                CMD_NONE,
                4'd9, 1, 0

            );

        end

        end_test;


        // =================================================
        // CMD-T36 : CMD_NONE WITH REMOTE VALID
        // =================================================

        begin_test(36, "Remote CMD_NONE with Valid");

        prepare_inputs;

        set_remote_command(CMD_NONE);

        clock_and_check(

            MASK_NONE,
            0, 1, 0, 0,
            CMD_NONE,
            4'd9, 1, 0

        );

        end_test;


        // =================================================
        // 21. FINAL IDLE CONDITION
        // =================================================

        prepare_inputs;

        @(posedge CLK);

        #1;


        // =================================================
        // 22. FINAL VERIFICATION SUMMARY
        // =================================================

        test_done = 1'b1;

        $display("");
        $display(
            "=================================================="
        );

        $display(
            " FACT_CMD_CTRL VERIFICATION SUMMARY"
        );

        $display(
            "=================================================="
        );

        $display(
            " TOTAL TEST CASES : %0d",
            total_count
        );

        $display(
            " PASS             : %0d",
            pass_count
        );

        $display(
            " FAIL             : %0d",
            fail_count
        );


        if ((fail_count == 0) &&
            (pass_count == 36) &&
            (total_count == 36))
        begin

            $display(
                " PASS RATE        : 100%%"
            );

            $display(
                " FINAL RESULT     : ALL PASS"
            );

        end

        else
        begin

            if (total_count != 0)
            begin

                $display(
                    " PASS RATE        : %0d%%",
                    (pass_count * 100) / total_count
                );

            end

            $display(
                " FINAL RESULT     : FAIL"
            );

        end


        $display(
            "=================================================="
        );

        $display(
            " SIMULATION COMPLETED"
        );

        $display(
            "=================================================="
        );


        #20;

        $finish;

    end


    // =====================================================
    // 23. SIMULATION WATCHDOG
    // =====================================================
    //
    // Prevent an endless simulation if the main test
    // sequence does not complete.
    // =====================================================

    initial
    begin

        #100000;

        if (test_done !== 1'b1)
        begin

            $display("");
            $display(
                "ERROR: FACT_CMD_CTRL SIMULATION TIMEOUT"
            );

            $finish;

        end

    end


endmodule


// =========================================================
// END OF FILE
// =========================================================
