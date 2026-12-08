`timescale 1ns / 1ps

// =========================================================
// Project     : F.A.C.T.
// Module ID   : A-05
// File Name   : FACT_UART_RX_TEST_TOP.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer A
// FPGA Board  : HBE-Combo III
// Tool        : Quartus II 13.0.1 SP1
// Language    : Verilog HDL-2001
// Status      : DRAFT
//
// Verification Target
// ---------------------------------------------------------
// FACT_UART_RX.v V1.0
//
// Function
// ---------------------------------------------------------
// 1. Hardware RESET Synchronization
// 2. Button Input Synchronization
// 3. BUS Switch Synchronization
// 4. Button Debounce
// 5. Button Rising Edge Detection
// 6. Internal UART Test Frame Generation
// 7. Normal UART Frame Transmission
// 8. Framing Error Frame Transmission
// 9. FACT_UART_RX Internal Loopback
// 10. Automatic Data Comparison
// 11. Verification Timeout Detection
// 12. Verification Result Latch
// 13. DATA / STATUS LED Display
//
// Hardware Assignment
// ---------------------------------------------------------
// BUS SW1~8 : UART TX Data
// Button 1  : Normal UART Frame
// Button 2  : Framing Error Frame
// Button 3  : Clear Display Results
// Button 4  : DATA / STATUS Mode
//
// UART Configuration
// ---------------------------------------------------------
// System Clock : 50 MHz
// Baud Rate    : 115200 bps
// UART Format  : 8N1
// Bit Order    : LSB First
// =========================================================


module FACT_UART_RX_TEST_TOP
#(
    parameter integer CLK_FREQ_HZ = 50000000,
    parameter integer BAUD_RATE   = 115200,
    parameter integer DEBOUNCE_MS = 20,

    parameter KEY_ACTIVE_LOW = 1'b0,
    parameter SW_ACTIVE_LOW  = 1'b0,
    parameter LED_ACTIVE_LOW = 1'b0
)
(
    // =====================================================
    // 1. HARDWARE INPUT PORTS
    // =====================================================

    input wire CLK,
    input wire RESETN,

    input wire [7:0] BUS_SW,

    input wire KEY_SEND,
    input wire KEY_ERROR,
    input wire KEY_CLEAR,
    input wire KEY_MODE,


    // =====================================================
    // 2. HARDWARE OUTPUT PORTS
    // =====================================================

    output wire [7:0] LED

);


    // =====================================================
    // 3. UART TIMING PARAMETERS
    // =====================================================

    localparam integer CLKS_PER_BIT_RAW =
        (CLK_FREQ_HZ + (BAUD_RATE / 2)) / BAUD_RATE;

    localparam integer CLKS_PER_BIT =
        (CLKS_PER_BIT_RAW < 1) ?
        1 : CLKS_PER_BIT_RAW;


    // -----------------------------------------------------
    // Button Debounce Timing
    // -----------------------------------------------------

    localparam integer DEBOUNCE_RAW =
        (CLK_FREQ_HZ / 1000) * DEBOUNCE_MS;

    localparam integer DEBOUNCE_COUNT_MAX =
        (DEBOUNCE_RAW < 1) ?
        1 : DEBOUNCE_RAW;


    // -----------------------------------------------------
    // Verification Timeout
    //
    // Maximum test duration : 20 UART bit periods
    // -----------------------------------------------------

    localparam integer TEST_TIMEOUT_CLKS =
        CLKS_PER_BIT * 20;


    // =====================================================
    // 4. INTERNAL UART TX FSM STATES
    // =====================================================

    localparam [2:0] TX_IDLE  = 3'd0;
    localparam [2:0] TX_START = 3'd1;
    localparam [2:0] TX_DATA  = 3'd2;
    localparam [2:0] TX_STOP  = 3'd3;
    localparam [2:0] TX_GAP   = 3'd4;


    // =====================================================
    // 5. RESET SYNCHRONIZER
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
    // 6. BUTTON INPUT POLARITY
    // =====================================================

    wire [3:0] key_raw;

    assign key_raw[0] =
        KEY_ACTIVE_LOW ? ~KEY_SEND : KEY_SEND;

    assign key_raw[1] =
        KEY_ACTIVE_LOW ? ~KEY_ERROR : KEY_ERROR;

    assign key_raw[2] =
        KEY_ACTIVE_LOW ? ~KEY_CLEAR : KEY_CLEAR;

    assign key_raw[3] =
        KEY_ACTIVE_LOW ? ~KEY_MODE : KEY_MODE;


    // =====================================================
    // 7. BUS SWITCH INPUT POLARITY
    // =====================================================

    wire [7:0] sw_raw;

    assign sw_raw =
        SW_ACTIVE_LOW ? ~BUS_SW : BUS_SW;


    // =====================================================
    // 8. INPUT SYNCHRONIZER
    // =====================================================

    reg [3:0] key_sync1;
    reg [3:0] key_sync2;

    reg [7:0] sw_sync1;
    reg [7:0] sw_sync2;


    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            key_sync1 <= 4'b0000;
            key_sync2 <= 4'b0000;

            sw_sync1 <= 8'h00;
            sw_sync2 <= 8'h00;

        end

        else
        begin

            key_sync1 <= key_raw;
            key_sync2 <= key_sync1;

            sw_sync1 <= sw_raw;
            sw_sync2 <= sw_sync1;

        end

    end


    // =====================================================
    // 9. BUTTON DEBOUNCE
    // =====================================================

    reg [3:0] key_stable;

    reg [31:0] debounce_count [0:3];

    integer i;


    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            key_stable <= 4'b0000;

            for (i = 0; i < 4; i = i + 1)
            begin

                debounce_count[i] <= 32'd0;

            end

        end

        else
        begin

            for (i = 0; i < 4; i = i + 1)
            begin

                if (key_sync2[i] == key_stable[i])
                begin

                    debounce_count[i] <= 32'd0;

                end

                else
                begin

                    if (
                        debounce_count[i] >=
                        DEBOUNCE_COUNT_MAX - 1
                    )
                    begin

                        key_stable[i] <= key_sync2[i];

                        debounce_count[i] <= 32'd0;

                    end

                    else
                    begin

                        debounce_count[i] <=
                            debounce_count[i] + 1'b1;

                    end

                end

            end

        end

    end


    // =====================================================
    // 10. BUTTON RISING EDGE DETECTION
    // =====================================================

    reg [3:0] key_stable_d;

    wire [3:0] key_pulse;


    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            key_stable_d <= 4'b0000;

        end

        else
        begin

            key_stable_d <= key_stable;

        end

    end


    assign key_pulse =
        key_stable & ~key_stable_d;


    // =====================================================
    // 11. BUTTON COMMAND SIGNALS
    // =====================================================

    wire send_pulse;
    wire error_pulse;
    wire clear_pulse;
    wire mode_pulse;

    assign send_pulse  = key_pulse[0];
    assign error_pulse = key_pulse[1];
    assign clear_pulse = key_pulse[2];
    assign mode_pulse  = key_pulse[3];


    // =====================================================
    // 12. INTERNAL UART TX REGISTERS
    // =====================================================

    reg [2:0] tx_state;

    reg [31:0] tx_baud_count;

    reg [2:0] tx_bit_index;

    reg [7:0] tx_data_reg;

    reg tx_error_frame;

    reg uart_tx_internal;

    reg tx_busy;


    // =====================================================
    // 13. FACT_UART_RX OUTPUT SIGNALS
    // =====================================================

    wire [7:0] rx_data;

    wire rx_valid;
    wire rx_busy;
    wire rx_error;


    // =====================================================
    // 14. VERIFICATION RESULT REGISTERS
    // =====================================================

    reg [7:0] rx_data_latch;

    reg [7:0] expected_data;

    reg [7:0] previous_rx_data;

    reg valid_latch;
    reg error_latch;

    reg pass_latch;
    reg fail_latch;

    reg error_test_latch;

    reg test_pending;

    reg test_error_expected;

    reg [31:0] test_timeout_count;


    // =====================================================
    // 15. TEST START CONDITION
    // =====================================================
    //
    // New transmission is allowed only when:
    //
    // 1. TX is idle.
    // 2. RX is not busy.
    // 3. No previous test is pending.
    // 4. Clear command is inactive.
    //
    // Error test has priority over normal test.
    // =====================================================

    wire test_start;

    assign test_start =
        resetn_sync &&
        (tx_state == TX_IDLE) &&
        !tx_busy &&
        !rx_busy &&
        !test_pending &&
        !clear_pulse &&
        (send_pulse || error_pulse);


    // =====================================================
    // 16. INTERNAL UART TEST FRAME GENERATOR
    // =====================================================
    //
    // Normal UART Frame
    //
    // START = 0
    // DATA  = 8 bits, LSB First
    // STOP  = 1
    //
    // Error UART Frame
    //
    // START = 0
    // DATA  = 8 bits, LSB First
    // STOP  = 0
    //
    // TX_GAP provides one additional idle bit period.
    // =====================================================

    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            tx_state <= TX_IDLE;

            tx_baud_count <= 32'd0;

            tx_bit_index <= 3'd0;

            tx_data_reg <= 8'h00;

            tx_error_frame <= 1'b0;

            uart_tx_internal <= 1'b1;

            tx_busy <= 1'b0;

        end

        else
        begin

            case (tx_state)


                // =========================================
                // TX_IDLE
                // =========================================

                TX_IDLE:
                begin

                    uart_tx_internal <= 1'b1;

                    tx_busy <= 1'b0;

                    tx_baud_count <= 32'd0;

                    tx_bit_index <= 3'd0;


                    if (test_start)
                    begin

                        tx_data_reg <= sw_sync2;

                        tx_error_frame <= error_pulse;

                        uart_tx_internal <= 1'b0;

                        tx_busy <= 1'b1;

                        tx_state <= TX_START;

                    end

                end


                // =========================================
                // TX_START
                // =========================================

                TX_START:
                begin

                    tx_busy <= 1'b1;

                    uart_tx_internal <= 1'b0;


                    if (
                        tx_baud_count >=
                        CLKS_PER_BIT - 1
                    )
                    begin

                        tx_baud_count <= 32'd0;

                        tx_bit_index <= 3'd0;

                        uart_tx_internal <=
                            tx_data_reg[0];

                        tx_state <= TX_DATA;

                    end

                    else
                    begin

                        tx_baud_count <=
                            tx_baud_count + 1'b1;

                    end

                end


                // =========================================
                // TX_DATA
                // =========================================

                TX_DATA:
                begin

                    tx_busy <= 1'b1;


                    if (
                        tx_baud_count >=
                        CLKS_PER_BIT - 1
                    )
                    begin

                        tx_baud_count <= 32'd0;


                        if (tx_bit_index == 3'd7)
                        begin

                            // Normal STOP = HIGH
                            // Error STOP  = LOW

                            uart_tx_internal <=
                                tx_error_frame ?
                                1'b0 : 1'b1;

                            tx_state <= TX_STOP;

                        end

                        else
                        begin

                            tx_bit_index <=
                                tx_bit_index + 1'b1;

                            uart_tx_internal <=
                                tx_data_reg[
                                    tx_bit_index + 1'b1
                                ];

                        end

                    end

                    else
                    begin

                        tx_baud_count <=
                            tx_baud_count + 1'b1;

                    end

                end


                // =========================================
                // TX_STOP
                // =========================================

                TX_STOP:
                begin

                    tx_busy <= 1'b1;


                    if (
                        tx_baud_count >=
                        CLKS_PER_BIT - 1
                    )
                    begin

                        tx_baud_count <= 32'd0;

                        uart_tx_internal <= 1'b1;

                        tx_state <= TX_GAP;

                    end

                    else
                    begin

                        tx_baud_count <=
                            tx_baud_count + 1'b1;

                    end

                end


                // =========================================
                // TX_GAP
                // =========================================
                //
                // Allow receiver recovery after an
                // invalid STOP bit.
                // =========================================

                TX_GAP:
                begin

                    uart_tx_internal <= 1'b1;

                    tx_busy <= 1'b1;


                    if (
                        tx_baud_count >=
                        CLKS_PER_BIT - 1
                    )
                    begin

                        tx_baud_count <= 32'd0;

                        tx_busy <= 1'b0;

                        tx_state <= TX_IDLE;

                    end

                    else
                    begin

                        tx_baud_count <=
                            tx_baud_count + 1'b1;

                    end

                end


                // =========================================
                // INVALID TX STATE RECOVERY
                // =========================================

                default:
                begin

                    tx_state <= TX_IDLE;

                    tx_baud_count <= 32'd0;

                    tx_bit_index <= 3'd0;

                    uart_tx_internal <= 1'b1;

                    tx_busy <= 1'b0;

                end

            endcase

        end

    end


    // =====================================================
    // 17. FACT_UART_RX DUT INSTANTIATION
    // =====================================================
    //
    // Internal UART Loopback
    //
    // uart_tx_internal --> FACT_UART_RX.UART_RX
    // =====================================================

    FACT_UART_RX
    #(
        .CLK_FREQ_HZ (CLK_FREQ_HZ),
        .BAUD_RATE   (BAUD_RATE)
    )
    u_fact_uart_rx
    (
        .CLK      (CLK),
        .RESETN   (resetn_sync),

        .UART_RX  (uart_tx_internal),

        .rx_data  (rx_data),
        .rx_valid (rx_valid),
        .rx_busy  (rx_busy),
        .rx_error (rx_error)
    );


    // =====================================================
    // 18. AUTOMATIC VERIFICATION CONTROLLER
    // =====================================================
    //
    // Normal Frame PASS:
    //
    // rx_valid = 1
    // rx_error = 0
    // rx_data  = expected_data
    //
    // Error Frame PASS:
    //
    // rx_error = 1
    // rx_valid = 0
    // rx_data remains unchanged
    //
    // Timeout:
    //
    // No valid/error event within TEST_TIMEOUT_CLKS
    // =====================================================

    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            rx_data_latch <= 8'h00;

            expected_data <= 8'h00;

            previous_rx_data <= 8'h00;

            valid_latch <= 1'b0;

            error_latch <= 1'b0;

            pass_latch <= 1'b0;

            fail_latch <= 1'b0;

            error_test_latch <= 1'b0;

            test_pending <= 1'b0;

            test_error_expected <= 1'b0;

            test_timeout_count <= 32'd0;

        end

        else
        begin

            // =============================================
            // CLEAR VERIFICATION DISPLAY
            // =============================================
            //
            // Clear is accepted only when no transmission
            // or verification is in progress.
            //
            // FACT_UART_RX internal data is not reset.
            // =============================================

            if (
                clear_pulse &&
                !test_pending &&
                !tx_busy &&
                !rx_busy
            )
            begin

                rx_data_latch <= 8'h00;

                expected_data <= 8'h00;

                previous_rx_data <= 8'h00;

                valid_latch <= 1'b0;

                error_latch <= 1'b0;

                pass_latch <= 1'b0;

                fail_latch <= 1'b0;

                error_test_latch <= 1'b0;

                test_error_expected <= 1'b0;

                test_timeout_count <= 32'd0;

            end

            else
            begin

                // =========================================
                // NORMAL RX EVENT LATCH
                // =========================================

                if (rx_valid)
                begin

                    rx_data_latch <= rx_data;

                    valid_latch <= 1'b1;

                end


                // =========================================
                // FRAMING ERROR EVENT LATCH
                // =========================================

                if (rx_error)
                begin

                    error_latch <= 1'b1;

                end


                // =========================================
                // START NEW VERIFICATION
                // =========================================

                if (test_start)
                begin

                    expected_data <= sw_sync2;

                    previous_rx_data <= rx_data;

                    test_pending <= 1'b1;

                    test_error_expected <= error_pulse;

                    error_test_latch <= error_pulse;

                    test_timeout_count <= 32'd0;

                    pass_latch <= 1'b0;

                    fail_latch <= 1'b0;

                end


                // =========================================
                // VERIFICATION IN PROGRESS
                // =========================================

                else if (test_pending)
                begin

                    // -------------------------------------
                    // Invalid simultaneous events
                    // -------------------------------------

                    if (rx_valid && rx_error)
                    begin

                        pass_latch <= 1'b0;

                        fail_latch <= 1'b1;

                        test_pending <= 1'b0;

                        test_timeout_count <= 32'd0;

                    end


                    // -------------------------------------
                    // Valid receive event
                    // -------------------------------------

                    else if (rx_valid)
                    begin

                        if (
                            !test_error_expected &&
                            (rx_data == expected_data)
                        )
                        begin

                            pass_latch <= 1'b1;

                            fail_latch <= 1'b0;

                        end

                        else
                        begin

                            pass_latch <= 1'b0;

                            fail_latch <= 1'b1;

                        end


                        test_pending <= 1'b0;

                        test_timeout_count <= 32'd0;

                    end


                    // -------------------------------------
                    // Framing error event
                    // -------------------------------------

                    else if (rx_error)
                    begin

                        if (
                            test_error_expected &&
                            (rx_data == previous_rx_data)
                        )
                        begin

                            pass_latch <= 1'b1;

                            fail_latch <= 1'b0;

                        end

                        else
                        begin

                            pass_latch <= 1'b0;

                            fail_latch <= 1'b1;

                        end


                        test_pending <= 1'b0;

                        test_timeout_count <= 32'd0;

                    end


                    // -------------------------------------
                    // Verification timeout
                    // -------------------------------------

                    else if (
                        test_timeout_count >=
                        TEST_TIMEOUT_CLKS - 1
                    )
                    begin

                        pass_latch <= 1'b0;

                        fail_latch <= 1'b1;

                        test_pending <= 1'b0;

                        test_timeout_count <= 32'd0;

                    end


                    // -------------------------------------
                    // Timeout counter increment
                    // -------------------------------------

                    else
                    begin

                        test_timeout_count <=
                            test_timeout_count + 1'b1;

                    end

                end


                // =========================================
                // UNEXPECTED RX EVENT OUTSIDE A TEST
                // =========================================

                else if (rx_valid || rx_error)
                begin

                    pass_latch <= 1'b0;

                    fail_latch <= 1'b1;

                end

            end

        end

    end


    // =====================================================
    // 19. LED DISPLAY MODE CONTROLLER
    // =====================================================
    //
    // MODE 0 : DATA DISPLAY
    // MODE 1 : STATUS DISPLAY
    //
    // Button 4 toggles the display mode.
    // =====================================================

    reg display_mode;


    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            display_mode <= 1'b0;

        end

        else
        begin

            if (mode_pulse)
            begin

                display_mode <= ~display_mode;

            end

        end

    end


    // =====================================================
    // 20. LED STATUS DISPLAY
    // =====================================================

    wire [7:0] led_status;


    assign led_status[0] = valid_latch;

    assign led_status[1] = error_latch;

    assign led_status[2] = pass_latch;

    assign led_status[3] = fail_latch;

    assign led_status[4] = tx_busy;

    assign led_status[5] = rx_busy;

    assign led_status[6] = error_test_latch;

    assign led_status[7] = display_mode;


    // =====================================================
    // 21. LED DISPLAY MULTIPLEXER
    // =====================================================

    wire [7:0] led_data;


    assign led_data =
        display_mode ?
        led_status :
        rx_data_latch;


    // =====================================================
    // 22. LED OUTPUT POLARITY
    // =====================================================

    assign LED =
        LED_ACTIVE_LOW ?
        ~led_data :
        led_data;


endmodule


// =========================================================
// END OF FILE
// =========================================================
