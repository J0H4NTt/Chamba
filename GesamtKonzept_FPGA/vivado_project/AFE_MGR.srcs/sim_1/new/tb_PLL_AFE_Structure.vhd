library ieee;
use ieee.std_logic_1164.all;
use ieee.fixed_pkg.all;
use ieee.math_real.all;

entity tb_PLL_AFE_Structure is
end entity;

architecture sim of tb_PLL_AFE_Structure is

    -- Simulationseinstellungen
    constant C_CLK_PERIOD      : time    := 10 ns;  -- 20 kHz Abtastrate
    constant C_TS_S            : real    := 10.0e-9;
    constant C_F_GRID          : real    := 50.0;
    constant C_U_PEAK          : real    := 325.0;
    constant C_H5              : real    := 0.02;   -- 2 % fünfte Harmonische
    constant C_H7              : real    := 0.01;   -- 1 % siebte Harmonische
    constant C_PHASE_SHIFT_DEG : real    := -30.0;  -- UN gegenüber HN
    constant C_SIM_SAMPLES     : natural := 2000000*4;   -- 200 ms = 10 Netzperioden

    signal s_clk             : std_logic := '0';
    signal s_start           : std_logic := '0';
    signal s_reset           : std_logic := '1';
    signal s_freigabe_opal   : std_logic := '0';

    signal s_u_alpha_hn      : sfixed(10 downto -13) := (others => '0');
    signal s_u_beta_hn       : sfixed(10 downto -13) := (others => '0');
    signal s_u_alpha_un      : sfixed(10 downto -13) := (others => '0');
    signal s_u_beta_un       : sfixed(10 downto -13) := (others => '0');
    signal s_u_hn_1          : sfixed(10 downto -13) := (others => '0');
    signal s_u_un_1          : sfixed(10 downto -13) := (others => '0');
    signal s_i_d_un_soll     : sfixed(10 downto -13) := (others => '0');

    signal s_fertig          : std_logic;
    signal s_theta_hn        : sfixed(2 downto -21);
    signal s_theta_un        : sfixed(2 downto -21);
    signal s_pll_not_locked_hn : std_logic;
    signal s_pll_not_locked_un : std_logic;
    signal s_o_i_d_un_soll   : sfixed(10 downto -13);
    signal s_u_un_pll_alpha  : sfixed(10 downto -7);
    signal s_ju_un_pll_beta  : sfixed(10 downto -7);
    signal s_u_pse_un        : sfixed(10 downto -7);
    signal s_trigger_sprung  : std_logic;

    -- Wandelt einen Realwert in das verwendete sfixed-Format um.
    function to_voltage(x : real) return sfixed is
    begin
        return to_sfixed(x, 10, -13);
    end function;

begin

    -- DUT
    dut : entity work.PLL_AFE_Structure
        port map (
            i_clk             => s_clk,
            i_Start            => s_start,
            i_Reset            => s_reset,

            i_U_alpha_HN      => s_u_alpha_hn,
            i_U_beta_HN       => s_u_beta_hn,
            i_U_alpha_UN      => s_u_alpha_un,
            i_U_beta_UN       => s_u_beta_un,

            i_U_HN_1           => s_u_hn_1,
            i_U_UN_1           => s_u_un_1,
            i_i_d_UN_soll      => s_i_d_un_soll,
            i_freigabe_opal    => s_freigabe_opal,

            o_Fertig           => s_fertig,
            o_theta_HN         => s_theta_hn,
            o_theta_UN         => s_theta_un,
            o_PLL_not_locked_HN => s_pll_not_locked_hn,
            o_PLL_not_locked_UN => s_pll_not_locked_un,
            o_i_d_UN_soll      => s_o_i_d_un_soll,

            o_U_UN_PLL_alpha   => s_u_un_pll_alpha,
            o_jU_UN_PLL_beta   => s_ju_un_pll_beta,
            o_U_PSE_UN         => s_u_pse_un,
            o_trigger_sprung   => s_trigger_sprung
        );
    trigger : entity work.trigger_generator
        port map (
            i_clk_100MHz => s_clk,
            o_ADC_Sample_Trigger => s_start, 
            o_Regelungszyklus_Trigger => open
        ); 
            
    -- 20-kHz-Takt
    clock_process : process
    begin
        loop
            s_clk <= '0';
            wait for C_CLK_PERIOD / 2;
            s_clk <= '1';
            wait for C_CLK_PERIOD / 2;
        end loop;
    end process;
    

    -- Eingangssignale erzeugen
    stimulus_process : process
        variable n           : natural := 0;
        variable t           : real;
        variable theta_hn    : real;
        variable theta_un    : real;
        variable phase_shift : real;

        variable alpha_hn   : real;
        variable beta_hn    : real;
        variable alpha_un   : real;
        variable beta_un    : real;
        variable phase_hn_1 : real;
        variable phase_un_1 : real;
    begin
        -- Reset und Eingänge initialisieren
        s_reset         <= '1';
        s_freigabe_opal <= '0';
        s_i_d_un_soll   <= to_voltage(0.0);

        wait for 5 * C_CLK_PERIOD;

        -- Annahme: Reset ist aktiv high.
        s_reset         <= '0';
        s_freigabe_opal <= '1';

        for n in 0 to C_SIM_SAMPLES - 1 loop
            wait until falling_edge(s_clk);

            t := real(n) * C_TS_S;

            theta_hn := 2.0 * MATH_PI * C_F_GRID * t;
            phase_shift := C_PHASE_SHIFT_DEG * MATH_PI / 180.0;
            theta_un := theta_hn + phase_shift;

            -- Raumzeiger-Konvention:
            -- Grundschwingung und 7. Harmonische drehen in positiver Richtung.
            -- Die 5. Harmonische wird als negative Sequenz modelliert.
            alpha_hn := C_U_PEAK *
                (sin(theta_hn)
                + C_H5 * sin(5.0 * theta_hn)
                + C_H7 * sin(7.0 * theta_hn));

            beta_hn := C_U_PEAK *
                (sin(theta_hn - MATH_PI / 2.0)
                + C_H5 * sin(5.0 * theta_hn + MATH_PI / 2.0)
                + C_H7 * sin(7.0 * theta_hn - MATH_PI / 2.0));

            alpha_un := C_U_PEAK *
                (sin(theta_un)
                + C_H5 * sin(5.0 * theta_un)
                + C_H7 * sin(7.0 * theta_un));

            beta_un := C_U_PEAK *
                (sin(theta_un - MATH_PI / 2.0)
                + C_H5 * sin(5.0 * theta_un + MATH_PI / 2.0)
                + C_H7 * sin(7.0 * theta_un - MATH_PI / 2.0));

            -- Phasenspannung: hier entspricht Phase A der Alpha-Komponente.
            phase_hn_1 := alpha_hn;
            phase_un_1 := alpha_un;

            s_u_alpha_hn <= to_voltage(alpha_hn);
            s_u_beta_hn  <= to_voltage(beta_hn);
            s_u_alpha_un <= to_voltage(alpha_un);
            s_u_beta_un  <= to_voltage(beta_un);
            s_u_hn_1     <= to_voltage(phase_hn_1);
            s_u_un_1     <= to_voltage(phase_un_1);

            -- Start für einen Taktimpuls setzen
        end loop;

        report "Stimulus beendet." severity note;
        wait;
    end process;

end architecture;