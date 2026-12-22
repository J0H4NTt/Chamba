----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.02.2022 23:45:16
-- Design Name: 
-- Module Name: voltageError_BTC_2L - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Berechnet anhand der aktuellen U_ZK Spannungen und der IGBT Totzeit den daraus entstehenden Spannungsfehler. Wird in der PWM optional kompensiert.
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
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity voltageError_BTC_2L is
generic (
    i_T_us              : in sfixed (10 downto -4) -- GANZE Periodendauer PWM. Bei 10kHz->100us. Bei 5kHz->200us.
);
Port (
    i_clk               : in STD_LOGIC;
    i_WSZ_us            : in sfixed (4 downto -4); -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden)
    --i_U_ZK_1_TP         : in sfixed (10 downto -5); -- U_ZK1 Spannung in 10 downto -5
    --i_U_ZK_2_TP         : in sfixed (10 downto -5); -- U_ZK2 Spannung in 10 downto -5
    i_U_ZK_TP           : in sfixed (10 downto -13); -- U_ZK Spannung in 10 downto -5
    --o_delta_u_set_pos   : out sfixed (10 downto -5); -- Spannungsfehler bei oberem Referenzsignale
    --o_delta_u_set_neg   : out sfixed (10 downto -5); -- Spannungsfehler bei unterem Referenzsignale
    o_delta_u_set       : out sfixed (10 downto -5) -- Spannungsfehler bei unterem Referenzsignale
);
end voltageError_BTC_2L;

architecture Behavioral of voltageError_BTC_2L is

signal r_normalised_gradient : sfixed (0 downto -13);

begin

r_normalised_gradient <= resize( to_sfixed(0.03,0,-13), r_normalised_gradient);


calc : process (i_clk)
begin
--    o_delta_u_set_pos     <= resize( i_U_ZK_1_TP * r_normalised_gradient, 10, -5);
--    o_delta_u_set_neg     <= resize( i_U_ZK_2_TP * r_normalised_gradient, 10, -5);
    o_delta_u_set     <= resize( i_U_ZK_TP * r_normalised_gradient, 10, -5);
end process calc;


end Behavioral;
