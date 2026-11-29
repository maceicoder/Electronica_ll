library IEEE;
use IEEE.std_logic_1164.all;
use std.env.finish;
use work.all;

entity calc_4b_tb is
end calc_4b_tb;

architecture tb of calc_4b_tb is
    -- Reloj de 12 MHz (T = 1 / 12 MHz = 83.333 ns)
    constant periodo : time := 83.333 ns;

    signal clk : std_logic := '0';
    signal x   : std_logic_vector(7 downto 0) := (others => '0');
    signal seg : std_logic_vector(6 downto 0);
    signal dp  : std_logic;
begin

    -- Generacion de reloj de 12 MHz
    clk <= not clk after periodo / 2;

    -- Instancia de la calculadora (display catodo comun: ACTIVE_LOW = false)
    DUT : entity work.calc_4b
        generic map (
            DISPLAY_ACTIVE_LOW => false
        )
        port map (
            clk => clk,
            x   => x,
            seg => seg,
            dp  => dp
        );

    prueba : process
    begin
        -- Esperar estabilizacion inicial de los sincronizadores
        wait for 4 * periodo;

        -- 1. Cargar A = 5 ("0101") con flanco ascendente en x(4) y mostrar A (x(7) = '0')
        x(7)          <= '0';
        x(3 downto 0) <= "0101";
        wait for 2 * periodo;
        x(4)          <= '1';
        wait for 4 * periodo;
        x(4)          <= '0';
        wait for 2 * periodo;
        assert seg = "1101101"
            report "Error: el display deberia mostrar '5' en el registro A"
            severity error;

        -- 2. Cargar B = 3 ("0011") con flanco ascendente en x(5) y mostrar B (x(7) = '1')
        x(7)          <= '1';
        x(3 downto 0) <= "0011";
        wait for 2 * periodo;
        x(5)          <= '1';
        wait for 4 * periodo;
        x(5)          <= '0';
        wait for 2 * periodo;
        assert seg = "1001111"
            report "Error: el display deberia mostrar '3' en el registro B"
            severity error;

        -- 3. Sumar A <- A + B (5 + 3 = 8) con sel_fn = "0000" y flanco en x(6)
        x(7)          <= '0';
        x(3 downto 0) <= "0000";
        wait for 2 * periodo;
        x(6)          <= '1';
        wait for 4 * periodo;
        x(6)          <= '0';
        wait for 2 * periodo;
        assert seg = "1111111" and dp = '0'
            report "Error: el display deberia mostrar '8' y dp = '0' tras A + B"
            severity error;

        -- 4. Cargar B = 8 ("1000") y restar A <- A - B (8 - 8 = 0) para verificar z = '1'
        x(3 downto 0) <= "1000";
        wait for 2 * periodo;
        x(5)          <= '1';
        wait for 4 * periodo;
        x(5)          <= '0';
        wait for 2 * periodo;

        x(3 downto 0) <= "0001"; -- sel_fn = resta
        wait for 2 * periodo;
        x(6)          <= '1';
        wait for 4 * periodo;
        x(6)          <= '0';
        wait for 2 * periodo;
        assert seg = "0111111" and dp = '1'
            report "Error: el display deberia mostrar '0' y dp = '1' (z = 1) tras 8 - 8"
            severity error;

        -- 5. Cargar B = 1 ("0001") y restar A <- A - B (0 - 1 = 0xF = -1 en C2)
        x(3 downto 0) <= "0001";
        wait for 2 * periodo;
        x(5)          <= '1';
        wait for 4 * periodo;
        x(5)          <= '0';
        wait for 2 * periodo;

        x(3 downto 0) <= "0001"; -- sel_fn = resta
        wait for 2 * periodo;
        x(6)          <= '1';
        wait for 4 * periodo;
        x(6)          <= '0';
        wait for 2 * periodo;
        assert seg = "1110001" and dp = '0'
            report "Error: el display deberia mostrar 'F' y dp = '0' tras 0 - 1"
            severity error;

        -- 6. Comparacion menor que en complemento a 2 (sel_fn = "0100"): A = -1 (0xF) < B = 1 (0x1) -> 1
        x(3 downto 0) <= "0100";
        wait for 2 * periodo;
        x(6)          <= '1';
        wait for 4 * periodo;
        x(6)          <= '0';
        wait for 2 * periodo;
        assert seg = "0000110" and dp = '0'
            report "Error: el display deberia mostrar '1' tras (-1 < 1) en C2"
            severity error;

        wait for 2 * periodo;
        finish;
    end process;

end tb;