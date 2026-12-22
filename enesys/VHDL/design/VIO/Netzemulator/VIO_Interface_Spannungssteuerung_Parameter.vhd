----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 01.09.2026 15:57:06
-- Design Name: 
-- Module Name: VIO_Interface_Spannungssteuerung_Parameter - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: VIO Interface bei Spannungsgesteuerten Systemen --> Hauptsaechlich fuer die Uebertragung der aktiven Daempfung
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

entity VIO_Interface_Spannungssteuerung_Parameter is
    Port ( 
    i_Clk					 :                 in  STD_LOGIC; 

    o_kAD                    :        out sfixed (10 downto -13)
    );
    
end VIO_Interface_Spannungssteuerung_Parameter;


architecture Behavioral of VIO_Interface_Spannungssteuerung_Parameter is

component vio_Para_Gesteuert is
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 6 downto 0 )
  );

end component;

signal r_kAD_vio : STD_LOGIC_VECTOR ( 6 downto 0 ) := (others => '0'); 


begin

VIO :  vio_Para_Gesteuert 
  Port map( 
    clk => i_clk, 
    probe_out0 => r_kAD_vio
  );


process_Conversion_Spannungssteuerung : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
        variable v_kAD_vio : integer range 0 to 127 := 0;

        
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core

				
				-- OUTPUTS: fetch values from VIO
                v_kAD_vio := to_integer(unsigned(r_kAD_vio));
				-- check output from VIO
                o_kAD <= resize( to_sfixed(-0.1,0,-10) * to_sfixed(v_kAD_vio,7,0) ,10,-13);

		end if;
end process process_Conversion_Spannungssteuerung;
end Behavioral;
