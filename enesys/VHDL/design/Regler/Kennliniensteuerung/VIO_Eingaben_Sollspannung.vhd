----------------------------------------------------------------------------------
-- Company: EneSys
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 18.03.2022 16:23:27
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

use ieee.fixed_pkg.all;

use IEEE.NUMERIC_STD.ALL;

entity VIO_interface_Sollspannung_GSR is
    Port (  
        i_Clk_10kHz              : in  STD_LOGIC; 
        o_Amplitude	             : out sfixed (10 downto -13);
        o_Frequenz	             : out sfixed(7 downto -7);
        o_Amplitude_Offset       : out sfixed( 10 downto -13)
);
end VIO_interface_Sollspannung_GSR;

architecture VIO_Interf of VIO_interface_Sollspannung_GSR is

--# COMPONENT #
component vio_Sollspannung_GSR is
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 10 downto 0 );
    probe_out1 : out STD_LOGIC_VECTOR ( 10 downto 0 );
    probe_out2 : out STD_LOGIC_VECTOR ( 10 downto 0 )

);
end component; 

--# SIGNALE #

--vio Reglerparameter   

signal r_Amplitude              : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_Amplitude_Offset       : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_Frequenz               : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_limVal_i_Soll_vio      : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');


begin

--# INSTANZEN #

vio_Set_Reglerpar : vio_Sollspannung_GSR
  Port map ( 
    clk => i_Clk_10kHz,
    probe_out0 => r_Amplitude, --Amplitude
    probe_out1 => r_Frequenz,  --Frequenz
    probe_out2 => r_Amplitude_Offset -- Offset für Kennliniensteuerung
  );
--# PROZESSE

process_Conversion : process(i_Clk_10kHz)
		-- Einige temporaere Signale als Variablen definiert
        variable v_Amplitude  : integer range 0 to 2047 := 0;
        variable v_Frequenz   : integer range 0 to 2047 := 0;
        variable v_Amplitude_Offset : integer range 0 to 2047 := 0;

        
begin
		if rising_edge(i_Clk_10kHz) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO
                v_Amplitude := to_integer(unsigned(r_Amplitude));
                v_Frequenz := to_integer(unsigned(r_Frequenz));
                v_Amplitude_Offset := to_integer(unsigned(r_Amplitude_Offset));
				
				o_Amplitude <= resize( to_sfixed(v_Amplitude, 10 , 0), 10, -13);
				o_Frequenz <= resize( to_sfixed(v_Frequenz, 10 , 0), 7, -7);				
				o_Amplitude_Offset <= resize( to_sfixed(v_Amplitude_Offset, 10, 0), 10, -13);
                
		end if;
end process process_Conversion;

end VIO_Interf;

