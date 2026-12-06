/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_REG_TEST_TOP.v
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer A
 * Board       : HBE-Combo III
 * Tool        : Quartus II 13.0.1 SP1
 * Language    : Verilog HDL-2001
 * Status      : DRAFT
 *
 * Function
 * ---------------------------------------------------------
 * 1. FACT_REG Standalone FPGA Test
 * 2. Hardware Reset
 * 3. Logical Reset
 * 4. Current Count Register Test
 * 5. Target Count Register Test
 * 6. Motor Direction Register Test
 * 7. Input Synchronization
 * 8. Button Debounce
 * 9. Button Rising Edge Detection
 * 10. LED Display Mode Selection
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial FACT_REG FPGA Test Top
 * ========================================================= */

module FACT_REG_TEST_TOP #(

    // =====================================================
    // 1. PARAMETERS
    // =====================================================
    // Temporary simulation/design values.
    // Confirm actual board clock before FPGA programming.

    parameter CLK_FREQ_HZ = 50000000,
    parameter DEBOUNCE_MS = 20,

    // 0 : Active High
    // 1 : Active Low

    parameter KEY_ACTIVE_LOW = 0,
    parameter LED_ACTIVE_LOW = 0

)(

    // =====================================================
    // 2. INPUT PORTS
    // =====================================================

    input         CLK,
    input         RESETN,

    input  [7:0]  BUS_SW,

    input         KEY_COUNT,
    input         KEY_RESET,
    input         KEY_CONFIG,

    // =====================================================
    // 3. OUTPUT PORTS
    // =====================================================

    output [7:0]  LED

);


    // =====================================================
    // 4. LOCAL PARAMETERS
    // =====================================================

    localparam DEBOUNCE_RAW =
        (CLK_FREQ_HZ / 1000) * DEBOUNCE_MS;

    localparam DEBOUNCE_CYCLES =
        (DEBOUNCE_RAW < 1) ? 1 : DEBOUNCE_RAW;


    // =====================================================
    // 5. INTERNAL SIGNALS
    // =====================================================

    wire [3:0] next_count;
    wire [3:0] target_value;

    wire motor_dir_req;
    wire count_update_en;
    wire config_en;
    wire dir_update_en;
    wire cmd_reset;

    wire [3:0] current_count;
    wire [3:0] target_count;
    wire motor_dir;

    wire [2:0] key_raw;

    reg [2:0] key_sync1;
    reg [2:0] key_sync2;

    reg [2:0] key_stable;
    reg [2:0] key_stable_d;

    wire [2:0] key_pulse;

    reg [31:0] debounce_count [0:2];

    reg [7:0] sw_sync1;
    reg [7:0] sw_sync2;

    reg [7:0] led_data;

    reg [1:0] reset_sync;

    wire resetn_sync;

    integer i;


    // =====================================================
    // 6. RESET SYNCHRONIZATION
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin
            reset_sync <= 2'b00;
        end
        else
        begin
            reset_sync <= {reset_sync[0], 1'b1};
        end

    end

    assign resetn_sync = reset_sync[1];


    // =====================================================
    // 7. BUTTON POLARITY NORMALIZATION
    // =====================================================

    assign key_raw[0] =
        KEY_ACTIVE_LOW ? ~KEY_COUNT : KEY_COUNT;

    assign key_raw[1] =
        KEY_ACTIVE_LOW ? ~KEY_RESET : KEY_RESET;

    assign key_raw[2] =
        KEY_ACTIVE_LOW ? ~KEY_CONFIG : KEY_CONFIG;


    // =====================================================
    // 8. BUTTON SYNCHRONIZATION
    // =====================================================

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
    // 9. BUS SWITCH SYNCHRONIZATION
    // =====================================================

    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin
            sw_sync1 <= 8'b00000000;
            sw_sync2 <= 8'b00000000;
        end
        else
        begin
            sw_sync1 <= BUS_SW;
            sw_sync2 <= sw_sync1;
        end

    end


    // =====================================================
    // 10. BUTTON DEBOUNCE
    // =====================================================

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

                if (key_sync2[i] == key_stable[i])
                begin

                    debounce_count[i] <= 32'd0;

                end
                else if (
                    debounce_count[i] >=
                    DEBOUNCE_CYCLES - 1
                )
                begin

                    key_stable[i] <= key_sync2[i];

                    debounce_count[i] <= 32'd0;

                end
                else
                begin

                    debounce_count[i] <=
                        debounce_count[i] + 32'd1;

                end

            end

        end

    end


    // =====================================================
    // 11. BUTTON EDGE DETECTION
    // =====================================================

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
    // 12. FACT_REG INPUT CONTROL
    // =====================================================

    // SW1 ~ SW4 : Input Data

    assign next_count   = sw_sync2[3:0];

    assign target_value = sw_sync2[3:0];


    // SW5 : Motor Direction Request

    assign motor_dir_req = sw_sync2[4];


    // KEY_COUNT : Current Count Update

    assign count_update_en = key_pulse[0];


    // KEY_RESET : Logical Reset

    assign cmd_reset = key_pulse[1];


    // SW6 + KEY_CONFIG : Configuration Update

    assign config_en =
        sw_sync2[5] & key_pulse[2];


    // SW7 : Direction Update Permission

    assign dir_update_en = sw_sync2[6];


    // =====================================================
    // 13. FACT_REG INSTANCE
    // =====================================================

    FACT_REG u_fact_reg (

        .CLK             (CLK),

        .RESETN          (resetn_sync),

        .cmd_reset       (cmd_reset),

        .count_update_en (count_update_en),

        .config_en       (config_en),

        .next_count      (next_count),

        .target_value    (target_value),

        .motor_dir_req   (motor_dir_req),

        .dir_update_en   (dir_update_en),

        .current_count   (current_count),

        .target_count    (target_count),

        .motor_dir       (motor_dir)

    );


    // =====================================================
    // 14. LED DISPLAY MODE
    // =====================================================

    always @(*)
    begin

        led_data = 8'b00000000;

        case (sw_sync2[7])

            // ---------------------------------------------
            // MODE 0 : Count Register Display
            // ---------------------------------------------

            1'b0:
            begin

                led_data[3:0] = current_count;

                led_data[7:4] = target_count;

            end


            // ---------------------------------------------
            // MODE 1 : Direction and Permission Display
            // ---------------------------------------------

            1'b1:
            begin

                led_data[0] = motor_dir;

                led_data[1] = config_en;

                led_data[2] = dir_update_en;

                led_data[7:3] = 5'b00000;

            end


            // ---------------------------------------------
            // DEFAULT
            // ---------------------------------------------

            default:
            begin

                led_data = 8'b00000000;

            end

        endcase

    end


    // =====================================================
    // 15. LED OUTPUT POLARITY
    // =====================================================

    assign LED =
        LED_ACTIVE_LOW ? ~led_data : led_data;


endmodule


/* =========================================================
 * END OF FILE
 * ========================================================= */
