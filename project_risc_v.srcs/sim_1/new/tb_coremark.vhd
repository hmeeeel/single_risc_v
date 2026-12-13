library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_coremark is
end;

architecture beh of tb_coremark is
    component top
    generic (CLK_DIV : std_logic_vector);
    port (clk, reset : in std_logic;
          sw_i : in std_logic_vector (15 downto 0);
          led_o : out std_logic_vector (15 downto 0));
    end component;

    constant T          : time    := 10 ns; 
    constant CLK_DIV    : std_logic_vector := x"2";
    constant T_CPU      : time    := to_integer(unsigned(CLK_DIV)) * T; 
    constant ITERATIONS : natural := 1;

    signal clk, reset : std_logic := '0';
    signal sw_i  : std_logic_vector(15 downto 0) := (others => '0');
    signal led_o : std_logic_vector(15 downto 0);

begin

    DUT : top generic map (CLK_DIV => CLK_DIV)
              port map (clk => clk, reset => reset, sw_i => sw_i, led_o => led_o);

    clk <= not clk after T / 2;

    process
        variable t_start : time;
        variable cycles  : natural;
    begin
        wait until led_o = X"0001";
        t_start := now;

        wait until led_o = X"0002";
        cycles := (now - t_start) / T_CPU;

        wait until led_o = X"0003";
        report "CoreMark: " & integer'image(ITERATIONS) & " iteration(s), "
             & integer'image(cycles) & " cycles";
        report "CoreMark/MHz = " & real'image(real(ITERATIONS) * 1.0e6 / real(cycles));

        assert false report "CoreMark finished" severity failure;
        wait;
    end process;
end;
