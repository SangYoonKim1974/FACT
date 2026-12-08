// =========================================================
// Project     : F.A.C.T.
// Module ID   : B-03
// File Name   : FACT_SEG_CTRL_TEST_TOP.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer B
// Language    : Verilog HDL (Verilog-2001)
// FPGA Board  : HBE-Combo III
// FPGA Device : Cyclone II EP2C70F672C8
// Tool        : Quartus II 13.0 SP1
// Status      : DRAFT
//
// Function
// ---------------------------------------------------------
// 1. FACT_TIMER Interface
// 2. FACT_SEG_CTRL Interface
// 3. 8-bit Production Count Input
// 4. BUS Switch Synchronization
// 5. Button Switch Synchronization
// 6. Button Debounce Control
// 7. Display Enable Toggle Control
// 8. Logical RESET Control
// 9. Hardware RESET Control
// 10. System Clock Heartbeat
// 11. Scan Tick Heartbeat
// 12. Debug LED Display
// 13. 6-Digit 7-Segment Hardware Verification
//
// Board Input
// ---------------------------------------------------------
// BUS SW1 ~ SW8 : Production Count (0 ~ 255)
// Button SW1    : Display Enable Toggle
// Button SW2    : Logical RESET
// Board RESET   : Hardware RESET
//
// Debug LED
// ---------------------------------------------------------
// LED1 : System Clock Heartbeat
// LED2 : Scan Tick Heartbeat
// LED3 : Display Enable Status
// LED4 : Button SW1 Status
// LED5 : Logical RESET Status
// LED6 : Count Zero Status
// LED7 : Count Maximum Status
// LED8 : Hardware RESET Release
// =========================================================

`timescale 1ns / 1ps


module FACT_SEG_CTRL_TEST_TOP
#(
    // =====================================================
    // 1. SYSTEM PARAMETER
    // =====================================================

    parameter CLK_FREQ_HZ = 50000000,

    parameter DEBOUNCE_TICK_HZ = 1000,

    parameter SCAN_TICK_HZ = 1000,

    parameter DEBOUNCE_MS = 20,


    // =====================================================
    // 2. INPUT POLARITY PARAMETER
    // =====================================================
    //
    // 0 : Active High
    // 1 : Active Low
    // =====================================================

    parameter BUTTON_ACTIVE_LOW = 1'b0,

    parameter BUS_SW_ACTIVE_LOW = 1'b0,


    // =====================================================
    // 3. OUTPUT POLARITY PARAMETER
    // =====================================================

    parameter LED_ACTIVE_LOW = 1'b0,

    parameter SEG_ACTIVE_LOW = 1'b1,

    parameter DIGIT_ACTIVE_LOW = 1'b1,


    // =====================================================
    // 4. DISPLAY PARAMETER
    // =====================================================

    parameter LEADING_ZERO_BLANK = 1'b1

)
(
    // =====================================================
    // 5. FPGA BOARD INPUT
    // =====================================================

    input  wire       CLK,

    input  wire       RESETN,

    input  wire [7:0] BUS_SW,

    input  wire [1:0] SW,


    // =====================================================
    // 6. FPGA BOARD OUTPUT
    // =====================================================

    output wire [7:0] LED,

    output wire [7:0] SEG,

    output wire [5:0] DIGIT

);


    // =====================================================
    // 7. LOCAL PARAMETER DEFINITION
    // =====================================================

    // System heartbeat
    //
    // Toggle every 0.5 second.
    // Full period = 1 second.

    localparam integer SYS_HEARTBEAT_DIV =
        (CLK_FREQ_HZ >= 2)
        ? (CLK_FREQ_HZ / 2)
        : 1;


    // Scan heartbeat
    //
    // 1000 Hz / 500 ticks
    // Toggle every 0.5 second.

    localparam integer SCAN_HEARTBEAT_DIV =
        (SCAN_TICK_HZ >= 2)
        ? (SCAN_TICK_HZ / 2)
        : 1;


    // Debounce sample count
    //
    // Default:
    // 1000 Hz * 20 ms / 1000 = 20 samples

    localparam integer DEBOUNCE_SAMPLE_RAW =
        (DEBOUNCE_TICK_HZ * DEBOUNCE_MS) / 1000;

    localparam integer DEBOUNCE_SAMPLE_COUNT =
        (DEBOUNCE_SAMPLE_RAW >= 1)
        ? DEBOUNCE_SAMPLE_RAW
        : 1;


    // =====================================================
    // 8. RESET SYNCHRONIZATION
    // =====================================================
    //
    // Asynchronous assertion
    // Synchronous release
    // =====================================================

    reg [1:0] reset_sync;

    wire resetn_internal;


    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            reset_sync <= 2'b00;

        end

        else
        begin

            reset_sync <=
                {reset_sync[0], 1'b1};

        end

    end


    assign resetn_internal = reset_sync[1];


    // =====================================================
    // 9. FACT_TIMER INTERNAL SIGNAL
    // =====================================================

    wire debounce_tick_en;

    wire scan_tick_en;

    wire motor_tick_en;

    wire piezo_tick_en;

    wire lcd_tick_en;


    // =====================================================
    // 10. FACT_TIMER INSTANCE
    // =====================================================
    //
    // System Clock   : 50 MHz
    // Debounce Tick  : 1 kHz
    // Scan Tick      : 1 kHz
    //
    // Motor, PIEZO and LCD ticks are not used
    // in this test top.
    // =====================================================

    FACT_TIMER
    #(
        .CLK_FREQ_HZ      (CLK_FREQ_HZ),

        .DEBOUNCE_TICK_HZ (DEBOUNCE_TICK_HZ),

        .SCAN_TICK_HZ     (SCAN_TICK_HZ)
    )
    U_FACT_TIMER
    (
        .CLK              (CLK),

        .RESETN           (resetn_internal),

        .debounce_tick_en (debounce_tick_en),

        .scan_tick_en     (scan_tick_en),

        .motor_tick_en    (motor_tick_en),

        .piezo_tick_en    (piezo_tick_en),

        .lcd_tick_en      (lcd_tick_en)

    );


    // =====================================================
    // 11. BUS SWITCH INPUT SYNCHRONIZATION
    // =====================================================
    //
    // Two-stage synchronization for asynchronous
    // external BUS Switch inputs.
    //
    // BUS_SW[0] : Weight 1
    // BUS_SW[7] : Weight 128
    // =====================================================

    wire [7:0] bus_sw_active;

    reg [7:0] bus_sw_meta;

    reg [7:0] bus_sw_sync;

    wire [7:0] count_data;


    assign bus_sw_active =
        BUS_SW_ACTIVE_LOW
        ? ~BUS_SW
        :  BUS_SW;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            bus_sw_meta <= 8'd0;

            bus_sw_sync <= 8'd0;

        end

        else
        begin

            bus_sw_meta <= bus_sw_active;

            bus_sw_sync <= bus_sw_meta;

        end

    end


    assign count_data = bus_sw_sync;


    // =====================================================
    // 12. BUTTON SWITCH INPUT SYNCHRONIZATION
    // =====================================================

    wire [1:0] sw_active;

    reg [1:0] sw_meta;

    reg [1:0] sw_sync;


    assign sw_active =
        BUTTON_ACTIVE_LOW
        ? ~SW
        :  SW;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            sw_meta <= 2'b00;

            sw_sync <= 2'b00;

        end

        else
        begin

            sw_meta <= sw_active;

            sw_sync <= sw_meta;

        end

    end


    // =====================================================
    // 13. BUTTON DEBOUNCE CONTROL
    // =====================================================
    //
    // Button SW1 : Display Enable Toggle
    // Button SW2 : Logical RESET
    //
    // Input must remain different from the current
    // debounced state for 20 consecutive samples.
    //
    // Default debounce interval : approximately 20 ms
    // =====================================================

    reg [1:0] sw_debounced;

    reg [31:0] debounce_count_sw1;

    reg [31:0] debounce_count_sw2;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            sw_debounced <= 2'b00;

            debounce_count_sw1 <= 32'd0;

            debounce_count_sw2 <= 32'd0;

        end

        else if (debounce_tick_en)
        begin

            // ---------------------------------------------
            // 13.1 Button SW1 Debounce
            // ---------------------------------------------

            if (sw_sync[0] == sw_debounced[0])
            begin

                debounce_count_sw1 <= 32'd0;

            end

            else if
            (
                debounce_count_sw1 >=
                (DEBOUNCE_SAMPLE_COUNT - 1)
            )
            begin

                sw_debounced[0] <= sw_sync[0];

                debounce_count_sw1 <= 32'd0;

            end

            else
            begin

                debounce_count_sw1 <=
                    debounce_count_sw1 + 32'd1;

            end


            // ---------------------------------------------
            // 13.2 Button SW2 Debounce
            // ---------------------------------------------

            if (sw_sync[1] == sw_debounced[1])
            begin

                debounce_count_sw2 <= 32'd0;

            end

            else if
            (
                debounce_count_sw2 >=
                (DEBOUNCE_SAMPLE_COUNT - 1)
            )
            begin

                sw_debounced[1] <= sw_sync[1];

                debounce_count_sw2 <= 32'd0;

            end

            else
            begin

                debounce_count_sw2 <=
                    debounce_count_sw2 + 32'd1;

            end

        end

    end


    // =====================================================
    // 14. BUTTON SW1 EDGE DETECTION
    // =====================================================
    //
    // Generate one pulse when the debounced button
    // changes from inactive to active.
    //
    // Holding SW1 does not repeatedly toggle display.
    // =====================================================

    reg sw1_debounced_d;

    wire sw1_press_pulse;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            sw1_debounced_d <= 1'b0;

        end

        else
        begin

            sw1_debounced_d <= sw_debounced[0];

        end

    end


    assign sw1_press_pulse =
        sw_debounced[0] &
        ~sw1_debounced_d;


    // =====================================================
    // 15. LOGICAL RESET CONTROL
    // =====================================================
    //
    // Logical RESET remains active while Button SW2
    // is held after debounce processing.
    // =====================================================

    wire cmd_reset;


    assign cmd_reset = sw_debounced[1];


    // =====================================================
    // 16. DISPLAY ENABLE CONTROL
    // =====================================================
    //
    // Hardware RESET : Display enabled by default
    // SW1 Press      : Toggle display enable
    // Logical RESET  : Preserve display enable state
    //
    // SW1 input is ignored while Logical RESET is active.
    // =====================================================

    reg display_en;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            display_en <= 1'b1;

        end

        else if (cmd_reset)
        begin

            display_en <= display_en;

        end

        else if (sw1_press_pulse)
        begin

            display_en <= ~display_en;

        end

    end


    // =====================================================
    // 17. FACT_SEG_CTRL INSTANCE
    // =====================================================

    FACT_SEG_CTRL
    #(
        .SEG_ACTIVE_LOW
        (
            SEG_ACTIVE_LOW
        ),

        .DIGIT_ACTIVE_LOW
        (
            DIGIT_ACTIVE_LOW
        ),

        .LEADING_ZERO_BLANK
        (
            LEADING_ZERO_BLANK
        )

    )
    U_FACT_SEG_CTRL
    (
        .CLK          (CLK),

        .RESETN       (resetn_internal),

        .cmd_reset    (cmd_reset),

        .scan_tick_en (scan_tick_en),

        .display_en   (display_en),

        .count_data   (count_data),

        .SEG          (SEG),

        .DIGIT        (DIGIT)

    );


    // =====================================================
    // 18. SYSTEM CLOCK HEARTBEAT
    // =====================================================
    //
    // 50 MHz / 25,000,000 = 2 toggles per second
    //
    // ON  : 0.5 second
    // OFF : 0.5 second
    //
    // Full period : 1 second
    // =====================================================

    reg [31:0] sys_heartbeat_count;

    reg sys_heartbeat;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            sys_heartbeat_count <= 32'd0;

            sys_heartbeat <= 1'b0;

        end

        else if
        (
            sys_heartbeat_count >=
            (SYS_HEARTBEAT_DIV - 1)
        )
        begin

            sys_heartbeat_count <= 32'd0;

            sys_heartbeat <= ~sys_heartbeat;

        end

        else
        begin

            sys_heartbeat_count <=
                sys_heartbeat_count + 32'd1;

        end

    end


    // =====================================================
    // 19. SCAN TICK HEARTBEAT
    // =====================================================
    //
    // 1000 scan ticks per second
    //
    // Toggle every 500 scan ticks.
    //
    // ON  : 0.5 second
    // OFF : 0.5 second
    //
    // Full period : 1 second
    // =====================================================

    reg [31:0] scan_heartbeat_count;

    reg scan_heartbeat;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            scan_heartbeat_count <= 32'd0;

            scan_heartbeat <= 1'b0;

        end

        else if (scan_tick_en)
        begin

            if
            (
                scan_heartbeat_count >=
                (SCAN_HEARTBEAT_DIV - 1)
            )
            begin

                scan_heartbeat_count <= 32'd0;

                scan_heartbeat <= ~scan_heartbeat;

            end

            else
            begin

                scan_heartbeat_count <=
                    scan_heartbeat_count + 32'd1;

            end

        end

    end


    // =====================================================
    // 20. PRODUCTION COUNT STATUS
    // =====================================================

    wire count_zero;

    wire count_max;


    assign count_zero =
        (count_data == 8'd0);


    assign count_max =
        (count_data == 8'd255);


    // =====================================================
    // 21. DEBUG LED INTERNAL MAPPING
    // =====================================================

    wire [7:0] led_internal;


    // LED1 : System Clock Heartbeat

    assign led_internal[0] =
        sys_heartbeat;


    // LED2 : Scan Tick Heartbeat

    assign led_internal[1] =
        scan_heartbeat;


    // LED3 : Display Enable Status

    assign led_internal[2] =
        display_en;


    // LED4 : Button SW1 Status

    assign led_internal[3] =
        sw_debounced[0];


    // LED5 : Logical RESET Status

    assign led_internal[4] =
        cmd_reset;


    // LED6 : Production Count Zero

    assign led_internal[5] =
        count_zero;


    // LED7 : Production Count Maximum

    assign led_internal[6] =
        count_max;


    // LED8 : Hardware RESET Release

    assign led_internal[7] =
        resetn_internal;


    // =====================================================
    // 22. HARDWARE RESET LED CONTROL
    // =====================================================
    //
    // All LEDs must remain OFF during Hardware RESET.
    // =====================================================

    wire [7:0] led_reset_control;


    assign led_reset_control =
        resetn_internal
        ? led_internal
        : 8'b00000000;


    // =====================================================
    // 23. LED OUTPUT POLARITY CONTROL
    // =====================================================

    assign LED =
        LED_ACTIVE_LOW
        ? ~led_reset_control
        :  led_reset_control;


endmodule


// =========================================================
// End of File
// FACT_SEG_CTRL_TEST_TOP.v
// Version : V1.0
// =========================================================
