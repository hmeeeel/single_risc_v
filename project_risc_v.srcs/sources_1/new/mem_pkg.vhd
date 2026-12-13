library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package mem_pkg is
    type word_array is array (natural range <>) of std_logic_vector(31 downto 0);

    impure function load_bin(file_name : string; words : natural) return word_array;
end;

package body mem_pkg is
    impure function load_bin(file_name : string; words : natural) return word_array is
        variable mem : word_array(0 to words - 1) := (others => (others => '0'));
        type char_file is file of character;
        file f : char_file open read_mode is file_name;
        variable c : character;
        variable k : natural := 0;
    begin
        while not endfile(f) and k < 4 * words loop
            read(f, c);
            mem(k / 4)(8 * (k mod 4) + 7 downto 8 * (k mod 4)) :=
                std_logic_vector(to_unsigned(character'pos(c), 8));
            k := k + 1;
        end loop;
        assert endfile(f) report file_name & " is larger than memory" severity failure;
        return mem;
    end;
end;
