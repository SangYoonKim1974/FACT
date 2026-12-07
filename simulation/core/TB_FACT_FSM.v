`timescale 1ns/1ps

//=============================================================================
// Project      : F.A.C.T. V1.0
// File Name    : TB_FACT_FSM.v
// Module Name  : TB_FACT_FSM
// Description  : FACT_FSM Self-Checking Testbench
// Developer    : Developer A
// Version      : V1.0
// Date         : 2026.12.07
// HDL          : Verilog-2001
//=============================================================================

module TB_FACT_FSM;

    //=========================================================================
    // 01. State Definition
    //=========================================================================

    localparam [2:0] STATE_IDLE  = 3'b000;
    localparam [2:0] STATE_RUN   = 3'b001;
    localparam [2:0] STATE_STOP  = 3'b010;
    localparam [2:0] STATE_DONE  = 3'b011;
    localparam [2:0] STATE_ERROR = 3'b100;

    localparam CLK_PERIOD = 20;

    //=========================================================================
    // 02. DUT Input Signals
    //=========================================================================

    reg CLK;
    reg RESETN;

    reg cmd_start;
    reg cmd_stop;
    reg cmd_reset;
    reg cmd_product;
    reg cmd_error;

    reg target_valid;
    reg target_reached;
    reg next_reached;

    //=========================================================================
    // 03. DUT Output Signals
    //=========================================================================

    wire [2:0] system_state;

    wire motor_enable;
    wire count_update_en;
    wire config_en;

    wire done_pulse;
    wire error_pulse;

    //=========================================================================
    // 04. Test Variables
    //=========================================================================

    integer total_count;
    integer pass_count;
    integer fail_count;

    integer model_count;
    integer i;

    reg case_ok;

    //=========================================================================
    // 05. DUT Instance
    //=========================================================================

    FACT_FSM DUT (
        .CLK             (CLK),
        .RESETN          (RESETN),

        .cmd_start       (cmd_start),
        .cmd_stop        (cmd_stop),
        .cmd_reset       (cmd_reset),
        .cmd_product     (cmd_product),
        .cmd_error       (cmd_error),

        .target_valid    (target_valid),
        .target_reached  (target_reached),
        .next_reached    (next_reached),

        .system_state    (system_state),

        .motor_enable    (motor_enable),
        .count_update_en (count_update_en),
        .config_en       (config_en),

        .done_pulse      (done_pulse),
        .error_pulse     (error_pulse)
    );

    //=========================================================================
    // 06. Clock Generator
    //=========================================================================

    initial
    begin
        CLK = 1'b0;
        forever #(CLK_PERIOD / 2) CLK = ~CLK;
    end

    //=========================================================================
    // 07. Count Reference Model
    //=========================================================================

    always @(posedge CLK or negedge RESETN)
    begin
        if (!RESETN)
            model_count <= 0;
        else if (cmd_reset)
            model_count <= 0;
        else if (count_update_en)
            model_count <= model_count + 1;
    end

    //=========================================================================
    // 08. Common Test Tasks
    //=========================================================================

    task clear_commands;
    begin
        cmd_start   = 1'b0;
        cmd_stop    = 1'b0;
        cmd_reset   = 1'b0;
        cmd_product = 1'b0;
        cmd_error   = 1'b0;
    end
    endtask

    task tick;
    begin
        @(posedge CLK);
        #1;
    end
    endtask

    task drive;
        input [4:0] commands;
    begin
        @(negedge CLK);

        {cmd_start,
         cmd_stop,
         cmd_reset,
         cmd_product,
         cmd_error} = commands;

        #1;
    end
    endtask

    task reset_dut;
    begin
        @(negedge CLK);

        clear_commands;

        target_valid   = 1'b1;
        target_reached = 1'b0;
        next_reached   = 1'b0;

        RESETN = 1'b0;

        tick;

        @(negedge CLK);
        RESETN = 1'b1;

        tick;
    end
    endtask

    task enter_run;
    begin
        reset_dut;
        drive(5'b10000);
        tick;
        drive(5'b00000);
    end
    endtask

    task enter_stop;
    begin
        enter_run;
        drive(5'b01000);
        tick;
        drive(5'b00000);
    end
    endtask

    task enter_done;
    begin
        enter_run;
        drive(5'b00010);
        next_reached = 1'b1;
        tick;
        drive(5'b00000);
    end
    endtask

    task enter_error;
    begin
        enter_run;
        drive(5'b00001);
        tick;
        drive(5'b00000);
    end
    endtask

    task check_result;
        input [8*80-1:0] test_name;
        input condition;
    begin
        total_count = total_count + 1;

        if (condition === 1'b1)
        begin
            pass_count = pass_count + 1;

            $display("[PASS] %0s", test_name);
        end
        else
        begin
            fail_count = fail_count + 1;

            $display("[FAIL] %0s", test_name);

            $display(
                "       STATE=%b MOTOR=%b COUNT_EN=%b CONFIG=%b",
                system_state,
                motor_enable,
                count_update_en,
                config_en
            );

            $display(
                "       DONE=%b ERROR=%b MODEL_COUNT=%0d",
                done_pulse,
                error_pulse,
                model_count
            );
        end
    end
    endtask

    //=========================================================================
    // 09. Main Test Sequence
    //=========================================================================

    initial
    begin

        RESETN = 1'b1;

        clear_commands;

        target_valid   = 1'b1;
        target_reached = 1'b0;
        next_reached   = 1'b0;

        total_count = 0;
        pass_count  = 0;
        fail_count  = 0;

        $display("==================================================");
        $display(" F.A.C.T. V1.0");
        $display(" FACT_FSM Self-Checking Testbench");
        $display(" Developer A");
        $display("==================================================");

        //---------------------------------------------------------------------
        // TC-FSM-001 : Hardware RESET
        //---------------------------------------------------------------------

        enter_run;

        @(negedge CLK);
        RESETN = 1'b0;
        #1;

        check_result("TC-FSM-001 : Hardware RESET",
                     (system_state == STATE_IDLE) &&
                     !motor_enable &&
                     !done_pulse &&
                     !error_pulse);

        //---------------------------------------------------------------------
        // TC-FSM-002 : Valid START
        //---------------------------------------------------------------------

        enter_run;

        check_result("TC-FSM-002 : Valid START",
                     (system_state == STATE_RUN) &&
                     motor_enable);

        //---------------------------------------------------------------------
        // TC-FSM-003 : Invalid START
        //---------------------------------------------------------------------

        reset_dut;
        drive(5'b10000);
        target_valid = 1'b0;
        tick;

        check_result("TC-FSM-003 : Invalid START",
                     system_state == STATE_IDLE);

        //---------------------------------------------------------------------
        // TC-FSM-004 : STOP in IDLE
        //---------------------------------------------------------------------

        reset_dut;
        drive(5'b01000);
        tick;

        check_result("TC-FSM-004 : STOP in IDLE",
                     system_state == STATE_IDLE);

        //---------------------------------------------------------------------
        // TC-FSM-005 : RUN to STOP
        //---------------------------------------------------------------------

        enter_stop;

        check_result("TC-FSM-005 : RUN to STOP",
                     (system_state == STATE_STOP) &&
                     !motor_enable);

        //---------------------------------------------------------------------
        // TC-FSM-006 : STOP to RUN
        //---------------------------------------------------------------------

        enter_stop;
        drive(5'b10000);
        tick;

        check_result("TC-FSM-006 : STOP to RUN",
                     system_state == STATE_RUN);

        //---------------------------------------------------------------------
        // TC-FSM-007 : Normal Product
        //---------------------------------------------------------------------

        enter_run;
        drive(5'b00010);

        case_ok = count_update_en;

        tick;

        check_result("TC-FSM-007 : Normal Product",
                     case_ok &&
                     (system_state == STATE_RUN) &&
                     (model_count == 1));

        //---------------------------------------------------------------------
        // TC-FSM-008 : Final Product
        //---------------------------------------------------------------------

        enter_done;

        check_result("TC-FSM-008 : Final Product",
                     (system_state == STATE_DONE) &&
                     !motor_enable);

        //---------------------------------------------------------------------
        // TC-FSM-009 : START in DONE
        //---------------------------------------------------------------------

        enter_done;
        drive(5'b10000);
        tick;

        check_result("TC-FSM-009 : START in DONE",
                     system_state == STATE_DONE);

        //---------------------------------------------------------------------
        // TC-FSM-010 : RUN to ERROR
        //---------------------------------------------------------------------

        enter_error;

        check_result("TC-FSM-010 : RUN to ERROR",
                     system_state == STATE_ERROR);

        //---------------------------------------------------------------------
        // TC-FSM-011 : START in ERROR
        //---------------------------------------------------------------------

        enter_error;
        drive(5'b10000);
        tick;

        check_result("TC-FSM-011 : START in ERROR",
                     system_state == STATE_ERROR);

        //---------------------------------------------------------------------
        // TC-FSM-012 : RESET in ERROR
        //---------------------------------------------------------------------

        enter_error;
        drive(5'b00100);
        tick;

        check_result("TC-FSM-012 : RESET in ERROR",
                     system_state == STATE_IDLE);

        //---------------------------------------------------------------------
        // TC-FSM-013 : RESET in DONE
        //---------------------------------------------------------------------

        enter_done;
        drive(5'b00100);
        tick;

        check_result("TC-FSM-013 : RESET in DONE",
                     system_state == STATE_IDLE);

        //---------------------------------------------------------------------
        // TC-FSM-014 : RESET in STOP
        //---------------------------------------------------------------------

        enter_stop;
        drive(5'b00100);
        tick;

        check_result("TC-FSM-014 : RESET in STOP",
                     system_state == STATE_IDLE);

        //---------------------------------------------------------------------
        // TC-FSM-015 : RESET in RUN
        //---------------------------------------------------------------------

        enter_run;
        drive(5'b00100);
        tick;

        check_result("TC-FSM-015 : RESET in RUN",
                     system_state == STATE_IDLE);

        //---------------------------------------------------------------------
        // TC-FSM-016 : Invalid State Recovery
        //---------------------------------------------------------------------

        reset_dut;

        @(negedge CLK);
        force DUT.system_state = 3'b111;
        #1;
        release DUT.system_state;

        tick;

        check_result("TC-FSM-016 : Invalid State Recovery",
                     system_state == STATE_ERROR);

        //---------------------------------------------------------------------
        // TC-FSM-017 : RESET + START
        //---------------------------------------------------------------------

        reset_dut;
        drive(5'b10100);
        tick;

        check_result("TC-FSM-017 : RESET + START",
                     system_state == STATE_IDLE);

        //---------------------------------------------------------------------
        // TC-FSM-018 : RESET + ERROR
        //---------------------------------------------------------------------

        enter_run;
        drive(5'b00101);
        tick;

        check_result("TC-FSM-018 : RESET + ERROR",
                     (system_state == STATE_IDLE) &&
                     !error_pulse);

        //---------------------------------------------------------------------
        // TC-FSM-019 : ERROR + STOP
        //---------------------------------------------------------------------

        enter_run;
        drive(5'b01001);
        tick;

        check_result("TC-FSM-019 : ERROR + STOP",
                     system_state == STATE_ERROR);

        //---------------------------------------------------------------------
        // TC-FSM-020 : ERROR + Product
        //---------------------------------------------------------------------

        enter_run;
        drive(5'b00011);

        case_ok = !count_update_en;

        tick;

        check_result("TC-FSM-020 : ERROR + Product",
                     case_ok &&
                     (system_state == STATE_ERROR) &&
                     (model_count == 0));

        //---------------------------------------------------------------------
        // TC-FSM-021 : STOP + Product
        //---------------------------------------------------------------------

        enter_run;
        drive(5'b01010);

        case_ok = !count_update_en;

        tick;

        check_result("TC-FSM-021 : STOP + Product",
                     case_ok &&
                     (system_state == STATE_STOP) &&
                     (model_count == 0));

        //---------------------------------------------------------------------
        // TC-FSM-022 : START + STOP
        //---------------------------------------------------------------------

        reset_dut;
        drive(5'b11000);
        tick;

        check_result("TC-FSM-022 : START + STOP",
                     system_state == STATE_IDLE);

        //---------------------------------------------------------------------
        // TC-FSM-023 : STOP + Final Product
        //---------------------------------------------------------------------

        enter_run;
        drive(5'b01010);
        next_reached = 1'b1;
        #1;

        case_ok = !count_update_en;

        tick;

        check_result("TC-FSM-023 : STOP + Final Product",
                     case_ok &&
                     (system_state == STATE_STOP) &&
                     !done_pulse &&
                     (model_count == 0));

        //---------------------------------------------------------------------
        // TC-FSM-024 : DONE Pulse
        //---------------------------------------------------------------------

        enter_done;

        case_ok = done_pulse;

        tick;

        check_result("TC-FSM-024 : DONE Pulse",
                     case_ok && !done_pulse);

        //---------------------------------------------------------------------
        // TC-FSM-025 : DONE Hold
        //---------------------------------------------------------------------

        enter_done;

        tick;
        tick;
        tick;

        check_result("TC-FSM-025 : DONE Hold",
                     (system_state == STATE_DONE) &&
                     !done_pulse);

        //---------------------------------------------------------------------
        // TC-FSM-026 : ERROR Pulse
        //---------------------------------------------------------------------

        enter_error;

        case_ok = error_pulse;

        tick;

        check_result("TC-FSM-026 : ERROR Pulse",
                     case_ok && !error_pulse);

        //---------------------------------------------------------------------
        // TC-FSM-027 : ERROR Hold
        //---------------------------------------------------------------------

        enter_error;

        tick;
        tick;
        tick;

        check_result("TC-FSM-027 : ERROR Hold",
                     (system_state == STATE_ERROR) &&
                     !error_pulse);

        //---------------------------------------------------------------------
        // Additional Test Cases
        //---------------------------------------------------------------------

        // TC-FSM-028 : ERROR in IDLE

        reset_dut;
        drive(5'b00001);
        tick;

        check_result("TC-FSM-028 : ERROR in IDLE",
                     system_state == STATE_ERROR);

        // TC-FSM-029 : ERROR in STOP

        enter_stop;
        drive(5'b00001);
        tick;

        check_result("TC-FSM-029 : ERROR in STOP",
                     system_state == STATE_ERROR);

        // TC-FSM-030 : ERROR in DONE

        enter_done;
        drive(5'b00001);
        tick;

        check_result("TC-FSM-030 : ERROR in DONE",
                     system_state == STATE_ERROR);

        // TC-FSM-031 : Product in IDLE

        reset_dut;
        drive(5'b00010);

        check_result("TC-FSM-031 : Product in IDLE",
                     !count_update_en);

        // TC-FSM-032 : Product in STOP

        enter_stop;
        drive(5'b00010);

        check_result("TC-FSM-032 : Product in STOP",
                     !count_update_en);

        // TC-FSM-033 : Product in DONE

        enter_done;
        drive(5'b00010);

        check_result("TC-FSM-033 : Product in DONE",
                     !count_update_en);

        // TC-FSM-034 : Product in ERROR

        enter_error;
        drive(5'b00010);

        check_result("TC-FSM-034 : Product in ERROR",
                     !count_update_en);

        // TC-FSM-035 : Configuration Enable

        reset_dut;

        case_ok = config_en;

        drive(5'b10000);
        tick;

        check_result("TC-FSM-035 : Configuration Enable",
                     case_ok && !config_en);

        // TC-FSM-036 : Final Product Timing

        enter_run;

        drive(5'b00010);
        next_reached = 1'b1;
        #1;

        case_ok = count_update_en;

        tick;

        check_result("TC-FSM-036 : Final Product Timing",
                     case_ok &&
                     (model_count == 1) &&
                     (system_state == STATE_DONE) &&
                     done_pulse &&
                     !count_update_en);

        // TC-FSM-037 : RESET During Event

        enter_done;

        @(negedge CLK);
        RESETN = 1'b0;
        #1;

        check_result("TC-FSM-037 : RESET During Event",
                     !done_pulse &&
                     !error_pulse &&
                     !motor_enable);

        // TC-FSM-038 : RESET Release

        reset_dut;

        check_result("TC-FSM-038 : RESET Release",
                     (system_state == STATE_IDLE) &&
                     config_en &&
                     !motor_enable &&
                     !done_pulse &&
                     !error_pulse);

        // TC-FSM-039 : Repeated START / STOP

        enter_run;

        case_ok = 1'b1;

        for (i = 0; i < 3; i = i + 1)
        begin
            drive(5'b01000);
            tick;

            if (system_state !== STATE_STOP)
                case_ok = 1'b0;

            drive(5'b10000);
            tick;

            if (system_state !== STATE_RUN)
                case_ok = 1'b0;
        end

        check_result("TC-FSM-039 : Repeated START / STOP",
                     case_ok);

        // TC-FSM-040 : All Invalid States

        case_ok = 1'b1;

        for (i = 5; i <= 7; i = i + 1)
        begin
            reset_dut;

            @(negedge CLK);
            force DUT.system_state = i[2:0];
            #1;
            release DUT.system_state;

            tick;

            if (system_state !== STATE_ERROR)
                case_ok = 1'b0;
        end

        check_result("TC-FSM-040 : All Invalid States",
                     case_ok);

        //=====================================================================
        // 10. Simulation Summary
        //=====================================================================

        $display("==================================================");
        $display(" SIMULATION TEST SUMMARY");
        $display("==================================================");

        $display(" Total Test Cases : %0d", total_count);
        $display(" Passed           : %0d", pass_count);
        $display(" Failed           : %0d", fail_count);

        $display(" Pass Rate        : %0.2f%%",
                 (100.0 * pass_count) / total_count);

        if ((fail_count == 0) && (total_count == 40))
            $display(" FINAL RESULT     : ALL TESTS PASSED");
        else
            $display(" FINAL RESULT     : TEST FAILED");

        $display("==================================================");

        $finish;

    end

endmodule

//=============================================================================
// End of File
//=============================================================================
