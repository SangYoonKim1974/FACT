`timescale 1ns / 1ps

// =========================================================
// Project     : F.A.C.T.
// Module ID   : A-05
// File Name   : TB_FACT_UART_RX.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer A
// Tool        : ModelSim ALTERA 10.1d
// Language    : Verilog HDL-2001
// Status      : DRAFT
//
// Verification Target
// ---------------------------------------------------------
// FACT_UART_RX.v V1.0
//
// Verification Environment
// ---------------------------------------------------------
// System Clock : 50 MHz
// Baud Rate    : 115200 bps
// UART Format  : 8N1
// Bit Order    : LSB First
//
// Verification Items
// ---------------------------------------------------------
// RX-T01 ~ RX-T07 : Hardware RESET
// RX-T08 ~ RX-T17 : Basic Data Reception
// RX-T18 ~ RX-T25 : FACT Command Reception
// RX-T26 ~ RX-T33 : Timing and Continuous Reception
// RX-T34 ~ RX-T40 : Error Detection and Recovery
//
// Total Test Cases : 40
// =========================================================


module TB_FACT_UART_RX;


    // =====================================================
    // 1. SIMULATION PARAMETERS
    // =====================================================

    parameter integer CLK_FREQ_HZ = 50000000;
    parameter integer BAUD_RATE   = 115200;

    parameter integer CLK_PERIOD_NS = 20;

    localparam real BIT_PERIOD_NS =
        1000000000.0 / BAUD_RATE;

    localparam real BIT_PERIOD_FAST_NS =
        1000000000.0 / (BAUD_RATE * 1.02);

    localparam real BIT_PERIOD_SLOW_NS =
        1000000000.0 / (BAUD_RATE * 0.98);

    localparam integer TOTAL_TEST_CASES = 40;


    // =====================================================
    // 2. DUT INPUT SIGNALS
    // =====================================================

    reg CLK;
    reg RESETN;
    reg UART_RX;


    // =====================================================
    // 3. DUT OUTPUT SIGNALS
    // =====================================================

    wire [7:0] rx_data;

    wire rx_valid;
    wire rx_busy;
    wire rx_error;


    // =====================================================
    // 4. TEST RESULT VARIABLES
    // =====================================================

    integer test_id;

    integer test_count;
    integer pass_count;
    integer fail_count;

    reg test_pass;

    reg [7:0] expected_data;

    reg [7:0] last_received_data;


    // =====================================================
    // 5. EVENT MONITOR VARIABLES
    // =====================================================

    integer valid_count;
    integer error_count;

    integer valid_width_errors;
    integer error_width_errors;

    integer simultaneous_errors;

    integer busy_seen_count;

    reg previous_valid;
    reg previous_error;

    reg [7:0] received_log [0:1023];

    integer valid_before;
    integer error_before;

    integer width_before;

    integer busy_before;

    integer i;

    reg [7:0] saved_data;


    // =====================================================
    // 6. UART RX FSM STATE DEFINITION
    // =====================================================

    localparam [2:0] RX_IDLE    = 3'b000;
    localparam [2:0] RX_START   = 3'b001;
    localparam [2:0] RX_DATA    = 3'b010;
    localparam [2:0] RX_STOP    = 3'b011;
    localparam [2:0] RX_RECOVER = 3'b100;


    // =====================================================
    // 7. DUT INSTANTIATION
    // =====================================================

    FACT_UART_RX
    #(
        .CLK_FREQ_HZ (CLK_FREQ_HZ),
        .BAUD_RATE   (BAUD_RATE)
    )
    DUT
    (
        .CLK      (CLK),
        .RESETN   (RESETN),

        .UART_RX  (UART_RX),

        .rx_data  (rx_data),
        .rx_valid (rx_valid),
        .rx_busy  (rx_busy),
        .rx_error (rx_error)
    );


    // =====================================================
    // 8. SYSTEM CLOCK GENERATION
    // =====================================================

    initial
    begin

        CLK = 1'b0;

        forever
            #(CLK_PERIOD_NS / 2) CLK = ~CLK;

    end


    // =====================================================
    // 9. CONTINUOUS UART EVENT MONITOR
    // =====================================================
    //
    // Sample after the DUT nonblocking assignments.
    //
    // rx_valid and rx_error are monitored every clock
    // to prevent missing one-clock pulses.
    // =====================================================

    always @(posedge CLK)
    begin

        #1;

        if (!RESETN)
        begin

            previous_valid = 1'b0;
            previous_error = 1'b0;

        end

        else
        begin

            // ---------------------------------------------
            // Valid Receive Event
            // ---------------------------------------------

            if (rx_valid === 1'b1)
            begin

                if (valid_count < 1024)
                    received_log[valid_count] = rx_data;

                valid_count = valid_count + 1;

                last_received_data = rx_data;

                $display(
                    "[UART RX] Time=%0t DATA=0x%02h",
                    $time,
                    rx_data
                );

            end


            // ---------------------------------------------
            // Framing Error Event
            // ---------------------------------------------

            if (rx_error === 1'b1)
            begin

                error_count = error_count + 1;

                $display(
                    "[UART ERROR] Time=%0t Framing Error",
                    $time
                );

            end


            // ---------------------------------------------
            // Busy Status Monitoring
            // ---------------------------------------------

            if (rx_busy === 1'b1)
            begin

                busy_seen_count = busy_seen_count + 1;

            end


            // ---------------------------------------------
            // Valid Pulse Width Verification
            // ---------------------------------------------

            if ((rx_valid === 1'b1) &&
                (previous_valid === 1'b1))
            begin

                valid_width_errors =
                    valid_width_errors + 1;

            end


            // ---------------------------------------------
            // Error Pulse Width Verification
            // ---------------------------------------------

            if ((rx_error === 1'b1) &&
                (previous_error === 1'b1))
            begin

                error_width_errors =
                    error_width_errors + 1;

            end


            // ---------------------------------------------
            // Valid and Error Mutual Exclusion
            // ---------------------------------------------

            if ((rx_valid === 1'b1) &&
                (rx_error === 1'b1))
            begin

                simultaneous_errors =
                    simultaneous_errors + 1;

            end


            previous_valid = rx_valid;
            previous_error = rx_error;

        end

    end


    // =====================================================
    // 10. TASK : WAIT SYSTEM CLOCKS
    // =====================================================

    task wait_clocks;

        input integer clocks;

        begin

            repeat (clocks)
                @(negedge CLK);

        end

    endtask


    // =====================================================
    // 11. TASK : APPLY HARDWARE RESET
    // =====================================================

    task apply_reset;

        begin

            @(negedge CLK);

            RESETN = 1'b0;
            UART_RX = 1'b1;

            wait_clocks(10);

            RESETN = 1'b1;

            wait_clocks(10);

        end

    endtask


    // =====================================================
    // 12. TASK : BEGIN TEST CASE
    // =====================================================

    task begin_test;

        input integer id;

        input [8*100-1:0] description;

        begin

            test_id = id;

            test_count = test_count + 1;

            test_pass = 1'b1;

            $display("");
            $display(
                "========================================"
            );

            $display(
                "RX-T%02d : %0s",
                id,
                description
            );

            $display(
                "========================================"
            );

        end

    endtask


    // =====================================================
    // 13. TASK : CHECK CONDITION
    // =====================================================

    task check_condition;

        input condition;

        input [8*100-1:0] description;

        begin

            if (condition !== 1'b1)
            begin

                test_pass = 1'b0;

                $display(
                    "  CHECK FAIL : %0s",
                    description
                );

                $display(
                    "  DATA=0x%02h VALID=%b BUSY=%b ERROR=%b",
                    rx_data,
                    rx_valid,
                    rx_busy,
                    rx_error
                );

                $display(
                    "  STATE=%0d VALID_COUNT=%0d ERROR_COUNT=%0d",
                    DUT.rx_state,
                    valid_count,
                    error_count
                );

            end

        end

    endtask


    // =====================================================
    // 14. TASK : END TEST CASE
    // =====================================================

    task end_test;

        begin

            if (test_pass === 1'b1)
            begin

                pass_count = pass_count + 1;

                $display(
                    "[PASS] RX-T%02d",
                    test_id
                );

            end

            else
            begin

                fail_count = fail_count + 1;

                $display(
                    "[FAIL] RX-T%02d",
                    test_id
                );

            end

        end

    endtask


    // =====================================================
    // 15. TASK : CHECK RESET OUTPUTS
    // =====================================================

    task check_reset_outputs;

        begin

            check_condition(
                rx_data === 8'h00,
                "rx_data must be zero"
            );

            check_condition(
                rx_valid === 1'b0,
                "rx_valid must be LOW"
            );

            check_condition(
                rx_busy === 1'b0,
                "rx_busy must be LOW"
            );

            check_condition(
                rx_error === 1'b0,
                "rx_error must be LOW"
            );

            check_condition(
                DUT.rx_state === RX_IDLE,
                "FSM must be RX_IDLE"
            );

        end

    endtask


    // =====================================================
    // 16. TASK : SEND UART FRAME
    // =====================================================
    //
    // START : LOW
    // DATA  : 8 bits, LSB First
    // STOP  : HIGH or LOW
    //
    // No additional idle delay is inserted.
    // This supports back-to-back UART frames.
    // =====================================================

    task uart_send_frame;

        input [7:0] data;

        input stop_value;

        input real bit_period;

        integer bit_number;

        begin

            // START BIT

            UART_RX = 1'b0;

            #(bit_period);


            // DATA BITS

            for (
                bit_number = 0;
                bit_number < 8;
                bit_number = bit_number + 1
            )
            begin

                UART_RX = data[bit_number];

                #(bit_period);

            end


            // STOP BIT

            UART_RX = stop_value;

            #(bit_period);

        end

    endtask


    // =====================================================
    // 17. TASK : SEND NORMAL UART BYTE
    // =====================================================

    task uart_send_byte;

        input [7:0] data;

        begin

            uart_send_frame(
                data,
                1'b1,
                BIT_PERIOD_NS
            );

        end

    endtask


    // =====================================================
    // 18. TASK : SEND INVALID STOP BIT
    // =====================================================

    task uart_send_bad_stop;

        input [7:0] data;

        begin

            uart_send_frame(
                data,
                1'b0,
                BIT_PERIOD_NS
            );

            // Return to UART idle level.

            UART_RX = 1'b1;

            #(BIT_PERIOD_NS);

            wait_clocks(5);

        end

    endtask


    // =====================================================
    // 19. TASK : SEND FALSE START
    // =====================================================

    task uart_send_false_start;

        begin

            UART_RX = 1'b0;

            #(BIT_PERIOD_NS / 4.0);

            UART_RX = 1'b1;

            #(BIT_PERIOD_NS * 2.0);

            wait_clocks(5);

        end

    endtask


    // =====================================================
    // 20. TASK : VERIFY SINGLE BYTE RECEPTION
    // =====================================================

    task verify_single_byte;

        input integer id;

        input [7:0] data;

        input [8*100-1:0] description;

        integer local_valid_before;

        integer local_error_before;

        begin

            begin_test(id, description);

            expected_data = data;

            local_valid_before = valid_count;

            local_error_before = error_count;

            UART_RX = 1'b1;

            #(BIT_PERIOD_NS);

            uart_send_byte(data);

            wait_clocks(5);


            check_condition(
                rx_data === data,
                "Received data mismatch"
            );

            check_condition(
                valid_count == local_valid_before + 1,
                "Exactly one valid event required"
            );

            check_condition(
                error_count == local_error_before,
                "Unexpected framing error"
            );

            check_condition(
                rx_busy === 1'b0,
                "rx_busy must return LOW"
            );

            check_condition(
                rx_valid === 1'b0,
                "rx_valid must return LOW"
            );

            check_condition(
                rx_error === 1'b0,
                "rx_error must remain LOW"
            );

            check_condition(
                DUT.rx_state === RX_IDLE,
                "FSM must return RX_IDLE"
            );


            $display(
                "  EXPECTED=0x%02h ACTUAL=0x%02h",
                data,
                rx_data
            );

            end_test;

        end

    endtask


    // =====================================================
    // 21. TASK : VERIFY CUSTOM BAUD RATE
    // =====================================================

    task verify_custom_baud;

        input integer id;

        input [7:0] data;

        input real bit_period;

        input [8*100-1:0] description;

        integer local_valid_before;

        integer local_error_before;

        begin

            begin_test(id, description);

            expected_data = data;

            local_valid_before = valid_count;

            local_error_before = error_count;

            UART_RX = 1'b1;

            #(BIT_PERIOD_NS);

            uart_send_frame(
                data,
                1'b1,
                bit_period
            );

            wait_clocks(5);


            check_condition(
                rx_data === data,
                "Baud tolerance data mismatch"
            );

            check_condition(
                valid_count == local_valid_before + 1,
                "One valid event required"
            );

            check_condition(
                error_count == local_error_before,
                "Unexpected framing error"
            );

            check_condition(
                rx_busy === 1'b0,
                "Receiver must return idle"
            );

            $display(
                "  BIT PERIOD = %0.3f ns",
                bit_period
            );

            $display(
                "  EXPECTED=0x%02h ACTUAL=0x%02h",
                data,
                rx_data
            );

            end_test;

        end

    endtask


    // =====================================================
    // 22. TASK : VERIFY RESET DURING RECEPTION
    // =====================================================

    task verify_reset_during_rx;

        input integer id;

        input [2:0] target_state;

        input [8*100-1:0] description;

        integer local_valid_before;

        integer local_error_before;

        integer timeout_count;

        begin

            begin_test(id, description);

            apply_reset;

            local_valid_before = valid_count;

            local_error_before = error_count;


            // A zero data frame keeps RX LOW
            // during START and DATA reception.

            UART_RX = 1'b0;

            timeout_count = 0;


            // Wait for the requested FSM state.

            while (
                (DUT.rx_state !== target_state) &&
                (timeout_count < 10000)
            )
            begin

                @(negedge CLK);

                timeout_count = timeout_count + 1;

            end


            check_condition(
                DUT.rx_state === target_state,
                "Requested RX state not reached"
            );

            check_condition(
                rx_busy === 1'b1,
                "Receiver must be busy before reset"
            );


            // Assert reset before the frame completes.

            RESETN = 1'b0;

            UART_RX = 1'b1;

            wait_clocks(5);

            check_reset_outputs;


            // Release reset.

            RESETN = 1'b1;

            #(BIT_PERIOD_NS * 12.0);

            wait_clocks(5);


            check_reset_outputs;

            check_condition(
                valid_count == local_valid_before,
                "Aborted frame must not generate valid"
            );

            check_condition(
                error_count == local_error_before,
                "Aborted frame must not generate error"
            );

            end_test;

        end

    endtask


    // =====================================================
    // 23. MAIN VERIFICATION SEQUENCE
    // =====================================================

    initial
    begin

        RESETN = 1'b1;
        UART_RX = 1'b1;

        test_id = 0;

        test_count = 0;
        pass_count = 0;
        fail_count = 0;

        test_pass = 1'b0;

        expected_data = 8'h00;

        last_received_data = 8'h00;

        valid_count = 0;
        error_count = 0;

        valid_width_errors = 0;
        error_width_errors = 0;

        simultaneous_errors = 0;

        busy_seen_count = 0;

        previous_valid = 1'b0;
        previous_error = 1'b0;

        saved_data = 8'h00;


        $display("");
        $display(
            "========================================"
        );

        $display(
            " F.A.C.T. RTL VERIFICATION"
        );

        $display(
            " FACT_UART_RX TESTBENCH V1.0"
        );

        $display(
            " Developer A / A-05"
        );

        $display(
            "========================================"
        );

        $display(
            " Clock       : %0d Hz",
            CLK_FREQ_HZ
        );

        $display(
            " Baud Rate   : %0d bps",
            BAUD_RATE
        );

        $display(
            " Bit Period  : %0.3f ns",
            BIT_PERIOD_NS
        );

        $display(
            " Test Cases  : %0d",
            TOTAL_TEST_CASES
        );


        // =================================================
        // GROUP 1 : HARDWARE RESET
        // =================================================


        // -------------------------------------------------
        // RX-T01 : Hardware RESET Assertion
        // -------------------------------------------------

        begin_test(
            1,
            "Hardware RESET assertion"
        );

        #1;

        RESETN = 1'b0;

        wait_clocks(10);

        check_reset_outputs;

        end_test;


        // -------------------------------------------------
        // RX-T02 : Hardware RESET Release
        // -------------------------------------------------

        begin_test(
            2,
            "Hardware RESET release"
        );

        RESETN = 1'b1;

        wait_clocks(10);

        check_reset_outputs;

        end_test;


        // -------------------------------------------------
        // RX-T03 : UART Idle
        // -------------------------------------------------

        begin_test(
            3,
            "UART idle without receive event"
        );

        valid_before = valid_count;
        error_before = error_count;

        UART_RX = 1'b1;

        #(BIT_PERIOD_NS * 12.0);

        wait_clocks(5);

        check_condition(
            valid_count == valid_before,
            "Unexpected valid event during idle"
        );

        check_condition(
            error_count == error_before,
            "Unexpected error event during idle"
        );

        check_condition(
            rx_busy === 1'b0,
            "rx_busy must remain LOW"
        );

        end_test;


        // -------------------------------------------------
        // RX-T04 : RESET During START
        // -------------------------------------------------

        verify_reset_during_rx(
            4,
            RX_START,
            "RESET during START reception"
        );


        // -------------------------------------------------
        // RX-T05 : RESET During DATA
        // -------------------------------------------------

        verify_reset_during_rx(
            5,
            RX_DATA,
            "RESET during DATA reception"
        );


        // -------------------------------------------------
        // RX-T06 : RESET During STOP
        // -------------------------------------------------

        verify_reset_during_rx(
            6,
            RX_STOP,
            "RESET during STOP reception"
        );


        // -------------------------------------------------
        // RX-T07 : RESET After Valid Reception
        // -------------------------------------------------

        begin_test(
            7,
            "RESET after valid data reception"
        );

        valid_before = valid_count;
        error_before = error_count;

        uart_send_byte(8'hA5);

        wait_clocks(5);

        check_condition(
            rx_data === 8'hA5,
            "Pre-reset data must be 0xA5"
        );

        check_condition(
            valid_count == valid_before + 1,
            "Pre-reset frame must be valid"
        );

        check_condition(
            error_count == error_before,
            "Unexpected pre-reset framing error"
        );

        apply_reset;

        check_reset_outputs;

        end_test;


        // =================================================
        // GROUP 2 : BASIC DATA RECEPTION
        // =================================================

        verify_single_byte(
            8, 8'h00, "Receive 0x00"
        );

        verify_single_byte(
            9, 8'hFF, "Receive 0xFF"
        );

        verify_single_byte(
            10, 8'h55, "Receive 0x55"
        );

        verify_single_byte(
            11, 8'hAA, "Receive 0xAA"
        );

        verify_single_byte(
            12, 8'hA5, "Receive 0xA5"
        );

        verify_single_byte(
            13, 8'h5A, "Receive 0x5A"
        );

        verify_single_byte(
            14, 8'h01, "Receive 0x01"
        );

        verify_single_byte(
            15, 8'h80, "Receive 0x80"
        );

        verify_single_byte(
            16, 8'h7F, "Receive 0x7F"
        );

        verify_single_byte(
            17, 8'hFE, "Receive 0xFE"
        );


        // =================================================
        // GROUP 3 : FACT COMMAND RECEPTION
        // =================================================

        verify_single_byte(
            18, 8'h00, "Receive CMD_NONE"
        );

        verify_single_byte(
            19, 8'h01, "Receive CMD_START"
        );

        verify_single_byte(
            20, 8'h02, "Receive CMD_STOP"
        );

        verify_single_byte(
            21, 8'h03, "Receive CMD_RESET"
        );

        verify_single_byte(
            22, 8'h04, "Receive CMD_PRODUCT"
        );

        verify_single_byte(
            23, 8'h05, "Receive CMD_ERROR"
        );

        verify_single_byte(
            24, 8'h06, "Receive CMD_CONFIG"
        );

        verify_single_byte(
            25, 8'hFF, "Receive invalid command data"
        );


        // =================================================
        // GROUP 4 : TIMING AND CONTINUOUS RECEPTION
        // =================================================


        // -------------------------------------------------
        // RX-T26 : Busy Assertion
        // -------------------------------------------------

        begin_test(
            26,
            "rx_busy assertion during reception"
        );

        busy_before = busy_seen_count;

        valid_before = valid_count;
        error_before = error_count;

        fork

            begin

                uart_send_byte(8'hA5);

            end

            begin

                #(BIT_PERIOD_NS * 2.0);

                wait_clocks(1);

                check_condition(
                    rx_busy === 1'b1,
                    "rx_busy must be HIGH during DATA"
                );

                check_condition(
                    DUT.rx_state === RX_DATA,
                    "FSM must be RX_DATA"
                );

            end

        join

        wait_clocks(5);

        check_condition(
            busy_seen_count > busy_before,
            "No busy status detected"
        );

        check_condition(
            valid_count == valid_before + 1,
            "Frame reception failed"
        );

        check_condition(
            error_count == error_before,
            "Unexpected framing error"
        );

        check_condition(
            rx_data === 8'hA5,
            "Received data mismatch"
        );

        end_test;


        // -------------------------------------------------
        // RX-T27 : Busy Deassertion
        // -------------------------------------------------

        begin_test(
            27,
            "rx_busy deassertion after reception"
        );

        valid_before = valid_count;
        error_before = error_count;
        busy_before = busy_seen_count;

        uart_send_byte(8'h5A);

        wait_clocks(5);

        check_condition(
            busy_seen_count > busy_before,
            "Busy must assert during reception"
        );

        check_condition(
            rx_busy === 1'b0,
            "Busy must deassert after reception"
        );

        check_condition(
            DUT.rx_state === RX_IDLE,
            "FSM must return RX_IDLE"
        );

        check_condition(
            valid_count == valid_before + 1,
            "Expected one valid event"
        );

        check_condition(
            error_count == error_before,
            "Unexpected framing error"
        );

        check_condition(
            rx_data === 8'h5A,
            "Received data mismatch"
        );

        end_test;


        // -------------------------------------------------
        // RX-T28 : Valid Pulse Width
        // -------------------------------------------------

        begin_test(
            28,
            "rx_valid one-clock pulse width"
        );

        valid_before = valid_count;

        error_before = error_count;

        width_before = valid_width_errors;

        uart_send_byte(8'hC3);

        wait_clocks(5);

        check_condition(
            valid_count == valid_before + 1,
            "Exactly one valid clock required"
        );

        check_condition(
            valid_width_errors == width_before,
            "rx_valid exceeds one clock"
        );

        check_condition(
            rx_valid === 1'b0,
            "rx_valid must return LOW"
        );

        check_condition(
            error_count == error_before,
            "Unexpected framing error"
        );

        end_test;


        // -------------------------------------------------
        // RX-T29 : Back-to-Back 2 Bytes
        // -------------------------------------------------

        begin_test(
            29,
            "Back-to-back reception of 2 bytes"
        );

        valid_before = valid_count;
        error_before = error_count;

        uart_send_byte(8'h12);
        uart_send_byte(8'h34);

        wait_clocks(5);

        check_condition(
            valid_count == valid_before + 2,
            "Expected two valid events"
        );

        check_condition(
            received_log[valid_before] === 8'h12,
            "First byte mismatch"
        );

        check_condition(
            received_log[valid_before + 1] === 8'h34,
            "Second byte mismatch"
        );

        check_condition(
            rx_data === 8'h34,
            "Final received byte mismatch"
        );

        check_condition(
            error_count == error_before,
            "Unexpected framing error"
        );

        end_test;


        // -------------------------------------------------
        // RX-T30 : Back-to-Back 8 Bytes
        // -------------------------------------------------

        begin_test(
            30,
            "Back-to-back reception of 8 bytes"
        );

        valid_before = valid_count;
        error_before = error_count;

        uart_send_byte(8'h00);
        uart_send_byte(8'h11);
        uart_send_byte(8'h22);
        uart_send_byte(8'h33);
        uart_send_byte(8'h44);
        uart_send_byte(8'h55);
        uart_send_byte(8'h66);
        uart_send_byte(8'h77);

        wait_clocks(5);

        check_condition(
            valid_count == valid_before + 8,
            "Expected eight valid events"
        );

        for (i = 0; i < 8; i = i + 1)
        begin

            expected_data = i * 8'h11;

            check_condition(
                received_log[valid_before + i]
                    === expected_data,
                "Back-to-back byte sequence mismatch"
            );

        end

        check_condition(
            rx_data === 8'h77,
            "Final received byte mismatch"
        );

        check_condition(
            error_count == error_before,
            "Unexpected framing error"
        );

        end_test;


        // -------------------------------------------------
        // RX-T31 : Long UART Idle
        // -------------------------------------------------

        begin_test(
            31,
            "Long idle and last data retention"
        );

        saved_data = rx_data;

        valid_before = valid_count;
        error_before = error_count;

        UART_RX = 1'b1;

        #(BIT_PERIOD_NS * 100.0);

        wait_clocks(5);

        check_condition(
            rx_data === saved_data,
            "Last received data must be retained"
        );

        check_condition(
            valid_count == valid_before,
            "Unexpected valid event"
        );

        check_condition(
            error_count == error_before,
            "Unexpected error event"
        );

        check_condition(
            rx_busy === 1'b0,
            "Receiver must remain idle"
        );

        end_test;


        // -------------------------------------------------
        // RX-T32 : Transmitter Baud Rate +2 Percent
        // -------------------------------------------------

        verify_custom_baud(
            32,
            8'hA5,
            BIT_PERIOD_FAST_NS,
            "Transmitter baud rate +2 percent"
        );


        // -------------------------------------------------
        // RX-T33 : Transmitter Baud Rate -2 Percent
        // -------------------------------------------------

        verify_custom_baud(
            33,
            8'h5A,
            BIT_PERIOD_SLOW_NS,
            "Transmitter baud rate -2 percent"
        );


        // =================================================
        // GROUP 5 : ERROR DETECTION AND RECOVERY
        // =================================================


        // -------------------------------------------------
        // RX-T34 : False Start Rejection
        // -------------------------------------------------

        begin_test(
            34,
            "False start rejection"
        );

        saved_data = rx_data;

        valid_before = valid_count;
        error_before = error_count;
        busy_before = busy_seen_count;

        uart_send_false_start;

        check_condition(
            busy_seen_count > busy_before,
            "False start must enter reception"
        );

        check_condition(
            valid_count == valid_before,
            "False start must not generate valid"
        );

        check_condition(
            error_count == error_before,
            "False start must not generate framing error"
        );

        check_condition(
            rx_data === saved_data,
            "Previous data must be retained"
        );

        check_condition(
            DUT.rx_state === RX_IDLE,
            "FSM must return RX_IDLE"
        );

        check_condition(
            rx_busy === 1'b0,
            "Busy must return LOW"
        );

        end_test;


        // -------------------------------------------------
        // RX-T35 : Invalid Stop Bit
        // -------------------------------------------------

        begin_test(
            35,
            "Framing error detection"
        );

        valid_before = valid_count;
        error_before = error_count;

        uart_send_bad_stop(8'h96);

        check_condition(
            error_count == error_before + 1,
            "Expected one framing error"
        );

        check_condition(
            valid_count == valid_before,
            "Invalid frame must not generate valid"
        );

        check_condition(
            rx_busy === 1'b0,
            "Receiver must not remain busy"
        );

        check_condition(
            DUT.rx_state === RX_IDLE,
            "Receiver must recover to RX_IDLE"
        );

        end_test;


        // -------------------------------------------------
        // RX-T36 : Error Pulse Width
        // -------------------------------------------------

        begin_test(
            36,
            "rx_error one-clock pulse width"
        );

        valid_before = valid_count;
        error_before = error_count;

        width_before = error_width_errors;

        uart_send_bad_stop(8'h69);

        check_condition(
            error_count == error_before + 1,
            "Exactly one error clock required"
        );

        check_condition(
            error_width_errors == width_before,
            "rx_error exceeds one clock"
        );

        check_condition(
            rx_error === 1'b0,
            "rx_error must return LOW"
        );

        check_condition(
            valid_count == valid_before,
            "Invalid frame must not generate valid"
        );

        end_test;


        // -------------------------------------------------
        // RX-T37 : Last Valid Data Retention
        // -------------------------------------------------

        begin_test(
            37,
            "Last valid data retained after framing error"
        );

        valid_before = valid_count;
        error_before = error_count;

        uart_send_byte(8'hA5);

        wait_clocks(5);

        check_condition(
            rx_data === 8'hA5,
            "Initial valid data mismatch"
        );

        check_condition(
            valid_count == valid_before + 1,
            "Initial valid frame missing"
        );

        check_condition(
            error_count == error_before,
            "Unexpected initial framing error"
        );

        valid_before = valid_count;
        error_before = error_count;

        uart_send_bad_stop(8'h5A);

        check_condition(
            rx_data === 8'hA5,
            "Invalid frame overwrote valid data"
        );

        check_condition(
            valid_count == valid_before,
            "Invalid frame generated valid"
        );

        check_condition(
            error_count == error_before + 1,
            "Framing error not detected"
        );

        end_test;


        // -------------------------------------------------
        // RX-T38 : Continuous LOW Input
        // -------------------------------------------------

        begin_test(
            38,
            "Continuous LOW and error repetition prevention"
        );

        saved_data = rx_data;

        valid_before = valid_count;
        error_before = error_count;

        UART_RX = 1'b0;

        #(BIT_PERIOD_NS * 30.0);

        wait_clocks(5);

        check_condition(
            error_count == error_before + 1,
            "Continuous LOW must generate only one error"
        );

        check_condition(
            valid_count == valid_before,
            "Continuous LOW must not generate valid"
        );

        check_condition(
            DUT.rx_state === RX_RECOVER,
            "FSM must remain RX_RECOVER"
        );

        check_condition(
            rx_busy === 1'b0,
            "Recovery state must not assert busy"
        );

        check_condition(
            rx_data === saved_data,
            "Previous valid data must be retained"
        );

        check_condition(
            rx_error === 1'b0,
            "Error pulse must not remain HIGH"
        );


        // Return UART line to idle.

        UART_RX = 1'b1;

        #(BIT_PERIOD_NS * 2.0);

        wait_clocks(5);

        check_condition(
            DUT.rx_state === RX_IDLE,
            "FSM must recover when UART returns HIGH"
        );

        end_test;


        // -------------------------------------------------
        // RX-T39 : Recovery After Framing Error
        // -------------------------------------------------

        begin_test(
            39,
            "Valid reception after framing error"
        );

        valid_before = valid_count;
        error_before = error_count;

        uart_send_bad_stop(8'hF0);

        check_condition(
            error_count == error_before + 1,
            "Expected framing error before recovery"
        );

        check_condition(
            valid_count == valid_before,
            "Invalid frame must not generate valid"
        );

        uart_send_byte(8'h3C);

        wait_clocks(5);

        check_condition(
            rx_data === 8'h3C,
            "Recovery data mismatch"
        );

        check_condition(
            valid_count == valid_before + 1,
            "Valid reception after recovery failed"
        );

        check_condition(
            error_count == error_before + 1,
            "Unexpected additional framing error"
        );

        check_condition(
            DUT.rx_state === RX_IDLE,
            "FSM must return RX_IDLE"
        );

        end_test;


        // -------------------------------------------------
        // RX-T40 : Valid and Error Mutual Exclusion
        // -------------------------------------------------

        begin_test(
            40,
            "Valid/error mutual exclusion and global pulse checks"
        );

        valid_before = valid_count;
        error_before = error_count;

        uart_send_byte(8'h55);

        uart_send_bad_stop(8'hAA);

        uart_send_byte(8'hC3);

        wait_clocks(5);

        check_condition(
            valid_count == valid_before + 2,
            "Expected two valid events"
        );

        check_condition(
            error_count == error_before + 1,
            "Expected one error event"
        );

        check_condition(
            simultaneous_errors == 0,
            "rx_valid and rx_error asserted together"
        );

        check_condition(
            valid_width_errors == 0,
            "Global rx_valid pulse width violation"
        );

        check_condition(
            error_width_errors == 0,
            "Global rx_error pulse width violation"
        );

        check_condition(
            rx_data === 8'hC3,
            "Final received data mismatch"
        );

        end_test;


        // =================================================
        // 24. FINAL VERIFICATION SUMMARY
        // =================================================

        wait_clocks(10);

        $display("");
        $display(
            "========================================"
        );

        $display(
            " FACT_UART_RX VERIFICATION SUMMARY"
        );

        $display(
            "========================================"
        );

        $display(
            " Expected Test Cases : %0d",
            TOTAL_TEST_CASES
        );

        $display(
            " Executed Test Cases : %0d",
            test_count
        );

        $display(
            " PASS Count          : %0d",
            pass_count
        );

        $display(
            " FAIL Count          : %0d",
            fail_count
        );

        $display(
            " UART Valid Events   : %0d",
            valid_count
        );

        $display(
            " UART Error Events   : %0d",
            error_count
        );

        $display(
            " Valid Width Errors  : %0d",
            valid_width_errors
        );

        $display(
            " Error Width Errors  : %0d",
            error_width_errors
        );

        $display(
            " Simultaneous Errors : %0d",
            simultaneous_errors
        );

        $display(
            "========================================"
        );


        if (
            (test_count == TOTAL_TEST_CASES) &&
            (pass_count == TOTAL_TEST_CASES) &&
            (fail_count == 0) &&
            (valid_width_errors == 0) &&
            (error_width_errors == 0) &&
            (simultaneous_errors == 0)
        )
        begin

            $display(
                " FINAL RESULT : ALL TESTS PASSED"
            );

            $display(
                " FACT_UART_RX : PASS"
            );

        end

        else
        begin

            $display(
                " FINAL RESULT : VERIFICATION FAILED"
            );

            $display(
                " FACT_UART_RX : FAIL"
            );

        end

        $display(
            "========================================"
        );

        $finish;

    end


    // =====================================================
    // 25. SIMULATION WATCHDOG
    // =====================================================
    //
    // Maximum simulation time : 20 ms
    //
    // Prevent infinite simulation if the main test
    // sequence does not complete.
    // =====================================================

    initial
    begin

        #20000000;

        $display("");
        $display(
            "[FATAL] SIMULATION WATCHDOG TIMEOUT"
        );

        $display(
            " FACT_UART_RX : FAIL"
        );

        $finish;

    end


endmodule


// =========================================================
// END OF FILE
// =========================================================
