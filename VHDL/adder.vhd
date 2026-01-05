library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter is
    port ( clk, rst : in std_logic;
           cntr : out std_logic_vector(9 downto 0) );
end;

architecture Behavioral of counter is
    signal counter : unsigned(9 downto 0);
begin
    -- run parallel (mapping continuously in time)
    counter_proc: process(clk)  -- event-driven parameter
    begin
        if rst = '1' then
            counter <= (others => '0');
        elsif rising_edge(clk) then -- or (clk'event and clk = '1') 
            counter <= counter + 1;
        end if;
    end process;
    -- run parallel (mapping continuously in time)
    cntr <= std_logic_vector(counter);  -- all output should be mapped by local signals
end;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity half_adder is
    port ( a, b : in std_logic;
           s, c : out std_logic );
end;

architecture Behavioral of half_adder is
begin
    s <= a xor b;
    c <= a and b;
end;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity full_adder is
    port ( a, b, c_in : in std_logic;
           s, c_out : out std_logic );
end;

architecture Behavioral of full_adder is
    signal s1, c1, c2 : std_logic;
begin
    -- two instance of half_adder with port mappings
    inst1_half : entity work.half_adder
    port map (a => a, b => b, s => s1, c => c1);
    
    inst2_half : entity work.half_adder
    port map (a => c_in, b => s1, s => s, c => c2);
    
    c_out <= c1 or c2;
end;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity four_bit_adder is
    port ( a, b : in std_logic_vector(3 downto 0);
           c_in : in std_logic;
           s : out std_logic_vector(3 downto 0);
           c_out : out std_logic );
end;

architecture Behavioral of four_bit_adder is
    component full_adder is
        port ( a, b, c_in : in std_logic;
               s, c_out : out std_logic );
    end component;
    signal c: std_logic_vector(4 downto 0);
begin
	inst: for i in 1 to 4 generate
		full: full_adder port map (a => a(i-1), b => b(i-1), c_in => c(i-1), s => s(i-1), c_out => c(i));
	end generate;
	-- parallel port mapping (continuously in time)
	c(0) <= c_in;
	c_out <= c(4);
end;
