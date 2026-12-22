-- Komparator: vergleicht pro Takt den Sollwert mit den beiden skalierten Traegern.
--   Soll > oberer Traeger  -> Zustand +
--   Soll < unterer Traeger -> Zustand -
--   sonst                  -> Zustand 0
-- Unabhaengig von pwm_predict.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

library pwm_lib;
use pwm_lib.pwm_types_pkg.ALL;

entity pwm_comparator is
    Generic (
        G_LAT_MUL : positive := 8;    -- Latenz fp_mul_s (Sollwert wird darum verzoegert)
        G_LAT_CMP : positive := 2     -- Latenz fp_cmp_s (aus IP-Summary)
    );
    Port (
        i_clk        : in  std_logic;
        i_sub_strobe : in  std_logic;                 -- s_car_sub (nur fuer die Freigabe)
        i_enable     : in  std_logic;                 -- z. B. s_valid aus pwm_in_conv

        i_U_soll_fp  : in  t_fp32_arr(1 to 3);        -- aus pwm_sample (o_U_soll_car), Zeitbezug: Eingang pwm_carrier_scale
        i_car_up_fp  : in  t_fp32;                    -- skalierter oberer Traeger  (0 ... +U_ZK1)
        i_car_lo_fp  : in  t_fp32;                    -- skalierter unterer Traeger (-U_ZK2 ... 0)

        o_pos        : out std_logic_vector(1 to 3);  -- Phase a,b,c im Zustand +
        o_neg        : out std_logic_vector(1 to 3);  -- Phase a,b,c im Zustand -
        o_run        : out std_logic                  -- Komparator freigegeben
    );
end pwm_comparator;

architecture rtl of pwm_comparator is

    component fp_cmp_s
        port (
            aclk                 : in  std_logic;
            s_axis_a_tvalid      : in  std_logic;
            s_axis_a_tdata       : in  std_logic_vector(31 downto 0);
            s_axis_b_tvalid      : in  std_logic;
            s_axis_b_tdata       : in  std_logic_vector(31 downto 0);
            m_axis_result_tvalid : out std_logic;
            m_axis_result_tdata  : out std_logic_vector(7 downto 0)
        );
    end component;

    -- Sollwert um die Multiplizierer-Latenz verzoegern (Angleich an den skalierten Traeger)
    type t_sd is array (1 to G_LAT_MUL) of std_logic_vector(95 downto 0);
    signal s_sd    : t_sd := (others => (others => '0'));
    signal s_sd_in : std_logic_vector(95 downto 0);
    signal s_soll  : t_fp32_arr(1 to 3);

    type t_slv8_arr is array (1 to 3) of std_logic_vector(7 downto 0);
    signal s_rp : t_slv8_arr;    -- Ergebnis: Soll   > car_up
    signal s_rn : t_slv8_arr;    -- Ergebnis: car_lo > Soll

    signal s_nv  : integer range 0 to 2 := 0;
    signal s_run : std_logic;

begin

    s_sd_in <= i_U_soll_fp(1) & i_U_soll_fp(2) & i_U_soll_fp(3);

    p_sd : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_sd(1) <= s_sd_in;
            for k in 2 to G_LAT_MUL loop
                s_sd(k) <= s_sd(k - 1);
            end loop;
        end if;
    end process;

    s_soll(1) <= s_sd(G_LAT_MUL)(95 downto 64);
    s_soll(2) <= s_sd(G_LAT_MUL)(63 downto 32);
    s_soll(3) <= s_sd(G_LAT_MUL)(31 downto 0);

    gen_ph : for j in 1 to 3 generate

        -- Soll > oberer Traeger
        u_gt_up : fp_cmp_s
            port map (
                aclk => i_clk,
                s_axis_a_tvalid => '1', s_axis_a_tdata => s_soll(j),
                s_axis_b_tvalid => '1', s_axis_b_tdata => i_car_up_fp,
                m_axis_result_tvalid => open, m_axis_result_tdata => s_rp(j) );

        -- unterer Traeger > Soll  (Soll < car_lo)
        u_gt_lo : fp_cmp_s
            port map (
                aclk => i_clk,
                s_axis_a_tvalid => '1', s_axis_a_tdata => i_car_lo_fp,
                s_axis_b_tvalid => '1', s_axis_b_tdata => s_soll(j),
                m_axis_result_tvalid => open, m_axis_result_tdata => s_rn(j) );

        o_pos(j) <= s_run and s_rp(j)(0);
        o_neg(j) <= s_run and s_rn(j)(0) and (not s_rp(j)(0));

    end generate;

    -- Freigabe nach zwei Subzyklen mit gueltiger Eingangswandlung
    p_run : process (i_clk)
    begin
        if rising_edge(i_clk) then
            if i_enable = '1' and i_sub_strobe = '1' and s_nv < 2 then
                s_nv <= s_nv + 1;
            end if;
        end if;
    end process;

    s_run <= '1' when s_nv = 2 else '0';
    o_run <= s_run;

end rtl;
 