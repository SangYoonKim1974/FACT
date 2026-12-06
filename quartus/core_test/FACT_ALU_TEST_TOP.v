/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_ALU_TEST_TOP.v
 * Module Name : FACT_ALU_TEST_TOP
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer A
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Design Type : Combinational Logic
 * Status      : DRAFT
 *
 * Function
 * 1. BUS Switch Input Interface
 * 2. Current Count Input
 * 3. Target Count Input
 * 4. FACT_ALU Instance
 * 5. LED Result Display
 * 6. Input and Output Polarity Configuration
 *
 * Revision History
 * V1.0 : Initial FPGA Board Test TOP
 * ========================================================= */

module FACT_ALU_TEST_TOP #(

    // =====================================================
    // 1. PARAMETER DEFINITION
    // =====================================================

    parameter SW_ACTIVE_LOW  = 1'b0,
    parameter LED_ACTIVE_LOW = 1'b0

)(

    // =====================================================
    // 2. INPUT PORT
    // =====================================================

    input wire [7:0] BUS_SW,

    // =====================================================
    // 3. OUTPUT PORT
    // =====================================================

    output wire [7:0] LED

);

    // =====================================================
    // 4. INTERNAL SIGNALS
    // =====================================================

    wire [7:0] sw_data;
    wire [7:0] led_data;

    wire [3:0] current_count;
    wire [3:0] target_count;

    wire [3:0] next_count;

    wire target_valid;
    wire target_reached;
    wire next_reached;
    wire overflow;

    // =====================================================
    // 5. BUS SWITCH POLARITY CONTROL
    // =====================================================

    assign sw_data =
        SW_ACTIVE_LOW ? ~BUS_SW : BUS_SW;

    // =====================================================
    // 6. CURRENT COUNT INPUT
    // =====================================================

    assign current_count = sw_data[3:0];

    // =====================================================
    // 7. TARGET COUNT INPUT
    // =====================================================

    assign target_count = sw_data[7:4];

    // =====================================================
    // 8. FACT_ALU INSTANCE
    // =====================================================

    FACT_ALU u_fact_alu (

        .current_count  (current_count),
        .target_count   (target_count),

        .next_count     (next_count),
        .target_valid   (target_valid),
        .target_reached (target_reached),
        .next_reached   (next_reached),
        .overflow       (overflow)

    );

    // =====================================================
    // 9. LED RESULT MAPPING
    // =====================================================

    assign led_data[3:0] = next_count;

    assign led_data[4] = target_valid;

    assign led_data[5] = target_reached;

    assign led_data[6] = next_reached;

    assign led_data[7] = overflow;

    // =====================================================
    // 10. LED POLARITY CONTROL
    // =====================================================

    assign LED =
        LED_ACTIVE_LOW ? ~led_data : led_data;

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
