//=============================================================================
// Project      : F.A.C.T. V1.0
// File Name    : FACT_FSM.v
// Module Name  : FACT_FSM
// Description  : System Finite State Machine
// Developer    : Developer A
// Version      : V1.0
// Date         : 2026.12.07
// HDL          : Verilog-2001
//
// Revision History
//-----------------------------------------------------------------------------
// Version  Date        Description
// V1.0     2026.12.07  Initial RTL implementation
//=============================================================================

module FACT_FSM (
    //-------------------------------------------------------------------------
    // Clock and Reset
    //-------------------------------------------------------------------------
    input  wire       CLK,
    input  wire       RESETN,

    //-------------------------------------------------------------------------
    // Command Inputs
    //-------------------------------------------------------------------------
    input  wire       cmd_start,
    input  wire       cmd_stop,
    input  wire       cmd_reset,
    input  wire       cmd_product,
    input  wire       cmd_error,

    //-------------------------------------------------------------------------
    // ALU Status Inputs
    //-------------------------------------------------------------------------
    input  wire       target_valid,
    input  wire       target_reached,
    input  wire       next_reached,

    //-------------------------------------------------------------------------
    // System State Output
    //-------------------------------------------------------------------------
    output reg  [2:0] system_state,

    //-------------------------------------------------------------------------
    // Control Outputs
    //-------------------------------------------------------------------------
    output wire       motor_enable,
    output wire       count_update_en,
    output wire       config_en,

    //-------------------------------------------------------------------------
    // Event Pulse Outputs
    //-------------------------------------------------------------------------
    output reg        done_pulse,
    output reg        error_pulse
);

    //=========================================================================
    // 01. State Definition
    //=========================================================================

    localparam [2:0] STATE_IDLE  = 3'b000;
    localparam [2:0] STATE_RUN   = 3'b001;
    localparam [2:0] STATE_STOP  = 3'b010;
    localparam [2:0] STATE_DONE  = 3'b011;
    localparam [2:0] STATE_ERROR = 3'b100;


    //=========================================================================
    // 02. Internal Signal Declaration
    //=========================================================================

    reg [2:0] next_state;


    //=========================================================================
    // 03. State Register
    //=========================================================================

    always @(posedge CLK or negedge RESETN)
    begin
        if (!RESETN)
        begin
            system_state <= STATE_IDLE;
        end
        else
        begin
            system_state <= next_state;
        end
    end


    //=========================================================================
    // 04. Next State Logic
    //=========================================================================

    always @(*)
    begin
        // Default: Hold current state
        next_state = system_state;

        // Priority 1: Logical RESET
        if (cmd_reset)
        begin
            next_state = STATE_IDLE;
        end

        // Priority 2: ERROR
        else if (cmd_error)
        begin
            next_state = STATE_ERROR;
        end

        else
        begin
            case (system_state)

                //-------------------------------------------------------------
                // IDLE State
                //-------------------------------------------------------------
                STATE_IDLE:
                begin
                    if (cmd_stop)
                    begin
                        next_state = STATE_IDLE;
                    end
                    else if (cmd_start &&
                             target_valid &&
                             !target_reached)
                    begin
                        next_state = STATE_RUN;
                    end
                end


                //-------------------------------------------------------------
                // RUN State
                //-------------------------------------------------------------
                STATE_RUN:
                begin
                    if (cmd_stop)
                    begin
                        next_state = STATE_STOP;
                    end
                    else if (target_valid &&
                             target_reached)
                    begin
                        next_state = STATE_DONE;
                    end
                    else if (count_update_en &&
                             next_reached)
                    begin
                        next_state = STATE_DONE;
                    end
                end


                //-------------------------------------------------------------
                // STOP State
                //-------------------------------------------------------------
                STATE_STOP:
                begin
                    if (cmd_stop)
                    begin
                        next_state = STATE_STOP;
                    end
                    else if (cmd_start &&
                             target_valid &&
                             !target_reached)
                    begin
                        next_state = STATE_RUN;
                    end
                end


                //-------------------------------------------------------------
                // DONE State
                //-------------------------------------------------------------
                STATE_DONE:
                begin
                    next_state = STATE_DONE;
                end


                //-------------------------------------------------------------
                // ERROR State
                //-------------------------------------------------------------
                STATE_ERROR:
                begin
                    next_state = STATE_ERROR;
                end


                //-------------------------------------------------------------
                // Invalid State Recovery
                //-------------------------------------------------------------
                default:
                begin
                    next_state = STATE_ERROR;
                end

            endcase
        end
    end


    //=========================================================================
    // 05. Motor Enable Logic
    //=========================================================================

    assign motor_enable =
        RESETN &&
        (system_state == STATE_RUN);


    //=========================================================================
    // 06. Count Update Enable Logic
    //=========================================================================

    assign count_update_en =
        RESETN                         &&
        (system_state == STATE_RUN)    &&
        cmd_product                    &&
        target_valid                   &&
        !target_reached                &&
        !cmd_reset                     &&
        !cmd_error                     &&
        !cmd_stop;


    //=========================================================================
    // 07. Configuration Enable Logic
    //=========================================================================

    assign config_en =
        RESETN &&
        (system_state == STATE_IDLE);


    //=========================================================================
    // 08. Event Pulse Generation
    //=========================================================================

    always @(posedge CLK or negedge RESETN)
    begin
        if (!RESETN)
        begin
            done_pulse  <= 1'b0;
            error_pulse <= 1'b0;
        end
        else
        begin
            // Default: Clear event pulses
            done_pulse  <= 1'b0;
            error_pulse <= 1'b0;

            // DONE state entry detection
            if ((system_state != STATE_DONE) &&
                (next_state == STATE_DONE))
            begin
                done_pulse <= 1'b1;
            end

            // ERROR state entry detection
            if ((system_state != STATE_ERROR) &&
                (next_state == STATE_ERROR))
            begin
                error_pulse <= 1'b1;
            end
        end
    end

endmodule

//=============================================================================
// End of File
//=============================================================================
