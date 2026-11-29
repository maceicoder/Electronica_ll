library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use IEEE.math_real.all;

entity alu is
    generic (
        constant N : natural := 32 -- cantidad de bits
    );
    port (
        a      : in  std_logic_vector(N - 1 downto 0);
        b      : in  std_logic_vector(N - 1 downto 0);
        sel_fn : in  std_logic_vector(3 downto 0);
        z      : out std_logic;
        y      : out std_logic_vector(N - 1 downto 0)
    );
end alu;

architecture arch of alu is
    constant Nd : natural := integer(ceil(log2(real(N)))); -- para desplazamientos
begin
    z <= nor y; -- unsigned(y) ?= 0

    with sel_fn select
        y <= std_logic_vector(unsigned(a) + unsigned(b))
                 when "0000",
             std_logic_vector(unsigned(a) - unsigned(b))
                 when "0001",
             std_logic_vector(shift_left(unsigned(a),
                 to_integer(unsigned(b(Nd - 1 downto 0)))))
                 when "0010" | "0011",
             (0 => (signed(a) ?< signed(b)), others => '0')
                 when "0100" | "0101",
             (0 => (unsigned(a) ?< unsigned(b)), others => '0')
                 when "0110" | "0111",
             a xor b
                 when "1000" | "1001",
             std_logic_vector(shift_right(unsigned(a),
                 to_integer(unsigned(b(Nd - 1 downto 0)))))
                 when "1010",
             std_logic_vector(shift_right(signed(a),
                 to_integer(unsigned(b(Nd - 1 downto 0)))))
                 when "1011",
             a or b
                 when "1100" | "1101",
             a and b
                 when others; -- "111-"
end arch;