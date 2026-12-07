library verilog;
use verilog.vl_types.all;
entity FACT_REG is
    port(
        CLK             : in     vl_logic;
        RESETN          : in     vl_logic;
        cmd_reset       : in     vl_logic;
        count_update_en : in     vl_logic;
        config_en       : in     vl_logic;
        dir_update_en   : in     vl_logic;
        next_count      : in     vl_logic_vector(3 downto 0);
        target_value    : in     vl_logic_vector(3 downto 0);
        motor_dir_req   : in     vl_logic;
        current_count   : out    vl_logic_vector(3 downto 0);
        target_count    : out    vl_logic_vector(3 downto 0);
        motor_dir       : out    vl_logic
    );
end FACT_REG;
