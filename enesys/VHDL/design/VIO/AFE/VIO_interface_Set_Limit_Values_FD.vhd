----------------------------------------------------------------------------------
-- Company: EneSys
-- Engineer: Benedikt Spichartz & Niklas John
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
        o_I_UN_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_U_UN_max : out sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
		o_U_UN_min : out sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
		o_I_C_UN_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_U_ZK_min : out sfixed (10 downto -13);  -- DC-Wert
		o_U_ZK_max :out sfixed (10 downto -13);  -- DC-Wert
		o_I_HN_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_U_HN_min : out sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
		o_U_HN_max : out sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
		o_I_C_HN_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_U_ZK_min_Zusch : out sfixed (10 downto -13) -- Absolutwert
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
	probe_out9 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
	probe_out10 : out STD_LOGIC_VECTOR ( 9 downto 0 ) --Grenzwert
  );
end component;


--# SIGNALE #

--vio Reglerparameter
signal r_I_UN_max_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_UN_max_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_UN_min_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_I_C_UN_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_min_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_max_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_I_HN_max_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_HN_min_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_HN_max_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_I_C_HN_max_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_min_Zusch_vio : STD_LOGIC_VECTOR ( 9 downto 0 );

signal r_I_HN_max : sfixed (10 downto -13) := to_sfixed(50,10,-13); -- Amplitudenwert
signal r_U_HN_max : sfixed (10 downto -13) := to_sfixed(400,10,-13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
signal r_U_HN_min : sfixed (10 downto -13) := to_sfixed(-400,10,-13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
signal r_I_C_HN_max : sfixed (10 downto -13) := to_sfixed(50,10,-13);   -- Amplitudenwert
signal r_U_ZK_min : sfixed (10 downto -13) := to_sfixed(10,10,-13);  -- DC-Wert
signal r_U_ZK_max : sfixed (10 downto -13) := to_sfixed(60,10,-13);  -- DC-Wert
signal r_I_UN_max : sfixed (10 downto -13) := to_sfixed(50,10,-13); -- Amplitudenwert
signal r_U_UN_min : sfixed (10 downto -13) := to_sfixed(-400,10,-13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
signal r_U_UN_max : sfixed (10 downto -13) := to_sfixed(400,10,-13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
signal r_I_C_UN_max : sfixed (10 downto -13) := to_sfixed(50,10,-13);   -- Amplitudenwert
signal r_U_ZK_min_Zusch : sfixed (10 downto -13) := to_sfixed(50,10,-13);   -- Amplitudenwert

begin

--# INSTANZEN #

vio_Failure_Detection : vio_Failure_Det
  Port map ( 
    clk => i_Clk,
    probe_out0 => r_I_UN_max_vio, --Grenzwert
    probe_out1 => r_U_UN_max_vio, --Grenzwert
    probe_out2 => r_U_UN_min_vio, --Grenzwert
    probe_out3 => r_I_C_UN_max_vio, --Grenzwert
    probe_out4 => r_U_ZK_min_vio, --Grenzwert
    probe_out5 => r_U_ZK_max_vio, --Grenzwert
    probe_out6 => r_I_HN_max_vio,  --Grenzwert
	probe_out7 => r_U_HN_min_vio, --Grenzwert
	probe_out8 => r_U_HN_max_vio, --Grenzwert
	probe_out9 => r_I_C_HN_max_vio, --Grenzwert
	probe_out10 => r_U_ZK_min_Zusch_vio --Grenzwert
  );

--# KOMBINATORIK #

--# PROZESSE

process_Conversion : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
        variable v_I_UN_max : integer range 0 to 1023;
        variable v_U_UN_max : integer range 0 to 1023;
        variable v_U_UN_min : integer range 0 to 1023;
        variable v_I_C_UN_max : integer range 0 to 1023;
        variable v_U_ZK_min : integer range 0 to 1023;
        variable v_U_ZK_max : integer range 0 to 1023;
        variable v_I_HN_max : integer range 0 to 1023;
		variable v_U_HN_max : integer range 0 to 1023;
		variable v_U_HN_min : integer range 0 to 1023;
		variable v_I_C_HN_max : integer range 0 to 1023;
		variable v_U_ZK_min_Zusch_vio : integer range 0 to 1023;
        
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO
                v_I_UN_max := to_integer(unsigned(r_I_UN_max_vio));
                v_U_UN_max := to_integer(unsigned(r_U_UN_max_vio));
                v_U_UN_min := to_integer(unsigned(r_U_UN_min_vio));
                v_I_C_UN_max := to_integer(unsigned(r_I_C_UN_max_vio));
                v_U_ZK_min := to_integer(unsigned(r_U_ZK_min_vio));
                v_U_ZK_max := to_integer(unsigned(r_U_ZK_max_vio));
                v_I_HN_max := to_integer(unsigned(r_I_HN_max_vio));
				v_U_HN_max := to_integer(unsigned(r_U_HN_max_vio));
				v_U_HN_min := to_integer(unsigned(r_U_HN_min_vio));
				v_I_C_HN_max := to_integer(unsigned(r_I_C_HN_max_vio));
				v_U_ZK_min_Zusch_vio := to_integer(unsigned(r_U_ZK_min_Zusch_vio));
				
				r_I_UN_max <= resize( to_sfixed(v_I_UN_max,10,0) ,10,-13);
				r_U_UN_max <= resize( to_sfixed(v_U_UN_max,10,0) ,10,-13);
				r_U_UN_min <= resize( to_sfixed(v_U_UN_min,10,0) ,10,-13);
				r_I_C_UN_max <= resize( to_sfixed(v_I_C_UN_max,10,0) ,10,-13);
				r_U_ZK_min <= resize( to_sfixed(v_U_ZK_min,10,0) ,10,-13);
				r_U_ZK_max <= resize( to_sfixed(v_U_ZK_max,10,0) ,10,-13);
				r_I_HN_max <= resize( to_sfixed(v_I_HN_max,10,0) ,10,-13);
				r_U_HN_max <= resize( to_sfixed(v_U_HN_max,10,0) ,10,-13);
				r_U_HN_min <= resize( to_sfixed(v_U_HN_min,10,0) ,10,-13);
				r_I_C_HN_max <= resize( to_sfixed(v_I_C_HN_max,10,0) ,10,-13);
				r_U_ZK_min_Zusch <= resize( to_sfixed(v_U_ZK_min_Zusch_vio,10,0) ,10,-13);
		end if;
end process process_Conversion;

o_I_UN_max <= r_I_UN_max;
o_U_UN_max <= r_U_UN_max;
o_U_UN_min <= r_U_UN_min;
o_I_C_UN_max <= r_I_C_UN_max;
o_U_ZK_min <= r_U_ZK_min;
o_U_ZK_max <= r_U_ZK_max;
o_I_HN_max <= r_I_HN_max;
o_U_HN_max <= r_U_HN_max;
o_U_HN_min <= r_U_HN_min;
o_I_C_HN_max <= r_I_C_HN_max;
o_U_ZK_min_Zusch <= r_U_ZK_min_Zusch;

end VIO_Interf;

