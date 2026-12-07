/* =========================================================
 * Project     : F.A.C.T.
 * Description : PIEZO Alarm Controller
 * File Name   : FACT_PIEZO_CTRL.v
 * Module Name : FACT_PIEZO_CTRL
 * Version     : V1.0
 * Date        : 2026.12.07
 * Developer   : Developer B
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Tool        : Quartus II 13.0.1 SP1
 * Status      : DRAFT
 *
 * Function
 * ---------------------------------------------------------
 * 1. DONE alarm generation
 * 2. ERROR alarm generation
 * 3. Parameter-based tone frequency control
 * 4. Parameter-based alarm duration control
 * 5. ERROR alarm repetition control
 * 6. ERROR alarm priority
 * 7. Active-low hardware reset
 * 8. Active-high logical reset
 * 9. Invalid parameter protection
 *
 * Design Rule
 * ---------------------------------------------------------
 * 1. Single system clock architecture
 * 2. Clock enable based operation
 * 3. No gated clock generation
 * 4. No SystemVerilog-specific syntax
 * 5. Event detection on system clock
 *
 * Reference
 * ---------------------------------------------------------
 * FACT_09_RTL_Interface_Definition.md
 * FACT_10_RTL_Design_Standard.md
 * FACT_11_RTL_Verification_Plan.md
 * FACT_TIMER.v
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial RTL design
 * ========================================================= */

module FACT_PIEZO_CTRL #(

    // =====================================================
    // 1. PARAMETER DEFINITION
    // =====================================================

    parameter integer PIEZO_TICK_HZ      = 10000,

    parameter integer DONE_TONE_HZ       = 1000,
    parameter integer DONE_DURATION_MS   = 500,

    parameter integer ERROR_TONE_HZ      = 500,
    parameter integer ERROR_ON_MS        = 200,
    parameter integer ERROR_OFF_MS       = 200,
    parameter integer ERROR_REPEAT_COUNT = 3,

    parameter PIEZO_IDLE_LEVEL           = 1'b0

)(

    // =====================================================
    // 2. INPUT PORT
    // =====================================================

    input wire CLK,
    input wire RESETN,

    input wire cmd_reset,
    input wire piezo_tick_en,

    input wire done_pulse,
    input wire error_pulse,

    // =====================================================
    // 3. OUTPUT PORT
    // =====================================================

    output reg PIEZO

);

    // =====================================================
    // 4. SAFE HALF PERIOD FUNCTION
    // =====================================================

    function integer calc_half_period;

        input integer tick_hz;
        input integer tone_hz;

        begin

            if ((tick_hz <= 0) ||
                (tone_hz <= 0) ||
                (tone_hz > (tick_hz / 2)))

                calc_half_period = 1;

            else

                calc_half_period =
                    (tick_hz / 2) / tone_hz;

        end

    endfunction


    // =====================================================
    // 5. SAFE DURATION FUNCTION
    // =====================================================

    function [63:0] calc_duration;

        input integer tick_hz;
        input integer duration_ms;

        reg [63:0] product;

        begin

            product = 64'd0;

            if ((tick_hz <= 0) ||
                (duration_ms <= 0))

                calc_duration = 64'd1;

            else
            begin

                product = tick_hz;
                product = product * duration_ms;

                calc_duration = product / 64'd1000;

                if (calc_duration == 64'd0)
                    calc_duration = 64'd1;

            end

        end

    endfunction


    // =====================================================
    // 6. COUNTER WIDTH FUNCTION
    // =====================================================

    function integer calc_width;

        input [63:0] count;

        reg [63:0] value;

        begin

            if (count <= 64'd1)

                calc_width = 1;

            else
            begin

                value = count - 64'd1;

                calc_width = 0;

                while (value != 64'd0)
                begin

                    value = value >> 1;

                    calc_width = calc_width + 1;

                end

            end

        end

    endfunction


    // =====================================================
    // 7. MAXIMUM VALUE FUNCTION
    // =====================================================

    function [63:0] max_value;

        input [63:0] value_a;
        input [63:0] value_b;

        begin

            if (value_a >= value_b)

                max_value = value_a;

            else

                max_value = value_b;

        end

    endfunction


    // =====================================================
    // 8. LOCAL PARAMETER DEFINITION
    // =====================================================

    localparam integer DONE_HALF_TICKS =
        calc_half_period(
            PIEZO_TICK_HZ,
            DONE_TONE_HZ
        );

    localparam integer ERROR_HALF_TICKS =
        calc_half_period(
            PIEZO_TICK_HZ,
            ERROR_TONE_HZ
        );

    localparam [63:0] DONE_DURATION_TICKS =
        calc_duration(
            PIEZO_TICK_HZ,
            DONE_DURATION_MS
        );

    localparam [63:0] ERROR_ON_TICKS =
        calc_duration(
            PIEZO_TICK_HZ,
            ERROR_ON_MS
        );

    localparam [63:0] ERROR_OFF_TICKS =
        calc_duration(
            PIEZO_TICK_HZ,
            ERROR_OFF_MS
        );


    // =====================================================
    // 9. COUNTER WIDTH DEFINITION
    // =====================================================

    localparam integer TONE_CNT_WIDTH =
        calc_width(
            max_value(
                DONE_HALF_TICKS,
                ERROR_HALF_TICKS
            )
        );

    localparam integer DURATION_CNT_WIDTH =
        calc_width(
            max_value(
                DONE_DURATION_TICKS,
                max_value(
                    ERROR_ON_TICKS,
                    ERROR_OFF_TICKS
                )
            )
        );

    localparam integer SAFE_REPEAT_COUNT =
        (ERROR_REPEAT_COUNT > 0) ?
         ERROR_REPEAT_COUNT : 1;

    localparam integer REPEAT_CNT_WIDTH =
        calc_width(SAFE_REPEAT_COUNT);


    // =====================================================
    // 10. COUNTER LIMIT DEFINITION
    // =====================================================

    localparam [TONE_CNT_WIDTH-1:0]
        DONE_TONE_LIMIT = DONE_HALF_TICKS - 1;

    localparam [TONE_CNT_WIDTH-1:0]
        ERROR_TONE_LIMIT = ERROR_HALF_TICKS - 1;

    localparam [DURATION_CNT_WIDTH-1:0]
        DONE_DURATION_LIMIT =
            DONE_DURATION_TICKS - 64'd1;

    localparam [DURATION_CNT_WIDTH-1:0]
        ERROR_ON_LIMIT =
            ERROR_ON_TICKS - 64'd1;

    localparam [DURATION_CNT_WIDTH-1:0]
        ERROR_OFF_LIMIT =
            ERROR_OFF_TICKS - 64'd1;

    localparam [REPEAT_CNT_WIDTH-1:0]
        ERROR_REPEAT_LIMIT = SAFE_REPEAT_COUNT - 1;


    // =====================================================
    // 11. PARAMETER VALIDATION
    // =====================================================

    localparam PARAM_VALID =

        (PIEZO_TICK_HZ > 0) &&

        (DONE_TONE_HZ > 0) &&
        (DONE_TONE_HZ <= (PIEZO_TICK_HZ / 2)) &&

        (ERROR_TONE_HZ > 0) &&
        (ERROR_TONE_HZ <= (PIEZO_TICK_HZ / 2)) &&

        (DONE_DURATION_MS > 0) &&
        (ERROR_ON_MS > 0) &&
        (ERROR_OFF_MS > 0) &&

        (ERROR_REPEAT_COUNT > 0);


    // =====================================================
    // 12. FSM STATE DEFINITION
    // =====================================================

    localparam [1:0] S_IDLE      = 2'b00;
    localparam [1:0] S_DONE      = 2'b01;
    localparam [1:0] S_ERROR_ON  = 2'b10;
    localparam [1:0] S_ERROR_OFF = 2'b11;


    // =====================================================
    // 13. INTERNAL REGISTER DEFINITION
    // =====================================================

    reg [1:0] sound_state;

    reg [TONE_CNT_WIDTH-1:0]
        tone_cnt;

    reg [DURATION_CNT_WIDTH-1:0]
        duration_cnt;

    reg [REPEAT_CNT_WIDTH-1:0]
        repeat_cnt;

    reg done_pulse_d;
    reg error_pulse_d;


    // =====================================================
    // 14. INTERNAL WIRE DEFINITION
    // =====================================================

    wire done_event;
    wire error_event;
    wire error_active;

    assign done_event =
        done_pulse & ~done_pulse_d;

    assign error_event =
        error_pulse & ~error_pulse_d;

    assign error_active =
        (sound_state == S_ERROR_ON) ||
        (sound_state == S_ERROR_OFF);


    // =====================================================
    // 15. EVENT EDGE DETECTION
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        if (!RESETN)
        begin

            done_pulse_d  <= 1'b0;
            error_pulse_d <= 1'b0;

        end

        else
        begin

            done_pulse_d  <= done_pulse;
            error_pulse_d <= error_pulse;

        end

    end


    // =====================================================
    // 16. PIEZO SOUND CONTROL
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin

        // -------------------------------------------------
        // 16.1. HARDWARE RESET
        // -------------------------------------------------

        if (!RESETN)
        begin

            sound_state  <= S_IDLE;

            tone_cnt     <= {TONE_CNT_WIDTH{1'b0}};
            duration_cnt <= {DURATION_CNT_WIDTH{1'b0}};
            repeat_cnt   <= {REPEAT_CNT_WIDTH{1'b0}};

            PIEZO        <= PIEZO_IDLE_LEVEL;

        end


        // -------------------------------------------------
        // 16.2. LOGICAL RESET / INVALID PARAMETER
        // -------------------------------------------------

        else if (cmd_reset || !PARAM_VALID)
        begin

            sound_state  <= S_IDLE;

            tone_cnt     <= {TONE_CNT_WIDTH{1'b0}};
            duration_cnt <= {DURATION_CNT_WIDTH{1'b0}};
            repeat_cnt   <= {REPEAT_CNT_WIDTH{1'b0}};

            PIEZO        <= PIEZO_IDLE_LEVEL;

        end


        // -------------------------------------------------
        // 16.3. ERROR EVENT PRIORITY
        // -------------------------------------------------

        else if (error_event && !error_active)
        begin

            sound_state  <= S_ERROR_ON;

            tone_cnt     <= {TONE_CNT_WIDTH{1'b0}};
            duration_cnt <= {DURATION_CNT_WIDTH{1'b0}};
            repeat_cnt   <= {REPEAT_CNT_WIDTH{1'b0}};

            PIEZO        <= PIEZO_IDLE_LEVEL;

        end


        // -------------------------------------------------
        // 16.4. NORMAL STATE OPERATION
        // -------------------------------------------------

        else
        begin

            case (sound_state)

                // =========================================
                // STATE : IDLE
                // =========================================

                S_IDLE:
                begin

                    tone_cnt     <= {TONE_CNT_WIDTH{1'b0}};
                    duration_cnt <= {DURATION_CNT_WIDTH{1'b0}};
                    repeat_cnt   <= {REPEAT_CNT_WIDTH{1'b0}};

                    PIEZO        <= PIEZO_IDLE_LEVEL;

                    if (done_event)
                    begin

                        sound_state <= S_DONE;

                    end

                end


                // =========================================
                // STATE : DONE ALARM
                // =========================================

                S_DONE:
                begin

                    if (piezo_tick_en)
                    begin

                        // DONE duration complete

                        if (duration_cnt ==
                            DONE_DURATION_LIMIT)
                        begin

                            sound_state <= S_IDLE;

                            duration_cnt <=
                                {DURATION_CNT_WIDTH{1'b0}};

                            tone_cnt <=
                                {TONE_CNT_WIDTH{1'b0}};

                            PIEZO <= PIEZO_IDLE_LEVEL;

                        end

                        else
                        begin

                            duration_cnt <=
                                duration_cnt + 1'b1;

                            // DONE tone generation

                            if (tone_cnt ==
                                DONE_TONE_LIMIT)
                            begin

                                tone_cnt <=
                                    {TONE_CNT_WIDTH{1'b0}};

                                PIEZO <= ~PIEZO;

                            end

                            else
                            begin

                                tone_cnt <= tone_cnt + 1'b1;

                            end

                        end

                    end

                end


                // =========================================
                // STATE : ERROR ALARM ON
                // =========================================

                S_ERROR_ON:
                begin

                    if (piezo_tick_en)
                    begin

                        // ERROR ON duration complete

                        if (duration_cnt ==
                            ERROR_ON_LIMIT)
                        begin

                            sound_state <= S_ERROR_OFF;

                            duration_cnt <=
                                {DURATION_CNT_WIDTH{1'b0}};

                            tone_cnt <=
                                {TONE_CNT_WIDTH{1'b0}};

                            PIEZO <= PIEZO_IDLE_LEVEL;

                        end

                        else
                        begin

                            duration_cnt <=
                                duration_cnt + 1'b1;

                            // ERROR tone generation

                            if (tone_cnt ==
                                ERROR_TONE_LIMIT)
                            begin

                                tone_cnt <=
                                    {TONE_CNT_WIDTH{1'b0}};

                                PIEZO <= ~PIEZO;

                            end

                            else
                            begin

                                tone_cnt <= tone_cnt + 1'b1;

                            end

                        end

                    end

                end


                // =========================================
                // STATE : ERROR ALARM OFF
                // =========================================

                S_ERROR_OFF:
                begin

                    PIEZO <= PIEZO_IDLE_LEVEL;

                    tone_cnt <=
                        {TONE_CNT_WIDTH{1'b0}};

                    if (piezo_tick_en)
                    begin

                        // ERROR OFF duration complete

                        if (duration_cnt ==
                            ERROR_OFF_LIMIT)
                        begin

                            duration_cnt <=
                                {DURATION_CNT_WIDTH{1'b0}};

                            // All repetitions complete

                            if (repeat_cnt ==
                                ERROR_REPEAT_LIMIT)
                            begin

                                sound_state <= S_IDLE;

                                repeat_cnt <=
                                    {REPEAT_CNT_WIDTH{1'b0}};

                            end

                            // Start next ERROR alarm

                            else
                            begin

                                repeat_cnt <=
                                    repeat_cnt + 1'b1;

                                sound_state <= S_ERROR_ON;

                            end

                        end

                        else
                        begin

                            duration_cnt <=
                                duration_cnt + 1'b1;

                        end

                    end

                end


                // =========================================
                // DEFAULT : SAFE RECOVERY
                // =========================================

                default:
                begin

                    sound_state <= S_IDLE;

                    tone_cnt <=
                        {TONE_CNT_WIDTH{1'b0}};

                    duration_cnt <=
                        {DURATION_CNT_WIDTH{1'b0}};

                    repeat_cnt <=
                        {REPEAT_CNT_WIDTH{1'b0}};

                    PIEZO <= PIEZO_IDLE_LEVEL;

                end

            endcase

        end

    end

endmodule
