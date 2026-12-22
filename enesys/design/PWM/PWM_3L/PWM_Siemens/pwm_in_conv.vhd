----------------------------------------------------------------------------------
-- Company: Ruhr Universitaet Bochum
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 13.11.2026 10:33:53
-- Design Name: 
-- Module Name: pwm_in_conv - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Conversion from sfixed to floating point half-precision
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

entity pwm_in_conv is
    Port (
        i_clk        : in  std_logic;
        i_U_ZK_1_TP  : in  sfixed(10 downto -13);
        i_U_ZK_2_TP  : in  sfixed(10 downto -13);
        i_U_soll_1   : in  sfixed(10 downto -13);
        i_U_soll_2   : in  sfixed(10 downto -13);
        i_U_soll_3   : in  sfixed(10 downto -13);
        i_I_RN_1     : in  sfixed(10 downto -13);
        i_I_RN_2     : in  sfixed(10 downto -13);
        i_I_RN_3     : in  sfixed(10 downto -13);

        o_valid      : out std_logic;
        o_U_ZK_fp    : out t_fp32_arr(1 to 2);
        o_U_soll_fp  : out t_fp32_arr(1 to 3);
        o_I_RN_fp    : out t_fp32_arr(1 to 3)
    );
end pwm_in_conv;

architecture rtl of pwm_in_conv is

    component fx2fp_s24_f13
        port (
            aclk                 : in  std_logic;
            s_axis_a_tvalid      : in  std_logic;
            s_axis_a_tdata       : in  std_logic_vector(23 downto 0);
            m_axis_result_tvalid : out std_logic;
            m_axis_result_tdata  : out std_logic_vector(31 downto 0)
        );
    end component;

    type t_slv24_arr is array (0 to 7) of std_logic_vector(23 downto 0);

    signal s_in : t_slv24_arr;
    signal s_fp : t_fp32_arr(0 to 7);
    signal s_v  : std_logic_vector(0 to 7);

begin

    s_in(0) <= to_slv(i_U_ZK_1_TP);
    s_in(1) <= to_slv(i_U_ZK_2_TP);
    s_in(2) <= to_slv(i_U_soll_1);
    s_in(3) <= to_slv(i_U_soll_2);
    s_in(4) <= to_slv(i_U_soll_3);
    s_in(5) <= to_slv(i_I_RN_1);
    s_in(6) <= to_slv(i_I_RN_2);
    s_in(7) <= to_slv(i_I_RN_3);

    gen_conv : for k in 0 to 7 generate
        u_cv : fx2fp_s24_f13
            port map (
                aclk                 => i_clk,
                s_axis_a_tvalid      => '1',
                s_axis_a_tdata       => s_in(k),
                m_axis_result_tvalid => s_v(k),
                m_axis_result_tdata  => s_fp(k)
            );
    end generate;

    o_U_ZK_fp   <= (1 => s_fp(0), 2 => s_fp(1));
    o_U_soll_fp <= (1 => s_fp(2), 2 => s_fp(3), 3 => s_fp(4));
    o_I_RN_fp   <= (1 => s_fp(5), 2 => s_fp(6), 3 => s_fp(7));

    o_valid <= '1' when s_v = "11111111" else '0';

end rtl;

