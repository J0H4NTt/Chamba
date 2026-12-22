----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 18.08.2026
-- Design Name: 
-- Module Name: Feigabe PWM Signale angepasst fuer 3L-Umrichter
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

entity Freigabe_PWM_3L is
  Port (
	i_clk_100MHz          : in STD_LOGIC; -- 100 MHz clock
	i_freigabe     		  : in STD_LOGIC; -- PWM starten (i_halt_ctrl=0) oder PWM stoppen und Ventile auf Null ziehen (i_halt_ctrl=1)
    i_Sa12                : in STD_LOGIC_VECTOR (3 downto 0); --Schaltsignale Eingang fuer Strang A
    i_Sb12                : in STD_LOGIC_VECTOR (3 downto 0); --Schaltsignale Eingang fuer Strang B
    i_Sc12                : in STD_LOGIC_VECTOR (3 downto 0); --Schaltsignale Eingang fuer Strang C
	o_Sa12                : out STD_LOGIC_VECTOR (3 downto 0); --Ausgabe Schaltworte IGBTs Phase a
	o_Sb12                : out STD_LOGIC_VECTOR (3 downto 0); --Ausgabe Schaltworte IGBTs Phase b
	o_Sc12                : out STD_LOGIC_VECTOR (3 downto 0) --Ausgabe Schaltworte IGBTs Phase c
);
end Freigabe_PWM_3L;

architecture Behavioral of Freigabe_PWM_3L is

signal r_Sa12_in : STD_LOGIC_VECTOR(3 downto 0);
signal r_Sb12_in : STD_LOGIC_VECTOR(3 downto 0);
signal r_Sc12_in : STD_LOGIC_VECTOR(3 downto 0);

signal r_Sa12_out : STD_LOGIC_VECTOR(3 downto 0);
signal r_Sb12_out : STD_LOGIC_VECTOR(3 downto 0);
signal r_Sc12_out : STD_LOGIC_VECTOR(3 downto 0);




begin

r_Sa12_in <= i_Sa12;
r_Sb12_in <= i_Sb12;
r_Sc12_in <= i_Sc12;
o_Sa12    <= r_Sa12_out;
o_Sb12    <= r_Sb12_out; 
o_Sc12    <= r_Sc12_out;  

Freigabe : process (i_clk_100MHz)
begin
    if rising_edge (i_clk_100MHz) then
		if i_freigabe = '1' then
			r_Sa12_out <= "0000";
			r_Sb12_out <= "0000";	
			r_Sc12_out <= "0000";
		else
			r_Sa12_out <= r_Sa12_in;
			r_Sb12_out <= r_Sb12_in; 
			r_Sc12_out <= r_Sc12_in; 			
	
		end if;
	end if;
	
end process;

end Behavioral;


