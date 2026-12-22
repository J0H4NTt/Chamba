----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 17:30:43
-- Design Name: 
-- Module Name: PD - Structural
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

entity PD is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- z.B. 10 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- z.B. 20us = 50kHz
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_epsilon       : in  sfixed (11 downto -7);
    i_sin_d         : in  sfixed (2 downto -21);
    i_k_PD          : in  integer range 0 to 255; -- Dummy, da bei dieser Auslegung k_PD = 1 ist!
    o_e_PD          : out sfixed (11 downto -7);
    o_Fertig        : out STD_LOGIC
  );
end PD;

architecture Structural of PD is

--# COMPONENT #

COMPONENT Mischer_PD is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_epsilon : in  sfixed (11 downto -7);
    i_sin_d   : in  sfixed (2 downto -21);
    o_e_PD    : out sfixed (11 downto -7);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

--# SIGNALE #

-- Mischer
signal r_Fertig_Mischer : STD_LOGIC := '0';
signal r_e_PD : sfixed (11 downto -7) := ( others => '0' );

-- Entity Ausgang
signal r_Fertig_PD : STD_LOGIC := '0';




begin --# BEGIN #

--# INSTANZEN #

Mischer : Mischer_PD
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_epsilon => i_epsilon,
    i_sin_d   => i_sin_d,
    o_e_PD    => r_e_PD,
    o_Fertig  => r_Fertig_Mischer
  );

--# KOMBINATORIK #

r_Fertig_PD <= r_Fertig_Mischer;
o_e_PD      <= r_e_PD;
o_Fertig    <= r_Fertig_PD;

--# PROZESSE #
-- keine Prozesse, da Struktur-Entität (Structural)


end Structural;
