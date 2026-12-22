----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 16.11.2026 13:19:47
-- Design Name: 
-- Module Name: pwm_predict - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Prediction fuer Modulator. Enthaelt das Ergebnis fuer einen Subzyklus 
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

entity pwm_predict is
    Generic (
        G_N_SUB   : positive := 10;
        G_LAT_DIV : positive := 28;   -- Latenz fp_div_s (aus IP-Summary)
        G_LAT_FMA : positive := 16    -- Latenz fp_fma_s (aus IP-Summary)
    );
    Port (
        i_clk        : in  std_logic;

        i_pre_strobe : in  std_logic;
        i_pre_k      : in  integer range 0 to G_N_SUB - 1;
        i_pre_up     : in  std_logic;
        i_U_soll_fp  : in  t_fp32_arr(1 to 3);   -- aus pwm_sample (o_U_soll_pre)
        i_U_ZK_fp    : in  t_fp32_arr(1 to 2);   -- aus pwm_sample (o_U_ZK_pre)

        o_t_up       : out t_fp32_arr(1 to 3);   -- Praediktion gegen oberen Traeger, Phase a,b,c
        o_t_lo       : out t_fp32_arr(1 to 3);   -- Praediktion gegen unteren Traeger
        o_valid      : out std_logic;            -- 1 Takt: o_t_* sind neu
        o_k          : out integer range 0 to G_N_SUB - 1;
        o_up         : out std_logic
    );
end pwm_predict;

architecture rtl of pwm_predict is

    constant C_LAT  : positive := G_LAT_DIV + G_LAT_FMA;
    constant C_FP_N : t_fp32   := real_to_fp32(real(G_N_SUB));

    -- Konstantentabellen (Elaborationszeit)
    function f_tab(n : positive; neg : boolean) return t_fp32_arr is
        variable r : t_fp32_arr(0 to n - 1);
    begin
        for k in 0 to n - 1 loop
            if neg then
                r(k) := real_to_fp32(-real(k));      -- -k
            else
                r(k) := real_to_fp32(real(n - k));   -- N-k
            end if;
        end loop;
        return r;
    end function;

    constant C_NEG : t_fp32_arr(0 to G_N_SUB - 1) := f_tab(G_N_SUB, true);
    constant C_POS : t_fp32_arr(0 to G_N_SUB - 1) := f_tab(G_N_SUB, false);

    component fp_div_s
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

    component fp_fma_s
        port (
            aclk                 : in  std_logic;
            s_axis_a_tvalid      : in  std_logic;
            s_axis_a_tdata       : in  std_logic_vector(31 downto 0);
            s_axis_b_tvalid      : in  std_logic;
            s_axis_b_tdata       : in  std_logic_vector(31 downto 0);
            s_axis_c_tvalid      : in  std_logic;
            s_axis_c_tdata       : in  std_logic_vector(31 downto 0);
            m_axis_result_tvalid : out std_logic;
            m_axis_result_tdata  : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Steuerinformation laeuft parallel zur Rechenkette mit
    type t_ctl is record
        v  : std_logic;
        up : std_logic;
        k  : integer range 0 to G_N_SUB - 1;
    end record;
    type t_ctl_arr is array (1 to C_LAT) of t_ctl;
    constant C_CTL_INIT : t_ctl := (v => '0', up => '1', k => 0);
    signal s_ctl    : t_ctl_arr := (others => C_CTL_INIT);   -- Index n = n Takte nach dem Vorab-Strobe
    signal s_ctl_in : t_ctl;

    -- Zwischenergebnisse
    signal s_x_up, s_x_lo : t_fp32_arr(1 to 3);   -- U_soll / U_ZK
    signal s_t_up, s_t_lo : t_fp32_arr(1 to 3);   -- FMA-Ergebnisse

    -- FMA-Operanden (aus den um G_LAT_DIV verzoegerten Steuerdaten)
    signal s_b    : t_fp32;
    signal s_c_up : t_fp32;
    signal s_c_lo : t_fp32;

    -- Ausgangsregister
    signal s_t_up_hold : t_fp32_arr(1 to 3) := (others => (others => '0'));
    signal s_t_lo_hold : t_fp32_arr(1 to 3) := (others => (others => '0'));
    signal s_valid_o   : std_logic := '0';
    signal s_up_o      : std_logic := '1';
    signal s_k_o       : integer range 0 to G_N_SUB - 1 := 0;

begin

    ---------------------------------------------------------------------------
    -- Steuer-Pipeline
    ---------------------------------------------------------------------------
    s_ctl_in <= (v => i_pre_strobe, up => i_pre_up, k => i_pre_k);

    p_ctl : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_ctl(1) <= s_ctl_in;
            for n in 2 to C_LAT loop
                s_ctl(n) <= s_ctl(n - 1);
            end loop;
        end if;
    end process;

    ---------------------------------------------------------------------------
    -- FMA-Operanden: b = +-N, c = Tabelle (Stufe nach dem Divider)
    ---------------------------------------------------------------------------
    s_b <= C_FP_N when s_ctl(G_LAT_DIV).up = '1'
           else '1' & C_FP_N(30 downto 0);                  -- -N

    -- oberer Traeger: steigend -k, fallend N-k
    s_c_up <= C_NEG(s_ctl(G_LAT_DIV).k) when s_ctl(G_LAT_DIV).up = '1'
              else C_POS(s_ctl(G_LAT_DIV).k);
    -- unterer Traeger: steigend N-k, fallend -k
    s_c_lo <= C_POS(s_ctl(G_LAT_DIV).k) when s_ctl(G_LAT_DIV).up = '1'
              else C_NEG(s_ctl(G_LAT_DIV).k);

    ---------------------------------------------------------------------------
    -- Rechenkette je Phase: x = U_soll / U_ZK, t = x * (+-N) + c
    ---------------------------------------------------------------------------
    gen_ph : for j in 1 to 3 generate

        u_div_up : fp_div_s
            port map (
                aclk => i_clk,
                s_axis_a_tvalid => '1', s_axis_a_tdata => i_U_soll_fp(j),
                s_axis_b_tvalid => '1', s_axis_b_tdata => i_U_ZK_fp(1),
                m_axis_result_tvalid => open, m_axis_result_tdata => s_x_up(j) );

        u_div_lo : fp_div_s
            port map (
                aclk => i_clk,
                s_axis_a_tvalid => '1', s_axis_a_tdata => i_U_soll_fp(j),
                s_axis_b_tvalid => '1', s_axis_b_tdata => i_U_ZK_fp(2),
                m_axis_result_tvalid => open, m_axis_result_tdata => s_x_lo(j) );

        u_fma_up : fp_fma_s
            port map (
                aclk => i_clk,
                s_axis_a_tvalid => '1', s_axis_a_tdata => s_x_up(j),
                s_axis_b_tvalid => '1', s_axis_b_tdata => s_b,
                s_axis_c_tvalid => '1', s_axis_c_tdata => s_c_up,
                m_axis_result_tvalid => open, m_axis_result_tdata => s_t_up(j) );

        u_fma_lo : fp_fma_s
            port map (
                aclk => i_clk,
                s_axis_a_tvalid => '1', s_axis_a_tdata => s_x_lo(j),
                s_axis_b_tvalid => '1', s_axis_b_tdata => s_b,
                s_axis_c_tvalid => '1', s_axis_c_tdata => s_c_lo,
                m_axis_result_tvalid => open, m_axis_result_tdata => s_t_lo(j) );

    end generate;

    ---------------------------------------------------------------------------
    -- Ergebnis nur bei markiertem Takt uebernehmen und halten
    ---------------------------------------------------------------------------
    p_out : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_valid_o <= s_ctl(C_LAT).v;
            if s_ctl(C_LAT).v = '1' then
                s_t_up_hold <= s_t_up;
                s_t_lo_hold <= s_t_lo;
                s_up_o      <= s_ctl(C_LAT).up;
                s_k_o       <= s_ctl(C_LAT).k;
            end if;
        end if;
    end process;

    o_t_up  <= s_t_up_hold;
    o_t_lo  <= s_t_lo_hold;
    o_valid <= s_valid_o;
    o_up    <= s_up_o;
    o_k     <= s_k_o;

end rtl;
