library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity TB_Class is end;

architecture Behavioral of TB_Class is
-- clock and counter signals
constant CLOCK_PERIOD : time := 10 ns;
signal counter : std_logic_vector(9 downto 0);
signal clk, rst : std_logic;
signal clk_en : boolean;
-- I/O variables
-- half adder
signal ha, hb : std_logic := '0';
signal hs, hc : std_logic;
-- full adder
signal fa, fb, fcin : std_logic := '0';
signal fs, fcout : std_logic;
-- four-bit adder
signal a, b : std_logic_vector(3 downto 0) := (others => '0');
signal cin : std_logic := '0';
signal s : std_logic_vector(3 downto 0);
signal cout : std_logic;

begin
    -- clock signal generation
    clk <= not clk after CLOCK_PERIOD / 2 when clk_en else '0';
    -- instance port mapping
    inst_cntr : entity work.counter
    port map (clk => clk, rst => rst, cntr => counter);

    sim_cntr: process
    begin
        clk_en <= true;
        rst <= '1';
        wait until rising_edge(clk);
        rst <= '0';
        -- ns offset for visualize of last counter increment
        wait for 15 * CLOCK_PERIOD + 1 ns;
        clk_en <= false;
        wait;
    end process;
    
    -- instance port mapping
    inst_half : entity work.half_adder
    port map (a => ha, b => hb, s => hs, c => hc);
    
    sim_half: process
    begin
        wait until rising_edge(clk);
        ha <= '1';
        wait for CLOCK_PERIOD;
        hb <= '1';
        wait for CLOCK_PERIOD;
        ha <= '0';
        wait for CLOCK_PERIOD;
        hb <= '0';
        wait;
    end process;
    
    -- instance port mapping
    inst_full : entity work.full_adder
    port map (a => fa, b => fb, c_in => fcin, s => fs, c_out => fcout);
    
    sim_full: process
    begin
        wait until rising_edge(clk);
        fa <= '1';
        wait for CLOCK_PERIOD;
        fb <= '1';
        wait for CLOCK_PERIOD;
        fcin <= '1';
        wait for CLOCK_PERIOD;
        fa <= '0';
        wait for CLOCK_PERIOD;
        fcin <= '0';
        wait for CLOCK_PERIOD;
        fb <= '0';
        wait;
    end process;
    
    -- instance port mapping
    inst_four : entity work.four_bit_adder
    port map (a => a, b => b, c_in => cin, s => s, c_out => cout);
    
    sim_four: process
    begin
        wait until rising_edge(clk);
        a <= "1010";
        b <= "0101";
        wait for CLOCK_PERIOD;
        cin <= '1';
        wait for CLOCK_PERIOD;
        b <= "0011";
        wait for CLOCK_PERIOD;
        b <= "1111";
        wait for CLOCK_PERIOD;
        a <= "1111";
        wait;
    end process;
end;
