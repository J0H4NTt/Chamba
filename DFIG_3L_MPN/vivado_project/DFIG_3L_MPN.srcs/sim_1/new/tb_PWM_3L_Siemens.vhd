library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.MATH_REAL.ALL;
use IEEE.FIXED_PKG.ALL;

entity tb_PWM_3L_Siemens is
end tb_PWM_3L_Siemens;

architecture sim of tb_PWM_3L_Siemens is

    -- Fuer die Simulation hohe Schaltfrequenz: H = 100 MHz / (2*100 kHz) = 500 Takte
    constant C_F_CLK_HZ : positive := 100_000_000;
    constant C_F_SW_HZ  : positive := 100_000;
    constant C_H        : positive := C_F_CLK_HZ / (2 * C_F_SW_HZ);

    constant C_T_CLK    : time := 10 ns;
    constant C_T_CLK5   : time := 200 ns;

    -- Grundschwingung (fuer die Simulation schnell gewaehlt)
    constant C_F_FUND_HZ : real := 5_000.0;
    constant C_U_AMP     : real := 200.0;   -- Sollwert-Amplitude in V
    constant C_I_AMP     : real := 50.0;    -- Strom-Amplitude in A
    constant C_U_ZK      : real := 400.0;   -- je Zwischenkreishaelfte

    signal i_clk              : std_logic := '0';
    signal i_clk_5_MHz        : std_logic := '0';
    signal i_compBlankingTime : std_logic := '0';

    signal i_U_ZK_1_TP : sfixed(10 downto -13) := to_sfixed(C_U_ZK, 10, -13);
    signal i_U_ZK_2_TP : sfixed(10 downto -13) := to_sfixed(C_U_ZK, 10, -13);
    signal i_U_soll_1  : sfixed(10 downto -13) := to_sfixed(0.0, 10, -13);
    signal i_U_soll_2  : sfixed(10 downto -13) := to_sfixed(0.0, 10, -13);
    signal i_U_soll_3  : sfixed(10 downto -13) := to_sfixed(0.0, 10, -13);
    signal i_I_RN_1    : sfixed(10 downto -13) := to_sfixed(0.0, 10, -13);
    signal i_I_RN_2    : sfixed(10 downto -13) := to_sfixed(0.0, 10, -13);
    signal i_I_RN_3    : sfixed(10 downto -13) := to_sfixed(0.0, 10, -13);

    signal o_Sa          : std_logic_vector(3 downto 0);
    signal o_Sb          : std_logic_vector(3 downto 0);
    signal o_Sc          : std_logic_vector(3 downto 0);
    signal o_edge_impuls  : std_logic;

begin

    ---------------------------------------------------------------------------
    -- DUT
    ---------------------------------------------------------------------------
    dut : entity work.PWM_3L_Siemens
        generic map (
            G_F_CLK_HZ => C_F_CLK_HZ,
            G_F_SW_HZ  => C_F_SW_HZ,
            G_N_SUB    => 10,
            G_LAT_CONV => 6,    -- an IP-Summary anpassen
            G_LAT_MUL  => 8,    -- an IP-Summary anpassen
            G_LAT_DIV  => 28,   -- an IP-Summary anpassen
            G_LAT_FMA  => 16,   -- an IP-Summary anpassen
            G_LAT_CMP  => 2     -- an IP-Summary anpassen
        )
        port map (
            i_clk              => i_clk,
            i_clk_5_MHz        => i_clk_5_MHz,
            i_compBlankingTime => i_compBlankingTime,
            i_U_ZK_1_TP        => i_U_ZK_1_TP,
            i_U_ZK_2_TP        => i_U_ZK_2_TP,
            i_U_soll_1         => i_U_soll_1,
            i_U_soll_2         => i_U_soll_2,
            i_U_soll_3         => i_U_soll_3,
            i_I_RN_1           => i_I_RN_1,
            i_I_RN_2           => i_I_RN_2,
            i_I_RN_3           => i_I_RN_3,
            o_Sa              => o_Sa,
            o_Sb              => o_Sb,
            o_Sc              => o_Sc,
            o_edge_impuls      => o_edge_impuls
        );

    ---------------------------------------------------------------------------
    -- Takte
    ---------------------------------------------------------------------------
    i_clk       <= not i_clk       after C_T_CLK  / 2;
    i_clk_5_MHz <= not i_clk_5_MHz after C_T_CLK5 / 2;

    ---------------------------------------------------------------------------
    -- Stimulus: dreiphasige Sollwerte und Stroeme, Update mit 5 MHz
    -- (fuer Praediktionstest mit konstanten Sollwerten diesen Prozess auskommentieren)
    ---------------------------------------------------------------------------
    p_stim : process (i_clk_5_MHz)
        variable v_phase : real := 0.0;
        constant C_DPH   : real := 2.0 * MATH_PI * C_F_FUND_HZ * 200.0e-9;
        constant C_PHI   : real := 0.3;   -- Phasenverschiebung Strom gegen Spannung
    begin
        if rising_edge(i_clk_5_MHz) then
            i_U_soll_1 <= to_sfixed(C_U_AMP * sin(v_phase), 10, -13);
            i_U_soll_2 <= to_sfixed(C_U_AMP * sin(v_phase - 2.0 * MATH_PI / 3.0), 10, -13);
            i_U_soll_3 <= to_sfixed(C_U_AMP * sin(v_phase + 2.0 * MATH_PI / 3.0), 10, -13);

            i_I_RN_1   <= to_sfixed(C_I_AMP * sin(v_phase - C_PHI), 10, -13);
            i_I_RN_2   <= to_sfixed(C_I_AMP * sin(v_phase - C_PHI - 2.0 * MATH_PI / 3.0), 10, -13);
            i_I_RN_3   <= to_sfixed(C_I_AMP * sin(v_phase - C_PHI + 2.0 * MATH_PI / 3.0), 10, -13);

            v_phase := v_phase + C_DPH;
            if v_phase >= 2.0 * MATH_PI then
                v_phase := v_phase - 2.0 * MATH_PI;
            end if;
        end if;
    end process;

    ---------------------------------------------------------------------------
    -- U_ZK1 aendert sich mitten in einer Flanke (Test der Subzyklen)
    -- Flanke = 5 us, Subzyklus = 0,5 us
    ---------------------------------------------------------------------------
    p_zk : process
    begin
        wait for 20 us;
        i_U_ZK_1_TP <= to_sfixed(300.0, 10, -13);
        wait for 3.3 us;
        i_U_ZK_1_TP <= to_sfixed(350.0, 10, -13);
        wait for 123 us;
        i_U_ZK_1_TP <= to_sfixed(375.0, 10, -13);
    end process;

    ---------------------------------------------------------------------------
    -- Check: edge_impuls kommt exakt alle H Takte
    ---------------------------------------------------------------------------
    p_chk_edge : process
        variable v_t_last : time    := 0 ns;
        variable v_n      : integer := 0;
    begin
        wait until rising_edge(o_edge_impuls);
        if v_n > 0 then
            assert (now - v_t_last) = C_H * C_T_CLK
                report "edge_impuls: falscher Abstand " & time'image(now - v_t_last) &
                       ", erwartet " & time'image(C_H * C_T_CLK)
                severity error;
        end if;
        v_t_last := now;
        v_n      := v_n + 1;
    end process;

    ---------------------------------------------------------------------------
    -- Check: nach dem Anlauf nur gueltige Schaltzustaende (+ / 0 / -)
    ---------------------------------------------------------------------------
    p_chk_state : process (i_clk)
        function ok(s : std_logic_vector(3 downto 0)) return boolean is
        begin
            return s = "1100" or s = "0110" or s = "0011";
        end function;
    begin
        if rising_edge(i_clk) and now > 5 us then
            assert ok(o_Sa) and ok(o_Sb) and ok(o_Sc)
                report "ungueltiger Schaltzustand an o_Sx"
                severity error;
        end if;
    end process;

    ---------------------------------------------------------------------------
    -- Simulationsende
    ---------------------------------------------------------------------------
    p_end : process
    begin
        wait for 600 us;
        report "Simulation beendet" severity note;
        wait;
    end process;

end sim;