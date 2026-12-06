/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_STEP_MOTOR_TEST_TOP.v
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer B
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Tool        : Quartus II 13.0.1 SP1
 * Status      : DRAFT
 *
 * Function
 * ---------------------------------------------------------
 * 1. Independent Step Motor Hardware Test
 * 2. FACT_TIMER Integration
 * 3. FACT_STEP_MOTOR Integration
 * 4. Reset Synchronization
 * 5. BUS Switch Synchronization
 * 6. Motor START / STOP Control
 * 7. CW / CCW Direction Control
 * 8. Half Step Motor Output
 * 9. LED Status Display
 * 10. Restart Interlock After Reset
 *
 * Revision History
 * ---------------------------------------------------------
 * V1.0 : Initial Hardware Test Top-Level Design
 *
 * Hardware Assumptions
 * ---------------------------------------------------------
 * CLK_FREQ_HZ = 50 MHz (Must be verified)
 * BUS SW      = Active High (Must be verified)
 * LED         = Active High (Must be verified)
 * Motor Dir 0 = CW  (Must be verified)
 * Motor Dir 1 = CCW (Must be verified)
 * ========================================================= */

module FACT_STEP_MOTOR_TEST_TOP
#(
    parameter CLK_FREQ_HZ = 50000000,
    parameter MOTOR_STEP_HZ = 100
)
(
    // =====================================================
    // 1. SYSTEM INPUT PORT
    // =====================================================

    input wire CLK,
    input wire RESETN,

    // =====================================================
    // 2. BUS SWITCH INPUT PORT
    // =====================================================

    input wire [7:0] BUS_SW,

    // =====================================================
    // 3. STEP MOTOR OUTPUT PORT
    // =====================================================

    output wire [3:0] MOTOR_DATA,

    // =====================================================
    // 4. LED OUTPUT PORT
    // =====================================================

    output wire [7:0] LED
);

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

            reset_sync <= {reset_sync[0], 1'b1};

        end

    end

    assign resetn_sync = reset_sync[1];


    // =====================================================
    // 6. INTERNAL SIGNAL DECLARATION
    // =====================================================

    wire debounce_en;
    wire scan_en;
    wire motor_step_en;
    wire piezo_tick_en;
    wire lcd_tick_en;

    wire motor_enable;
    wire motor_dir;

    reg [1:0] bus_sw_meta;
    reg [1:0] bus_sw_sync;

    reg [1:0] sw_valid_pipe;

    reg start_armed;


    // =====================================================
    // 7. BUS SWITCH SYNCHRONIZER
    // =====================================================

    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            bus_sw_meta <= 2'b00;
            bus_sw_sync <= 2'b00;

            sw_valid_pipe <= 2'b00;

        end

        else
        begin

            bus_sw_meta <= BUS_SW[1:0];
            bus_sw_sync <= bus_sw_meta;

            sw_valid_pipe <= {sw_valid_pipe[0], 1'b1};

        end

    end


    // =====================================================
    // 8. RESTART INTERLOCK
    // =====================================================
    // Motor cannot restart automatically after RESET.
    // SW1 must first be observed in the OFF position.
    // =====================================================

    always @(posedge CLK or negedge resetn_sync)
    begin

        if (!resetn_sync)
        begin

            start_armed <= 1'b0;

        end

        else
        begin

            if (sw_valid_pipe[1] && !bus_sw_sync[0])
            begin

                start_armed <= 1'b1;

            end

        end

    end


    // =====================================================
    // 9. MOTOR CONTROL SIGNAL
    // =====================================================
    // BUS SW1 : START / STOP
    // BUS SW2 : CW / CCW
    // =====================================================

    assign motor_enable =
        resetn_sync &&
        start_armed &&
        bus_sw_sync[0];

    assign motor_dir = bus_sw_sync[1];


    // =====================================================
    // 10. FACT_TIMER INSTANCE
    // =====================================================

    FACT_TIMER
    #(
        .CLK_FREQ_HZ       (CLK_FREQ_HZ),
        .DEBOUNCE_TICK_HZ  (1000),
        .SEG_SCAN_HZ       (1000),
        .MOTOR_STEP_HZ     (MOTOR_STEP_HZ),
        .PIEZO_TICK_HZ     (10000),
        .LCD_TICK_HZ       (1000000)
    )
    u_fact_timer
    (
        .CLK               (CLK),
        .RESETN            (resetn_sync),

        .debounce_en       (debounce_en),
        .scan_en           (scan_en),
        .motor_step_en     (motor_step_en),
        .piezo_tick_en     (piezo_tick_en),
        .lcd_tick_en       (lcd_tick_en)
    );


    // =====================================================
    // 11. FACT_STEP_MOTOR INSTANCE
    // =====================================================

    FACT_STEP_MOTOR u_fact_step_motor
    (
        .CLK               (CLK),
        .RESETN            (resetn_sync),

        .motor_step_en     (motor_step_en),
        .motor_enable      (motor_enable),
        .motor_dir         (motor_dir),

        .MOTOR_DATA        (MOTOR_DATA)
    );


    // =====================================================
    // 12. LED STATUS DISPLAY
    // =====================================================

    // LED1 : Motor Enable

    assign LED[0] = motor_enable;

    // LED2 : Motor Stop Command

    assign LED[1] = ~motor_enable;

    // LED3 : CW Direction Selection

    assign LED[2] = ~motor_dir;

    // LED4 : CCW Direction Selection

    assign LED[3] = motor_dir;

    // LED5 ~ LED8 : Motor Output Pattern

    assign LED[4] = MOTOR_DATA[0];
    assign LED[5] = MOTOR_DATA[1];
    assign LED[6] = MOTOR_DATA[2];
    assign LED[7] = MOTOR_DATA[3];


endmodule

/* =========================================================
 * END OF FILE
 * ========================================================= */
