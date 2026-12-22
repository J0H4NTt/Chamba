----------------------------------------------------------------------------------
-- Company: RUB     
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 16.11.2026 21:49:31
-- Design Name: 
-- Module Name: pwm_sample - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
-- Zentraler Sample-Block (liegt VOR pwm_predict und pwm_carrier_scale)
--
-- U_ZK   : wird bei jedem Subzyklus neu abgetastet (Vorab-Strobe)
-- U_soll : wird nur einmal pro Dreiecksflanke abgetastet (Vorab-Strobe von Subzyklus 0,
--          also kurz vor der Spitze), danach bis zur naechsten Flanke gehalten
--
-- Zwei Zeitbezuege:
--   *_pre : fuer pwm_predict. Im Vorab-Strobe-Takt gilt sofort der neue Wert (Bypass).
--   *_car : fuer pwm_carrier_scale bzw. Spitze des Traegers. Werden erst im Takt des
--           (verzoegerten) sub_strobe bzw. edge_impuls des Dreieckgenerators uebernommen,
--           damit sie zum Traegerwert am Eingang von pwm_carrier_scale passen.
-- Beide Zeitbezuege stammen aus derselben Abtastung, Praediktion und Traeger
-- rechnen also mit identischen Werten.
--
-- Voraussetzung: G_LEAD + G_LAT_CONV + G_LAT_MUL <= H/N (wird im Top geprueft).
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

library pwm_lib;
use pwm_lib.pwm_types_pkg.ALL;

entity pwm_sample is
    Generic (
        G_N_SUB : positive := 10
    );
    Port (
        i_clk         : in  std_logic;

        -- Zeitbezug Vorab-Strobe (aus pwm_tri_gen, ungedelayed)
        i_pre_strobe  : in  std_logic;
        i_pre_k       : in  integer range 0 to G_N_SUB - 1;

        -- Zeitbezug Traeger (aus pwm_tri_gen, um die Generator-Latenz verzoegert)
        i_sub_strobe  : in  std_logic;
        i_edge_impuls : in  std_logic;

        -- live aus pwm_in_conv
        i_U_ZK_fp     : in  t_fp32_arr(1 to 2);
        i_U_soll_fp   : in  t_fp32_arr(1 to 3);

        -- fuer pwm_predict
        o_U_ZK_pre    : out t_fp32_arr(1 to 2);
        o_U_soll_pre  : out t_fp32_arr(1 to 3);

        -- fuer pwm_carrier_scale / Traegerspitze
        o_U_ZK_car    : out t_fp32_arr(1 to 2);
        o_U_soll_car  : out t_fp32_arr(1 to 3)
    );
end pwm_sample;

architecture rtl of pwm_sample is

    -- Stufe 1: Abtastung am Vorab-Strobe
    signal s_zk_pre_h   : t_fp32_arr(1 to 2) := (others => (others => '0'));
    signal s_zk_pre_u   : t_fp32_arr(1 to 2);
    signal s_soll_pre_h : t_fp32_arr(1 to 3) := (others => (others => '0'));
    signal s_soll_pre_u : t_fp32_arr(1 to 3);
    signal s_first      : std_logic;

    -- Stufe 2: Uebernahme am Traegertakt
    signal s_zk_car_h   : t_fp32_arr(1 to 2) := (others => (others => '0'));
    signal s_zk_car_u   : t_fp32_arr(1 to 2);
    signal s_soll_car_h : t_fp32_arr(1 to 3) := (others => (others => '0'));
    signal s_soll_car_u : t_fp32_arr(1 to 3);

begin

    -- U_soll nur am Beginn einer Flanke (Subzyklus 0)
    s_first <= '1' when (i_pre_strobe = '1' and i_pre_k = 0) else '0';

    gen_zk : for j in 1 to 2 generate
        -- U_ZK: jeder Subzyklus
        s_zk_pre_u(j) <= i_U_ZK_fp(j) when i_pre_strobe = '1' else s_zk_pre_h(j);
        -- Uebernahme in die Traegerstufe
        s_zk_car_u(j) <= s_zk_pre_h(j) when i_sub_strobe = '1' else s_zk_car_h(j);
    end generate;

    gen_soll : for j in 1 to 3 generate
        s_soll_pre_u(j) <= i_U_soll_fp(j) when s_first = '1' else s_soll_pre_h(j);
        s_soll_car_u(j) <= s_soll_pre_h(j) when i_edge_impuls = '1' else s_soll_car_h(j);
    end generate;

    p_hold : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_zk_pre_h   <= s_zk_pre_u;
            s_soll_pre_h <= s_soll_pre_u;
            s_zk_car_h   <= s_zk_car_u;
            s_soll_car_h <= s_soll_car_u;
        end if;
    end process;

    o_U_ZK_pre   <= s_zk_pre_u;
    o_U_soll_pre <= s_soll_pre_u;
    o_U_ZK_car   <= s_zk_car_u;
    o_U_soll_car <= s_soll_car_u;

end rtl;
