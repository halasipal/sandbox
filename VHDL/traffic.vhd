LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY traffic IS
	GENERIC (
		freq : IN NATURAL := 100e6
	);
	PORT (
		clk, rst : IN std_logic;
		led0, led1, led2 : OUT std_logic
	);
END traffic;

ARCHITECTURE behav OF traffic IS
	TYPE states IS (red_yellow, green, yellow, red);
	SIGNAL state : states;
	SIGNAL counter : NATURAL;
	SIGNAL wait_sec : NATURAL;
	SIGNAL started : BOOLEAN := false;

BEGIN
	state_changer : PROCESS (clk) BEGIN
		IF rising_edge(clk) THEN
			IF rst = '1' THEN
				IF counter > 0 THEN
					led0 <= '0';
					led1 <= '0';
					led2 <= '0';
				END IF;
				started <= true;
				state <= red_yellow;
				counter <= 0;
				wait_sec <= 1;
			ELSIF started THEN
				IF counter < wait_sec * freq THEN
					counter <= counter + 1;
				ELSE
					counter <= 0;
					led0 <= '0';
					led1 <= '0';
					led2 <= '0';
					CASE state IS
						WHEN red_yellow => 
							state <= green;
							led0 <= '1';
							wait_sec <= 5;
						WHEN green => 
							state <= yellow;
							led1 <= '1';
							wait_sec <= 2;
						WHEN yellow => 
							state <= red;
							led2 <= '1';
							wait_sec <= 5;
						WHEN red => 
							state <= red_yellow;
							led1 <= '1';
							led2 <= '1';
							wait_sec <= 2;
					END CASE;
				END IF;
			END IF;
		END IF;
	END PROCESS;
END behav;