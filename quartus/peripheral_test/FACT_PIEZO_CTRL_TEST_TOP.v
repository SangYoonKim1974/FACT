// ==========================================================
// Project     : F.A.C.T.
// Description : FACT PIEZO Controller FPGA Board Test Top
// File Name   : FACT_PIEZO_CTRL_TEST_TOP.v
// Module Name : FACT_PIEZO_CTRL_TEST_TOP
// Version     : V1.0
// Author      : Developer B
// Date        : 2026.12.07
// Board       : HBE-Combo III
// Tool        : Quartus II 13.0.1 SP1 Web Edition
// Language    : Verilog-2001
// Status      : DRAFT
//
// Function
// ----------------------------------------------------------
// 1. 50 MHz System Clock
// 2. Hardware RESET Synchronization
// 3. Switch Input Synchronization
// 4. Switch Debounce
// 5. DONE / ERROR Event Generation
// 6. Logical RESET Control
// 7. FACT_TIMER Instance
// 8. FACT_PIEZO_CTRL Instance
// 9. PIEZO Alarm Output
// 10. LED Debug Output
//
// Reference
// ----------------------------------------------------------
// FACT_05_System_Architecture.md
// FACT_09_RTL_Interface_Definition.md
// FACT_10_RTL_Design_Standard.md
// FACT_11_RTL_Verification_Plan.md
// FACT_PIEZO_CTRL_README.md V1.1
// FACT_TIMER.v
// FACT_PIEZO_CTRL.v
//
// Revision History
// ----------------------------------------------------------
// V1.0 : Initial FPGA Board Test Top
// ==========================================================


module FACT_PIEZO_CTRL_TEST_TOP
#(
    // ======================================================
    // SYSTEM PARAMETER
    // ======================================================

    parameter integer CLK_FREQ_HZ = 50000000,

    parameter integer PIEZO_TICK_HZ = 10000,


    // ======================================================
    // SWITCH PARAMETER
    // ======================================================

    parameter integer DEBOUNCE_MS = 20,

    parameter SW_ACTIVE_LEVEL = 1'b1,


    // ======================================================
    // DONE ALARM PARAMETER
    // ======================================================

    parameter integer DONE_TONE_HZ = 1000,

    parameter integer DONE_DURATION_MS = 500,


    // ======================================================
    // ERROR ALARM PARAMETER
    // ======================================================

    parameter integer ERROR_TONE_HZ = 500,

    parameter integer ERROR_ON_MS = 200,

    parameter integer ERROR_OFF_MS = 200,

    parameter integer ERROR_REPEAT_COUNT = 3,


    // ======================================================
    // OUTPUT PARAMETER
    // ======================================================

    parameter PIEZO_IDLE_LEVEL = 1'b0,

    parameter LED_ACTIVE_LEVEL = 1'b1,


    // ======================================================
    // DEBUG PARAMETER
    // ======================================================

    parameter integer EVENT_LED_MS = 500
)
(
    // ======================================================
    // SYSTEM INPUT
    // ======================================================

    input  wire       CLK,

    input  wire       RESETN,


    // ======================================================
    // TEST CONTROL INPUT
    // ======================================================

    input  wire [2:0] SW,


    // ======================================================
    // BOARD OUTPUT
    // ======================================================

    output wire [7:0] LED,

    output wire       PIEZO
);


// ==========================================================
// 1. CONSTANT FUNCTION
// ==========================================================


// ----------------------------------------------------------
// 1.1. Calculate Counter Bit Width
// ----------------------------------------------------------

function integer calc_width;

    input integer count;

    integer value;

    begin

        value = count - 1;

        calc_width = 0;

        while (value > 0) begin

            value = value >> 1;

            calc_width = calc_width + 1;

        end

        if (calc_width < 1)

            calc_width = 1;

    end

endfunction


// ----------------------------------------------------------
// 1.2. Convert Milliseconds to Clock Cycles
// ----------------------------------------------------------

function integer calc_ms_cycles;

    input integer freq_hz;

    input integer time_ms;

    reg [63:0] temp;

    begin

        if ((freq_hz <= 0) || (time_ms <= 0)) begin

            calc_ms_cycles = 1;

        end

        else begin

            temp = freq_hz;

            temp = temp * time_ms;

            temp = temp / 1000;

            if (temp == 0)

                calc_ms_cycles = 1;

            else

                calc_ms_cycles = temp;

        end

    end

endfunction


// ==========================================================
// 2. LOCALPARAM DEFINITION
// ==========================================================


// ----------------------------------------------------------
// 2.1. System Clock Heartbeat
// ----------------------------------------------------------

localparam integer CLK_HEARTBEAT_COUNT =

    (CLK_FREQ_HZ >= 2) ?

    (CLK_FREQ_HZ / 2) : 1;


localparam integer CLK_HEARTBEAT_WIDTH =

    calc_width(CLK_HEARTBEAT_COUNT);


// ----------------------------------------------------------
// 2.2. PIEZO Tick Heartbeat
// ----------------------------------------------------------

localparam integer PIEZO_HEARTBEAT_COUNT =

    (PIEZO_TICK_HZ >= 2) ?

    (PIEZO_TICK_HZ / 2) : 1;


localparam integer PIEZO_HEARTBEAT_WIDTH =

    calc_width(PIEZO_HEARTBEAT_COUNT);


// ----------------------------------------------------------
// 2.3. Switch Debounce
// ----------------------------------------------------------

localparam integer DEBOUNCE_COUNT =

    calc_ms_cycles(CLK_FREQ_HZ, DEBOUNCE_MS);


localparam integer DEBOUNCE_WIDTH =

    calc_width(DEBOUNCE_COUNT);


// ----------------------------------------------------------
// 2.4. Event LED Display
// ----------------------------------------------------------

localparam integer EVENT_LED_COUNT =

    calc_ms_cycles(CLK_FREQ_HZ, EVENT_LED_MS);


localparam integer EVENT_LED_WIDTH =

    calc_width(EVENT_LED_COUNT);


// ==========================================================
// 3. INTERNAL SIGNAL DEFINITION
// ==========================================================


// ----------------------------------------------------------
// 3.1. RESET Signal
// ----------------------------------------------------------

reg [1:0] reset_sync;

wire resetn_int;


// ----------------------------------------------------------
// 3.2. Switch Synchronization
// ----------------------------------------------------------

reg [2:0] sw_sync_ff1;

reg [2:0] sw_sync_ff2;

wire [2:0] sw_active;


// ----------------------------------------------------------
// 3.3. Switch Debounce
// ----------------------------------------------------------

reg [2:0] sw_stable;

reg [2:0] sw_stable_d;


reg [DEBOUNCE_WIDTH-1:0] debounce_cnt0;

reg [DEBOUNCE_WIDTH-1:0] debounce_cnt1;

reg [DEBOUNCE_WIDTH-1:0] debounce_cnt2;


// ----------------------------------------------------------
// 3.4. Event Signal
// ----------------------------------------------------------

wire done_pulse;

wire error_pulse;

wire cmd_reset;


// ----------------------------------------------------------
// 3.5. FACT_TIMER Signal
// ----------------------------------------------------------

wire piezo_tick_en;


// ----------------------------------------------------------
// 3.6. System Clock Heartbeat
// ----------------------------------------------------------

reg [CLK_HEARTBEAT_WIDTH-1:0] clk_heartbeat_cnt;

reg clk_heartbeat;


// ----------------------------------------------------------
// 3.7. PIEZO Tick Heartbeat
// ----------------------------------------------------------

reg [PIEZO_HEARTBEAT_WIDTH-1:0] piezo_heartbeat_cnt;

reg piezo_heartbeat;


// ----------------------------------------------------------
// 3.8. DONE Event LED
// ----------------------------------------------------------

reg [EVENT_LED_WIDTH-1:0] done_led_cnt;

reg done_led;


// ----------------------------------------------------------
// 3.9. ERROR Event LED
// ----------------------------------------------------------

reg [EVENT_LED_WIDTH-1:0] error_led_cnt;

reg error_led;


// ----------------------------------------------------------
// 3.10. LED Output
// ----------------------------------------------------------

wire [7:0] led_raw;


// ==========================================================
// 4. RESET SYNCHRONIZER
// ==========================================================
//
// Asynchronous RESET Assertion
// Synchronous RESET Release
//
// RESETN = 0 : Immediate RESET
// RESETN = 1 : Release after two CLK rising edges
//
// ==========================================================

always @(posedge CLK or negedge RESETN) begin

    if (!RESETN) begin

        reset_sync <= 2'b00;

    end

    else begin

        reset_sync <= {reset_sync[0], 1'b1};

    end

end


assign resetn_int = reset_sync[1];


// ==========================================================
// 5. SWITCH INPUT SYNCHRONIZER
// ==========================================================
//
// External Switch Input
// Two-stage Synchronizer
//
// ==========================================================

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        sw_sync_ff1 <= {3{~SW_ACTIVE_LEVEL}};

        sw_sync_ff2 <= {3{~SW_ACTIVE_LEVEL}};

    end

    else begin

        sw_sync_ff1 <= SW;

        sw_sync_ff2 <= sw_sync_ff1;

    end

end


assign sw_active =

    (SW_ACTIVE_LEVEL == 1'b1) ?

    sw_sync_ff2 : ~sw_sync_ff2;


// ==========================================================
// 6. SWITCH DEBOUNCE
// ==========================================================


// ----------------------------------------------------------
// 6.1. DONE Switch Debounce
// ----------------------------------------------------------

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        sw_stable[0] <= 1'b0;

        debounce_cnt0 <= {DEBOUNCE_WIDTH{1'b0}};

    end

    else begin

        if (sw_active[0] == sw_stable[0]) begin

            debounce_cnt0 <= {DEBOUNCE_WIDTH{1'b0}};

        end

        else begin

            if (debounce_cnt0 == DEBOUNCE_COUNT - 1) begin

                sw_stable[0] <= sw_active[0];

                debounce_cnt0 <= {DEBOUNCE_WIDTH{1'b0}};

            end

            else begin

                debounce_cnt0 <= debounce_cnt0 + 1'b1;

            end

        end

    end

end


// ----------------------------------------------------------
// 6.2. ERROR Switch Debounce
// ----------------------------------------------------------

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        sw_stable[1] <= 1'b0;

        debounce_cnt1 <= {DEBOUNCE_WIDTH{1'b0}};

    end

    else begin

        if (sw_active[1] == sw_stable[1]) begin

            debounce_cnt1 <= {DEBOUNCE_WIDTH{1'b0}};

        end

        else begin

            if (debounce_cnt1 == DEBOUNCE_COUNT - 1) begin

                sw_stable[1] <= sw_active[1];

                debounce_cnt1 <= {DEBOUNCE_WIDTH{1'b0}};

            end

            else begin

                debounce_cnt1 <= debounce_cnt1 + 1'b1;

            end

        end

    end

end


// ----------------------------------------------------------
// 6.3. Logical RESET Switch Debounce
// ----------------------------------------------------------

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        sw_stable[2] <= 1'b0;

        debounce_cnt2 <= {DEBOUNCE_WIDTH{1'b0}};

    end

    else begin

        if (sw_active[2] == sw_stable[2]) begin

            debounce_cnt2 <= {DEBOUNCE_WIDTH{1'b0}};

        end

        else begin

            if (debounce_cnt2 == DEBOUNCE_COUNT - 1) begin

                sw_stable[2] <= sw_active[2];

                debounce_cnt2 <= {DEBOUNCE_WIDTH{1'b0}};

            end

            else begin

                debounce_cnt2 <= debounce_cnt2 + 1'b1;

            end

        end

    end

end


// ==========================================================
// 7. EVENT EDGE DETECTION
// ==========================================================

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        sw_stable_d <= 3'b000;

    end

    else begin

        sw_stable_d <= sw_stable;

    end

end


// ----------------------------------------------------------
// 7.1. DONE Event
// ----------------------------------------------------------

assign done_pulse =

    sw_stable[0] & ~sw_stable_d[0];


// ----------------------------------------------------------
// 7.2. ERROR Event
// ----------------------------------------------------------

assign error_pulse =

    sw_stable[1] & ~sw_stable_d[1];


// ----------------------------------------------------------
// 7.3. Logical RESET
// ----------------------------------------------------------

assign cmd_reset = sw_stable[2];


// ==========================================================
// 8. FACT_TIMER INSTANCE
// ==========================================================
//
// System Clock    : 50 MHz
// PIEZO Tick      : 10 kHz
// Tick Period     : 100 us
// Divider         : 5000
//
// NOTE:
// Check the actual FACT_TIMER parameter and port names
// before Quartus compilation.
//
// Unused timer output ports may remain unconnected.
//
// ==========================================================

FACT_TIMER #(

    .CLK_FREQ_HZ  (CLK_FREQ_HZ),

    .PIEZO_TICK_HZ (PIEZO_TICK_HZ)

) u_fact_timer (

    .CLK           (CLK),

    .RESETN        (resetn_int),

    .piezo_tick_en (piezo_tick_en)

);


// ==========================================================
// 9. FACT_PIEZO_CTRL INSTANCE
// ==========================================================

FACT_PIEZO_CTRL #(

    .PIEZO_TICK_HZ      (PIEZO_TICK_HZ),

    .DONE_TONE_HZ       (DONE_TONE_HZ),

    .DONE_DURATION_MS   (DONE_DURATION_MS),

    .ERROR_TONE_HZ      (ERROR_TONE_HZ),

    .ERROR_ON_MS        (ERROR_ON_MS),

    .ERROR_OFF_MS       (ERROR_OFF_MS),

    .ERROR_REPEAT_COUNT (ERROR_REPEAT_COUNT),

    .PIEZO_IDLE_LEVEL   (PIEZO_IDLE_LEVEL)

) u_fact_piezo_ctrl (

    .CLK           (CLK),

    .RESETN        (resetn_int),

    .cmd_reset     (cmd_reset),

    .piezo_tick_en (piezo_tick_en),

    .done_pulse    (done_pulse),

    .error_pulse   (error_pulse),

    .PIEZO         (PIEZO)

);


// ==========================================================
// 10. SYSTEM CLOCK HEARTBEAT
// ==========================================================
//
// LED1
//
// 50 MHz System Clock
// Toggle every 25,000,000 Clock Cycles
// Full Blink Period = 1 Second
//
// ==========================================================

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        clk_heartbeat_cnt <=

            {CLK_HEARTBEAT_WIDTH{1'b0}};

        clk_heartbeat <= 1'b0;

    end

    else begin

        if (clk_heartbeat_cnt ==

            CLK_HEARTBEAT_COUNT - 1) begin

            clk_heartbeat_cnt <=

                {CLK_HEARTBEAT_WIDTH{1'b0}};

            clk_heartbeat <= ~clk_heartbeat;

        end

        else begin

            clk_heartbeat_cnt <=

                clk_heartbeat_cnt + 1'b1;

        end

    end

end


// ==========================================================
// 11. PIEZO TICK HEARTBEAT
// ==========================================================
//
// LED2
//
// PIEZO Tick Frequency = 10 kHz
// Toggle every 5000 PIEZO Ticks
// Full Blink Period = 1 Second
//
// ==========================================================

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        piezo_heartbeat_cnt <=

            {PIEZO_HEARTBEAT_WIDTH{1'b0}};

        piezo_heartbeat <= 1'b0;

    end

    else begin

        if (piezo_tick_en) begin

            if (piezo_heartbeat_cnt ==

                PIEZO_HEARTBEAT_COUNT - 1) begin

                piezo_heartbeat_cnt <=

                    {PIEZO_HEARTBEAT_WIDTH{1'b0}};

                piezo_heartbeat <= ~piezo_heartbeat;

            end

            else begin

                piezo_heartbeat_cnt <=

                    piezo_heartbeat_cnt + 1'b1;

            end

        end

    end

end


// ==========================================================
// 12. DONE EVENT LED DISPLAY
// ==========================================================
//
// LED5
//
// A one-clock DONE pulse is extended to 500 ms
// for visual observation.
//
// This LED indicates the input event,
// not the internal DONE alarm state.
//
// ==========================================================

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        done_led_cnt <= {EVENT_LED_WIDTH{1'b0}};

        done_led <= 1'b0;

    end

    else if (cmd_reset) begin

        done_led_cnt <= {EVENT_LED_WIDTH{1'b0}};

        done_led <= 1'b0;

    end

    else if (done_pulse) begin

        done_led_cnt <= {EVENT_LED_WIDTH{1'b0}};

        done_led <= 1'b1;

    end

    else if (done_led) begin

        if (done_led_cnt == EVENT_LED_COUNT - 1) begin

            done_led_cnt <= {EVENT_LED_WIDTH{1'b0}};

            done_led <= 1'b0;

        end

        else begin

            done_led_cnt <= done_led_cnt + 1'b1;

        end

    end

end


// ==========================================================
// 13. ERROR EVENT LED DISPLAY
// ==========================================================
//
// LED6
//
// A one-clock ERROR pulse is extended to 500 ms
// for visual observation.
//
// This LED indicates the input event,
// not the internal ERROR alarm state.
//
// ==========================================================

always @(posedge CLK or negedge resetn_int) begin

    if (!resetn_int) begin

        error_led_cnt <= {EVENT_LED_WIDTH{1'b0}};

        error_led <= 1'b0;

    end

    else if (cmd_reset) begin

        error_led_cnt <= {EVENT_LED_WIDTH{1'b0}};

        error_led <= 1'b0;

    end

    else if (error_pulse) begin

        error_led_cnt <= {EVENT_LED_WIDTH{1'b0}};

        error_led <= 1'b1;

    end

    else if (error_led) begin

        if (error_led_cnt == EVENT_LED_COUNT - 1) begin

            error_led_cnt <= {EVENT_LED_WIDTH{1'b0}};

            error_led <= 1'b0;

        end

        else begin

            error_led_cnt <= error_led_cnt + 1'b1;

        end

    end

end


// ==========================================================
// 14. LED DEBUG OUTPUT
// ==========================================================
//
// LED1 : System Clock Heartbeat
// LED2 : PIEZO Tick Heartbeat
// LED3 : DONE Switch Status
// LED4 : ERROR Switch Status
// LED5 : DONE Event Display
// LED6 : ERROR Event Display
// LED7 : Logical RESET Status
// LED8 : Hardware RESET Release Status
//
// ==========================================================

assign led_raw[0] = clk_heartbeat;

assign led_raw[1] = piezo_heartbeat;

assign led_raw[2] = sw_stable[0];

assign led_raw[3] = sw_stable[1];

assign led_raw[4] = done_led;

assign led_raw[5] = error_led;

assign led_raw[6] = cmd_reset;

assign led_raw[7] = resetn_int;


// ==========================================================
// 15. LED ACTIVE LEVEL CONTROL
// ==========================================================

assign LED =

    (LED_ACTIVE_LEVEL == 1'b1) ?

    led_raw : ~led_raw;


endmodule


// ==========================================================
// End of File
// ==========================================================
