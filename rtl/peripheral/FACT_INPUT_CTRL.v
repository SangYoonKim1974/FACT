// =========================================================
// Project     : F.A.C.T.
// Module ID   : B-01
// File Name   : FACT_INPUT_CTRL.v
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
// 1. 16-bit Button Switch Input Processing
// 2. 8-bit BUS Switch Input Processing
// 3. Two-Stage Input Synchronization
// 4. Button Debounce Control
// 5. BUS Switch Debounce Control
// 6. Button Rising Edge Detection
// 7. Button Falling Edge Detection
// 8. Single Pulse Command Generation
// 9. CONFIG / COUNT / RESET Command Mapping
// 10. Command Priority Control
// 11. Multiple Command Button Detection
// 12. Hardware RESET Control
// 13. Configurable Input Polarity
// 14. FACT_TIMER Debounce Tick Interface
// 15. Startup Input Protection
// 16. BUS Data Change Detection
//
// Default Command Mapping
// ---------------------------------------------------------
// Button SW1 : CONFIG
// Button SW2 : COUNT
// Button SW3 : Logical RESET
//
// Command Priority
// ---------------------------------------------------------
// RESET > CONFIG > COUNT
//
// Timing
// ---------------------------------------------------------
// System Clock  : 50 MHz
// Debounce Tick : 1 kHz
// Debounce Time : 20 ms
// Command Pulse : 1 System Clock
// =========================================================

`timescale 1ns / 1ps


module FACT_INPUT_CTRL
#(
    // =====================================================
    // 1. DEBOUNCE PARAMETER
    // =====================================================

    parameter integer DEBOUNCE_TICK_HZ = 1000,

    parameter integer BUTTON_DEBOUNCE_MS = 20,

    parameter integer BUS_DEBOUNCE_MS = 20,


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
    // 3. COMMAND BUTTON MAPPING
    // =====================================================
    //
    // Valid index range : 0 ~ 15
    //
    // SW[0] : Button SW1
    // SW[1] : Button SW2
    // SW[2] : Button SW3
    //
    // Command indices must be different.
    // =====================================================

    parameter integer CONFIG_BUTTON_INDEX = 0,

    parameter integer COUNT_BUTTON_INDEX = 1,

    parameter integer RESET_BUTTON_INDEX = 2

)
(
    // =====================================================
    // 4. SYSTEM INPUT
    // =====================================================

    input  wire        CLK,

    input  wire        RESETN,

    input  wire        debounce_tick_en,


    // =====================================================
    // 5. FPGA BOARD INPUT
    // =====================================================

    input  wire [15:0] SW,

    input  wire [7:0]  BUS_SW,


    // =====================================================
    // 6. BUTTON OUTPUT
    // =====================================================

    output wire [15:0] button_level,

    output reg  [15:0] button_press_pulse,

    output reg  [15:0] button_release_pulse,


    // =====================================================
    // 7. BUS SWITCH OUTPUT
    // =====================================================

    output reg  [7:0]  bus_data,

    output reg         bus_change_pulse,


    // =====================================================
    // 8. COMMAND OUTPUT
    // =====================================================

    output reg         cmd_config,

    output reg         cmd_count,

    output reg         cmd_reset,


    // =====================================================
    // 9. INPUT STATUS OUTPUT
    // =====================================================

    output wire        input_ready,

    output wire        button_conflict

);


    // =====================================================
    // 10. CONSTANT FUNCTION
    // =====================================================
    //
    // Calculate counter bit width.
    //
    // Verilog-2001 compatible implementation.
    // Minimum width is one bit.
    // =====================================================

    function integer calc_width;

        input integer value;

        integer temp;

        begin

            temp = value - 1;

            calc_width = 0;

            while (temp > 0)
            begin

                temp = temp >> 1;

                calc_width = calc_width + 1;

            end

            if (calc_width < 1)
                calc_width = 1;

        end

    endfunction


    // =====================================================
    // 11. LOCAL PARAMETER DEFINITION
    // =====================================================

    // -----------------------------------------------------
    // 11.1 Button Debounce Sample Count
    // -----------------------------------------------------
    //
    // Default:
    // 1000 Hz * 20 ms / 1000 = 20 samples
    //
    // Round up to the next integer sample.
    // -----------------------------------------------------

    localparam integer BUTTON_SAMPLE_RAW =
        ((DEBOUNCE_TICK_HZ *
          BUTTON_DEBOUNCE_MS) + 999) / 1000;


    localparam integer BUTTON_SAMPLE_COUNT =
        (BUTTON_SAMPLE_RAW >= 1)
        ? BUTTON_SAMPLE_RAW
        : 1;


    // -----------------------------------------------------
    // 11.2 BUS Debounce Sample Count
    // -----------------------------------------------------

    localparam integer BUS_SAMPLE_RAW =
        ((DEBOUNCE_TICK_HZ *
          BUS_DEBOUNCE_MS) + 999) / 1000;


    localparam integer BUS_SAMPLE_COUNT =
        (BUS_SAMPLE_RAW >= 1)
        ? BUS_SAMPLE_RAW
        : 1;


    // -----------------------------------------------------
    // 11.3 Counter Width
    // -----------------------------------------------------

    localparam integer BUTTON_COUNTER_WIDTH =
        calc_width(BUTTON_SAMPLE_COUNT);


    localparam integer BUS_COUNTER_WIDTH =
        calc_width(BUS_SAMPLE_COUNT);


    // =====================================================
    // 12. RESET SYNCHRONIZATION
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
    // 13. INPUT POLARITY CONTROL
    // =====================================================
    //
    // Internal input logic:
    //
    // Button pressed  = 1
    // Button released = 0
    //
    // BUS Switch ON   = 1
    // BUS Switch OFF  = 0
    // =====================================================

    wire [15:0] sw_active;

    wire [7:0] bus_sw_active;


    assign sw_active =
        BUTTON_ACTIVE_LOW
        ? ~SW
        :  SW;


    assign bus_sw_active =
        BUS_SW_ACTIVE_LOW
        ? ~BUS_SW
        :  BUS_SW;


    // =====================================================
    // 14. BUTTON INPUT SYNCHRONIZATION
    // =====================================================
    //
    // Two-stage synchronization reduces metastability risk.
    // =====================================================

    reg [15:0] sw_meta;

    reg [15:0] sw_sync;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            sw_meta <= 16'd0;

            sw_sync <= 16'd0;

        end

        else
        begin

            sw_meta <= sw_active;

            sw_sync <= sw_meta;

        end

    end


    // =====================================================
    // 15. BUS SWITCH INPUT SYNCHRONIZATION
    // =====================================================

    reg [7:0] bus_sw_meta;

    reg [7:0] bus_sw_sync;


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


    // =====================================================
    // 16. SYNCHRONIZER VALID CONTROL
    // =====================================================
    //
    // Wait until external input synchronizers
    // have received actual board input values.
    // =====================================================

    reg [1:0] sync_valid;

    wire inputs_synchronized;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            sync_valid <= 2'b00;

        end

        else
        begin

            sync_valid <=
                {sync_valid[0], 1'b1};

        end

    end


    assign inputs_synchronized = sync_valid[1];


    // =====================================================
    // 17. BUTTON DEBOUNCE CONTROL
    // =====================================================
    //
    // Each button has an independent debounce counter.
    //
    // A new button state is accepted only after
    // BUTTON_SAMPLE_COUNT consecutive samples.
    //
    // Default:
    // 20 samples at 1 kHz = approximately 20 ms
    // =====================================================

    reg [15:0] button_stable;

    reg [BUTTON_COUNTER_WIDTH-1:0]
        button_debounce_count [0:15];

    integer button_index;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            button_stable <= 16'd0;

            for (button_index = 0;
                 button_index < 16;
                 button_index = button_index + 1)
            begin

                button_debounce_count[button_index]
                    <= 0;

            end

        end

        else if (inputs_synchronized &&
                 debounce_tick_en)
        begin

            for (button_index = 0;
                 button_index < 16;
                 button_index = button_index + 1)
            begin

                // -----------------------------------------
                // Input matches current stable state.
                // Clear debounce counter.
                // -----------------------------------------

                if (sw_sync[button_index] ==
                    button_stable[button_index])
                begin

                    button_debounce_count[button_index]
                        <= 0;

                end


                // -----------------------------------------
                // New input state has remained stable
                // for the required number of samples.
                // -----------------------------------------

                else if
                (
                    button_debounce_count[button_index]
                    >= (BUTTON_SAMPLE_COUNT - 1)
                )
                begin

                    button_stable[button_index]
                        <= sw_sync[button_index];

                    button_debounce_count[button_index]
                        <= 0;

                end


                // -----------------------------------------
                // Continue debounce sampling.
                // -----------------------------------------

                else
                begin

                    button_debounce_count[button_index]
                        <=
                        button_debounce_count[button_index]
                        + 1'b1;

                end

            end

        end

    end


    assign button_level = button_stable;


    // =====================================================
    // 18. BUS SWITCH DEBOUNCE CONTROL
    // =====================================================
    //
    // BUS Switch is processed as one 8-bit word.
    //
    // The complete BUS value must remain unchanged
    // for BUS_SAMPLE_COUNT consecutive samples.
    //
    // This reduces acceptance of unstable
    // intermediate switch values.
    // =====================================================

    reg [7:0] bus_candidate;

    reg bus_candidate_valid;

    reg bus_valid;

    reg [BUS_COUNTER_WIDTH-1:0]
        bus_debounce_count;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            bus_candidate <= 8'd0;

            bus_candidate_valid <= 1'b0;

            bus_debounce_count <= 0;

            bus_data <= 8'd0;

            bus_valid <= 1'b0;

            bus_change_pulse <= 1'b0;

        end

        else
        begin

            // Default pulse state

            bus_change_pulse <= 1'b0;


            if (inputs_synchronized &&
                debounce_tick_en)
            begin

                // -----------------------------------------
                // First sample or new BUS candidate
                // -----------------------------------------

                if (!bus_candidate_valid ||
                    (bus_sw_sync != bus_candidate))
                begin

                    bus_candidate <= bus_sw_sync;

                    bus_candidate_valid <= 1'b1;


                    if (BUS_SAMPLE_COUNT == 1)
                    begin

                        bus_debounce_count <= 0;

                        bus_data <= bus_sw_sync;

                        bus_valid <= 1'b1;


                        if (bus_valid &&
                            (bus_data != bus_sw_sync))
                        begin

                            bus_change_pulse <= 1'b1;

                        end

                    end

                    else
                    begin

                        bus_debounce_count <= 1;

                    end

                end


                // -----------------------------------------
                // Candidate is unchanged.
                // -----------------------------------------

                else if
                (
                    !bus_valid ||
                    (bus_candidate != bus_data)
                )
                begin

                    if
                    (
                        bus_debounce_count >=
                        (BUS_SAMPLE_COUNT - 1)
                    )
                    begin

                        bus_data <= bus_candidate;

                        bus_valid <= 1'b1;

                        bus_debounce_count <= 0;


                        // Do not generate a change pulse
                        // for the initial BUS acquisition.

                        if (bus_valid &&
                            (bus_data != bus_candidate))
                        begin

                            bus_change_pulse <= 1'b1;

                        end

                    end

                    else
                    begin

                        bus_debounce_count <=
                            bus_debounce_count + 1'b1;

                    end

                end


                // -----------------------------------------
                // BUS already matches accepted value.
                // -----------------------------------------

                else
                begin

                    bus_debounce_count <= 0;

                end

            end

        end

    end


    // =====================================================
    // 19. STARTUP BUTTON PROTECTION
    // =====================================================
    //
    // A button held during Hardware RESET must not
    // generate a command automatically after reset.
    //
    // Each button is armed only after its released
    // state has been sampled for the debounce interval.
    //
    // Once armed, normal button operation is allowed.
    // =====================================================

    reg [15:0] button_armed;

    reg [BUTTON_COUNTER_WIDTH-1:0]
        release_debounce_count [0:15];

    integer arm_index;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            button_armed <= 16'd0;

            for (arm_index = 0;
                 arm_index < 16;
                 arm_index = arm_index + 1)
            begin

                release_debounce_count[arm_index]
                    <= 0;

            end

        end

        else if (inputs_synchronized &&
                 debounce_tick_en)
        begin

            for (arm_index = 0;
                 arm_index < 16;
                 arm_index = arm_index + 1)
            begin

                if (!button_armed[arm_index])
                begin

                    if (sw_sync[arm_index])
                    begin

                        release_debounce_count[arm_index]
                            <= 0;

                    end

                    else if
                    (
                        release_debounce_count[arm_index]
                        >= (BUTTON_SAMPLE_COUNT - 1)
                    )
                    begin

                        button_armed[arm_index]
                            <= 1'b1;

                        release_debounce_count[arm_index]
                            <= 0;

                    end

                    else
                    begin

                        release_debounce_count[arm_index]
                            <=
                            release_debounce_count[arm_index]
                            + 1'b1;

                    end

                end

            end

        end

    end


    // =====================================================
    // 20. INPUT READY STATUS
    // =====================================================
    //
    // Input ready requires:
    //
    // 1. Internal reset released
    // 2. Input synchronizers valid
    // 3. Initial BUS data acquired
    // 4. CONFIG button armed
    // 5. COUNT button armed
    // 6. RESET button armed
    //
    // Unused buttons do not block input_ready.
    // =====================================================

    assign input_ready =
        resetn_internal &&
        inputs_synchronized &&
        bus_valid &&
        button_armed[CONFIG_BUTTON_INDEX] &&
        button_armed[COUNT_BUTTON_INDEX] &&
        button_armed[RESET_BUTTON_INDEX];


    // =====================================================
    // 21. BUTTON EDGE DETECTION
    // =====================================================
    //
    // Press Pulse:
    // Stable button changes from 0 to 1.
    //
    // Release Pulse:
    // Stable button changes from 1 to 0.
    //
    // Pulse width:
    // One system clock.
    // =====================================================

    reg [15:0] button_stable_d;


    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            button_stable_d <= 16'd0;

            button_press_pulse <= 16'd0;

            button_release_pulse <= 16'd0;

        end

        else
        begin

            button_stable_d <= button_stable;


            button_press_pulse <=
                button_stable &
                ~button_stable_d &
                button_armed;


            button_release_pulse <=
                ~button_stable &
                button_stable_d &
                button_armed;

        end

    end


    // =====================================================
    // 22. COMMAND BUTTON LEVEL
    // =====================================================

    wire config_button_level;

    wire count_button_level;

    wire reset_button_level;


    assign config_button_level =
        button_stable[CONFIG_BUTTON_INDEX];


    assign count_button_level =
        button_stable[COUNT_BUTTON_INDEX];


    assign reset_button_level =
        button_stable[RESET_BUTTON_INDEX];


    // =====================================================
    // 23. COMMAND REQUEST
    // =====================================================

    wire config_request;

    wire count_request;

    wire reset_request;


    assign config_request =
        button_press_pulse[CONFIG_BUTTON_INDEX];


    assign count_request =
        button_press_pulse[COUNT_BUTTON_INDEX];


    assign reset_request =
        button_press_pulse[RESET_BUTTON_INDEX];


    // =====================================================
    // 24. MULTIPLE COMMAND BUTTON DETECTION
    // =====================================================
    //
    // Conflict is active when two or more command
    // buttons are pressed after debounce processing.
    //
    // This is a level status, not a pulse.
    // =====================================================

    assign button_conflict =

        (config_button_level &&
         count_button_level)

        ||

        (config_button_level &&
         reset_button_level)

        ||

        (count_button_level &&
         reset_button_level);


    // =====================================================
    // 25. COMMAND PRIORITY CONTROL
    // =====================================================
    //
    // Priority:
    //
    // 1. Logical RESET
    // 2. CONFIG
    // 3. COUNT
    //
    // Command outputs are one-clock pulses.
    //
    // A held higher-priority button blocks
    // lower-priority command requests.
    //
    // Blocked commands are not queued.
    //
    // All commands are disabled until input_ready.
    // =====================================================

    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            cmd_config <= 1'b0;

            cmd_count <= 1'b0;

            cmd_reset <= 1'b0;

        end

        else
        begin

            // Default command pulse state

            cmd_config <= 1'b0;

            cmd_count <= 1'b0;

            cmd_reset <= 1'b0;


            if (input_ready)
            begin

                // -----------------------------------------
                // Priority 1 : Logical RESET
                // -----------------------------------------

                if (reset_request)
                begin

                    cmd_reset <= 1'b1;

                end


                // -----------------------------------------
                // Block lower-priority commands
                // while RESET button is held.
                // -----------------------------------------

                else if (reset_button_level)
                begin

                    cmd_config <= 1'b0;

                    cmd_count <= 1'b0;

                end


                // -----------------------------------------
                // Priority 2 : CONFIG
                // -----------------------------------------

                else if (config_request)
                begin

                    cmd_config <= 1'b1;

                end


                // -----------------------------------------
                // Block COUNT while CONFIG is held.
                // -----------------------------------------

                else if (config_button_level)
                begin

                    cmd_count <= 1'b0;

                end


                // -----------------------------------------
                // Priority 3 : COUNT
                // -----------------------------------------

                else if (count_request)
                begin

                    cmd_count <= 1'b1;

                end

            end

        end

    end


endmodule


// =========================================================
// End of File
// FACT_INPUT_CTRL.v
// Version : V1.0
// =========================================================
