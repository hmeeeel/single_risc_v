library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.mem_pkg.all;

entity d_mem is
    port (
        clk, memwrite : in  std_logic;
        funct3 : in  std_logic_vector(2 downto 0);  --lb/lh/lw/lbu/lhu, sb/sh/sw
        aluresult, writedata : in  std_logic_vector(31 downto 0);

        sw_i : in  std_logic_vector(15 downto 0);
        led_o : out std_logic_vector(15 downto 0);

        readdata : out std_logic_vector(31 downto 0)
    );
end;

architecture beh of d_mem is
    constant WORDS : natural := 4096;
    constant DATA_FILE : string := "../../../../benchmark/data.bin";

    constant SW_ADDR   : std_logic_vector(31 downto 0) := X"C0000000";
    constant LED_ADDR  : std_logic_vector(31 downto 0) := X"C0000004";
    constant PUTC_ADDR : std_logic_vector(31 downto 0) := X"C0000014";

    signal ram : word_array(0 to WORDS - 1) := load_bin(DATA_FILE, WORDS);
    signal led_reg : std_logic_vector(15 downto 0) := (others => '0');

    signal is_ram : std_logic;
    signal idx : integer range 0 to WORDS - 1;
    signal be : std_logic_vector(3 downto 0);
    signal wdata : std_logic_vector(31 downto 0);
    signal word : std_logic_vector(31 downto 0);
    signal byte : std_logic_vector(7 downto 0);
    signal half : std_logic_vector(15 downto 0);
    signal ram_rd : std_logic_vector(31 downto 0);
begin
    is_ram <= '1' when unsigned(aluresult(31 downto 14)) = 0 else '0';
    idx    <= to_integer(unsigned(aluresult(13 downto 2)));

    -- запись: funct3 = 000 sb, 001 sh, 010 sw
    be <= "1111" when funct3(1) = '1' else                        -- sw
          "1100" when funct3(0) = '1' and aluresult(1) = '1' else -- sh, старшее полуслово
          "0011" when funct3(0) = '1' else                        -- sh, младшее полуслово
          "1000" when aluresult(1 downto 0) = "11" else           -- sb
          "0100" when aluresult(1 downto 0) = "10" else
          "0010" when aluresult(1 downto 0) = "01" else
          "0001";

    wdata <= writedata                                       when funct3(1) = '1' else  -- sw
             writedata(15 downto 0) & writedata(15 downto 0) when funct3(0) = '1' else  -- sh
             writedata(7 downto 0) & writedata(7 downto 0) & writedata(7 downto 0) & writedata(7 downto 0); -- sb

    process (clk)
    begin
        if rising_edge(clk) then
            if memwrite = '1' then
                if aluresult = LED_ADDR then
                    led_reg <= writedata(15 downto 0);
                elsif is_ram = '1' then
                    for i in 0 to 3 loop
                        if be(i) = '1' then
                            ram(idx)(8 * i + 7 downto 8 * i) <= wdata(8 * i + 7 downto 8 * i);
                        end if;
                    end loop;
                end if;
            end if;
        end if;
    end process;

    word <= ram(idx);

    with aluresult(1 downto 0) select
        byte <= word(7 downto 0)   when "00",
                word(15 downto 8)  when "01",
                word(23 downto 16) when "10",
                word(31 downto 24) when others;

    half <= word(31 downto 16) when aluresult(1) = '1' else word(15 downto 0);

    with funct3 select
        ram_rd <= std_logic_vector(resize(signed(byte), 32))   when "000",  -- lb
                  std_logic_vector(resize(signed(half), 32))   when "001",  -- lh
                  std_logic_vector(resize(unsigned(byte), 32)) when "100",  -- lbu
                  std_logic_vector(resize(unsigned(half), 32)) when "101",  -- lhu
                  word                                         when others; -- lw

    readdata <= (X"0000" & sw_i) when aluresult = SW_ADDR else ram_rd;
    led_o <= led_reg;

    putc : process (clk)
        variable l : line;
    begin
        if rising_edge(clk) then
            if memwrite = '1' and aluresult = PUTC_ADDR then
                if writedata(7 downto 0) = X"0A" then
                    writeline(output, l);
                else
                    write(l, character'val(to_integer(unsigned(writedata(7 downto 0)))));
                end if;
            end if;
        end if;
    end process;
end;
