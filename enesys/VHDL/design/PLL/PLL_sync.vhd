library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;
use IEEE.NUMERIC_STD.ALL;

entity PLL_null_MAJG is
    Port ( 
        i_clk : in std_logic;
		i_theta_UN : in sfixed (2 downto -21);
		o_PLL_is_null : out std_logic
        );
end PLL_null_MAJG;

architecture Behavioral of PLL_null_MAJG is

signal r_PLL_theta     : sfixed (2 downto -21);
constant lower_limit   : sfixed (2 downto -21) := to_sfixed( -0.1, 2, -21);
constant upper_limit   : sfixed (2 downto -21) := to_sfixed( 0.1, 2, -21);
signal r_PLL_is_null   : std_logic := '0';

begin

o_PLL_is_null <= r_PLL_is_null;


AKTION: process (i_clk)
begin
if rising_edge(i_Clk) then

r_PLL_theta <= i_theta_UN;

if ( (r_PLL_theta >= lower_limit) AND (r_PLL_theta <= upper_limit) ) then
            r_PLL_is_null <= '1';
        else
            r_PLL_is_null <= '0';
        end if;
end if;

end process;

end Behavioral;