/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_TIMER_TEST_TOP.v
 * Module Name : FACT_TIMER_TEST_TOP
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
 * 1. FACT_TIMER module instantiation
 * 2. Debounce enable monitoring
 * 3. Segment scan enable monitoring
 * 4. Motor step enable monitoring
 * 5. PIEZO tick enable monitoring
 * 6. LCD tick enable monitoring
 * 7. System clock heartbeat
 * 8. Hardware reset verification
 * 9. Parameter validation
 * 10. LED monitoring
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial FPGA board test module
 * ========================================================= */

module FACT_TIMER_TEST_TOP #(

    // Must be changed to the confirmed board clock frequency.
    parameter integer CLK_FREQ_HZ = 0,

    parameter integer DEBOUNCE_TICK_HZ = 1000,
    parameter integer SEG_SCAN_HZ      = 1000,
    parameter integer MOTOR_STEP_HZ    = 100,
    parameter integer PIEZO_TICK_HZ    = 10000,
    parameter integer LCD_TICK_HZ      = 1000000,

    // 0 : Active High LED
    // 1 : Active Low LED
    parameter LED_ACTIVE_LOW = 1'b0

)(

    // =====================================================
    // 1. INPUT PORT
    // =====================================================

    input CLK,
    input RESETN,

    // =====================================================
    // 2. OUTPUT PORT
    // =====================================================

    output [7:0] LED

);

    // =====================================================
    // 3. PARAMETER VALIDATION
    // =====================================================

    localparam PARAM_VALID =

        (CLK_FREQ_HZ > 0) &&

        (DEBOUNCE_TICK_HZ > 0) &&
        (DEBOUNCE_TICK_HZ <= CLK_FREQ_HZ) &&

        (SEG_SCAN_HZ > 0) &&
        (SEG_SCAN_HZ <= CLK_FREQ_HZ) &&

        (MOTOR_STEP_HZ > 0) &&
        (MOTOR_STEP_HZ <= CLK_FREQ_HZ) &&

        (PIEZO_TICK_HZ > 0) &&
        (PIEZO_TICK_HZ <= CLK_FREQ_HZ) &&

        (LCD_TICK_HZ > 0) &&
        (LCD_TICK_HZ <= CLK_FREQ_HZ);

    // =====================================================
    // 4. LED MONITORING DIVIDER
    // =====================================================

    localparam integer DEBOUNCE_LED_DIV =
        (DEBOUNCE_TICK_HZ >= 2) ?
        (DEBOUNCE_TICK_HZ / 2) : 1;

    localparam integer SCAN_LED_DIV =
        (SEG_SCAN_HZ >= 2) ?
        (SEG_SCAN_HZ / 2) : 1;

    localparam integer MOTOR_LED_DIV =
        (MOTOR_STEP_HZ >= 2) ?
        (MOTOR_STEP_HZ / 2) : 1;

    localparam integer PIEZO_LED_DIV =
        (PIEZO_TICK_HZ >= 2) ?
        (PIEZO_TICK_HZ / 2) : 1;

    localparam integer LCD_LED_DIV =
        (LCD_TICK_HZ >= 2) ?
        (LCD_TICK_HZ / 2) : 1;

    localparam integer HEARTBEAT_DIV =
        (CLK_FREQ_HZ >= 2) ?
        (CLK_FREQ_HZ / 2) : 1;

    // =====================================================
    // 5. FACT_TIMER OUTPUT SIGNAL
    // =====================================================

    wire debounce_en;
    wire scan_en;
    wire motor_step_en;
    wire piezo_tick_en;
    wire lcd_tick_en;

    // =====================================================
    // 6. LED MONITORING COUNTER
    // =====================================================

    reg [31:0] debounce_led_cnt;
    reg [31:0] scan_led_cnt;
    reg [31:0] motor_led_cnt;
    reg [31:0] piezo_led_cnt;
    reg [31:0] lcd_led_cnt;
    reg [31:0] heartbeat_cnt;

    // =====================================================
    // 7. LED INTERNAL SIGNAL
    // =====================================================

    reg debounce_led;
    reg scan_led;
    reg motor_led;
    reg piezo_led;
    reg lcd_led;
    reg heartbeat_led;

    wire [7:0] led_internal;

    // =====================================================
    // 8. FACT_TIMER INSTANTIATION
    // =====================================================

    FACT_TIMER #(

        .CLK_FREQ_HZ      (CLK_FREQ_HZ),
        .DEBOUNCE_TICK_HZ (DEBOUNCE_TICK_HZ),
        .SEG_SCAN_HZ      (SEG_SCAN_HZ),
        .MOTOR_STEP_HZ    (MOTOR_STEP_HZ),
        .PIEZO_TICK_HZ    (PIEZO_TICK_HZ),
        .LCD_TICK_HZ      (LCD_TICK_HZ)

    ) u_fact_timer (

        .CLK           (CLK),
        .RESETN        (RESETN),

        .debounce_en   (debounce_en),
        .scan_en       (scan_en),
        .motor_step_en (motor_step_en),
        .piezo_tick_en (piezo_tick_en),
        .lcd_tick_en   (lcd_tick_en)

    );

    // =====================================================
    // 9. DEBOUNCE LED MONITOR
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            debounce_led_cnt <= 32'd0;
            debounce_led     <= 1'b0;

        end

        else if (PARAM_VALID && debounce_en)
        begin

            if (debounce_led_cnt ==
                DEBOUNCE_LED_DIV - 1)
            begin

                debounce_led_cnt <= 32'd0;
                debounce_led <= ~debounce_led;

            end

            else
            begin

                debounce_led_cnt <=
                    debounce_led_cnt + 32'd1;

            end

        end

    end

    // =====================================================
    // 10. SEGMENT SCAN LED MONITOR
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            scan_led_cnt <= 32'd0;
            scan_led     <= 1'b0;

        end

        else if (PARAM_VALID && scan_en)
        begin

            if (scan_led_cnt == SCAN_LED_DIV - 1)
            begin

                scan_led_cnt <= 32'd0;
                scan_led <= ~scan_led;

            end

            else
            begin

                scan_led_cnt <= scan_led_cnt + 32'd1;

            end

        end

    end

    // =====================================================
    // 11. MOTOR STEP LED MONITOR
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            motor_led_cnt <= 32'd0;
            motor_led     <= 1'b0;

        end

        else if (PARAM_VALID && motor_step_en)
        begin

            if (motor_led_cnt == MOTOR_LED_DIV - 1)
            begin

                motor_led_cnt <= 32'd0;
                motor_led <= ~motor_led;

            end

            else
            begin

                motor_led_cnt <= motor_led_cnt + 32'd1;

            end

        end

    end

    // =====================================================
    // 12. PIEZO LED MONITOR
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            piezo_led_cnt <= 32'd0;
            piezo_led     <= 1'b0;

        end

        else if (PARAM_VALID && piezo_tick_en)
        begin

            if (piezo_led_cnt == PIEZO_LED_DIV - 1)
            begin

                piezo_led_cnt <= 32'd0;
                piezo_led <= ~piezo_led;

            end

            else
            begin

                piezo_led_cnt <= piezo_led_cnt + 32'd1;

            end

        end

    end

    // =====================================================
    // 13. LCD LED MONITOR
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            lcd_led_cnt <= 32'd0;
            lcd_led     <= 1'b0;

        end

        else if (PARAM_VALID && lcd_tick_en)
        begin

            if (lcd_led_cnt == LCD_LED_DIV - 1)
            begin

                lcd_led_cnt <= 32'd0;
                lcd_led <= ~lcd_led;

            end

            else
            begin

                lcd_led_cnt <= lcd_led_cnt + 32'd1;

            end

        end

    end

    // =====================================================
    // 14. SYSTEM CLOCK HEARTBEAT
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            heartbeat_cnt <= 32'd0;
            heartbeat_led <= 1'b0;

        end

        else if (CLK_FREQ_HZ > 0)
        begin

            if (heartbeat_cnt == HEARTBEAT_DIV - 1)
            begin

                heartbeat_cnt <= 32'd0;
                heartbeat_led <= ~heartbeat_led;

            end

            else
            begin

                heartbeat_cnt <= heartbeat_cnt + 32'd1;

            end

        end

    end

    // =====================================================
    // 15. LED OUTPUT ASSIGNMENT
    // =====================================================

    assign led_internal[0] = debounce_led;
    assign led_internal[1] = scan_led;
    assign led_internal[2] = motor_led;
    assign led_internal[3] = piezo_led;
    assign led_internal[4] = lcd_led;
    assign led_internal[5] = heartbeat_led;
    assign led_internal[6] = RESETN;
    assign led_internal[7] = RESETN && PARAM_VALID;

    // =====================================================
    // 16. LED POLARITY CONTROL
    // =====================================================

    assign LED = LED_ACTIVE_LOW ?
                 ~led_internal : led_internal;

endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
