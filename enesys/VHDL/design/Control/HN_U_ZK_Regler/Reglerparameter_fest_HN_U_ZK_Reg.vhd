----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12.10.2022 15:01:42
-- Design Name: 
-- Module Name: Reglerparameter_fest - Behavioral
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

use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Reglerparameter_fest_HN_U_ZK_Reg is
    Port ( 
		i_Clk					 : in  STD_LOGIC; 
        --Aktive Daempfung
        o_kAD : out sfixed (10 downto -13);
        -- Stromregler
        o_kp : out sfixed (8 downto -1);
        o_ki : out sfixed (19 downto 5);
        -- ZK-Regler
        o_kp_UZK : out sfixed (-9 downto -19);
        o_ki_UZK : out sfixed (-3 downto -13);
        o_limVal_i_Soll : out sfixed(10 downto -13);
        --PLL
        o_Wahl_Spannung_PLL : out std_logic_vector(2 downto 0)
    );
    
end Reglerparameter_fest_HN_U_ZK_Reg;


architecture Behavioral of Reglerparameter_fest_HN_U_ZK_Reg is

begin
-- Aktive Daempfung
o_kAD <= to_sfixed(1.0,10,-13);
-- Stromregler
o_kp <= to_sfixed(-6.0, 8, -1); 
o_ki <= to_sfixed(-4000.0, 19, 5); 
o_limVal_i_Soll <= to_sfixed(50.0,10,-13);
-- PLL
o_Wahl_Spannung_PLL <= "111";
-- ZK-Regler
o_kp_UZK <= to_sfixed(0.00025221,-9,-19);
o_ki_UZK <= to_sfixed(0.008,-3,-13);

end Behavioral;
