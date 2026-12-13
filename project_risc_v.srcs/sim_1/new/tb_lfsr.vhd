library ieee;
use ieee.std_logic_1164.all;

entity tb_lfsr is
end;

architecture beh of tb_lfsr is

    component top
        port (
            clk, reset : in std_logic;
            sw_i : in std_logic_vector(15 downto 0);
            led_o : out std_logic_vector(15 downto 0)
        );
    end component;

    constant T : time := 10 ns;

    signal clk, reset : std_logic := '0';
    signal sw_i, led_o : std_logic_vector(15 downto 0);
    
begin

    DUT : top
      port map (
            clk   => clk,
            reset => reset,
            sw_i  => sw_i,
            led_o => led_o
        );
        
    clk <= not clk after T / 2;

    process
    begin
        sw_i <= X"008E"; -- 1000 1110
        reset <= '1';
        wait for 2 * T;

        reset <= '0';
        
        for i in 1 to 64 loop
            wait on led_o; 
        end loop;

        report "64 transitions reached at: " & time'image(now);
        
        wait;
    end process;

end;