// =========================================================
// Project     : F.A.C.T.
// Module ID   : B-03
// File Name   : FACT_SEG_CTRL.v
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
// 1. 8-bit Production Count Display
// 2. Binary to BCD Conversion
// 3. 7-Segment Decimal Decoder
// 4. 6-Digit Dynamic Scan Control
// 5. FACT_TIMER Scan Tick Interface
// 6. Leading Zero Suppression
// 7. Display Enable Control
// 8. Hardware RESET Control
// 9. Logical RESET Control
// 10. Configurable Output Polarity
// 11. Inter-Digit Blanking
// 12. Frame-Based Display Data Update
// =========================================================

`timescale 1ns / 1ps


module FACT_SEG_CTRL
#(
    // -----------------------------------------------------
    // Output Polarity Configuration
    //
    // 0 : Active High
    // 1 : Active Low
    // -----------------------------------------------------

    parameter SEG_ACTIVE_LOW   = 1'b1,
    parameter DIGIT_ACTIVE_LOW = 1'b1,

    // -----------------------------------------------------
    // Leading Zero Configuration
    //
    // 0 : Display leading zeros
    // 1 : Suppress leading zeros
    // -----------------------------------------------------

    parameter LEADING_ZERO_BLANK = 1'b1
)
(
    // =====================================================
    // 1. INPUT SIGNALS
    // =====================================================

    input  wire       CLK,
    input  wire       RESETN,

    input  wire       cmd_reset,

    input  wire       scan_tick_en,

    input  wire       display_en,

    input  wire [7:0] count_data,


    // =====================================================
    // 2. OUTPUT SIGNALS
    // =====================================================

    output wire [7:0] SEG,

    output wire [5:0] DIGIT

);


    // =====================================================
    // 3. LOCAL PARAMETER DEFINITION
    // =====================================================

    localparam [2:0] DIGIT_0 = 3'd0;
    localparam [2:0] DIGIT_1 = 3'd1;
    localparam [2:0] DIGIT_2 = 3'd2;
    localparam [2:0] DIGIT_3 = 3'd3;
    localparam [2:0] DIGIT_4 = 3'd4;
    localparam [2:0] DIGIT_5 = 3'd5;

    localparam [3:0] BCD_BLANK = 4'hF;

    localparam [7:0] SEG_ALL_OFF = 8'h00;

    localparam [5:0] DIGIT_ALL_OFF = 6'b000000;


    // =====================================================
    // 4. INTERNAL SIGNAL DEFINITION
    // =====================================================

    // Current scan digit index

    reg [2:0] scan_index;


    // Display frame BCD buffer
    //
    // [11:8] : Hundreds
    // [7:4]  : Tens
    // [3:0]  : Ones

    reg [11:0] display_bcd;


    // Binary to BCD conversion result

    wire [11:0] count_bcd;


    // Selected BCD digit

    reg [3:0] selected_bcd;


    // Active-high internal segment pattern

    wire [7:0] seg_decoded;


    // Active-high internal digit selection

    reg [5:0] digit_decoded;


    // Final internal output signals

    wire [7:0] seg_internal;

    wire [5:0] digit_internal;


    // Inter-digit blanking counter
    //
    // 2 : All digits OFF before segment change
    // 1 : Segment update while all digits OFF
    // 0 : Selected digit enabled

    reg [1:0] blank_count;


    // Registered segment output pattern

    reg [7:0] seg_pattern;


    // Display enable delay

    reg display_en_d;


    // =====================================================
    // 5. BINARY TO BCD CONVERSION FUNCTION
    // =====================================================
    //
    // Input Range  : 0 ~ 255
    // Output Range : 000 ~ 255
    //
    // Conversion Method : Double Dabble
    //                     Shift and Add-3
    //
    // No division or modulo operators are required.
    // =====================================================

    function [11:0] binary_to_bcd;

        input [7:0] binary_data;

        integer i;

        reg [11:0] bcd_temp;

        begin

            bcd_temp = 12'd0;

            for (i = 7; i >= 0; i = i - 1)
            begin

                // Ones correction

                if (bcd_temp[3:0] >= 4'd5)
                    bcd_temp[3:0] =
                        bcd_temp[3:0] + 4'd3;


                // Tens correction

                if (bcd_temp[7:4] >= 4'd5)
                    bcd_temp[7:4] =
                        bcd_temp[7:4] + 4'd3;


                // Hundreds correction

                if (bcd_temp[11:8] >= 4'd5)
                    bcd_temp[11:8] =
                        bcd_temp[11:8] + 4'd3;


                // Shift next binary bit

                bcd_temp =
                    {bcd_temp[10:0], binary_data[i]};

            end

            binary_to_bcd = bcd_temp;

        end

    endfunction


    // =====================================================
    // 6. 7-SEGMENT DECODER FUNCTION
    // =====================================================
    //
    // Bit Mapping
    //
    // SEG[7] = dp
    // SEG[6] = g
    // SEG[5] = f
    // SEG[4] = e
    // SEG[3] = d
    // SEG[2] = c
    // SEG[1] = b
    // SEG[0] = a
    //
    // Internal decoder uses active-high logic.
    // Decimal point is always OFF in V1.0.
    // =====================================================

    function [7:0] bcd_to_segment;

        input [3:0] bcd_data;

        begin

            case (bcd_data)

                4'd0: bcd_to_segment = 8'h3F;

                4'd1: bcd_to_segment = 8'h06;

                4'd2: bcd_to_segment = 8'h5B;

                4'd3: bcd_to_segment = 8'h4F;

                4'd4: bcd_to_segment = 8'h66;

                4'd5: bcd_to_segment = 8'h6D;

                4'd6: bcd_to_segment = 8'h7D;

                4'd7: bcd_to_segment = 8'h07;

                4'd8: bcd_to_segment = 8'h7F;

                4'd9: bcd_to_segment = 8'h6F;

                default:
                    bcd_to_segment = SEG_ALL_OFF;

            endcase

        end

    endfunction


    // =====================================================
    // 7. BINARY TO BCD CONVERSION
    // =====================================================

    assign count_bcd = binary_to_bcd(count_data);


    // =====================================================
    // 8. SCAN CONTROL AND FRAME BUFFER
    // =====================================================
    //
    // Scan sequence
    //
    // DIGIT_0 -> DIGIT_1 -> DIGIT_2
    //         -> DIGIT_3 -> DIGIT_4
    //         -> DIGIT_5 -> DIGIT_0
    //
    // Display data is updated when a new frame starts.
    //
    // RESET and display enable changes restart scanning
    // from DIGIT_0.
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            scan_index   <= DIGIT_0;

            display_bcd  <= 12'd0;

            blank_count  <= 2'd2;

            seg_pattern  <= SEG_ALL_OFF;

            display_en_d <= 1'b0;

        end

        else
        begin

            display_en_d <= display_en;


            // ---------------------------------------------
            // 8.1 Logical RESET
            // ---------------------------------------------

            if (cmd_reset)
            begin

                scan_index  <= DIGIT_0;

                display_bcd <= 12'd0;

                blank_count <= 2'd2;

                seg_pattern <= SEG_ALL_OFF;

            end


            // ---------------------------------------------
            // 8.2 Display Disable
            // ---------------------------------------------

            else if (!display_en)
            begin

                scan_index  <= DIGIT_0;

                display_bcd <= count_bcd;

                blank_count <= 2'd2;

                seg_pattern <= SEG_ALL_OFF;

            end


            // ---------------------------------------------
            // 8.3 Display Enable Rising Edge
            // ---------------------------------------------

            else if (!display_en_d)
            begin

                scan_index  <= DIGIT_0;

                display_bcd <= count_bcd;

                blank_count <= 2'd2;

                seg_pattern <= SEG_ALL_OFF;

            end


            // ---------------------------------------------
            // 8.4 Scan Tick Processing
            // ---------------------------------------------

            else if (scan_tick_en)
            begin

                // Disable all digits before switching.

                blank_count <= 2'd2;


                // End of display frame

                if (scan_index >= DIGIT_5)
                begin

                    scan_index <= DIGIT_0;

                    // Capture new count data.

                    display_bcd <= count_bcd;

                end

                else
                begin

                    scan_index <= scan_index + 3'd1;

                end

            end


            // ---------------------------------------------
            // 8.5 Inter-Digit Blanking
            // ---------------------------------------------

            else if (blank_count != 2'd0)
            begin

                blank_count <= blank_count - 2'd1;


                // Update segment data while digits
                // remain disabled.

                if (blank_count == 2'd2)
                begin

                    seg_pattern <= seg_decoded;

                end

            end

        end

    end


    // =====================================================
    // 9. DISPLAY DIGIT SELECTION
    // =====================================================

    always @(*)
    begin

        selected_bcd = BCD_BLANK;

        case (scan_index)


            // ---------------------------------------------
            // 9.1 Ones Digit
            // ---------------------------------------------
            //
            // Ones digit is always displayed.
            //
            // Example:
            // count_data = 0 -> Display "0"
            // ---------------------------------------------

            DIGIT_0:
            begin

                selected_bcd = display_bcd[3:0];

            end


            // ---------------------------------------------
            // 9.2 Tens Digit
            // ---------------------------------------------

            DIGIT_1:
            begin

                if (LEADING_ZERO_BLANK &&
                    (display_bcd[11:4] == 8'd0))
                begin

                    selected_bcd = BCD_BLANK;

                end

                else
                begin

                    selected_bcd = display_bcd[7:4];

                end

            end


            // ---------------------------------------------
            // 9.3 Hundreds Digit
            // ---------------------------------------------

            DIGIT_2:
            begin

                if (LEADING_ZERO_BLANK &&
                    (display_bcd[11:8] == 4'd0))
                begin

                    selected_bcd = BCD_BLANK;

                end

                else
                begin

                    selected_bcd = display_bcd[11:8];

                end

            end


            // ---------------------------------------------
            // 9.4 Unused Upper Digits
            // ---------------------------------------------

            DIGIT_3,
            DIGIT_4,
            DIGIT_5:
            begin

                selected_bcd = BCD_BLANK;

            end


            // ---------------------------------------------
            // 9.5 Invalid Scan Index
            // ---------------------------------------------

            default:
            begin

                selected_bcd = BCD_BLANK;

            end

        endcase

    end


    // =====================================================
    // 10. SEGMENT DECODER
    // =====================================================

    assign seg_decoded =
        bcd_to_segment(selected_bcd);


    // =====================================================
    // 11. DIGIT SELECT DECODER
    // =====================================================
    //
    // Only one digit can be enabled at a time.
    //
    // Blank digits remain disabled.
    // =====================================================

    always @(*)
    begin

        digit_decoded = DIGIT_ALL_OFF;

        if (selected_bcd != BCD_BLANK)
        begin

            case (scan_index)

                DIGIT_0:
                    digit_decoded = 6'b000001;

                DIGIT_1:
                    digit_decoded = 6'b000010;

                DIGIT_2:
                    digit_decoded = 6'b000100;

                DIGIT_3:
                    digit_decoded = 6'b001000;

                DIGIT_4:
                    digit_decoded = 6'b010000;

                DIGIT_5:
                    digit_decoded = 6'b100000;

                default:
                    digit_decoded = DIGIT_ALL_OFF;

            endcase

        end

    end


    // =====================================================
    // 12. OUTPUT ENABLE CONTROL
    // =====================================================
    //
    // Hardware RESET : All outputs OFF
    // Logical RESET  : All outputs OFF
    // Display Disable: All outputs OFF
    // Blanking       : All digits OFF
    // =====================================================

    assign seg_internal =
        (!RESETN ||
         cmd_reset ||
         !display_en ||
         !display_en_d)
        ? SEG_ALL_OFF
        : seg_pattern;


    assign digit_internal =
        (!RESETN ||
         cmd_reset ||
         !display_en ||
         !display_en_d ||
         (blank_count != 2'd0))
        ? DIGIT_ALL_OFF
        : digit_decoded;


    // =====================================================
    // 13. OUTPUT POLARITY CONTROL
    // =====================================================
    //
    // Active High
    //   ON  = Logic 1
    //   OFF = Logic 0
    //
    // Active Low
    //   ON  = Logic 0
    //   OFF = Logic 1
    // =====================================================

    assign SEG =
        SEG_ACTIVE_LOW
        ? ~seg_internal
        :  seg_internal;


    assign DIGIT =
        DIGIT_ACTIVE_LOW
        ? ~digit_internal
        :  digit_internal;


endmodule


// =========================================================
// End of File
// FACT_SEG_CTRL.v
// Version : V1.0
// =========================================================
