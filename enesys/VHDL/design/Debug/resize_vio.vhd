----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.08.2021 11:22:02
-- Design Name: 
-- Module Name: resize_vio - Behavioral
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

entity resize_vio is
Generic
(
    a_in : integer;     -- Breite a_in bis b_in des Signals i_in
    b_in : integer;
    a_mult : integer;   -- Q-Format a_in . b_in des Signals i_mult
    b_mult : integer;
    a_out : integer;    -- Q-Format a_out . b_out des Signals o_out
    b_out : integer
);
Port (
i_clk : in STD_LOGIC;
i_in  : in STD_LOGIC_VECTOR ( a_in downto b_in );     --Eingangswert
i_mult : in sfixed (a_mult downto b_mult);     --Multiplikationswert
-- outs3
o_out  : out sfixed (a_out downto b_out)     --Ausgangswert
);
end resize_vio;

architecture Behavioral of resize_vio is

begin

tasks : process(i_clk) -- zustandsabhngige tasks
begin
if rising_edge(i_clk) then
    o_out <= resize(i_mult*to_sfixed(signed(i_in), a_mult, b_mult), a_out, b_out); 
end if;
end process;

end Behavioral;
