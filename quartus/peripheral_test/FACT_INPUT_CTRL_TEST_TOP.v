// =========================================================
// Project     : F.A.C.T.
// Module ID   : B-01
// File Name   : FACT_INPUT_CTRL_TEST_TOP.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer B
// Tool        : Quartus II 13.0 SP1
// FPGA Board  : HBE-Combo III
// FPGA Device : Cyclone II EP2C70F672C8
// Language    : Verilog HDL (Verilog-2001)
// Status      : DRAFT
//
// Function
// ---------------------------------------------------------
// 1. Hardware RESET Synchronization
// 2. FACT_TIMER Integration
// 3. FACT_INPUT_CTRL Integration
// 4. System Clock Heartbeat
// 5. Debounce Tick Heartbeat
// 6. CONFIG / COUNT / RESET Command Display
// 7. BUS Switch Data Display
// 8. Button Level Display
// 9. Button Press Event Display
// 10. Button Release Event Display
// 11. Button Conflict Display
// 12. LED Display Mode Selection
// 13. FPGA Board Verification
//
// Button Assignment
// ---------------------------------------------------------
// SW1  : CONFIG Command
// SW2  : COUNT Command
// SW3  : RESET Command
// SW4  : General Button
// SW5  : General Button
// SW6  : General Button
// SW7  : General Button
// SW8  : General Button
// SW9  : General Button
// SW10 : General Button
// SW11 : General Button
// SW12 : General Button
// SW13 : General Button
// SW14 : Previous Display Mode
// SW15 : Next Display Mode
// SW16 : Default Display Mode
//
// Display Mode
// ---------------------------------------------------------
// MODE 0 : SYSTEM STATUS
// MODE 1 : BUS DATA
// MODE 2 : BUTTON LEVEL LOW
// MODE 3 : BUTTON LEVEL HIGH
// MODE 4 : BUTTON PRESS LOW
// MODE 5 : BUTTON PRESS HIGH
// MODE 6 : BUTTON RELEASE LOW
// MODE 7 : BUTTON RELEASE HIGH
//
// Clock
// ---------------------------------------------------------
// System Clock       : 50 MHz
// Debounce Tick      : 1 kHz
// Button Debounce    : 20 ms
// BUS Debounce       : 20 ms
// LED Event Display  : 500 ms
// Heartbeat Period   : 1 second
// =========================================================

`timescale 1ns / 1ps


module FACT_INPUT_CTRL_TEST_TOP
#(
    // =====================================================
    // 1. SYSTEM PARAMETER
    // =====================================================

    parameter CLK_FREQ_HZ = 50000000,

    parameter DEBOUNCE_TICK_HZ = 1000,

    parameter BUTTON_DEBOUNCE_MS = 20,

    parameter BUS_DEBOUNCE_MS = 20,

    parameter EVENT_DISPLAY_MS = 500,


    // =====================================================
    // 2. INPUT / OUTPUT POLARITY
    // =====================================================

    parameter BUTTON_ACTIVE_LOW = 1'b0,

    parameter BUS_SW_ACTIVE_LOW = 1'b0,

    parameter LED_ACTIVE_LOW = 1'b0

)
(
    // =====================================================
    // 3. TOP LEVEL PORT
    // =====================================================

    input wire CLK,

    input wire RESETN,

    input wire [15:0] SW,

    input wire [7:0] BUS_SW,

    output wire [7:0] LED

);


    // =====================================================
    // 4. LOCAL PARAMETER
    // =====================================================

    localparam CONFIG_BUTTON_INDEX = 0;

    localparam COUNT_BUTTON_INDEX = 1;

    localparam RESET_BUTTON_INDEX = 2;


    localparam MODE_PREV_BUTTON_INDEX = 13;

    localparam MODE_NEXT_BUTTON_INDEX = 14;

    localparam MODE_HOME_BUTTON_INDEX = 15;


    // -----------------------------------------------------
    // 4.1 Display Mode Definition
    // -----------------------------------------------------

    localparam MODE_SYSTEM_STATUS = 3'd0;

    localparam MODE_BUS_DATA = 3'd1;

    localparam MODE_BUTTON_LEVEL_LOW = 3'd2;

    localparam MODE_BUTTON_LEVEL_HIGH = 3'd3;

    localparam MODE_BUTTON_PRESS_LOW = 3'd4;

    localparam MODE_BUTTON_PRESS_HIGH = 3'd5;

    localparam MODE_BUTTON_RELEASE_LOW = 3'd6;

    localparam MODE_BUTTON_RELEASE_HIGH = 3'd7;


    // -----------------------------------------------------
    // 4.2 System Heartbeat Parameter
    // -----------------------------------------------------
    //
    // 50 MHz / 2 = 25,000,000 clocks
    //
    // LED Toggle Period = 500 ms
    // LED Full Period   = 1 second
    // -----------------------------------------------------

    localparam HEARTBEAT_HALF_COUNT =
        ((CLK_FREQ_HZ / 2) < 1) ?
        1 : (CLK_FREQ_HZ / 2);


    // -----------------------------------------------------
    // 4.3 Debounce Tick Heartbeat Parameter
    // -----------------------------------------------------
    //
    // 1,000 ticks / 2 = 500 ticks
    //
    // LED Toggle Period = 500 ms
    // LED Full Period   = 1 second
    // -----------------------------------------------------

    localparam TICK_HEARTBEAT_HALF_COUNT =
        ((DEBOUNCE_TICK_HZ / 2) < 1) ?
        1 : (DEBOUNCE_TICK_HZ / 2);


    // -----------------------------------------------------
    // 4.4 Event Display Parameter
    // -----------------------------------------------------
    //
    // 1,000 Hz * 500 ms / 1,000
    // = 500 debounce ticks
    // -----------------------------------------------------

    localparam EVENT_DISPLAY_TICKS_RAW =
        ((DEBOUNCE_TICK_HZ * EVENT_DISPLAY_MS)
         + 999) / 1000;

    localparam EVENT_DISPLAY_TICKS =
        (EVENT_DISPLAY_TICKS_RAW < 1) ?
        1 : EVENT_DISPLAY_TICKS_RAW;


    // =====================================================
    // 5. COUNTER WIDTH FUNCTION
    // =====================================================
    //
    // Verilog-2001 compatible counter width calculation.
    // =====================================================

    function integer clog2;

        input integer value;

        integer temp;

        begin

            temp = value - 1;

            clog2 = 0;

            while (temp > 0)
            begin

                temp = temp >> 1;

                clog2 = clog2 + 1;

            end

            if (clog2 < 1)
                clog2 = 1;

        end

    endfunction


    // =====================================================
    // 6. COUNTER WIDTH DEFINITION
    // =====================================================

    localparam HEARTBEAT_COUNTER_WIDTH =
        clog2(HEARTBEAT_HALF_COUNT);

    localparam TICK_HEARTBEAT_COUNTER_WIDTH =
        clog2(TICK_HEARTBEAT_HALF_COUNT);

    localparam EVENT_COUNTER_WIDTH =
        clog2(EVENT_DISPLAY_TICKS + 1);


    // =====================================================
    // 7. HARDWARE RESET SYNCHRONIZATION
    // =====================================================
    //
    // Asynchronous assertion
    // Synchronous deassertion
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
    // 8. FACT_TIMER SIGNAL
    // =====================================================

    wire debounce_tick_en;

    wire scan_tick_en;

    wire motor_tick_en;

    wire piezo_tick_en;

    wire lcd_tick_en;


    // =====================================================
    // 9. FACT_TIMER INSTANCE
    // =====================================================
    //
    // Only debounce_tick_en is used by this TEST_TOP.
    //
    // Other timer outputs are not used.
    // =====================================================

    FACT_TIMER
    #(
        .CLK_FREQ_HZ       (CLK_FREQ_HZ),

        .DEBOUNCE_TICK_HZ  (DEBOUNCE_TICK_HZ)
    )
    U_FACT_TIMER
    (
        .CLK               (CLK),

        .RESETN            (resetn_internal),

        .debounce_tick_en  (debounce_tick_en),

        .scan_tick_en      (scan_tick_en),

        .motor_tick_en     (motor_tick_en),

        .piezo_tick_en     (piezo_tick_en),

        .lcd_tick_en       (lcd_tick_en)
    );


    // =====================================================
    // 10. FACT_INPUT_CTRL SIGNAL
    // =====================================================

    wire [15:0] button_level;

    wire [15:0] button_press_pulse;

    wire [15:0] button_release_pulse;

    wire [7:0] bus_data;

    wire bus_change_pulse;

    wire cmd_config;

    wire cmd_count;

    wire cmd_reset;

    wire input_ready;

    wire button_conflict;


    // =====================================================
    // 11. FACT_INPUT_CTRL INSTANCE
    // =====================================================

    FACT_INPUT_CTRL
    #(
        .DEBOUNCE_TICK_HZ    (DEBOUNCE_TICK_HZ),

        .BUTTON_DEBOUNCE_MS  (BUTTON_DEBOUNCE_MS),

        .BUS_DEBOUNCE_MS     (BUS_DEBOUNCE_MS),

        .BUTTON_ACTIVE_LOW   (BUTTON_ACTIVE_LOW),

        .BUS_SW_ACTIVE_LOW   (BUS_SW_ACTIVE_LOW),

        .CONFIG_BUTTON_INDEX (CONFIG_BUTTON_INDEX),

        .COUNT_BUTTON_INDEX  (COUNT_BUTTON_INDEX),

        .RESET_BUTTON_INDEX  (RESET_BUTTON_INDEX)
    )
    U_FACT_INPUT_CTRL
    (
        .CLK                  (CLK),

        .RESETN               (resetn_internal),

        .debounce_tick_en     (debounce_tick_en),

        .SW                   (SW),

        .BUS_SW               (BUS_SW),

        .button_level         (button_level),

        .button_press_pulse   (button_press_pulse),

        .button_release_pulse (button_release_pulse),

        .bus_data             (bus_data),

        .bus_change_pulse     (bus_change_pulse),

        .cmd_config           (cmd_config),

        .cmd_count            (cmd_count),

        .cmd_reset            (cmd_reset),

        .input_ready          (input_ready),

        .button_conflict      (button_conflict)
    );


    // =====================================================
    // 12. SYSTEM CLOCK HEARTBEAT
    // =====================================================
    //
    // LED1
    //
    // ON  : 500 ms
    // OFF : 500 ms
    //
    // Full period : 1 second
    // =====================================================

    reg [HEARTBEAT_COUNTER_WIDTH-1:0]
        heartbeat_counter;

    reg heartbeat_led;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            heartbeat_counter <=
                {HEARTBEAT_COUNTER_WIDTH{1'b0}};

            heartbeat_led <= 1'b0;

        end

        else if
        (
            heartbeat_counter ==
            (HEARTBEAT_HALF_COUNT - 1)
        )
        begin

            heartbeat_counter <=
                {HEARTBEAT_COUNTER_WIDTH{1'b0}};

            heartbeat_led <= ~heartbeat_led;

        end

        else
        begin

            heartbeat_counter <=
                heartbeat_counter + 1'b1;

        end

    end


    // =====================================================
    // 13. DEBOUNCE TICK HEARTBEAT
    // =====================================================
    //
    // LED2
    //
    // Toggle every 500 debounce ticks.
    //
    // Full period : 1 second
    // =====================================================

    reg [TICK_HEARTBEAT_COUNTER_WIDTH-1:0]
        tick_heartbeat_counter;

    reg tick_heartbeat_led;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            tick_heartbeat_counter <=
                {TICK_HEARTBEAT_COUNTER_WIDTH{1'b0}};

            tick_heartbeat_led <= 1'b0;

        end

        else if (debounce_tick_en)
        begin

            if
            (
                tick_heartbeat_counter ==
                (TICK_HEARTBEAT_HALF_COUNT - 1)
            )
            begin

                tick_heartbeat_counter <=
                    {TICK_HEARTBEAT_COUNTER_WIDTH{1'b0}};

                tick_heartbeat_led <=
                    ~tick_heartbeat_led;

            end

            else
            begin

                tick_heartbeat_counter <=
                    tick_heartbeat_counter + 1'b1;

            end

        end

    end


    // =====================================================
    // 14. COMMAND EVENT DISPLAY COUNTER
    // =====================================================
    //
    // Original command pulse : 1 system clock
    //
    // Display duration       : 500 ms nominal
    //
    // Event priority:
    // New event reloads the corresponding counter.
    // =====================================================

    reg [EVENT_COUNTER_WIDTH-1:0]
        config_event_counter;

    reg [EVENT_COUNTER_WIDTH-1:0]
        count_event_counter;

    reg [EVENT_COUNTER_WIDTH-1:0]
        reset_event_counter;


    wire config_event_led;

    wire count_event_led;

    wire reset_event_led;


    assign config_event_led =
        (config_event_counter != 0);

    assign count_event_led =
        (count_event_counter != 0);

    assign reset_event_led =
        (reset_event_counter != 0);


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            config_event_counter <=
                {EVENT_COUNTER_WIDTH{1'b0}};

            count_event_counter <=
                {EVENT_COUNTER_WIDTH{1'b0}};

            reset_event_counter <=
                {EVENT_COUNTER_WIDTH{1'b0}};

        end

        else
        begin

            // ---------------------------------------------
            // 14.1 CONFIG Command Display
            // ---------------------------------------------

            if (cmd_config)
            begin

                config_event_counter <=
                    EVENT_DISPLAY_TICKS;

            end

            else if
            (
                debounce_tick_en &&
                (config_event_counter != 0)
            )
            begin

                config_event_counter <=
                    config_event_counter - 1'b1;

            end


            // ---------------------------------------------
            // 14.2 COUNT Command Display
            // ---------------------------------------------

            if (cmd_count)
            begin

                count_event_counter <=
                    EVENT_DISPLAY_TICKS;

            end

            else if
            (
                debounce_tick_en &&
                (count_event_counter != 0)
            )
            begin

                count_event_counter <=
                    count_event_counter - 1'b1;

            end


            // ---------------------------------------------
            // 14.3 RESET Command Display
            // ---------------------------------------------

            if (cmd_reset)
            begin

                reset_event_counter <=
                    EVENT_DISPLAY_TICKS;

            end

            else if
            (
                debounce_tick_en &&
                (reset_event_counter != 0)
            )
            begin

                reset_event_counter <=
                    reset_event_counter - 1'b1;

            end

        end

    end


    // =====================================================
    // 15. BUTTON PRESS / RELEASE EVENT DISPLAY
    // =====================================================
    //
    // Each button has independent display counters.
    //
    // Press Event   : 500 ms nominal
    // Release Event : 500 ms nominal
    //
    // Total:
    // 16 Press Counters
    // 16 Release Counters
    // =====================================================

    wire [15:0] button_press_led;

    wire [15:0] button_release_led;


    genvar button_index;


    generate

        for
        (
            button_index = 0;

            button_index < 16;

            button_index = button_index + 1
        )
        begin : GEN_BUTTON_EVENT_DISPLAY


            reg [EVENT_COUNTER_WIDTH-1:0]
                press_display_counter;

            reg [EVENT_COUNTER_WIDTH-1:0]
                release_display_counter;


            // ---------------------------------------------
            // 15.1 Button Press Display
            // ---------------------------------------------

            assign button_press_led[button_index] =
                (press_display_counter != 0);


            always
            @(posedge CLK or negedge resetn_internal)
            begin

                if (!resetn_internal)
                begin

                    press_display_counter <=
                        {EVENT_COUNTER_WIDTH{1'b0}};

                end

                else if
                (
                    button_press_pulse[button_index]
                )
                begin

                    press_display_counter <=
                        EVENT_DISPLAY_TICKS;

                end

                else if
                (
                    debounce_tick_en &&
                    (press_display_counter != 0)
                )
                begin

                    press_display_counter <=
                        press_display_counter - 1'b1;

                end

            end


            // ---------------------------------------------
            // 15.2 Button Release Display
            // ---------------------------------------------

            assign button_release_led[button_index] =
                (release_display_counter != 0);


            always
            @(posedge CLK or negedge resetn_internal)
            begin

                if (!resetn_internal)
                begin

                    release_display_counter <=
                        {EVENT_COUNTER_WIDTH{1'b0}};

                end

                else if
                (
                    button_release_pulse[button_index]
                )
                begin

                    release_display_counter <=
                        EVENT_DISPLAY_TICKS;

                end

                else if
                (
                    debounce_tick_en &&
                    (release_display_counter != 0)
                )
                begin

                    release_display_counter <=
                        release_display_counter - 1'b1;

                end

            end

        end

    endgenerate


    // =====================================================
    // 16. LED DISPLAY MODE CONTROL
    // =====================================================
    //
    // SW14 : Previous Mode
    // SW15 : Next Mode
    // SW16 : Default Mode
    //
    // Priority:
    //
    // SW16 > SW15 > SW14
    //
    // Mode range : 0 ~ 7
    // =====================================================

    reg [2:0] display_mode;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            display_mode <= MODE_SYSTEM_STATUS;

        end

        else if (input_ready)
        begin

            // ---------------------------------------------
            // 16.1 Default Mode
            // ---------------------------------------------

            if
            (
                button_press_pulse[
                    MODE_HOME_BUTTON_INDEX
                ]
            )
            begin

                display_mode <= MODE_SYSTEM_STATUS;

            end


            // ---------------------------------------------
            // 16.2 Next Mode
            // ---------------------------------------------

            else if
            (
                button_press_pulse[
                    MODE_NEXT_BUTTON_INDEX
                ]
            )
            begin

                if
                (
                    display_mode ==
                    MODE_BUTTON_RELEASE_HIGH
                )
                begin

                    display_mode <=
                        MODE_SYSTEM_STATUS;

                end

                else
                begin

                    display_mode <=
                        display_mode + 3'd1;

                end

            end


            // ---------------------------------------------
            // 16.3 Previous Mode
            // ---------------------------------------------

            else if
            (
                button_press_pulse[
                    MODE_PREV_BUTTON_INDEX
                ]
            )
            begin

                if
                (
                    display_mode ==
                    MODE_SYSTEM_STATUS
                )
                begin

                    display_mode <=
                        MODE_BUTTON_RELEASE_HIGH;

                end

                else
                begin

                    display_mode <=
                        display_mode - 3'd1;

                end

            end

        end

    end


    // =====================================================
    // 17. LED DISPLAY MULTIPLEXER
    // =====================================================

    reg [7:0] led_data;


    always @(*)
    begin

        led_data = 8'b00000000;


        if (resetn_internal)
        begin

            case (display_mode)

                // -----------------------------------------
                // MODE 0 : SYSTEM STATUS
                // -----------------------------------------
                //
                // LED1 : System Clock Heartbeat
                // LED2 : Debounce Tick Heartbeat
                // LED3 : Input Ready
                // LED4 : CONFIG Event
                // LED5 : COUNT Event
                // LED6 : RESET Event
                // LED7 : Button Conflict
                // LED8 : Hardware RESET Release
                // -----------------------------------------

                MODE_SYSTEM_STATUS:
                begin

                    led_data[0] = heartbeat_led;

                    led_data[1] = tick_heartbeat_led;

                    led_data[2] = input_ready;

                    led_data[3] = config_event_led;

                    led_data[4] = count_event_led;

                    led_data[5] = reset_event_led;

                    led_data[6] = button_conflict;

                    led_data[7] = resetn_internal;

                end


                // -----------------------------------------
                // MODE 1 : BUS DATA
                // -----------------------------------------

                MODE_BUS_DATA:
                begin

                    led_data = bus_data;

                end


                // -----------------------------------------
                // MODE 2 : BUTTON LEVEL LOW
                // -----------------------------------------

                MODE_BUTTON_LEVEL_LOW:
                begin

                    led_data = button_level[7:0];

                end


                // -----------------------------------------
                // MODE 3 : BUTTON LEVEL HIGH
                // -----------------------------------------

                MODE_BUTTON_LEVEL_HIGH:
                begin

                    led_data = button_level[15:8];

                end


                // -----------------------------------------
                // MODE 4 : BUTTON PRESS LOW
                // -----------------------------------------

                MODE_BUTTON_PRESS_LOW:
                begin

                    led_data = button_press_led[7:0];

                end


                // -----------------------------------------
                // MODE 5 : BUTTON PRESS HIGH
                // -----------------------------------------

                MODE_BUTTON_PRESS_HIGH:
                begin

                    led_data = button_press_led[15:8];

                end


                // -----------------------------------------
                // MODE 6 : BUTTON RELEASE LOW
                // -----------------------------------------

                MODE_BUTTON_RELEASE_LOW:
                begin

                    led_data = button_release_led[7:0];

                end


                // -----------------------------------------
                // MODE 7 : BUTTON RELEASE HIGH
                // -----------------------------------------

                MODE_BUTTON_RELEASE_HIGH:
                begin

                    led_data =
                        button_release_led[15:8];

                end


                // -----------------------------------------
                // DEFAULT
                // -----------------------------------------

                default:
                begin

                    led_data = 8'b00000000;

                end

            endcase

        end

    end


    // =====================================================
    // 18. LED OUTPUT POLARITY
    // =====================================================

    assign LED =
        LED_ACTIVE_LOW ? ~led_data : led_data;


endmodule


// =========================================================
// End of File
// FACT_INPUT_CTRL_TEST_TOP.v
// Version : V1.0
// =========================================================
