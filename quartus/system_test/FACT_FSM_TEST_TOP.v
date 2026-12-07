//=============================================================================
// Project      : F.A.C.T. V1.0
// File Name    : FACT_FSM_TEST_TOP.v
// Module Name  : FACT_FSM_TEST_TOP
// Description  : FACT_FSM FPGA Hardware Verification TOP
// Developer    : Developer A
// Version      : V1.0
// Date         : 2026.12.07
// HDL          : Verilog-2001
// Board        : HBE-Combo III
//
// Revision History
//-----------------------------------------------------------------------------
// Version  Date        Description
// V1.0     2026.12.07  Initial hardware verification TOP
//=============================================================================

module FACT_FSM_TEST_TOP #(

    //=========================================================================
    // 01. Parameter Definition
    //=========================================================================

    parameter integer CLK_FREQ_HZ = 50000000,

    parameter integer DEBOUNCE_MS = 20,

    parameter BUTTON_ACTIVE_LOW = 1'b1,

    parameter SWITCH_ACTIVE_LOW = 1'b0,

    parameter LED_ACTIVE_LOW = 1'b0

)(
    //=========================================================================
    // 02. Clock and Reset
    //=========================================================================

    input  wire       CLK,
    input  wire       RESETN,

    //=========================================================================
    // 03. Board Button Inputs
    //=========================================================================

    input  wire       BTN_START,
    input  wire       BTN_STOP,
    input  wire       BTN_PRODUCT,
    input  wire       BTN_ERROR,
    input  wire       BTN_RESET,

    //=========================================================================
    // 04. Board Switch Inputs
    //=========================================================================

    input  wire [3:0] BUS_SW,

    //=========================================================================
    // 05. Board LED Outputs
    //=========================================================================

    output wire [7:0] LED
);

    //=========================================================================
    // 06. State Definition
    //=========================================================================

    localparam [2:0] STATE_IDLE  = 3'b000;
    localparam [2:0] STATE_RUN   = 3'b001;
    localparam [2:0] STATE_STOP  = 3'b010;
    localparam [2:0] STATE_DONE  = 3'b011;
    localparam [2:0] STATE_ERROR = 3'b100;


    //=========================================================================
    // 07. Debounce Parameter Definition
    //=========================================================================

    localparam integer DEBOUNCE_CYCLES_RAW =
        (CLK_FREQ_HZ / 1000) * DEBOUNCE_MS;

    localparam integer DEBOUNCE_CYCLES =
        (DEBOUNCE_CYCLES_RAW < 1) ?
        1 : DEBOUNCE_CYCLES_RAW;


    //=========================================================================
    // 08. Counter Width Function
    //=========================================================================

    function integer calc_width;

        input integer value;

        integer temp;

        begin

            temp = value - 1;

            calc_width = 0;

            while (temp > 0)
            begin
                calc_width = calc_width + 1;
                temp = temp >> 1;
            end

            if (calc_width < 1)
                calc_width = 1;

        end

    endfunction


    localparam integer DEBOUNCE_WIDTH =
        calc_width(DEBOUNCE_CYCLES);


    //=========================================================================
    // 09. Internal Signal Declaration
    //=========================================================================

    // Reset synchronization

    reg [1:0] reset_sync;

    wire resetn_internal;


    // Button input signals

    wire [4:0] button_raw;

    wire [4:0] button_normalized;

    reg  [4:0] button_sync_ff1;

    reg  [4:0] button_sync_ff2;

    reg  [4:0] button_stable;

    reg  [4:0] button_previous;

    wire [4:0] button_pulse;


    // Debounce counters

    reg [DEBOUNCE_WIDTH-1:0] debounce_counter [0:4];

    integer i;


    // Switch synchronization

    wire [3:0] switch_normalized;

    reg  [3:0] switch_sync_ff1;

    reg  [3:0] switch_sync_ff2;


    // FSM command signals

    wire cmd_start;

    wire cmd_stop;

    wire cmd_product;

    wire cmd_error;

    wire cmd_reset;


    // Virtual target and count registers

    reg [3:0] target_count;

    reg [3:0] current_count;

    wire [4:0] next_count;


    // Virtual ALU status signals

    wire target_valid;

    wire target_reached;

    wire next_reached;


    // FACT_FSM outputs

    wire [2:0] system_state;

    wire motor_enable;

    wire count_update_en;

    wire config_en;

    wire done_pulse;

    wire error_pulse;


    // Event sticky flags

    reg done_event_latched;

    reg error_event_latched;


    // LED logical output

    wire [7:0] led_internal;


    //=========================================================================
    // 10. Reset Synchronizer
    //=========================================================================
    //
    // Asynchronous assertion
    // Synchronous deassertion
    //
    //=========================================================================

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


    assign resetn_internal = reset_sync[1];


    //=========================================================================
    // 11. Button Input Mapping
    //=========================================================================

    assign button_raw = {

        BTN_RESET,

        BTN_ERROR,

        BTN_PRODUCT,

        BTN_STOP,

        BTN_START

    };


    //=========================================================================
    // 12. Button Polarity Normalization
    //=========================================================================

    assign button_normalized =

        BUTTON_ACTIVE_LOW ?

        ~button_raw :

        button_raw;


    //=========================================================================
    // 13. Button Input Synchronizer
    //=========================================================================

    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            button_sync_ff1 <= 5'b00000;

            button_sync_ff2 <= 5'b00000;

        end

        else
        begin

            button_sync_ff1 <= button_normalized;

            button_sync_ff2 <= button_sync_ff1;

        end

    end


    //=========================================================================
    // 14. Button Debounce Logic
    //=========================================================================

    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            button_stable <= 5'b00000;

            for (i = 0; i < 5; i = i + 1)
            begin

                debounce_counter[i] <=
                    {DEBOUNCE_WIDTH{1'b0}};

            end

        end

        else
        begin

            for (i = 0; i < 5; i = i + 1)
            begin

                if (button_sync_ff2[i] ==
                    button_stable[i])
                begin

                    debounce_counter[i] <=
                        {DEBOUNCE_WIDTH{1'b0}};

                end

                else
                begin

                    if (debounce_counter[i] ==
                        DEBOUNCE_CYCLES - 1)
                    begin

                        button_stable[i] <=
                            button_sync_ff2[i];

                        debounce_counter[i] <=
                            {DEBOUNCE_WIDTH{1'b0}};

                    end

                    else
                    begin

                        debounce_counter[i] <=
                            debounce_counter[i] + 1'b1;

                    end

                end

            end

        end

    end


    //=========================================================================
    // 15. Button Previous State Register
    //=========================================================================

    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            button_previous <= 5'b00000;

        end

        else
        begin

            button_previous <= button_stable;

        end

    end


    //=========================================================================
    // 16. One Clock Pulse Generation
    //=========================================================================

    assign button_pulse =

        button_stable & ~button_previous;


    //=========================================================================
    // 17. FSM Command Mapping
    //=========================================================================

    assign cmd_start   = button_pulse[0];

    assign cmd_stop    = button_pulse[1];

    assign cmd_product = button_pulse[2];

    assign cmd_error   = button_pulse[3];

    assign cmd_reset   = button_pulse[4];


    //=========================================================================
    // 18. Switch Polarity Normalization
    //=========================================================================

    assign switch_normalized =

        SWITCH_ACTIVE_LOW ?

        ~BUS_SW :

        BUS_SW;


    //=========================================================================
    // 19. Switch Input Synchronizer
    //=========================================================================

    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            switch_sync_ff1 <= 4'b0000;

            switch_sync_ff2 <= 4'b0000;

        end

        else
        begin

            switch_sync_ff1 <= switch_normalized;

            switch_sync_ff2 <= switch_sync_ff1;

        end

    end


    //=========================================================================
    // 20. Virtual Target Count Register
    //=========================================================================
    //
    // Target count can be changed only when configuration
    // is enabled by FACT_FSM.
    //
    //=========================================================================

    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            target_count <= 4'd0;

        end

        else if (cmd_reset)
        begin

            target_count <= 4'd0;

        end

        else if (config_en)
        begin

            target_count <= switch_sync_ff2;

        end

    end


    //=========================================================================
    // 21. Virtual Current Count Register
    //=========================================================================

    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            current_count <= 4'd0;

        end

        else if (cmd_reset)
        begin

            current_count <= 4'd0;

        end

        else if (count_update_en)
        begin

            if (current_count < 4'd15)
            begin

                current_count <= current_count + 1'b1;

            end

        end

    end


    //=========================================================================
    // 22. Virtual ALU Logic
    //=========================================================================

    assign next_count =

        {1'b0, current_count} + 5'd1;


    assign target_valid =

        (target_count != 4'd0);


    assign target_reached =

        target_valid &&

        (current_count >= target_count);


    assign next_reached =

        target_valid &&

        (next_count >= {1'b0, target_count});


    //=========================================================================
    // 23. FACT_FSM DUT Instance
    //=========================================================================

    FACT_FSM U_FACT_FSM (

        // Clock and Reset

        .CLK             (CLK),

        .RESETN          (resetn_internal),


        // Command Inputs

        .cmd_start       (cmd_start),

        .cmd_stop        (cmd_stop),

        .cmd_reset       (cmd_reset),

        .cmd_product     (cmd_product),

        .cmd_error       (cmd_error),


        // ALU Status Inputs

        .target_valid    (target_valid),

        .target_reached  (target_reached),

        .next_reached    (next_reached),


        // System State Output

        .system_state    (system_state),


        // Control Outputs

        .motor_enable    (motor_enable),

        .count_update_en (count_update_en),

        .config_en       (config_en),


        // Event Pulse Outputs

        .done_pulse      (done_pulse),

        .error_pulse     (error_pulse)

    );


    //=========================================================================
    // 24. DONE and ERROR Event Sticky Flags
    //=========================================================================

    always @(posedge CLK or negedge resetn_internal)
    begin

        if (!resetn_internal)
        begin

            done_event_latched  <= 1'b0;

            error_event_latched <= 1'b0;

        end

        else if (cmd_reset)
        begin

            done_event_latched  <= 1'b0;

            error_event_latched <= 1'b0;

        end

        else
        begin

            if (done_pulse)
            begin

                done_event_latched <= 1'b1;

            end


            if (error_pulse)
            begin

                error_event_latched <= 1'b1;

            end

        end

    end


    //=========================================================================
    // 25. LED State Decoder
    //=========================================================================

    // LED1 : IDLE State

    assign led_internal[0] =

        resetn_internal &&

        (system_state == STATE_IDLE);


    // LED2 : RUN State

    assign led_internal[1] =

        resetn_internal &&

        (system_state == STATE_RUN);


    // LED3 : STOP State

    assign led_internal[2] =

        resetn_internal &&

        (system_state == STATE_STOP);


    // LED4 : DONE State

    assign led_internal[3] =

        resetn_internal &&

        (system_state == STATE_DONE);


    // LED5 : ERROR State

    assign led_internal[4] =

        resetn_internal &&

        (system_state == STATE_ERROR);


    // LED6 : Motor Enable

    assign led_internal[5] =

        resetn_internal &&

        motor_enable;


    // LED7 : DONE Event History

    assign led_internal[6] =

        resetn_internal &&

        done_event_latched;


    // LED8 : ERROR Event History

    assign led_internal[7] =

        resetn_internal &&

        error_event_latched;


    //=========================================================================
    // 26. LED Output Polarity
    //=========================================================================

    assign LED =

        LED_ACTIVE_LOW ?

        ~led_internal :

        led_internal;


endmodule

//=============================================================================
// End of File
//=============================================================================
