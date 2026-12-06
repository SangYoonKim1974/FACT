/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_ALU.v
 * Module Name : FACT_ALU
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer A
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Design Type : Combinational Logic
 * Status      : DRAFT
 *
 * Function
 * 1. Production Count Increment
 * 2. Saturation Logic
 * 3. Target Count Validation
 * 4. Current Count Comparison
 * 5. Next Count Comparison
 * 6. Overflow Detection
 *
 * Revision History
 * V1.0 : Initial RTL Design
 * ========================================================= */

module FACT_ALU (

    // =====================================================
    // 1. INPUT PORT
    // =====================================================

    input  wire [3:0] current_count,
    input  wire [3:0] target_count,

    // =====================================================
    // 2. OUTPUT PORT
    // =====================================================

    output wire [3:0] next_count,
    output wire       target_valid,
    output wire       target_reached,
    output wire       next_reached,
    output wire       overflow

);

    // =====================================================
    // 3. CONSTANT DEFINITION
    // =====================================================

    localparam [3:0] MIN_TARGET = 4'd1;
    localparam [3:0] MAX_COUNT  = 4'd15;

    // =====================================================
    // 4. TARGET VALIDATION
    // =====================================================

    assign target_valid =
        (target_count >= MIN_TARGET);

    // =====================================================
    // 5. OVERFLOW DETECTION
    // =====================================================

    assign overflow =
        (current_count == MAX_COUNT);

    // =====================================================
    // 6. COUNT INCREMENT AND SATURATION
    // =====================================================

    assign next_count =
        overflow ? MAX_COUNT :
                   (current_count + 4'd1);

    // =====================================================
    // 7. CURRENT TARGET COMPARISON
    // =====================================================

    assign target_reached =
        target_valid &&
        (current_count >= target_count);

    // =====================================================
    // 8. NEXT TARGET COMPARISON
    // =====================================================

    assign next_reached =
        target_valid &&
        (next_count >= target_count);

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
