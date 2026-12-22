----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 13.11.2026 18:17:03
-- Design Name: 
-- Module Name: pwm_carrier_scale - rt1
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Skalierung der Carrier Signale, sodass Komperator arbeitet. 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

library pwm_lib;
use pwm_lib.pwm_types_pkg.ALL;

entity pwm_carrier_scale is
    Generic (
        G_LAT_MUL : positive := 8    -- Latenz fp_mul_s (aus IP-Summary)
    );
    Port (
        i_clk          : in  std_logic;

        i_tri_fp       : in  t_fp32;      -- 0 ... +1
        i_tri_sh_fp    : in  t_fp32;      -- -1 ... 0
        i_sub_strobe   : in  std_logic;   -- Beginn eines Subzyklus (am Traegerwert ausgerichtet)
        i_edge_impuls  : in  std_logic;
        i_dir_up       : in  std_logic;
        i_U_ZK_fp      : in  t_fp32_arr(1 to 2);   -- bereits pro Subzyklus abgetastet (pwm_sample)

        o_car_up_fp    : out t_fp32;      --  0 ... +U_ZK1
        o_car_lo_fp    : out t_fp32;      -- -U_ZK2 ... 0
        o_sub_strobe   : out std_logic;
        o_edge_impuls  : out std_logic;
        o_dir_up       : out std_logic
    );
end pwm_carrier_scale;

architecture rtl of pwm_carrier_scale is

    component fp_mul_s
        port (
            aclk                 : in  std_logic;
            s_axis_a_tvalid      : in  std_logic;
            s_axis_a_tdata       : in  std_logic_vector(31 downto 0);
            s_axis_b_tvalid      : in  std_logic;
            s_axis_b_tdata       : in  std_logic_vector(31 downto 0);
            m_axis_result_tvalid : out std_logic;
            m_axis_result_tdata  : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Laufzeitausgleich (sub, edge, up) um die Multiplizierer-Latenz
    type t_ctl_dly is array (1 to G_LAT_MUL) of std_logic_vector(2 downto 0);
    signal s_ctl_dly : t_ctl_dly := (others => "001");
    signal s_ctl_in  : std_logic_vector(2 downto 0);

    signal s_v_up, s_v_lo : std_logic;

begin

    -- oberer Traeger: tri * U_ZK1
    u_mul_up : fp_mul_s
        port map (
            aclk => i_clk,
            s_axis_a_tvalid => '1', s_axis_a_tdata => i_tri_fp,
            s_axis_b_tvalid => '1', s_axis_b_tdata => i_U_ZK_fp(1),
            m_axis_result_tvalid => s_v_up, m_axis_result_tdata => o_car_up_fp );

    -- unterer Traeger: (tri-1) * U_ZK2
    u_mul_lo : fp_mul_s
        port map (
            aclk => i_clk,
            s_axis_a_tvalid => '1', s_axis_a_tdata => i_tri_sh_fp,
            s_axis_b_tvalid => '1', s_axis_b_tdata => i_U_ZK_fp(2),
            m_axis_result_tvalid => s_v_lo, m_axis_result_tdata => o_car_lo_fp );

    s_ctl_in <= i_sub_strobe & i_edge_impuls & i_dir_up;

    p_dly : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_ctl_dly(1) <= s_ctl_in;
            for k in 2 to G_LAT_MUL loop
                s_ctl_dly(k) <= s_ctl_dly(k - 1);
            end loop;
        end if;
    end process;

    o_sub_strobe  <= s_ctl_dly(G_LAT_MUL)(2);
    o_edge_impuls <= s_ctl_dly(G_LAT_MUL)(1);
    o_dir_up      <= s_ctl_dly(G_LAT_MUL)(0);

end rtl;