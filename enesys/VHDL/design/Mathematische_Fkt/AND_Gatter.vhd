----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 27.02.2023
-- Design Name: 
-- Module Name: AND_Gatter - Behavioral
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

entity AND_Gatter is
Port (
	i_clk : in std_logic;
	i_bit_1  : in std_logic;
	i_bit_2  : in std_logic;
	o_ergebnis : out std_logic
);
end AND_Gatter;

architecture Behavioral of AND_Gatter is

begin

AND_Prozess : process(i_clk)
begin
    if rising_edge(i_clk) then
		o_ergebnis <= i_bit_1 and i_bit_2;
	end if;
end process;

end Behavioral;