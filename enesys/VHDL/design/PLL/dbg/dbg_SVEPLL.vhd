----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 14.02.2022 14:11:37
-- Design Name: 
-- Module Name: dbg_SVEPLL - Debug
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
    -- Debug SVEPLL mit Pipeline
    -- Kann spaeter nach Verifikation geloescht werden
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

entity dbg_SVEPLL is
  Port ( 
    i_Clk               : in STD_LOGIC;
    i_Fertig_PLL_alpha  : in STD_LOGIC;
    i_Fertig_PLL_beta   : in STD_LOGIC;
    i_Starte_PSE        : in STD_LOGIC;
    i_Fertig_SVEPLL     : in STD_LOGIC;
    i_Eingangsspg_alpha : in sfixed (10 downto  -7);
    i_U_PSE             : in sfixed (10 downto  -7);
    i_theta             : in sfixed ( 2 downto -21)
  );
end dbg_SVEPLL;

architecture Debug of dbg_SVEPLL is

--# COMPONENT #


--# SIGNALE #


--# DEBUG MARKERS # 
signal d_Fertig_PLL_alpha : STD_LOGIC := '0';
signal d_Fertig_PLL_beta  : STD_LOGIC := '0';
signal d_Starte_PSE       : STD_LOGIC := '0';
signal d_Fertig_SVEPLL    : STD_LOGIC := '0';
signal d_u_alpha : integer range -16384 to 16383 := 0;
signal d_u_PSE   : integer range -16384 to 16383 := 0;
signal d_theta   : integer range  -8192 to  8191 := 0;

attribute mark_debug : string;
attribute mark_debug of d_Fertig_PLL_alpha : signal is "true";
attribute mark_debug of d_Fertig_PLL_beta  : signal is "true";
attribute mark_debug of d_Starte_PSE       : signal is "true";
attribute mark_debug of d_Fertig_SVEPLL    : signal is "true";
attribute mark_debug of d_u_alpha          : signal is "true";
attribute mark_debug of d_u_PSE            : signal is "true";
attribute mark_debug of d_theta            : signal is "true";

begin --# BEGIN #

--# INSTANZEN #


--# KOMBINATORIK #


--# PROZESSE #
DBG_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    d_Fertig_PLL_alpha <= i_Fertig_PLL_alpha;
    d_Fertig_PLL_beta  <= i_Fertig_PLL_beta ;
    d_Starte_PSE       <= i_Starte_PSE      ;
    d_Fertig_SVEPLL    <= i_Fertig_SVEPLL   ;
    d_u_alpha          <= to_integer( resize( (to_sfixed( 100, 8,0) * i_Eingangsspg_alpha) , 15, 0 ) );
    d_u_PSE            <= to_integer( resize( (to_sfixed( 100, 8,0) * i_U_PSE            ) , 15, 0 ) );
    d_theta            <= to_integer( resize( (to_sfixed(1000,11,0) * i_theta            ) , 14, 0 ) );
  end if;
end process;


end Debug;
