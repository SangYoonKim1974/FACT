library verilog;
use verilog.vl_types.all;
entity FACT_TIMER is
    generic(
        CLK_FREQ_HZ     : integer := 0;
        DEBOUNCE_TICK_HZ: integer := 1000;
        SEG_SCAN_HZ     : integer := 1000;
        MOTOR_STEP_HZ   : integer := 100;
        PIEZO_TICK_HZ   : integer := 10000;
        LCD_TICK_HZ     : integer := 1000000
    );
    port(
        CLK             : in     vl_logic;
        RESETN          : in     vl_logic;
        debounce_en     : out    vl_logic;
        scan_en         : out    vl_logic;
        motor_step_en   : out    vl_logic;
        piezo_tick_en   : out    vl_logic;
        lcd_tick_en     : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLK_FREQ_HZ : constant is 2;
    attribute mti_svvh_generic_type of DEBOUNCE_TICK_HZ : constant is 2;
    attribute mti_svvh_generic_type of SEG_SCAN_HZ : constant is 2;
    attribute mti_svvh_generic_type of MOTOR_STEP_HZ : constant is 2;
    attribute mti_svvh_generic_type of PIEZO_TICK_HZ : constant is 2;
    attribute mti_svvh_generic_type of LCD_TICK_HZ : constant is 2;
end FACT_TIMER;
