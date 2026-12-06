/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_REG.v
 * Module Name : FACT_REG
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer A
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Design Type : Sequential Logic
 * Status      : DRAFT
 *
 * Function
 * 1. Production Count Register
 * 2. Target Count Register
 * 3. Motor Direction Register
 * 4. Count Update Enable Control
 * 5. Configuration Enable Control
 * 6. Direction Update Enable Control
 * 7. Active Low Hardware Reset
 * 8. Synchronous Logical Reset
 * 9. Register Data Hold
 *
 * Revision History
 * V1.0 : Initial RTL Design
 * ========================================================= */

module FACT_REG (

    // =====================================================
    // 1. CLOCK AND RESET
    // =====================================================

    input wire CLK,
    input wire RESETN,

    // =====================================================
    // 2. CONTROL INPUT PORT
    // =====================================================

    input wire cmd_reset,
    input wire count_update_en,
    input wire config_en,
    input wire dir_update_en,

    // =====================================================
    // 3. DATA INPUT PORT
    // =====================================================

    input wire [3:0] next_count,
    input wire [3:0] target_value,

    input wire motor_dir_req,

    // =====================================================
    // 4. REGISTER OUTPUT PORT
    // =====================================================

    output reg [3:0] current_count,
    output reg [3:0] target_count,

    output reg motor_dir

);

    // =====================================================
    // 5. CONSTANT DEFINITION
    // =====================================================

    localparam [3:0] INITIAL_COUNT  = 4'd0;
    localparam [3:0] INITIAL_TARGET = 4'd0;

    localparam INITIAL_DIRECTION = 1'b0;

    // =====================================================
    // 6. REGISTER CONTROL
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        // -------------------------------------------------
        // 6.1. ASYNCHRONOUS HARDWARE RESET
        // -------------------------------------------------

        if (!RESETN)
        begin

            current_count <= INITIAL_COUNT;

            target_count <= INITIAL_TARGET;

            motor_dir <= INITIAL_DIRECTION;

        end

        // -------------------------------------------------
        // 6.2. SYNCHRONOUS LOGICAL RESET
        // -------------------------------------------------

        else if (cmd_reset)
        begin

            current_count <= INITIAL_COUNT;

            target_count <= INITIAL_TARGET;

            motor_dir <= INITIAL_DIRECTION;

        end

        // -------------------------------------------------
        // 6.3. NORMAL REGISTER OPERATION
        // -------------------------------------------------

        else
        begin

            // ---------------------------------------------
            // Production Count Register
            // ---------------------------------------------

            if (count_update_en)
            begin

                current_count <= next_count;

            end

            // ---------------------------------------------
            // Target Count Register
            // ---------------------------------------------

            if (config_en)
            begin

                target_count <= target_value;

            end

            // ---------------------------------------------
            // Motor Direction Register
            // ---------------------------------------------

            if (config_en && dir_update_en)
            begin

                motor_dir <= motor_dir_req;

            end

        end

    end

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
