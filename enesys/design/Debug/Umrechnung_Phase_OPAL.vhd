----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 04.02.2022 21:10:55
-- Design Name: 
-- Module Name: Umrechnung_Phase_OPAL - Behavioral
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


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Umrechnung_Phase_OPAL is
    Port (
        i_clk : in STD_LOGIC;
        i_theta_Netz : in sfixed (2 downto -21);
        o_theta_Netz : out signed(17 downto 0)
    );
end Umrechnung_Phase_OPAL;

architecture Behavioral of Umrechnung_Phase_OPAL is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
--signal d_theta_Netz : signed(18 downto 0); -- 0...18 Bit Ausgabe
signal d_theta_Netz : signed(17 downto 0); -- 0...17 Bit Ausgabe
--signal mult_65536 : sfixed(18 downto 0) := to_sfixed(65536, 18,0); -- 0...18 Bit Ausgabe
signal mult_32768 : sfixed(17 downto 0) := to_sfixed(32768, 17,0); -- 0...17 Bit Ausgabe

begin                 
 -- ################################################################################################

resize_process : process (i_clk)
begin
    if rising_edge (i_clk) then        
        --d_theta_Netz <= to_signed( resize(i_theta_Netz*mult_65536, mult_65536), d_theta_Netz); --Multiplikation mit 2^16=65536 -- 0...18 Bit Ausgabe
        d_theta_Netz <= to_signed( resize(i_theta_Netz*mult_32768, mult_32768), d_theta_Netz); --Multiplikation mit 2^15=32768 -- 0...17 Bit Ausgabe
    end if;
end process resize_process;

o_theta_Netz <= d_theta_Netz;
 
end Behavioral;
