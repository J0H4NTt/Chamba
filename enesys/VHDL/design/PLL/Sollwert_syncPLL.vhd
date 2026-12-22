library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;
use IEEE.NUMERIC_STD.ALL;

entity Sollwert_syncPLL is
    Port ( 
        i_clk : in std_logic;
		i_PLL_is_null : in std_logic;
		i_freigabe_opal : in std_logic;
		i_Sollwert : in sfixed (10 downto -13);
		o_sollwert : out sfixed (10 downto -13);
		o_trigger_sprung : out std_logic
        );
end Sollwert_syncPLL;


architecture Behavioral of Sollwert_syncPLL is

signal r_Sollwert     : sfixed (10 downto -13);
signal r_Sollwert_temp : sfixed (10 downto -13);
signal r_PLL_is_null : std_logic;

begin

o_sollwert <= r_Sollwert;

AKTION: process (i_clk)
begin
if rising_edge(i_Clk) then
r_PLL_is_null<= i_PLL_is_null;
r_Sollwert_temp <= i_Sollwert;
o_sollwert <= r_Sollwert;
o_trigger_sprung <=i_PLL_is_null AND i_freigabe_opal;


if  (i_PLL_is_null =  '1')  then
r_Sollwert <= r_Sollwert_temp;
        end if;
end if;

end process;

end Behavioral;