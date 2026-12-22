----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 25.08.2021 17:52:29
-- Design Name: 
-- Module Name: resize_mult_ab_to_int_cd - Behavioral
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

entity resize_sfixed is
    Generic
(
    a : integer;        -- Eingangswert im Q-Format Qa.b
    b : integer;
    c : integer;        -- Ausgangswert im Q-Format Qc.d
    d : integer
);
Port (
i_ab  : in sfixed (a downto b);     --Eingangswert
o_cd  : out sfixed (c downto d)    --Ausgangswert
);
end resize_sfixed;

architecture Behavioral of resize_sfixed is

begin

o_cd <= resize(i_ab, c, d);


end Behavioral;