----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 13.11.2026 11:51:05
-- Design Name: 
-- Module Name: pwm_tri_gen - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Grund Dreiecksgenerator --> Generiert FlankenSignal von normiert von 0 - 1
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
use IEEE.NUMERIC_STD.ALL;

library pwm_lib;
use pwm_lib.pwm_types_pkg.ALL;

entity pwm_tri_gen is
    Generic (
        G_F_CLK_HZ  : positive := 100_000_000;
        G_F_SW_HZ   : positive := 10_000;
        G_N_SUB     : positive := 10;       -- Subzyklen pro Flanke
        G_LAT_CONV  : positive := 6;        -- Latenz i2fp_s24_f0 (aus IP-Summary)
        G_LAT_MUL   : positive := 8;        -- Latenz fp_mul_s    (aus IP-Summary)
        G_LEAD      : positive := 23        -- Vorlauf des Vorab-Strobe in Takten (1 ... H/N-1)
    );
    Port (
        i_clk         : in  std_logic;
        o_tri_fp      : out t_fp32;     -- oberer Traeger  0 ... +1
        o_tri_sh_fp   : out t_fp32;     -- unterer Traeger -1 ... 0
        o_sub_strobe  : out std_logic;  -- 1 Takt am Beginn jedes Subzyklus (enthaelt edge_impuls)
        o_edge_impuls : out std_logic;  -- 1 Takt an jedem Umkehrpunkt
        o_dir_up      : out std_logic;  -- '1' = steigende Flanke
        o_pre_strobe  : out std_logic;                          -- ungedelayed, G_LEAD vor Subzyklus-Beginn
        o_pre_k       : out integer range 0 to G_N_SUB - 1;     -- Index des kommenden Subzyklus
        o_pre_up      : out std_logic                           -- Richtung des kommenden Subzyklus
    );
end pwm_tri_gen;

architecture rtl of pwm_tri_gen is

    constant C_H     : positive := G_F_CLK_HZ / (2 * G_F_SW_HZ);   -- Takte pro Flanke
    constant C_HS    : positive := C_H / G_N_SUB;                  -- Takte pro Subzyklus
    constant C_LAT   : positive := G_LAT_CONV + G_LAT_MUL;
    constant C_INV_H : t_fp32   := real_to_fp32(1.0 / real(C_H));

    component i2fp_s24_f0
        port (
            aclk                 : in  std_logic;
            s_axis_a_tvalid      : in  std_logic;
            s_axis_a_tdata       : in  std_logic_vector(23 downto 0);
            m_axis_result_tvalid : out std_logic;
            m_axis_result_tdata  : out std_logic_vector(31 downto 0)
        );
    end component;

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

    -- Zaehler
    signal s_cnt   : integer range 0 to C_H := 0;
    signal s_up    : std_logic := '1';
    signal s_edge  : std_logic := '0';

    -- Subzyklen
    signal s_sc     : integer range 0 to C_HS - 1 := 0;
    signal s_sub    : std_logic := '1';
    signal s_k      : integer range 0 to G_N_SUB - 1 := 0;
    signal s_pre    : std_logic := '0';
    signal s_pre_k  : integer range 0 to G_N_SUB - 1 := 1;
    signal s_pre_up : std_logic := '1';

    -- oberer Traeger
    signal s_cnt_slv : std_logic_vector(23 downto 0);
    signal s_cnt_fp  : t_fp32;
    signal s_v_conv  : std_logic;
    signal s_v_mul   : std_logic;

    -- unterer Traeger
    signal s_cnt_sh_slv : std_logic_vector(23 downto 0);
    signal s_cnt_sh_fp  : t_fp32;
    signal s_v_conv_sh  : std_logic;
    signal s_v_mul_sh   : std_logic;

    -- Laufzeitausgleich (sub, edge, up)
    type t_dly is array (0 to C_LAT - 1) of std_logic_vector(2 downto 0);
    signal s_dly : t_dly := (others => "001");

begin

    assert (C_H mod G_N_SUB) = 0
        report "pwm_tri_gen: H ist nicht durch G_N_SUB teilbar"
        severity failure;

    assert (G_LEAD >= 1) and (G_LEAD <= C_HS - 1)
        report "pwm_tri_gen: G_LEAD muss zwischen 1 und H/N-1 liegen"
        severity failure;

    ---------------------------------------------------------------------------
    -- Auf/Ab-Zaehler, Subzyklus-Zaehler, Vorab-Strobe
    ---------------------------------------------------------------------------
    p_cnt : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_edge <= '0';

            -- Subzyklus-Zaehler (synchron zur Flanke, weil H = N * C_HS)
            s_sub <= '0';
            if s_sc = C_HS - 1 then
                s_sc  <= 0;
                s_sub <= '1';
            else
                s_sc <= s_sc + 1;
            end if;

            -- Index des laufenden Subzyklus (gilt ab dem Takt, in dem s_sub = '1' ist)
            if s_sc = C_HS - 1 then
                if s_k = G_N_SUB - 1 then
                    s_k <= 0;
                else
                    s_k <= s_k + 1;
                end if;
            end if;

            -- Vorab-Strobe samt k/Richtung des kommenden Subzyklus
            s_pre <= '0';
            if s_sc = C_HS - G_LEAD - 1 then
                s_pre <= '1';
                if s_k = G_N_SUB - 1 then
                    s_pre_k  <= 0;
                    s_pre_up <= not s_up;     -- naechste Flanke laeuft in Gegenrichtung
                else
                    s_pre_k  <= s_k + 1;
                    s_pre_up <= s_up;
                end if;
            end if;

            -- Auf/Ab-Zaehler 0 -> H -> 0
            if s_up = '1' then
                if s_cnt = C_H - 1 then
                    s_cnt  <= C_H;
                    s_up   <= '0';
                    s_edge <= '1';
                else
                    s_cnt <= s_cnt + 1;
                end if;
            else
                if s_cnt = 1 then
                    s_cnt  <= 0;
                    s_up   <= '1';
                    s_edge <= '1';
                else
                    s_cnt <= s_cnt - 1;
                end if;
            end if;
        end if;
    end process;

    -- 0 ... H
    s_cnt_slv    <= std_logic_vector(to_signed(s_cnt, 24));
    -- -H ... 0
    s_cnt_sh_slv <= std_logic_vector(to_signed(s_cnt - C_H, 24));

    ---------------------------------------------------------------------------
    -- Oberer Traeger
    ---------------------------------------------------------------------------
    u_i2f : i2fp_s24_f0
        port map (
            aclk => i_clk, s_axis_a_tvalid => '1', s_axis_a_tdata => s_cnt_slv,
            m_axis_result_tvalid => s_v_conv, m_axis_result_tdata => s_cnt_fp );

    u_mul : fp_mul_s
        port map (
            aclk => i_clk,
            s_axis_a_tvalid => '1', s_axis_a_tdata => s_cnt_fp,
            s_axis_b_tvalid => '1', s_axis_b_tdata => C_INV_H,
            m_axis_result_tvalid => s_v_mul, m_axis_result_tdata => o_tri_fp );

    ---------------------------------------------------------------------------
    -- Unterer (shifted) Traeger
    ---------------------------------------------------------------------------
    u_i2f_sh : i2fp_s24_f0
        port map (
            aclk => i_clk, s_axis_a_tvalid => '1', s_axis_a_tdata => s_cnt_sh_slv,
            m_axis_result_tvalid => s_v_conv_sh, m_axis_result_tdata => s_cnt_sh_fp );

    u_mul_sh : fp_mul_s
        port map (
            aclk => i_clk,
            s_axis_a_tvalid => '1', s_axis_a_tdata => s_cnt_sh_fp,
            s_axis_b_tvalid => '1', s_axis_b_tdata => C_INV_H,
            m_axis_result_tvalid => s_v_mul_sh, m_axis_result_tdata => o_tri_sh_fp );

    ---------------------------------------------------------------------------
    -- Laufzeitausgleich sub / edge / Richtung
    ---------------------------------------------------------------------------
    p_dly : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_dly(0) <= s_sub & s_edge & s_up;
            for k in 1 to C_LAT - 1 loop
                s_dly(k) <= s_dly(k - 1);
            end loop;
        end if;
    end process;

    o_sub_strobe  <= s_dly(C_LAT - 1)(2);
    o_edge_impuls <= s_dly(C_LAT - 1)(1);
    o_dir_up      <= s_dly(C_LAT - 1)(0);

    o_pre_strobe <= s_pre;
    o_pre_k      <= s_pre_k;
    o_pre_up     <= s_pre_up;

end rtl;