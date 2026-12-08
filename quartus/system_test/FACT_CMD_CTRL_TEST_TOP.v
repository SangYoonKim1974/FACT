// =========================================================
// Project     : F.A.C.T.
// Module ID   : A-04
// File Name   : FACT_CMD_CTRL_TEST_TOP.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer A
// FPGA Board  : HBE-Combo III
// Tool        : Quartus II 13.0.1 SP1
// Language    : Verilog HDL-2001
// Status      : DRAFT
//
// Description
// ---------------------------------------------------------
// 1. Hardware Reset Synchronization
// 2. Switch Input Synchronization
// 3. Button Input Synchronization
// 4. Button Debounce
// 5. One Clock Button Pulse Generation
// 6. Local Command Generation
// 7. Virtual Remote Command Generation
// 8. Invalid Command Verification
// 9. Command Priority Verification
// 10. Command Conflict Verification
// 11. Configuration Data Verification
// 12. Command Result Register
// 13. LED Display Mode Selection
//
// Button Assignment
// ---------------------------------------------------------
// Button1 : Local Command Execute
// Button2 : Remote Command Execute
// Button3 : Display Clear
//
// BUS Switch Assignment
// ---------------------------------------------------------
// BUS SW1~3 : Command Code
// BUS SW4~7 : Target Value / Special Test Selection
// BUS SW8   : LED Display Mode
//
// Display Mode 0
// ---------------------------------------------------------
// LED1 : START
// LED2 : STOP
// LED3 : RESET
// LED4 : PRODUCT
// LED5 : ERROR
// LED6 : CONFIG
// LED7 : VALID
// LED8 : INVALID
//
// Display Mode 1
// ---------------------------------------------------------
// LED1 : TARGET[0]
// LED2 : TARGET[1]
// LED3 : TARGET[2]
// LED4 : TARGET[3]
// LED5 : MOTOR DIR REQUEST
// LED6 : DIR UPDATE ENABLE
// LED7 : COMMAND SOURCE
// LED8 : COMMAND CONFLICT
// =========================================================


module FACT_CMD_CTRL_TEST_TOP
#(

    // =====================================================
    // 1. SYSTEM PARAMETERS
    // =====================================================

    parameter CLK_FREQ_HZ    = 50000000,
    parameter DEBOUNCE_MS    = 20,

    parameter KEY_ACTIVE_LOW = 1'b0,
    parameter SW_ACTIVE_LOW  = 1'b0,
    parameter LED_ACTIVE_LOW = 1'b0

)
(

    // =====================================================
    // 2. SYSTEM INPUT
    // =====================================================

    input  wire       CLK,
    input  wire       RESETN,


    // =====================================================
    // 3. BOARD INPUT
    // =====================================================

    input  wire [7:0] BUS_SW,

    input  wire       KEY_LOCAL,
    input  wire       KEY_REMOTE,
    input  wire       KEY_CLEAR,


    // =====================================================
    // 4. BOARD OUTPUT
    // =====================================================

    output wire [7:0] LED

);


    // =====================================================
    // 5. COMMAND CODE DEFINITION
    // =====================================================

    localparam [7:0] CMD_NONE    = 8'h00;
    localparam [7:0] CMD_START   = 8'h01;
    localparam [7:0] CMD_STOP    = 8'h02;
    localparam [7:0] CMD_RESET   = 8'h03;
    localparam [7:0] CMD_PRODUCT = 8'h04;
    localparam [7:0] CMD_ERROR   = 8'h05;
    localparam [7:0] CMD_CONFIG  = 8'h06;

    localparam [7:0] CMD_INVALID = 8'hFF;

    localparam [2:0] TEST_SPECIAL = 3'b111;


    // =====================================================
    // 6. DEBOUNCE PARAMETER
    // =====================================================
    //
    // 50 MHz x 20 ms = 1,000,000 clocks
    //
    // Minimum debounce cycle is one clock.
    // =====================================================

    localparam DEBOUNCE_RAW =
        (CLK_FREQ_HZ / 1000) * DEBOUNCE_MS;

    localparam DEBOUNCE_CYCLES =
        (DEBOUNCE_RAW < 1) ? 1 : DEBOUNCE_RAW;


    // =====================================================
    // 7. HARDWARE RESET SYNCHRONIZER
    // =====================================================

    reg [1:0] reset_sync;

    wire resetn_sync;


    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            reset_sync <= 2'b00;

        end

        else
        begin

            reset_sync <= {

                reset_sync[0],
                1'b1

            };

        end

    end


    assign resetn_sync = reset_sync[1];


    // =====================================================
    // 8. RAW BOARD INPUT POLARITY
    // =====================================================

    wire [2:0] key_raw;
    wire [7:0] sw_raw;


    assign key_raw[0] =
        KEY_ACTIVE_LOW ? ~KEY_LOCAL : KEY_LOCAL;

    assign key_raw[1] =
        KEY_ACTIVE_LOW ? ~KEY_REMOTE : KEY_REMOTE;

    assign key_raw[2] =
        KEY_ACTIVE_LOW ? ~KEY_CLEAR : KEY_CLEAR;


    assign sw_raw =
        SW_ACTIVE_LOW ? ~BUS_SW : BUS_SW;


    // =====================================================
    // 9. BUTTON INPUT SYNCHRONIZER
    // =====================================================

    reg [2:0] key_sync1;
    reg [2:0] key_sync2;


    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            key_sync1 <= 3'b000;
            key_sync2 <= 3'b000;

        end

        else
        begin

            key_sync1 <= key_raw;
            key_sync2 <= key_sync1;

        end

    end


    // =====================================================
    // 10. SWITCH INPUT SYNCHRONIZER
    // =====================================================

    reg [7:0] sw_sync1;
    reg [7:0] sw_sync2;


    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            sw_sync1 <= 8'h00;
            sw_sync2 <= 8'h00;

        end

        else
        begin

            sw_sync1 <= sw_raw;
            sw_sync2 <= sw_sync1;

        end

    end


    // =====================================================
    // 11. BUTTON DEBOUNCE
    // =====================================================

    reg [2:0] key_stable;

    reg [31:0] debounce_count [0:2];

    integer i;


    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            key_stable <= 3'b000;

            for (i = 0; i < 3; i = i + 1)
            begin

                debounce_count[i] <= 32'd0;

            end

        end

        else
        begin

            for (i = 0; i < 3; i = i + 1)
            begin

                // -----------------------------------------
                // Input matches the current stable state.
                // -----------------------------------------

                if (key_sync2[i] == key_stable[i])
                begin

                    debounce_count[i] <= 32'd0;

                end


                // -----------------------------------------
                // New input state is stable long enough.
                // -----------------------------------------

                else if (

                    debounce_count[i] >=
                    (DEBOUNCE_CYCLES - 1)

                )
                begin

                    key_stable[i] <= key_sync2[i];

                    debounce_count[i] <= 32'd0;

                end


                // -----------------------------------------
                // Continue debounce counting.
                // -----------------------------------------

                else
                begin

                    debounce_count[i] <=
                        debounce_count[i] + 32'd1;

                end

            end

        end

    end


    // =====================================================
    // 12. BUTTON RISING EDGE DETECTION
    // =====================================================

    reg [2:0] key_stable_d;

    wire [2:0] key_pulse;


    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            key_stable_d <= 3'b000;

        end

        else
        begin

            key_stable_d <= key_stable;

        end

    end


    assign key_pulse =
        key_stable & ~key_stable_d;


    // =====================================================
    // 13. BUTTON EVENT DEFINITION
    // =====================================================

    wire local_pulse;
    wire remote_pulse;
    wire clear_pulse;


    assign local_pulse  = key_pulse[0];
    assign remote_pulse = key_pulse[1];
    assign clear_pulse  = key_pulse[2];


    // =====================================================
    // 14. SWITCH DATA DECODING
    // =====================================================

    wire [2:0] command_select;

    wire [3:0] target_select;

    wire display_mode;


    assign command_select = sw_sync2[2:0];

    assign target_select = sw_sync2[6:3];

    assign display_mode = sw_sync2[7];


    // =====================================================
    // 15. LOCAL COMMAND GENERATION
    // =====================================================

    reg local_start;
    reg local_stop;
    reg local_reset;
    reg local_product;
    reg local_error;
    reg local_config;


    always @(*)
    begin

        local_start   = 1'b0;
        local_stop    = 1'b0;
        local_reset   = 1'b0;
        local_product = 1'b0;
        local_error   = 1'b0;
        local_config  = 1'b0;


        if (local_pulse)
        begin

            case (command_select)

                // -----------------------------------------
                // NONE
                // -----------------------------------------

                3'b000:
                begin

                    // No command.

                end


                // -----------------------------------------
                // START
                // -----------------------------------------

                3'b001:
                begin

                    local_start = 1'b1;

                end


                // -----------------------------------------
                // STOP
                // -----------------------------------------

                3'b010:
                begin

                    local_stop = 1'b1;

                end


                // -----------------------------------------
                // RESET
                // -----------------------------------------

                3'b011:
                begin

                    local_reset = 1'b1;

                end


                // -----------------------------------------
                // PRODUCT
                // -----------------------------------------

                3'b100:
                begin

                    local_product = 1'b1;

                end


                // -----------------------------------------
                // ERROR
                // -----------------------------------------

                3'b101:
                begin

                    local_error = 1'b1;

                end


                // -----------------------------------------
                // CONFIG
                // -----------------------------------------

                3'b110:
                begin

                    local_config = 1'b1;

                end


                // -----------------------------------------
                // SPECIAL PRIORITY TEST
                // -----------------------------------------

                TEST_SPECIAL:
                begin

                    case (target_select)

                        // START + STOP

                        4'd1:
                        begin

                            local_start = 1'b1;
                            local_stop  = 1'b1;

                        end


                        // STOP + ERROR

                        4'd2:
                        begin

                            local_stop  = 1'b1;
                            local_error = 1'b1;

                        end


                        // ERROR + RESET

                        4'd3:
                        begin

                            local_error = 1'b1;
                            local_reset = 1'b1;

                        end


                        // START + CONFIG

                        4'd4:
                        begin

                            local_start  = 1'b1;
                            local_config = 1'b1;

                        end


                        // CONFIG + PRODUCT

                        4'd5:
                        begin

                            local_config  = 1'b1;
                            local_product = 1'b1;

                        end


                        // All Local Commands

                        default:
                        begin

                            local_start   = 1'b1;
                            local_stop    = 1'b1;
                            local_reset   = 1'b1;
                            local_product = 1'b1;
                            local_error   = 1'b1;
                            local_config  = 1'b1;

                        end

                    endcase

                end


                default:
                begin

                    // No command.

                end

            endcase

        end

    end


    // =====================================================
    // 16. LOCAL CONFIGURATION DATA
    // =====================================================
    //
    // Local CONFIG:
    // Target           = BUS SW4~7
    // Motor Direction  = 1
    // Direction Update = 1
    //
    // Fixed direction values are used for board testing.
    // =====================================================

    wire [3:0] local_target;

    wire local_motor_dir;
    wire local_dir_update_en;


    assign local_target = target_select;

    assign local_motor_dir = 1'b1;

    assign local_dir_update_en = 1'b1;


    // =====================================================
    // 17. VIRTUAL REMOTE COMMAND GENERATION
    // =====================================================
    //
    // Button2 generates a virtual UART command event.
    //
    // Command Select 0~6:
    //     Remote Command = 0x00~0x06
    //
    // Command Select 7:
    //     Remote Command = 0xFF (Invalid)
    // =====================================================

    wire remote_valid;

    wire [7:0] remote_cmd;


    assign remote_valid = remote_pulse;


    assign remote_cmd =

        (command_select == TEST_SPECIAL) ?

        CMD_INVALID :

        {5'b00000, command_select};


    // =====================================================
    // 18. REMOTE CONFIGURATION DATA
    // =====================================================
    //
    // Remote CONFIG:
    // Target           = BUS SW4~7
    // Motor Direction  = 0
    // Direction Update = 0
    //
    // Local and Remote use different direction values
    // to verify configuration source selection.
    // =====================================================

    wire [3:0] remote_target;

    wire remote_motor_dir;
    wire remote_dir_update_en;


    assign remote_target = target_select;

    assign remote_motor_dir = 1'b0;

    assign remote_dir_update_en = 1'b0;


    // =====================================================
    // 19. FACT_CMD_CTRL OUTPUT SIGNALS
    // =====================================================

    wire cmd_start;
    wire cmd_stop;
    wire cmd_reset;
    wire cmd_product;
    wire cmd_error;
    wire cmd_config;


    wire [3:0] target_value;

    wire motor_dir_req;
    wire dir_update_en;


    wire cmd_valid;
    wire cmd_invalid;
    wire cmd_conflict;
    wire cmd_source;

    wire [7:0] cmd_code;


    // =====================================================
    // 20. FACT_CMD_CTRL INSTANTIATION
    // =====================================================

    FACT_CMD_CTRL
    #(

        .CMD_NONE    (CMD_NONE),
        .CMD_START   (CMD_START),
        .CMD_STOP    (CMD_STOP),
        .CMD_RESET   (CMD_RESET),
        .CMD_PRODUCT (CMD_PRODUCT),
        .CMD_ERROR   (CMD_ERROR),
        .CMD_CONFIG  (CMD_CONFIG)

    )
    u_fact_cmd_ctrl
    (

        // ---------------------------------------------
        // Clock and Reset
        // ---------------------------------------------

        .CLK                  (CLK),
        .RESETN               (resetn_sync),


        // ---------------------------------------------
        // Local Command Input
        // ---------------------------------------------

        .local_start          (local_start),
        .local_stop           (local_stop),
        .local_reset          (local_reset),
        .local_product        (local_product),
        .local_error          (local_error),
        .local_config         (local_config),

        .local_target         (local_target),
        .local_motor_dir      (local_motor_dir),
        .local_dir_update_en  (local_dir_update_en),


        // ---------------------------------------------
        // Remote Command Input
        // ---------------------------------------------

        .remote_valid         (remote_valid),
        .remote_cmd           (remote_cmd),

        .remote_target        (remote_target),
        .remote_motor_dir     (remote_motor_dir),
        .remote_dir_update_en (remote_dir_update_en),


        // ---------------------------------------------
        // FSM Command Output
        // ---------------------------------------------

        .cmd_start            (cmd_start),
        .cmd_stop             (cmd_stop),
        .cmd_reset            (cmd_reset),
        .cmd_product          (cmd_product),
        .cmd_error            (cmd_error),


        // ---------------------------------------------
        // Configuration Output
        // ---------------------------------------------

        .cmd_config           (cmd_config),

        .target_value         (target_value),
        .motor_dir_req        (motor_dir_req),
        .dir_update_en        (dir_update_en),


        // ---------------------------------------------
        // Command Monitoring Output
        // ---------------------------------------------

        .cmd_valid            (cmd_valid),
        .cmd_invalid          (cmd_invalid),
        .cmd_conflict         (cmd_conflict),
        .cmd_source           (cmd_source),
        .cmd_code             (cmd_code)

    );


    // =====================================================
    // 21. COMMAND RESULT CAPTURE SIGNAL
    // =====================================================
    //
    // A result is captured when a valid or invalid
    // command is detected.
    // =====================================================

    wire result_capture;


    assign result_capture =

        cmd_valid   |
        cmd_invalid |
        cmd_conflict;


    // =====================================================
    // 22. TEST RESULT REGISTER
    // =====================================================
    //
    // FACT_CMD_CTRL outputs are one-clock pulses.
    //
    // The result register stores the latest command
    // result so that it can be observed using LEDs.
    //
    // The previous result is replaced, not accumulated.
    // =====================================================

    reg result_start;
    reg result_stop;
    reg result_reset;
    reg result_product;
    reg result_error;
    reg result_config;

    reg result_valid;
    reg result_invalid;
    reg result_conflict;
    reg result_source;

    reg [7:0] result_code;

    reg [3:0] result_target;

    reg result_motor_dir;
    reg result_dir_update_en;


    always @(posedge CLK or negedge resetn_sync)
    begin

        // ---------------------------------------------
        // 22.1. Hardware RESET
        // ---------------------------------------------

        if (!resetn_sync)
        begin

            result_start   <= 1'b0;
            result_stop    <= 1'b0;
            result_reset   <= 1'b0;
            result_product <= 1'b0;
            result_error   <= 1'b0;
            result_config  <= 1'b0;

            result_valid    <= 1'b0;
            result_invalid  <= 1'b0;
            result_conflict <= 1'b0;
            result_source   <= 1'b0;

            result_code <= CMD_NONE;

            result_target <= 4'd0;

            result_motor_dir     <= 1'b0;
            result_dir_update_en <= 1'b0;

        end


        // ---------------------------------------------
        // 22.2. Display Clear
        // ---------------------------------------------

        else if (clear_pulse)
        begin

            result_start   <= 1'b0;
            result_stop    <= 1'b0;
            result_reset   <= 1'b0;
            result_product <= 1'b0;
            result_error   <= 1'b0;
            result_config  <= 1'b0;

            result_valid    <= 1'b0;
            result_invalid  <= 1'b0;
            result_conflict <= 1'b0;
            result_source   <= 1'b0;

            result_code <= CMD_NONE;

            result_target <= 4'd0;

            result_motor_dir     <= 1'b0;
            result_dir_update_en <= 1'b0;

        end


        // ---------------------------------------------
        // 22.3. Capture Latest Command Result
        // ---------------------------------------------

        else if (result_capture)
        begin

            result_start   <= cmd_start;
            result_stop    <= cmd_stop;
            result_reset   <= cmd_reset;
            result_product <= cmd_product;
            result_error   <= cmd_error;
            result_config  <= cmd_config;

            result_valid    <= cmd_valid;
            result_invalid  <= cmd_invalid;
            result_conflict <= cmd_conflict;
            result_source   <= cmd_source;

            result_code <= cmd_code;

            result_target <= target_value;

            result_motor_dir <= motor_dir_req;

            result_dir_update_en <= dir_update_en;

        end

    end


    // =====================================================
    // 23. LED DISPLAY MODE 0
    // =====================================================
    //
    // Command Result Display
    // =====================================================

    wire [7:0] led_command;


    assign led_command[0] = result_start;
    assign led_command[1] = result_stop;
    assign led_command[2] = result_reset;
    assign led_command[3] = result_product;
    assign led_command[4] = result_error;
    assign led_command[5] = result_config;
    assign led_command[6] = result_valid;
    assign led_command[7] = result_invalid;


    // =====================================================
    // 24. LED DISPLAY MODE 1
    // =====================================================
    //
    // Configuration and Status Display
    // =====================================================

    wire [7:0] led_status;


    assign led_status[3:0] = result_target;

    assign led_status[4] = result_motor_dir;

    assign led_status[5] = result_dir_update_en;

    assign led_status[6] = result_source;

    assign led_status[7] = result_conflict;


    // =====================================================
    // 25. LED DISPLAY MULTIPLEXER
    // =====================================================

    wire [7:0] led_data;


    assign led_data =

        display_mode ?

        led_status :

        led_command;


    // =====================================================
    // 26. LED OUTPUT POLARITY
    // =====================================================

    assign LED =

        LED_ACTIVE_LOW ?

        ~led_data :

        led_data;


endmodule


// =========================================================
// END OF FILE
// =========================================================
