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

entity VIO_interface_Set_Limit_Values_FD is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        --Aktive Daempfung
        o_I_Netz_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_U_Netz_max : out sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
		o_U_Netz_min : out sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
		o_I_C_max : out sfixed (10 downto -13);   -- Amplitudenwert
		o_U_ZK_min : out sfixed (10 downto -13);  -- DC-Wert
		o_U_ZK_max : out sfixed (10 downto -13);  -- DC-Wert
		o_I_Gen_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_U_Gen_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_n_max : out sfixed (10 downto -13);     -- Absolutwert
		
		o_U_ZK_min_Zusch : out sfixed (10 downto -13)     -- Absolutwert
    );
end VIO_interface_Set_Limit_Values_FD;

architecture VIO_Interf of VIO_interface_Set_Limit_Values_FD is

--# COMPONENT #

component vio_Failure_Det is
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out1 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out2 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out3 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out4 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out5 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out6 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
	probe_out7 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
	probe_out8 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
	probe_out9 : out STD_LOGIC_VECTOR ( 9 downto 0 )
  );
end component;


--# SIGNALE #

--vio Reglerparameter
signal r_I_Netz_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_Netz_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_Netz_min_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_I_C_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_min_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_I_Gen_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_Gen_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_n_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_min_Zusch_vio : STD_LOGIC_VECTOR ( 9 downto 0 );

signal r_I_Netz_max : sfixed (10 downto -13);
signal r_U_Netz_max : sfixed (10 downto -13);
signal r_U_Netz_min : sfixed (10 downto -13);
signal r_I_C_max : sfixed (10 downto -13);
signal r_U_ZK_min : sfixed (10 downto -13);
signal r_U_ZK_max : sfixed (10 downto -13);
signal r_I_Gen_max : sfixed (10 downto -13);
signal r_U_Gen_max : sfixed (10 downto -13);
signal r_n_max : sfixed (10 downto -13);
signal r_U_ZK_min_Zusch : sfixed (10 downto -13);

begin

--# INSTANZEN #

vio_Failure_Detection : vio_Failure_Det
  Port map ( 
    clk => i_Clk,
    probe_out0 => r_I_Netz_max_vio, --Grenzwert
    probe_out1 => r_U_Netz_max_vio, --Grenzwert
    probe_out2 => r_U_Netz_min_vio, --Grenzwert
    probe_out3 => r_I_C_max_vio, --Grenzwert
    probe_out4 => r_U_ZK_min_vio, --Grenzwert
    probe_out5 => r_U_ZK_max_vio, --Grenzwert
    probe_out6 => r_I_Gen_max_vio,  --Grenzwert
	probe_out7 => r_U_Gen_max_vio, --Grenzwert
	probe_out8 => r_n_max_vio, --Grenzwert
	probe_out9 => r_U_ZK_min_Zusch_vio --Grenzwert
  );

--# KOMBINATORIK #

--# PROZESSE

process_Conversion : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
        variable v_I_Netz_max : integer range 0 to 1023;
        variable v_U_Netz_max : integer range 0 to 1023;
        variable v_U_Netz_min : integer range 0 to 1023;
        variable v_I_C_max : integer range 0 to 1023;
        variable v_U_ZK_min : integer range 0 to 1023;
        variable v_U_ZK_max : integer range 0 to 1023;
        variable v_I_Gen_max : integer range 0 to 1023;
		variable v_U_Gen_max : integer range 0 to 1023;
		variable v_n_max : integer range 0 to 1023;
		variable v_U_ZK_min_Zusch_vio : integer range 0 to 1023;
        
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO
                v_I_Netz_max := to_integer(unsigned(r_I_Netz_max_vio));
                v_U_Netz_max := to_integer(unsigned(r_U_Netz_max_vio));
                v_U_Netz_min := to_integer(unsigned(r_U_Netz_min_vio));
                v_I_C_max := to_integer(unsigned(r_I_C_max_vio));
                v_U_ZK_min := to_integer(unsigned(r_U_ZK_min_vio));
                v_U_ZK_max := to_integer(unsigned(r_U_ZK_max_vio));
                v_I_Gen_max := to_integer(unsigned(r_I_Gen_max_vio));
				v_U_Gen_max := to_integer(unsigned(r_U_Gen_max_vio));
				v_n_max := to_integer(unsigned(r_n_max_vio));
				v_U_ZK_min_Zusch_vio := to_integer(unsigned(r_U_ZK_min_Zusch_vio));
				
				r_I_Netz_max <= resize( to_sfixed(v_I_Netz_max,10,0) ,10,-13);
				r_U_Netz_max <= resize( to_sfixed(v_U_Netz_max,10,0) ,10,-13);
				r_U_Netz_min <= resize( to_sfixed(v_U_Netz_min,10,0) ,10,-13);
				r_I_C_max <= resize( to_sfixed(v_I_C_max,10,0) ,10,-13);
				r_U_ZK_min <= resize( to_sfixed(v_U_ZK_min,10,0) ,10,-13);
				r_U_ZK_max <= resize( to_sfixed(v_U_ZK_max,10,0) ,10,-13);
				r_I_Gen_max <= resize( to_sfixed(v_I_Gen_max,10,0) ,10,-13);
				r_U_Gen_max <= resize( to_sfixed(v_U_Gen_max,10,0) ,10,-13);
				r_n_max <= resize( to_sfixed(v_n_max,10,0) ,10,-13);
				r_U_ZK_min_Zusch <= resize( to_sfixed(v_U_ZK_min_Zusch_vio,10,0) ,10,-13);
		end if;
end process process_Conversion;

o_I_Netz_max <= r_I_Netz_max;
o_U_Netz_max <= r_U_Netz_max;
o_U_Netz_min <= r_U_Netz_min;
o_I_C_max <= r_I_C_max;
o_U_ZK_min <= r_U_ZK_min;
o_U_ZK_max <= r_U_ZK_max;
o_I_Gen_max <= r_I_Gen_max;
o_U_Gen_max <= r_U_Gen_max;
o_n_max <= r_n_max;
o_U_ZK_min_Zusch <= r_U_ZK_min_Zusch;

end VIO_Interf;

