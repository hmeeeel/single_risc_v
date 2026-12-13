library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mem_pkg.all;

entity instr_mem is
    port (pc : in std_logic_vector (31 downto 0);
          instr : out std_logic_vector(31 downto 0));
end;

architecture beh of instr_mem is
    -- 16: 0x00000000-0x00003FFC
    constant WORDS : natural := 4096;
    constant CODE_FILE : string := "../../../../benchmark/code.bin";
    constant rom : word_array(0 to WORDS - 1) := load_bin(CODE_FILE, WORDS);
begin
    instr <= rom(to_integer(unsigned(pc(13 downto 2))));
end;
