library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use std.textio.all; -- manipulacion de archivos de texto
use std.env.finish;
use work.all;

entity alu_tb is
end alu_tb;

architecture tb of alu_tb is
    constant periodo : time    := 10 ns;
    constant N       : natural := 32;
    signal sel_fn    : std_logic_vector(3 downto 0);
    signal a, b, y   : std_logic_vector(N - 1 downto 0);
    signal z         : std_logic;
begin
    dut : entity alu
        generic map (N => N)
        port map (
            a      => a,
            b      => b,
            y      => y,
            z      => z,
            sel_fn => sel_fn
        );

    prueba : process
        file vector_prueba  : text open read_mode is "vectores_prueba.txt";
        variable l          : line;
        variable va, vb, vy : std_logic_vector(N - 1 downto 0);
        variable vz         : std_logic;
        variable vsel       : std_logic_vector(3 downto 0);
        variable leido      : boolean;
    begin
        while not endfile(vector_prueba) loop
            readline(vector_prueba, l);
            hread(l, va, leido);
            if not leido then next; end if;
            hread(l, vb, leido);
            if not leido then next; end if;
            hread(l, vsel, leido);
            if not leido then next; end if;
            hread(l, vy, leido);
            if not leido then next; end if;
            read(l, vz, leido);
            if not leido then next; end if;

            a      <= va;
            b      <= vb;
            sel_fn <= vsel;
            wait for periodo;

            assert vy = y report "y distinto al esperado" severity error;
            assert vz = z report "z distinto al esperado" severity error;
        end loop;

        wait for periodo;
        finish;
    end process;
end tb;