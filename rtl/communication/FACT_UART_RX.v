// =========================================================
// Project     : F.A.C.T.
// Module ID   : A-05
// File Name   : FACT_UART_RX.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer A
// FPGA Board  : HBE-Combo III
// Tool        : Quartus II 13.0.1 SP1
// Simulation  : ModelSim ALTERA 10.1d
// Language    : Verilog HDL-2001
// Status      : DRAFT
//
// Description
// ---------------------------------------------------------
// 1. UART RX Input Synchronization
// 2. UART Start Bit Detection
// 3. Start Bit Center Verification
// 4. Baud Rate Timing Generation
// 5. 8-bit Serial-to-Parallel Conversion
// 6. LSB First Data Reception
// 7. Stop Bit Verification
// 8. Receive Valid Pulse Generation
// 9. Receive Busy Status Generation
// 10. Framing Error Detection
// 11. False Start Rejection
// 12. Framing Error Recovery
// 13. Last Valid Data Retention
// 14. Back-to-Back Frame Reception
//
// UART Configuration
// ---------------------------------------------------------
// System Clock : 50 MHz
// Baud Rate    : 115200 bps (Default)
// Data Bits    : 8
// Parity       : None
// Stop Bits    : 1
// Bit Order    : LSB First
// UART Format  : 8N1
// Idle Level   : HIGH
//
// Output Policy
// ---------------------------------------------------------
// rx_data  : Last successfully received data
// rx_valid : One-clock pulse on successful reception
// rx_busy  : HIGH during frame reception
// rx_error : One-clock pulse on framing error
// =========================================================


module FACT_UART_RX
#(

    // =====================================================
    // 1. SYSTEM PARAMETERS
    // =====================================================

    parameter integer CLK_FREQ_HZ = 50000000,

    parameter integer BAUD_RATE = 115200

)
(

    // =====================================================
    // 2. SYSTEM INPUT
    // =====================================================

    input  wire       CLK,

    input  wire       RESETN,


    // =====================================================
    // 3. UART SERIAL INPUT
    // =====================================================

    input  wire       UART_RX,


    // =====================================================
    // 4. UART RECEIVE OUTPUT
    // =====================================================

    output reg  [7:0] rx_data,

    output reg        rx_valid,

    output wire       rx_busy,

    output reg        rx_error

);


    // =====================================================
    // 5. BAUD RATE TIMING PARAMETER
    // =====================================================
    //
    // Default Configuration:
    //
    // CLK_FREQ_HZ = 50,000,000 Hz
    // BAUD_RATE   =    115,200 bps
    //
    // CLKS_PER_BIT = 434 clocks
    //
    // Rounded integer division is used.
    //
    // Minimum supported CLKS_PER_BIT is 4.
    // =====================================================

    localparam integer CLKS_PER_BIT =

        (CLK_FREQ_HZ + (BAUD_RATE / 2)) / BAUD_RATE;


    localparam integer HALF_CLKS_PER_BIT =

        CLKS_PER_BIT / 2;


    // =====================================================
    // 6. COUNTER WIDTH CALCULATION FUNCTION
    // =====================================================
    //
    // Verilog HDL-2001 compatible replacement for $clog2.
    //
    // Example:
    //
    // CLKS_PER_BIT = 434
    // Counter Width = 9 bits
    // Counter Range = 0 ~ 511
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
            begin

                clog2 = 1;

            end

        end

    endfunction


    localparam integer BAUD_CNT_WIDTH =

        clog2(CLKS_PER_BIT);


    // =====================================================
    // 7. UART RX FSM STATE DEFINITION
    // =====================================================

    localparam [2:0] RX_IDLE    = 3'b000;

    localparam [2:0] RX_START   = 3'b001;

    localparam [2:0] RX_DATA    = 3'b010;

    localparam [2:0] RX_STOP    = 3'b011;

    localparam [2:0] RX_RECOVER = 3'b100;


    // =====================================================
    // 8. UART RX INPUT SYNCHRONIZER
    // =====================================================
    //
    // UART_RX is asynchronous to the FPGA system clock.
    //
    // A two-stage synchronizer reduces the probability
    // of metastability propagation.
    //
    // UART idle level is HIGH.
    // Therefore, synchronizer reset values are HIGH.
    // =====================================================

    reg rx_sync1;

    reg rx_sync2;


    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            rx_sync1 <= 1'b1;

            rx_sync2 <= 1'b1;

        end

        else
        begin

            rx_sync1 <= UART_RX;

            rx_sync2 <= rx_sync1;

        end

    end


    // =====================================================
    // 9. INTERNAL REGISTER DEFINITION
    // =====================================================

    reg [2:0] rx_state;

    reg [BAUD_CNT_WIDTH-1:0] baud_count;

    reg [2:0] bit_index;

    reg [7:0] rx_shift_reg;


    // =====================================================
    // 10. UART RECEIVE BUSY STATUS
    // =====================================================
    //
    // rx_busy is asserted during:
    //
    // RX_START
    // RX_DATA
    // RX_STOP
    //
    // RX_RECOVER is not an active frame reception state.
    // =====================================================

    assign rx_busy =

        RESETN &&

        (

            (rx_state == RX_START) ||

            (rx_state == RX_DATA)  ||

            (rx_state == RX_STOP)

        );


    // =====================================================
    // 11. UART RECEIVE STATE MACHINE
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        // =================================================
        // 11.1. HARDWARE RESET
        // =================================================

        if (!RESETN)
        begin

            rx_state <= RX_IDLE;


            baud_count <= {BAUD_CNT_WIDTH{1'b0}};

            bit_index <= 3'd0;

            rx_shift_reg <= 8'h00;


            rx_data <= 8'h00;

            rx_valid <= 1'b0;

            rx_error <= 1'b0;

        end


        // =================================================
        // 11.2. NORMAL UART OPERATION
        // =================================================

        else
        begin

            // ---------------------------------------------
            // Default pulse outputs
            //
            // rx_valid and rx_error are asserted for
            // one system clock only.
            // ---------------------------------------------

            rx_valid <= 1'b0;

            rx_error <= 1'b0;


            // =============================================
            // UART RX STATE MACHINE
            // =============================================

            case (rx_state)


                // =========================================
                // STATE 0 : RX_IDLE
                // =========================================
                //
                // Wait for UART_RX LOW.
                //
                // UART idle level is HIGH.
                // A LOW level indicates a possible
                // Start Bit.
                // =========================================

                RX_IDLE:
                begin

                    baud_count <=
                        {BAUD_CNT_WIDTH{1'b0}};

                    bit_index <= 3'd0;


                    if (rx_sync2 == 1'b0)
                    begin

                        rx_shift_reg <= 8'h00;

                        rx_state <= RX_START;

                    end

                end


                // =========================================
                // STATE 1 : RX_START
                // =========================================
                //
                // Wait until the center of the Start Bit.
                //
                // If RX is still LOW:
                //     Valid Start Bit.
                //
                // If RX is HIGH:
                //     False Start.
                //     Return to RX_IDLE.
                // =========================================

                RX_START:
                begin

                    if (

                        baud_count ==

                        (HALF_CLKS_PER_BIT - 1)

                    )
                    begin

                        baud_count <=
                            {BAUD_CNT_WIDTH{1'b0}};


                        if (rx_sync2 == 1'b0)
                        begin

                            bit_index <= 3'd0;

                            rx_state <= RX_DATA;

                        end

                        else
                        begin

                            rx_state <= RX_IDLE;

                        end

                    end

                    else
                    begin

                        baud_count <= baud_count + 1'b1;

                    end

                end


                // =========================================
                // STATE 2 : RX_DATA
                // =========================================
                //
                // Receive 8 data bits.
                //
                // Each data bit is sampled near the
                // center of its UART bit period.
                //
                // UART bit order:
                //
                // D0 -> D1 -> D2 -> D3
                // D4 -> D5 -> D6 -> D7
                //
                // LSB First.
                // =========================================

                RX_DATA:
                begin

                    if (

                        baud_count ==

                        (CLKS_PER_BIT - 1)

                    )
                    begin

                        baud_count <=
                            {BAUD_CNT_WIDTH{1'b0}};


                        // ---------------------------------
                        // Store received data bit.
                        // ---------------------------------

                        rx_shift_reg[bit_index] <= rx_sync2;


                        // ---------------------------------
                        // Check final data bit.
                        // ---------------------------------

                        if (bit_index == 3'd7)
                        begin

                            bit_index <= 3'd0;

                            rx_state <= RX_STOP;

                        end

                        else
                        begin

                            bit_index <= bit_index + 3'd1;

                        end

                    end

                    else
                    begin

                        baud_count <= baud_count + 1'b1;

                    end

                end


                // =========================================
                // STATE 3 : RX_STOP
                // =========================================
                //
                // Verify the Stop Bit.
                //
                // Valid Stop Bit:
                //     UART_RX = HIGH
                //     Update rx_data.
                //     Generate rx_valid pulse.
                //
                // Invalid Stop Bit:
                //     UART_RX = LOW
                //     Generate rx_error pulse.
                //     Preserve previous rx_data.
                //     Enter RX_RECOVER.
                // =========================================

                RX_STOP:
                begin

                    if (

                        baud_count ==

                        (CLKS_PER_BIT - 1)

                    )
                    begin

                        baud_count <=
                            {BAUD_CNT_WIDTH{1'b0}};

                        bit_index <= 3'd0;


                        if (rx_sync2 == 1'b1)
                        begin

                            // -----------------------------
                            // Successful UART reception
                            // -----------------------------

                            rx_data <= rx_shift_reg;

                            rx_valid <= 1'b1;

                            rx_state <= RX_IDLE;

                        end

                        else
                        begin

                            // -----------------------------
                            // UART framing error
                            //
                            // rx_data is not updated.
                            // -----------------------------

                            rx_error <= 1'b1;

                            rx_state <= RX_RECOVER;

                        end

                    end

                    else
                    begin

                        baud_count <= baud_count + 1'b1;

                    end

                end


                // =========================================
                // STATE 4 : RX_RECOVER
                // =========================================
                //
                // Wait until UART_RX returns HIGH after
                // a framing error.
                //
                // Prevent repeated false frame reception
                // while the UART input remains LOW.
                // =========================================

                RX_RECOVER:
                begin

                    baud_count <=
                        {BAUD_CNT_WIDTH{1'b0}};

                    bit_index <= 3'd0;


                    if (rx_sync2 == 1'b1)
                    begin

                        rx_state <= RX_IDLE;

                    end

                end


                // =========================================
                // DEFAULT : INVALID FSM STATE
                // =========================================
                //
                // Recover from an undefined FSM state.
                //
                // Preserve the last valid received data.
                // =========================================

                default:
                begin

                    rx_state <= RX_RECOVER;

                    baud_count <=
                        {BAUD_CNT_WIDTH{1'b0}};

                    bit_index <= 3'd0;

                    rx_shift_reg <= 8'h00;

                end


            endcase

        end

    end


endmodule


// =========================================================
// END OF FILE
// =========================================================
