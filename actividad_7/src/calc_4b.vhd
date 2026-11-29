library ieee;
use ieee.std_logic_1164.all;

entity calc_4b is
    generic (
        DISPLAY_ACTIVE_LOW : boolean := false
    );
    port (
        clk : in  std_logic;                    -- Reloj de 12 MHz (Pin 94)
        x   : in  std_logic_vector(7 downto 0); -- Panel de 8 interruptores x(7..0)
        seg : out std_logic_vector(6 downto 0); -- Display 7 segmentos (gfedcba)
        dp  : out std_logic                     -- Punto decimal (salida z de la ALU)
    );
end calc_4b;

architecture arch of calc_4b is
    -- 1. Registros internos de 4 bits para los operandos A y B
    signal reg_A : std_logic_vector(3 downto 0) := (others => '0');
    signal reg_B : std_logic_vector(3 downto 0) := (others => '0');

    -- 2. Señales auxiliares para sincronizar interruptores y detectar flancos
    signal x_sync1 : std_logic_vector(7 downto 0) := (others => '0');
    signal x_sync2 : std_logic_vector(7 downto 0) := (others => '0');
    signal x_prev  : std_logic_vector(6 downto 4) := (others => '0');

    signal pulso_x4 : std_logic;
    signal pulso_x5 : std_logic;
    signal pulso_x6 : std_logic;

    -- 3. Cables internos que conectan los multiplexores
    signal mux_A1   : std_logic_vector(3 downto 0);
    signal mux_A2   : std_logic_vector(3 downto 0);
    signal mux_B    : std_logic_vector(3 downto 0);
    signal mux_disp : std_logic_vector(3 downto 0);

    -- 4. Cables de salida de la ALU
    signal alu_y : std_logic_vector(3 downto 0);
    signal alu_z : std_logic;
begin

    -- PASO A: Sincronización de entradas con el reloj de 12 MHz
    process(clk)
    begin
        if rising_edge(clk) then
            x_sync1 <= x;
            x_sync2 <= x_sync1;
            x_prev  <= x_sync2(6 downto 4);
        end if;
    end process;

    -- PASO B: Detectores de flanco ascendente (bloques con símbolo _/‾ en el esquema)
    pulso_x4 <= x_sync2(4) and not x_prev(4);
    pulso_x5 <= x_sync2(5) and not x_prev(5);
    pulso_x6 <= x_sync2(6) and not x_prev(6);

    -- PASO C: Multiplexores 2 a 1 previos a los registros A y B
    mux_A1 <= x_sync2(3 downto 0) when pulso_x4 = '1' else reg_A;
    mux_A2 <= alu_y               when pulso_x6 = '1' else mux_A1;
    mux_B  <= x_sync2(3 downto 0) when pulso_x5 = '1' else reg_B;

    -- PASO D: Actualización sincrónica de los registros A y B
    process(clk)
    begin
        if rising_edge(clk) then
            reg_A <= mux_A2;
            reg_B <= mux_B;
        end if;
    end process;

    -- PASO E: Instancia de la ALU parametrizada en 4 bits
    u_alu : entity work.alu
        generic map (
            N => 4
        )
        port map (
            a      => reg_A,
            b      => reg_B,
            sel_fn => x_sync2(3 downto 0),
            z      => alu_z,
            y      => alu_y
        );

    -- PASO F: Multiplexor de visualización (controlado por x(7))
    mux_disp <= reg_A when x_sync2(7) = '0' else reg_B;

   -- PASO G: Decodificador hex_7seg y punto decimal
    u_hex : entity work.hex_7seg
        generic map (
            ACTIVE_LOW => DISPLAY_ACTIVE_LOW
        )
        port map (
            ent_hex => mux_disp,
            seg     => seg
        );

    dp <= not alu_z when DISPLAY_ACTIVE_LOW else alu_z;

end arch;