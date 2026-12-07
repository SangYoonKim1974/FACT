/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_TIMER.v
 * Module Name : FACT_TIMER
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
 * 1. Common peripheral timing generation
 * 2. Debounce clock enable generation
 * 3. 7-Segment scan enable generation
 * 4. Step motor enable generation
 * 5. PIEZO timing enable generation
 * 6. LCD timing enable generation
 * 7. Active-low hardware reset
 * 8. Invalid parameter protection
 *
 * Design Rule
 * ---------------------------------------------------------
 * 1. Single system clock architecture
 * 2. Independent timing counters
 * 3. Clock enable based operation
 * 4. No gated clock generation
 * 5. No SystemVerilog-specific syntax
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial RTL design
 * ========================================================= */

module FACT_TIMER #(

    // =====================================================
    // 1. PARAMETER DEFINITION
    // =====================================================

    parameter integer CLK_FREQ_HZ      = 50000000,

    parameter integer DEBOUNCE_TICK_HZ = 1000,
    parameter integer SEG_SCAN_HZ      = 1000,
    parameter integer MOTOR_STEP_HZ    = 100,
    parameter integer PIEZO_TICK_HZ    = 10000,
    parameter integer LCD_TICK_HZ      = 1000000

)(

    // =====================================================
    // 2. INPUT PORT
    // =====================================================

    input wire CLK,
    input wire RESETN,

    // =====================================================
    // 3. OUTPUT PORT
    // =====================================================

    output reg debounce_en,
    output reg scan_en,
    output reg motor_step_en,
    output reg piezo_tick_en,
    output reg lcd_tick_en

);

    // =====================================================
    // 4. SAFE CLOCK DIVIDER FUNCTION
    // =====================================================

    function integer calc_divider;

        input integer clk_hz;
        input integer tick_hz;

        begin

            if ((clk_hz <= 0) ||
                (tick_hz <= 0) ||
                (tick_hz > clk_hz))

                calc_divider = 1;

            else

                calc_divider = clk_hz / tick_hz;

        end

    endfunction

    // =====================================================
    // 5. COUNTER WIDTH FUNCTION
    // =====================================================

    function integer calc_width;

        input integer divider;

        integer temp;

        begin

            temp = divider - 1;

            calc_width = 0;

            while (temp > 0)
            begin

                calc_width = calc_width + 1;

                temp = temp >> 1;

            end

            if (calc_width < 1)

                calc_width = 1;

        end

    endfunction

    // =====================================================
    // 6. PARAMETER VALIDATION
    // =====================================================

    localparam DEBOUNCE_VALID =
        (CLK_FREQ_HZ > 0) &&
        (DEBOUNCE_TICK_HZ > 0) &&
        (DEBOUNCE_TICK_HZ <= CLK_FREQ_HZ);

    localparam SCAN_VALID =
        (CLK_FREQ_HZ > 0) &&
        (SEG_SCAN_HZ > 0) &&
        (SEG_SCAN_HZ <= CLK_FREQ_HZ);

    localparam MOTOR_VALID =
        (CLK_FREQ_HZ > 0) &&
        (MOTOR_STEP_HZ > 0) &&
        (MOTOR_STEP_HZ <= CLK_FREQ_HZ);

    localparam PIEZO_VALID =
        (CLK_FREQ_HZ > 0) &&
        (PIEZO_TICK_HZ > 0) &&
        (PIEZO_TICK_HZ <= CLK_FREQ_HZ);

    localparam LCD_VALID =
        (CLK_FREQ_HZ > 0) &&
        (LCD_TICK_HZ > 0) &&
        (LCD_TICK_HZ <= CLK_FREQ_HZ);

    // =====================================================
    // 7. CLOCK DIVIDER DEFINITION
    // =====================================================

    localparam integer DEBOUNCE_DIV =
        calc_divider(CLK_FREQ_HZ, DEBOUNCE_TICK_HZ);

    localparam integer SCAN_DIV =
        calc_divider(CLK_FREQ_HZ, SEG_SCAN_HZ);

    localparam integer MOTOR_DIV =
        calc_divider(CLK_FREQ_HZ, MOTOR_STEP_HZ);

    localparam integer PIEZO_DIV =
        calc_divider(CLK_FREQ_HZ, PIEZO_TICK_HZ);

    localparam integer LCD_DIV =
        calc_divider(CLK_FREQ_HZ, LCD_TICK_HZ);

    // =====================================================
    // 8. COUNTER WIDTH DEFINITION
    // =====================================================

    localparam integer DEBOUNCE_WIDTH =
        calc_width(DEBOUNCE_DIV);

    localparam integer SCAN_WIDTH =
        calc_width(SCAN_DIV);

    localparam integer MOTOR_WIDTH =
        calc_width(MOTOR_DIV);

    localparam integer PIEZO_WIDTH =
        calc_width(PIEZO_DIV);

    localparam integer LCD_WIDTH =
        calc_width(LCD_DIV);

    // =====================================================
    // 9. INTERNAL COUNTER REGISTER
    // =====================================================

    reg [DEBOUNCE_WIDTH-1:0] debounce_cnt;
    reg [SCAN_WIDTH-1:0]     scan_cnt;
    reg [MOTOR_WIDTH-1:0]    motor_cnt;
    reg [PIEZO_WIDTH-1:0]    piezo_cnt;
    reg [LCD_WIDTH-1:0]      lcd_cnt;

    // =====================================================
    // 10. DEBOUNCE CLOCK ENABLE
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            debounce_cnt <= 0;
            debounce_en  <= 1'b0;

        end

        else if (!DEBOUNCE_VALID)
        begin

            debounce_cnt <= 0;
            debounce_en  <= 1'b0;

        end

        else if (debounce_cnt == DEBOUNCE_DIV - 1)
        begin

            debounce_cnt <= 0;
            debounce_en  <= 1'b1;

        end

        else
        begin

            debounce_cnt <= debounce_cnt + 1'b1;
            debounce_en  <= 1'b0;

        end

    end

    // =====================================================
    // 11. 7-SEGMENT SCAN CLOCK ENABLE
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            scan_cnt <= 0;
            scan_en  <= 1'b0;

        end

        else if (!SCAN_VALID)
        begin

            scan_cnt <= 0;
            scan_en  <= 1'b0;

        end

        else if (scan_cnt == SCAN_DIV - 1)
        begin

            scan_cnt <= 0;
            scan_en  <= 1'b1;

        end

        else
        begin

            scan_cnt <= scan_cnt + 1'b1;
            scan_en  <= 1'b0;

        end

    end

    // =====================================================
    // 12. STEP MOTOR CLOCK ENABLE
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            motor_cnt     <= 0;
            motor_step_en <= 1'b0;

        end

        else if (!MOTOR_VALID)
        begin

            motor_cnt     <= 0;
            motor_step_en <= 1'b0;

        end

        else if (motor_cnt == MOTOR_DIV - 1)
        begin

            motor_cnt     <= 0;
            motor_step_en <= 1'b1;

        end

        else
        begin

            motor_cnt     <= motor_cnt + 1'b1;
            motor_step_en <= 1'b0;

        end

    end

    // =====================================================
    // 13. PIEZO TIMING CLOCK ENABLE
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            piezo_cnt     <= 0;
            piezo_tick_en <= 1'b0;

        end

        else if (!PIEZO_VALID)
        begin

            piezo_cnt     <= 0;
            piezo_tick_en <= 1'b0;

        end

        else if (piezo_cnt == PIEZO_DIV - 1)
        begin

            piezo_cnt     <= 0;
            piezo_tick_en <= 1'b1;

        end

        else
        begin

            piezo_cnt     <= piezo_cnt + 1'b1;
            piezo_tick_en <= 1'b0;

        end

    end

    // =====================================================
    // 14. LCD TIMING CLOCK ENABLE
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            lcd_cnt     <= 0;
            lcd_tick_en <= 1'b0;

        end

        else if (!LCD_VALID)
        begin

            lcd_cnt     <= 0;
            lcd_tick_en <= 1'b0;

        end

        else if (lcd_cnt == LCD_DIV - 1)
        begin

            lcd_cnt     <= 0;
            lcd_tick_en <= 1'b1;

        end

        else
        begin

            lcd_cnt     <= lcd_cnt + 1'b1;
            lcd_tick_en <= 1'b0;

        end

    end

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
