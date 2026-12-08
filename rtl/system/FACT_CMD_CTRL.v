// =========================================================
// Project     : F.A.C.T.
// Module ID   : A-04
// File Name   : FACT_CMD_CTRL.v
// Version     : V1.0
// Date        : 2026.12.08
// Developer   : Developer A
// Language    : Verilog HDL-2001
// Tool        : Quartus II 13.0.1 SP1
// Status      : DRAFT
//
// Description
// ---------------------------------------------------------
// 1. Local Command Reception
// 2. Remote Command Reception
// 3. Remote Command Decoding
// 4. Command Validation
// 5. Command Priority Arbitration
// 6. Command Pulse Generation
// 7. Configuration Data Selection
// 8. Command Status Monitoring
//
// Command Priority
// ---------------------------------------------------------
// RESET > ERROR > STOP > START > CONFIG > PRODUCT
//
// Interface Assumptions
// ---------------------------------------------------------
// 1. All inputs are synchronous to CLK.
// 2. Local commands are one-clock event pulses.
// 3. remote_valid is a one-clock event pulse.
// 4. Remote configuration data is already decoded.
// 5. Lower-priority simultaneous commands are discarded.
// 6. FACT_FSM controls system-state transitions.
// 7. Configuration permission is checked externally.
// =========================================================


module FACT_CMD_CTRL
#(
    // =====================================================
    // 1. COMMAND CODE PARAMETERS
    // =====================================================

    parameter [7:0] CMD_NONE    = 8'h00,
    parameter [7:0] CMD_START   = 8'h01,
    parameter [7:0] CMD_STOP    = 8'h02,
    parameter [7:0] CMD_RESET   = 8'h03,
    parameter [7:0] CMD_PRODUCT = 8'h04,
    parameter [7:0] CMD_ERROR   = 8'h05,
    parameter [7:0] CMD_CONFIG  = 8'h06
)
(
    // =====================================================
    // 2. SYSTEM CLOCK AND RESET
    // =====================================================

    input  wire       CLK,
    input  wire       RESETN,


    // =====================================================
    // 3. LOCAL COMMAND INPUT
    // =====================================================

    input  wire       local_start,
    input  wire       local_stop,
    input  wire       local_reset,
    input  wire       local_product,
    input  wire       local_error,
    input  wire       local_config,

    input  wire [3:0] local_target,
    input  wire       local_motor_dir,
    input  wire       local_dir_update_en,


    // =====================================================
    // 4. REMOTE COMMAND INPUT
    // =====================================================

    input  wire       remote_valid,
    input  wire [7:0] remote_cmd,

    input  wire [3:0] remote_target,
    input  wire       remote_motor_dir,
    input  wire       remote_dir_update_en,


    // =====================================================
    // 5. FSM COMMAND OUTPUT
    // =====================================================

    output reg        cmd_start,
    output reg        cmd_stop,
    output reg        cmd_reset,
    output reg        cmd_product,
    output reg        cmd_error,


    // =====================================================
    // 6. CONFIGURATION COMMAND OUTPUT
    // =====================================================

    output reg        cmd_config,

    output reg  [3:0] target_value,
    output reg        motor_dir_req,
    output reg        dir_update_en,


    // =====================================================
    // 7. COMMAND MONITORING OUTPUT
    // =====================================================

    output reg        cmd_valid,
    output reg        cmd_invalid,
    output reg        cmd_conflict,
    output reg        cmd_source,
    output reg  [7:0] cmd_code

);


    // =====================================================
    // 8. INTERNAL COMMAND SIGNALS
    // =====================================================

    wire remote_start_req;
    wire remote_stop_req;
    wire remote_reset_req;
    wire remote_product_req;
    wire remote_error_req;
    wire remote_config_req;

    wire remote_invalid_req;

    wire start_req;
    wire stop_req;
    wire reset_req;
    wire product_req;
    wire error_req;
    wire config_req;

    wire [11:0] request_vector;

    reg  [3:0] request_count;

    integer i;


    // =====================================================
    // 9. REMOTE COMMAND DECODER
    // =====================================================

    assign remote_start_req =
        remote_valid && (remote_cmd == CMD_START);

    assign remote_stop_req =
        remote_valid && (remote_cmd == CMD_STOP);

    assign remote_reset_req =
        remote_valid && (remote_cmd == CMD_RESET);

    assign remote_product_req =
        remote_valid && (remote_cmd == CMD_PRODUCT);

    assign remote_error_req =
        remote_valid && (remote_cmd == CMD_ERROR);

    assign remote_config_req =
        remote_valid && (remote_cmd == CMD_CONFIG);


    // =====================================================
    // 10. REMOTE COMMAND VALIDATION
    // =====================================================

    assign remote_invalid_req =
        remote_valid &&
        !(
            remote_start_req   ||
            remote_stop_req    ||
            remote_reset_req   ||
            remote_product_req ||
            remote_error_req   ||
            remote_config_req
         );


    // =====================================================
    // 11. LOCAL / REMOTE COMMAND MERGE
    // =====================================================

    assign start_req =
        local_start | remote_start_req;

    assign stop_req =
        local_stop | remote_stop_req;

    assign reset_req =
        local_reset | remote_reset_req;

    assign product_req =
        local_product | remote_product_req;

    assign error_req =
        local_error | remote_error_req;

    assign config_req =
        local_config | remote_config_req;


    // =====================================================
    // 12. SIMULTANEOUS COMMAND DETECTION
    // =====================================================
    //
    // Count valid command requests from both sources.
    //
    // Two identical commands from different sources
    // are also treated as simultaneous requests.
    //
    // Invalid remote commands are not counted.
    // =====================================================

    assign request_vector = {

        local_reset,
        local_error,
        local_stop,
        local_start,
        local_config,
        local_product,

        remote_reset_req,
        remote_error_req,
        remote_stop_req,
        remote_start_req,
        remote_config_req,
        remote_product_req

    };


    always @(*)
    begin

        request_count = 4'd0;

        for (i = 0; i < 12; i = i + 1)
        begin

            if (request_vector[i])
            begin
                request_count = request_count + 4'd1;
            end

        end

    end


    // =====================================================
    // 13. COMMAND ARBITRATION AND OUTPUT REGISTER
    // =====================================================
    //
    // Priority:
    //
    // 1. RESET
    // 2. ERROR
    // 3. STOP
    // 4. START
    // 5. CONFIG
    // 6. PRODUCT
    //
    // cmd_source:
    //
    // 0 = Local Command
    // 1 = Remote Command
    //
    // Local source wins when the same command
    // is requested by both sources.
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        // -------------------------------------------------
        // 13.1. HARDWARE RESET
        // -------------------------------------------------

        if (!RESETN)
        begin

            cmd_start     <= 1'b0;
            cmd_stop      <= 1'b0;
            cmd_reset     <= 1'b0;
            cmd_product   <= 1'b0;
            cmd_error     <= 1'b0;
            cmd_config    <= 1'b0;

            target_value  <= 4'd0;
            motor_dir_req <= 1'b0;
            dir_update_en <= 1'b0;

            cmd_valid     <= 1'b0;
            cmd_invalid   <= 1'b0;
            cmd_conflict  <= 1'b0;
            cmd_source    <= 1'b0;
            cmd_code      <= CMD_NONE;

        end

        else
        begin

            // ---------------------------------------------
            // 13.2. DEFAULT OUTPUT
            // ---------------------------------------------
            //
            // Command outputs are cleared every clock.
            // A valid input event activates one command.
            // Configuration payload is retained.
            // ---------------------------------------------

            cmd_start     <= 1'b0;
            cmd_stop      <= 1'b0;
            cmd_reset     <= 1'b0;
            cmd_product   <= 1'b0;
            cmd_error     <= 1'b0;
            cmd_config    <= 1'b0;

            cmd_valid     <= 1'b0;
            cmd_source    <= 1'b0;
            cmd_code      <= CMD_NONE;

            dir_update_en <= 1'b0;


            // ---------------------------------------------
            // 13.3. COMMAND MONITORING
            // ---------------------------------------------

            cmd_invalid  <= remote_invalid_req;

            cmd_conflict <= (request_count > 4'd1);


            // ---------------------------------------------
            // 13.4. PRIORITY 1 : RESET
            // ---------------------------------------------

            if (reset_req)
            begin

                cmd_reset     <= 1'b1;

                cmd_valid     <= 1'b1;
                cmd_code      <= CMD_RESET;
                cmd_source    <= !local_reset;

                target_value  <= 4'd0;
                motor_dir_req <= 1'b0;
                dir_update_en <= 1'b0;

            end


            // ---------------------------------------------
            // 13.5. PRIORITY 2 : ERROR
            // ---------------------------------------------

            else if (error_req)
            begin

                cmd_error  <= 1'b1;

                cmd_valid  <= 1'b1;
                cmd_code   <= CMD_ERROR;
                cmd_source <= !local_error;

            end


            // ---------------------------------------------
            // 13.6. PRIORITY 3 : STOP
            // ---------------------------------------------

            else if (stop_req)
            begin

                cmd_stop   <= 1'b1;

                cmd_valid  <= 1'b1;
                cmd_code   <= CMD_STOP;
                cmd_source <= !local_stop;

            end


            // ---------------------------------------------
            // 13.7. PRIORITY 4 : START
            // ---------------------------------------------

            else if (start_req)
            begin

                cmd_start  <= 1'b1;

                cmd_valid  <= 1'b1;
                cmd_code   <= CMD_START;
                cmd_source <= !local_start;

            end


            // ---------------------------------------------
            // 13.8. PRIORITY 5 : CONFIG
            // ---------------------------------------------

            else if (config_req)
            begin

                cmd_config <= 1'b1;

                cmd_valid  <= 1'b1;
                cmd_code   <= CMD_CONFIG;


                // -----------------------------------------
                // Local CONFIG Priority
                // -----------------------------------------

                if (local_config)
                begin

                    cmd_source <= 1'b0;

                    target_value <=
                        local_target;

                    motor_dir_req <=
                        local_motor_dir;

                    dir_update_en <=
                        local_dir_update_en;

                end


                // -----------------------------------------
                // Remote CONFIG
                // -----------------------------------------

                else
                begin

                    cmd_source <= 1'b1;

                    target_value <=
                        remote_target;

                    motor_dir_req <=
                        remote_motor_dir;

                    dir_update_en <=
                        remote_dir_update_en;

                end

            end


            // ---------------------------------------------
            // 13.9. PRIORITY 6 : PRODUCT
            // ---------------------------------------------

            else if (product_req)
            begin

                cmd_product <= 1'b1;

                cmd_valid   <= 1'b1;
                cmd_code    <= CMD_PRODUCT;
                cmd_source  <= !local_product;

            end

        end

    end


endmodule


// =========================================================
// END OF FILE
// =========================================================
