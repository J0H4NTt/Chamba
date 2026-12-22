----------------------------------------------------------------------------------
-- Company: 
-- Engineer: jan Goericke
-- 
-- Create Date: 03.05.2024 10:42:51
-- Design Name: 
-- Module Name: AWU_MAJG - Behavioral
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

entity AWU_MAJG is
Port ( 
 i_clk : in STD_LOGIC;
 i_awu : in sfixed (23 downto -13);
 i_lim_flag : in std_logic;
 o_awu : out sfixed (23 downto -13)
);
end AWU_MAJG;

architecture Behavioral of AWU_MAJG is

signal r_lim_flag : STD_LOGIC;
signal r_i_awu, r_o_awu : sfixed (23 downto -13);

begin

r_lim_flag <= i_lim_flag;
r_i_awu <= i_awu;
o_awu <= r_o_awu;

AWU : process (i_clk)
begin
    if r_lim_flag = '1' then
    r_o_awu <= to_sfixed(0.0,23,-13); 
else
r_o_awu <= r_i_awu;
end if;
end process AWU;
end Behavioral;
