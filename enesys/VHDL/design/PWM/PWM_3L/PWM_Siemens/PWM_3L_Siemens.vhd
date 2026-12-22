----------------------------------------------------------------------------------
-- Company: Ruhr-Universitaet Bochum
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 13.11.2026 09:49:10
-- Design Name: 
-- Module Name: PWM_3L_Siemens - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: PWM Modulator for 3L Converter using Floating Point Operators. Optimized for Siemens Mobility
-- Description: 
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
use IEEE.FIXED_PKG.ALL;

library pwm_lib;
use pwm_lib.pwm_types_pkg.ALL;

entity PWM_3L_Siemens is
    Generic (
        G_F_CLK_HZ : positive := 100_000_000;
        G_F_SW_HZ  : positive := 10_000;
        G_N_SUB    : positive := 10;   -- Subzyklen pro Flanke
        G_LAT_CONV : positive := 6;    -- Latenz i2fp_s24_f0 (aus IP-Summary)
        G_LAT_MUL  : positive := 8;    -- Latenz fp_mul_s    (aus IP-Summary)
        G_LAT_DIV  : positive := 28;   -- Latenz fp_div_s    (aus IP-Summary)
        G_LAT_FMA  : positive := 16;   -- Latenz fp_fma_s    (aus IP-Summary)
        G_LAT_CMP  : positive := 2     -- Latenz fp_cmp_s    (aus IP-Summary)
    );
    Port (
        i_clk              : in  STD_LOGIC; -- 100 MHz
        i_clk_5_MHz        : in  STD_LOGIC; -- 5 MHz
        i_compBlankingTime : in  STD_LOGIC; -- WSZ-Kompensation aktivieren oder deaktivieren
        i_U_ZK_1_TP        : in  sfixed(10 downto -13);
        i_U_ZK_2_TP        : in  sfixed(10 downto -13);
        i_U_soll_1         : in  sfixed(10 downto -13);
        i_U_soll_2         : in  sfixed(10 downto -13);
        i_U_soll_3         : in  sfixed(10 downto -13);
        i_I_RN_1           : in  sfixed(10 downto -13);
        i_I_RN_2           : in  sfixed(10 downto -13);
        i_I_RN_3           : in  sfixed(10 downto -13);
        o_Sa               : out STD_LOGIC_VECTOR(3 downto 0);
        o_Sb               : out STD_LOGIC_VECTOR(3 downto 0);
        o_Sc               : out STD_LOGIC_VECTOR(3 downto 0);
        o_edge_impuls      : out STD_LOGIC
    );
end PWM_3L_Siemens;

architecture rtl of PWM_3L_Siemens is

    -- Vorlauf des Vorab-Strobe, damit das Praediktionsergebnis im Takt von s_car_sub vorliegt
    function f_lead(lat_div, lat_fma, lat_conv, lat_mul : positive) return positive is
        variable v : integer;
    begin
        v := lat_div + lat_fma + 1 - lat_conv - 2 * lat_mul;
        if v < 1 then return 1; else return v; end if;
    end function;

    constant C_LEAD : positive := f_lead(G_LAT_DIV, G_LAT_FMA, G_LAT_CONV, G_LAT_MUL);
    constant C_H    : positive := G_F_CLK_HZ / (2 * G_F_SW_HZ);
    constant C_HS   : positive := C_H / G_N_SUB;


    -- Eingangswandlung
    signal s_valid     : std_logic;
    signal s_U_ZK_fp   : t_fp32_arr(1 to 2);
    signal s_U_soll_fp : t_fp32_arr(1 to 3);
    signal s_I_RN_fp   : t_fp32_arr(1 to 3);

    -- Dreieckgenerator
    signal s_tri_fp    : t_fp32;
    signal s_tri_sh_fp : t_fp32;
    signal s_tri_sub   : std_logic;
    signal s_tri_edge  : std_logic;
    signal s_tri_up    : std_logic;
    signal s_pre_strobe : std_logic;
    signal s_pre_k      : integer range 0 to G_N_SUB - 1;
    signal s_pre_up     : std_logic;

    -- Traegerskalierung
    signal s_car_up_fp : t_fp32;
    signal s_car_lo_fp : t_fp32;
    signal s_car_sub   : std_logic;
    signal s_car_edge  : std_logic;
    signal s_car_up    : std_logic;

    -- Praediktion
    signal s_t_up      : t_fp32_arr(1 to 3);
    signal s_t_lo      : t_fp32_arr(1 to 3);
    signal s_pr_valid  : std_logic;
    signal s_pr_up     : std_logic;
    signal s_pr_k      : integer range 0 to G_N_SUB - 1;

    -- Sample-Block
    signal s_zk_pre     : t_fp32_arr(1 to 2);
    signal s_soll_pre   : t_fp32_arr(1 to 3);
    signal s_zk_car     : t_fp32_arr(1 to 2);
    signal s_U_soll_hld : t_fp32_arr(1 to 3);   -- U_soll, am Traegertakt der Spitze uebernommen

    -- Komparator
    signal s_pos : std_logic_vector(1 to 3);
    signal s_neg : std_logic_vector(1 to 3);
    signal s_run : std_logic;

begin

    assert C_LEAD + G_LAT_CONV + G_LAT_MUL <= C_HS
        report "PWM_3L_Siemens: G_LEAD + G_LAT_CONV + G_LAT_MUL muss <= H/N sein (Sample-Block)"
        severity failure;

    u_in_conv : entity work.pwm_in_conv
        port map (
            i_clk       => i_clk,
            i_U_ZK_1_TP => i_U_ZK_1_TP,
            i_U_ZK_2_TP => i_U_ZK_2_TP,
            i_U_soll_1  => i_U_soll_1,
            i_U_soll_2  => i_U_soll_2,
            i_U_soll_3  => i_U_soll_3,
            i_I_RN_1    => i_I_RN_1,
            i_I_RN_2    => i_I_RN_2,
            i_I_RN_3    => i_I_RN_3,
            o_valid     => s_valid,
            o_U_ZK_fp   => s_U_ZK_fp,
            o_U_soll_fp => s_U_soll_fp,
            o_I_RN_fp   => s_I_RN_fp
        );

    u_tri_gen : entity work.pwm_tri_gen
        generic map (
            G_F_CLK_HZ => G_F_CLK_HZ,
            G_F_SW_HZ  => G_F_SW_HZ,
            G_N_SUB    => G_N_SUB,
            G_LAT_CONV => G_LAT_CONV,
            G_LAT_MUL  => G_LAT_MUL,
            G_LEAD     => C_LEAD
        )
        port map (
            i_clk         => i_clk,
            o_tri_fp      => s_tri_fp,
            o_tri_sh_fp   => s_tri_sh_fp,
            o_sub_strobe  => s_tri_sub,
            o_edge_impuls => s_tri_edge,
            o_dir_up      => s_tri_up,
            o_pre_strobe  => s_pre_strobe,
            o_pre_k       => s_pre_k,
            o_pre_up      => s_pre_up
        );

    u_sample : entity work.pwm_sample
        generic map (
            G_N_SUB => G_N_SUB
        )
        port map (
            i_clk         => i_clk,
            i_pre_strobe  => s_pre_strobe,
            i_pre_k       => s_pre_k,
            i_sub_strobe  => s_tri_sub,
            i_edge_impuls => s_tri_edge,
            i_U_ZK_fp     => s_U_ZK_fp,
            i_U_soll_fp   => s_U_soll_fp,
            o_U_ZK_pre    => s_zk_pre,
            o_U_soll_pre  => s_soll_pre,
            o_U_ZK_car    => s_zk_car,
            o_U_soll_car  => s_U_soll_hld
        );

    u_car_scale : entity work.pwm_carrier_scale
        generic map (
            G_LAT_MUL => G_LAT_MUL
        )
        port map (
            i_clk         => i_clk,
            i_tri_fp      => s_tri_fp,
            i_tri_sh_fp   => s_tri_sh_fp,
            i_sub_strobe  => s_tri_sub,
            i_edge_impuls => s_tri_edge,
            i_dir_up      => s_tri_up,
            i_U_ZK_fp     => s_zk_car,
            o_car_up_fp   => s_car_up_fp,
            o_car_lo_fp   => s_car_lo_fp,
            o_sub_strobe  => s_car_sub,
            o_edge_impuls => s_car_edge,
            o_dir_up      => s_car_up
        );

    u_predict : entity work.pwm_predict
        generic map (
            G_N_SUB   => G_N_SUB,
            G_LAT_DIV => G_LAT_DIV,
            G_LAT_FMA => G_LAT_FMA
        )
        port map (
            i_clk        => i_clk,
            i_pre_strobe => s_pre_strobe,
            i_pre_k      => s_pre_k,
            i_pre_up     => s_pre_up,
            i_U_soll_fp  => s_soll_pre,
            i_U_ZK_fp    => s_zk_pre,
            o_t_up       => s_t_up,
            o_t_lo       => s_t_lo,
            o_valid      => s_pr_valid,
            o_k          => s_pr_k,
            o_up         => s_pr_up
        );

    u_cmp : entity work.pwm_comparator
        generic map (
            G_LAT_MUL => G_LAT_MUL,
            G_LAT_CMP => G_LAT_CMP
        )
        port map (
            i_clk        => i_clk,
            i_sub_strobe => s_car_sub,
            i_enable     => s_valid,
            i_U_soll_fp  => s_U_soll_hld,
            i_car_up_fp  => s_car_up_fp,
            i_car_lo_fp  => s_car_lo_fp,
            o_pos        => s_pos,
            o_neg        => s_neg,
            o_run        => s_run
        );

    u_sw : entity work.pwm_switch_ctrl
        generic map (
            G_LAT_CMP => G_LAT_CMP
        )
        port map (
            i_clk         => i_clk,
            i_edge_impuls => s_car_edge,
            i_pos         => s_pos,
            i_neg         => s_neg,
            o_Sa          => o_Sa,
            o_Sb          => o_Sb,
            o_Sc          => o_Sc
        );

    o_edge_impuls <= s_car_edge;

end rtl;