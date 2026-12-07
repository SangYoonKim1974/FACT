library verilog;
use verilog.vl_types.all;
entity FACT_ALU is
    port(
        current_count   : in     vl_logic_vector(3 downto 0);
        target_count    : in     vl_logic_vector(3 downto 0);
        next_count      : out    vl_logic_vector(3 downto 0);
        target_valid    : out    vl_logic;
        target_reached  : out    vl_logic;
        next_reached    : out    vl_logic;
        overflow        : out    vl_logic
    );
end FACT_ALU;
