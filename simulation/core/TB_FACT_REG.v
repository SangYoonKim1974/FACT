`timescale 1ns / 1ps

/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : TB_FACT_REG.v
 * Module Name : TB_FACT_REG
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer A
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Simulator   : ModelSim
 * DUT         : FACT_REG
 * Status      : DRAFT
 *
 * Verification
 * 1. Hardware Reset
 * 2. Logical Reset
 * 3. Production Count Register
 * 4. Target Count Register
 * 5. Motor Direction Register
 * 6. Count Update Enable
 * 7. Configuration Enable
 * 8. Direction Update Enable
 * 9. Register Data Hold
 * 10. Reset Priority
 * 11. Simultaneous Register Update
 * 12. Automatic PASS / FAIL Checking
 *
 * Revision History
 * V1.0 : Initial Self-Checking Testbench
 * ========================================================= */

module TB_FACT_REG;

    // =====================================================
    // 1. CLOCK AND RESET
    // =====================================================

    reg CLK;
    reg RESETN;

    // =====================================================
    // 2. DUT CONTROL INPUT SIGNALS
    // =====================================================

    reg cmd_reset;
    reg count_update_en;
    reg config_en;
    reg dir_update_en;

    // =====================================================
    // 3. DUT DATA INPUT SIGNALS
    // =====================================================

    reg [3:0] next_count;
    reg [3:0] target_value;

    reg motor_dir_req;

    // =====================================================
    // 4. DUT OUTPUT SIGNALS
    // =====================================================

    wire [3:0] current_count;
    wire [3:0] target_count;

    wire motor_dir;

    // =====================================================
    // 5. EXPECTED RESULT SIGNALS
    // =====================================================

    reg [3:0] expected_current_count;
    reg [3:0] expected_target_count;

    reg expected_motor_dir;

    // =====================================================
    // 6. TEST CONTROL VARIABLES
    // =====================================================

    integer test_count;
    integer pass_count;
    integer fail_count;

    // =====================================================
    // 7. DUT INSTANCE
    // =====================================================

    FACT_REG u_fact_reg (

        .CLK             (CLK),
        .RESETN          (RESETN),

        .cmd_reset       (cmd_reset),
        .count_update_en (count_update_en),
        .config_en       (config_en),
        .dir_update_en   (dir_update_en),

        .next_count      (next_count),
        .target_value    (target_value),
        .motor_dir_req   (motor_dir_req),

        .current_count   (current_count),
        .target_count    (target_count),
        .motor_dir       (motor_dir)

    );

    // =====================================================
    // 8. CLOCK GENERATOR
    // =====================================================
    // Clock Period    : 20 ns
    // Clock Frequency : 50 MHz
    // =====================================================

    initial
    begin
        CLK = 1'b0;
    end

    always #10 CLK = ~CLK;

    // =====================================================
    // 9. CONTROL SIGNAL INITIALIZATION TASK
    // =====================================================

    task clear_controls;

        begin

            cmd_reset       = 1'b0;
            count_update_en = 1'b0;
            config_en       = 1'b0;
            dir_update_en   = 1'b0;

        end

    endtask

    // =====================================================
    // 10. WAIT FOR REGISTER UPDATE
    // =====================================================

    task wait_clock;

        begin

            @(posedge CLK);

            // Wait for nonblocking assignments
            #1;

        end

    endtask

    // =====================================================
    // 11. AUTOMATIC RESULT CHECK TASK
    // =====================================================

    task check_result;

        input [3:0] exp_current;
        input [3:0] exp_target;
        input       exp_direction;

        begin

            expected_current_count = exp_current;
            expected_target_count  = exp_target;
            expected_motor_dir     = exp_direction;

            test_count = test_count + 1;

            if (
                (current_count === expected_current_count) &&
                (target_count  === expected_target_count) &&
                (motor_dir     === expected_motor_dir)
            )
            begin

                pass_count = pass_count + 1;

                $display(
                    "[PASS] TC-REG-%03d CUR=%02d TGT=%02d DIR=%b",
                    test_count,
                    current_count,
                    target_count,
                    motor_dir
                );

            end

            else
            begin

                fail_count = fail_count + 1;

                $display(
                    "[FAIL] TC-REG-%03d",
                    test_count
                );

                $display(
                    " EXPECTED : CUR=%d TGT=%d DIR=%b",
                    expected_current_count,
                    expected_target_count,
                    expected_motor_dir
                );

                $display(
                    " ACTUAL   : CUR=%d TGT=%d DIR=%b",
                    current_count,
                    target_count,
                    motor_dir
                );

            end

        end

    endtask

    // =====================================================
    // 12. MAIN TEST SEQUENCE
    // =====================================================

    initial
    begin

        // -------------------------------------------------
        // 12.1. INITIALIZATION
        // -------------------------------------------------

        RESETN = 1'b1;

        clear_controls;

        next_count    = 4'd0;
        target_value  = 4'd0;
        motor_dir_req = 1'b0;

        expected_current_count = 4'd0;
        expected_target_count  = 4'd0;
        expected_motor_dir     = 1'b0;

        test_count = 0;
        pass_count = 0;
        fail_count = 0;

        $display("");
        $display("============================================================");
        $display(" F.A.C.T. FACT_REG RTL VERIFICATION");
        $display("============================================================");
        $display(" Module     : FACT_REG");
        $display(" Testbench  : TB_FACT_REG");
        $display(" Version    : V1.0");
        $display(" Developer  : A");
        $display(" Test Cases : 12");
        $display("============================================================");

        // -------------------------------------------------
        // TC-REG-001 : HARDWARE RESET
        // -------------------------------------------------

        #2;

        RESETN = 1'b0;

        #1;

        check_result(
            4'd0,
            4'd0,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-002 : INITIAL DATA HOLD
        // -------------------------------------------------

        @(negedge CLK);

        RESETN = 1'b1;

        clear_controls;

        wait_clock;

        check_result(
            4'd0,
            4'd0,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-003 : COUNT UPDATE ENABLE
        // -------------------------------------------------

        @(negedge CLK);

        clear_controls;

        count_update_en = 1'b1;
        next_count      = 4'd5;

        wait_clock;

        check_result(
            4'd5,
            4'd0,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-004 : COUNT UPDATE DISABLE
        // -------------------------------------------------

        @(negedge CLK);

        clear_controls;

        next_count = 4'd9;

        wait_clock;

        check_result(
            4'd5,
            4'd0,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-005 : TARGET CONFIGURATION ENABLE
        // -------------------------------------------------

        @(negedge CLK);

        clear_controls;

        config_en    = 1'b1;
        target_value = 4'd10;

        wait_clock;

        check_result(
            4'd5,
            4'd10,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-006 : TARGET CONFIGURATION DISABLE
        // -------------------------------------------------

        @(negedge CLK);

        clear_controls;

        target_value = 4'd15;

        wait_clock;

        check_result(
            4'd5,
            4'd10,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-007 : CW DIRECTION SETTING
        // -------------------------------------------------

        // Prepare opposite direction first

        @(negedge CLK);

        clear_controls;

        config_en     = 1'b1;
        dir_update_en = 1'b1;

        target_value  = 4'd10;
        motor_dir_req = 1'b1;

        wait_clock;

        // Change direction from 1 to 0

        @(negedge CLK);

        motor_dir_req = 1'b0;

        wait_clock;

        check_result(
            4'd5,
            4'd10,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-008 : CCW DIRECTION SETTING
        // -------------------------------------------------

        @(negedge CLK);

        motor_dir_req = 1'b1;

        wait_clock;

        check_result(
            4'd5,
            4'd10,
            1'b1
        );

        // -------------------------------------------------
        // TC-REG-009 : DIRECTION UPDATE DISABLE
        // -------------------------------------------------

        // Case A: config_en = 1, dir_update_en = 0

        @(negedge CLK);

        clear_controls;

        config_en     = 1'b1;
        target_value  = 4'd10;
        motor_dir_req = 1'b0;

        wait_clock;

        // Case B: config_en = 0, dir_update_en = 1

        @(negedge CLK);

        clear_controls;

        dir_update_en = 1'b1;
        motor_dir_req = 1'b0;

        wait_clock;

        check_result(
            4'd5,
            4'd10,
            1'b1
        );

        // -------------------------------------------------
        // TC-REG-010 : LOGICAL RESET
        // -------------------------------------------------

        @(negedge CLK);

        clear_controls;

        cmd_reset = 1'b1;

        wait_clock;

        check_result(
            4'd0,
            4'd0,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-011 : RESET PRIORITY
        // -------------------------------------------------

        @(negedge CLK);

        cmd_reset       = 1'b1;
        count_update_en = 1'b1;
        config_en       = 1'b1;
        dir_update_en   = 1'b1;

        next_count    = 4'd12;
        target_value  = 4'd15;
        motor_dir_req = 1'b1;

        wait_clock;

        check_result(
            4'd0,
            4'd0,
            1'b0
        );

        // -------------------------------------------------
        // TC-REG-012 : SIMULTANEOUS REGISTER UPDATE
        // -------------------------------------------------

        @(negedge CLK);

        cmd_reset       = 1'b0;
        count_update_en = 1'b1;
        config_en       = 1'b1;
        dir_update_en   = 1'b1;

        next_count    = 4'd7;
        target_value  = 4'd15;
        motor_dir_req = 1'b1;

        wait_clock;

        check_result(
            4'd7,
            4'd15,
            1'b1
        );

        // -------------------------------------------------
        // 12.2. TEST SUMMARY
        // -------------------------------------------------

        @(negedge CLK);

        clear_controls;

        $display("");
        $display("============================================================");
        $display(" FACT_REG TEST SUMMARY");
        $display("============================================================");

        $display(" Total Test Cases : %0d", test_count);
        $display(" PASS Count       : %0d", pass_count);
        $display(" FAIL Count       : %0d", fail_count);

        $display("------------------------------------------------------------");

        if (
            (test_count == 12) &&
            (pass_count == 12) &&
            (fail_count == 0)
        )
        begin

            $display(" FINAL RESULT     : PASS");

        end

        else
        begin

            $display(" FINAL RESULT     : FAIL");

        end

        $display("============================================================");

        $finish;

    end

    // =====================================================
    // 13. SIMULATION TIMEOUT
    // =====================================================

    initial
    begin

        #10000;

        $display("[ERROR] SIMULATION TIMEOUT");
        $display(" FINAL RESULT : FAIL");

        $finish;

    end

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
