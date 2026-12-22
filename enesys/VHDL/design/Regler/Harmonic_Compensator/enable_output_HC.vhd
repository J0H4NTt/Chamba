----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.05.2024 17:03:19
-- Design Name: 
-- Module Name: enable_output_HC - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity enable_output_HC is
 Port ( 
 i_clk : in std_logic;
 i_enable_hc : in std_logic;
 i_integral : in sfixed (10 downto -13);
 o_integral : out sfixed (10 downto -13)
 );
end enable_output_HC;

architecture Behavioral of enable_output_HC is

signal r_enable_hc : std_logic := '0';
signal r_integral_null : sfixed(10 downto -13) := to_sfixed(0.0,10,-13);

begin

r_enable_hc <= i_enable_hc;

disabled : process (i_clk)

begin

if rising_edge (i_clk) then

if r_enable_hc = '1' then
    o_integral <= i_integral;
elsif r_enable_hc = '0' then
o_integral <= r_integral_null;
end if;

end if;

end process disabled;

end Behavioral;
