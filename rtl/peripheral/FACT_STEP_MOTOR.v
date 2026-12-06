/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_STEP_MOTOR.v
 * Module Name : FACT_STEP_MOTOR
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer B
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Tool        : Quartus II 13.0.1 SP1
 * Status      : DRAFT
 *
 * Function
 * ---------------------------------------------------------
 * 1. Eight-state half-step motor control
 * 2. Motor enable control
 * 3. CW and CCW direction control
 * 4. Clock enable based step control
 * 5. Forward and reverse counter wrap-around
 * 6. Motor stop independent of step enable
 * 7. Hardware reset control
 * 8. Configurable motor inactive output
 * 9. Step position retention during stop
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial half-step motor controller
 * ========================================================= */

module FACT_STEP_MOTOR #(

    // Provisional inactive output.
    // Verify motor driver polarity before FPGA download.
    parameter [3:0] MOTOR_OFF_PATTERN = 4'b0000

)(

    // =====================================================
    // 1. INPUT PORT
    // =====================================================

    input CLK,
    input RESETN,

    input motor_step_en,
    input motor_enable,
    input motor_dir,

    // =====================================================
    // 2. OUTPUT PORT
    // =====================================================

    output reg [3:0] MOTOR_DATA

);

    // =====================================================
    // 3. DIRECTION DEFINITION
    // =====================================================

    localparam DIR_CW  = 1'b0;
    localparam DIR_CCW = 1'b1;

    // =====================================================
    // 4. INTERNAL SIGNAL
    // =====================================================

    reg [2:0] step_index;
    reg [2:0] next_step_index;

    reg motor_active;

    // =====================================================
    // 5. HALF-STEP OUTPUT DECODER
    // =====================================================

    function [3:0] decode_half_step;

        input [2:0] index;

        begin

            case (index)

                3'd0:
                    decode_half_step = 4'b1100;

                3'd1:
                    decode_half_step = 4'b0100;

                3'd2:
                    decode_half_step = 4'b0110;

                3'd3:
                    decode_half_step = 4'b0010;

                3'd4:
                    decode_half_step = 4'b0011;

                3'd5:
                    decode_half_step = 4'b0001;

                3'd6:
                    decode_half_step = 4'b1001;

                3'd7:
                    decode_half_step = 4'b1000;

                default:
                    decode_half_step = MOTOR_OFF_PATTERN;

            endcase

        end

    endfunction

    // =====================================================
    // 6. NEXT STEP CALCULATION
    // =====================================================

    always @(*)
    begin

        next_step_index = step_index;

        case (motor_dir)

            // ---------------------------------------------
            // 6.1. CW Direction
            // ---------------------------------------------

            DIR_CW:
            begin

                if (step_index == 3'd7)
                begin

                    next_step_index = 3'd0;

                end

                else
                begin

                    next_step_index =
                        step_index + 3'd1;

                end

            end

            // ---------------------------------------------
            // 6.2. CCW Direction
            // ---------------------------------------------

            DIR_CCW:
            begin

                if (step_index == 3'd0)
                begin

                    next_step_index = 3'd7;

                end

                else
                begin

                    next_step_index =
                        step_index - 3'd1;

                end

            end

            default:
            begin

                next_step_index = step_index;

            end

        endcase

    end

    // =====================================================
    // 7. MOTOR CONTROL
    // =====================================================
    //
    // Priority
    // -----------------------------------------------------
    // 1. Hardware Reset
    // 2. Motor Disable
    // 3. Motor Activation
    // 4. Motor Step Enable
    // 5. Hold Current State
    //
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        // -------------------------------------------------
        // 7.1. Hardware Reset
        // -------------------------------------------------

        if (!RESETN)
        begin

            step_index   <= 3'd0;

            motor_active <= 1'b0;

            MOTOR_DATA   <= MOTOR_OFF_PATTERN;

        end

        // -------------------------------------------------
        // 7.2. Motor Stop
        // -------------------------------------------------
        // Stop does not depend on motor_step_en.
        // Preserve the last step index.
        // -------------------------------------------------

        else if (!motor_enable)
        begin

            motor_active <= 1'b0;

            MOTOR_DATA   <= MOTOR_OFF_PATTERN;

        end

        // -------------------------------------------------
        // 7.3. Motor Start or Restart
        // -------------------------------------------------
        // Restore the retained phase.
        // Do not advance the phase on the activation cycle.
        // -------------------------------------------------

        else if (!motor_active)
        begin

            motor_active <= 1'b1;

            MOTOR_DATA   <= decode_half_step(
                                step_index
                            );

        end

        // -------------------------------------------------
        // 7.4. Normal Half-Step Operation
        // -------------------------------------------------

        else if (motor_step_en)
        begin

            step_index <= next_step_index;

            MOTOR_DATA <= decode_half_step(
                              next_step_index
                          );

        end

        // -------------------------------------------------
        // 7.5. Hold Current State
        // -------------------------------------------------

        else
        begin

            step_index   <= step_index;

            motor_active <= motor_active;

            MOTOR_DATA   <= MOTOR_DATA;

        end

    end

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
