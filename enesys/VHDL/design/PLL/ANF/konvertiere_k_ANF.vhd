----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 05.12.2021 22:33:01
-- Design Name: 
-- Module Name: konvertiere_k_ANF - Behavioral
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

entity konvertiere_k_ANF is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_k_ANF : in integer range 0 to 511;
    o_k_ANF : out sfixed (11 downto 0)
  );
end konvertiere_k_ANF;

architecture Behavioral of konvertiere_k_ANF is

signal tmp : sfixed (11 downto 0) := to_sfixed(300,11,0);

begin

o_k_ANF <= tmp;

Konvertierung : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    tmp <= to_sfixed(i_k_ANF,tmp);
  end if;
end process;


end Behavioral;
