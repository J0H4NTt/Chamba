----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 01.10.2021 12:19:51
-- Design Name: 
-- Module Name: clock_divider - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity clock_divider is
Generic (
    divider_half : integer -- f_Low = f_High / (2*divider_half)
);
Port (
    i_clk_High  : in std_logic;
    o_clk_Low  : out std_logic
);
end clock_divider;

architecture Behavioral of clock_divider is

signal clk_High : std_logic;
signal clk_Low : std_logic := '0';

begin

clk_High <= i_clk_High;

main_process : process (i_clk_High)
variable counter : integer range 0 to divider_half - 1 := 0;
begin
if rising_edge (i_clk_High) then 
    if counter = divider_half - 1 then
        clk_Low <= not clk_Low;
        counter := 0;
    else
        counter := counter + 1;
    end if;
end if;
end process main_process;

o_clk_Low <= clk_Low;

end Behavioral;
