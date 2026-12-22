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

entity VIO_interface_Set_Limit_Values_FD_ZK_Regler is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        --Aktive Daempfung
        o_I_RN_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_I_C_max  :  out sfixed (10 downto -13); -- 0x00A = 10A
		o_U_UN_max : out sfixed (10 downto -13); -- 0x172 = 370V (vorher: 350, werden aber bei viel Blindstrom überschritten)
		o_U_ZK_min : out sfixed (10 downto -13);  -- DC-Wert : 0x21C = 540V
        o_U_ZK_max            : out sfixed (10 downto -13);  -- DC-Wert : 0x2EE = 750V 
		o_U_S_max             :  out sfixed (10 downto -13); -- 0x172 = 370V (vorher: 350, werden aber bei viel Blindstrom überschritten)
		o_U_ZK_min_zuschalten : out sfixed (10 downto -13); -- 0x1E5 = 485V
        o_U_ZK_zuruecksetzen : out sfixed (10 downto -13) -- 0x1D6 = 470V
    );
end VIO_interface_Set_Limit_Values_FD_ZK_Regler;

architecture VIO_Interf of VIO_interface_Set_Limit_Values_FD_ZK_Regler is

--# COMPONENT #

component vio_FD_ZK_Regler is
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out1 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out2 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out3 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out4 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out5 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
    probe_out6 : out STD_LOGIC_VECTOR ( 9 downto 0 ); --Grenzwert
	probe_out7 : out STD_LOGIC_VECTOR ( 9 downto 0 ) --Grenzwert
  );
end component;


--# SIGNALE #

--vio Reglerparameter
signal r_I_RN_max_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_I_C_max_vio    : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_UN_max_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_max_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_min_vio   : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_S_max_vio    : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_min_zuschalten_vio : STD_LOGIC_VECTOR ( 9 downto 0 );
signal r_U_ZK_zuruecksetzen_vio  : STD_LOGIC_VECTOR ( 9 downto 0 );

signal r_I_RN_max  : sfixed (10 downto -13) := to_sfixed(50,10,-13);
signal r_I_C_max   : sfixed (10 downto -13) := to_sfixed(10,10,-13);
signal r_U_UN_max  : sfixed (10 downto -13) := to_sfixed(400,10,-13);
signal r_U_ZK_max  : sfixed (10 downto -13) := to_sfixed(60,10,-13);  -- DC-Wert
signal r_U_ZK_min  : sfixed (10 downto -13) := to_sfixed(10,10,-13);  -- DC-Wert
signal r_U_S_max   : sfixed (10 downto -13) := to_sfixed(400,10,-13);
signal r_U_ZK_min_zuschalten   : sfixed (10 downto -13) := to_sfixed(50,10,-13);
signal r_U_ZK_zuruecksetzen    : sfixed (10 downto -13) := to_sfixed(50,10,-13);

begin

--# INSTANZEN #

vio_Failure_Detection : vio_FD_ZK_Regler
  Port map ( 
    clk => i_Clk,
    probe_out0 => r_I_RN_max_vio, --Grenzwert
    probe_out1 => r_I_C_max_vio, --Grenzwert
    probe_out2 => r_U_UN_max_vio, --Grenzwert
    probe_out3 => r_U_ZK_min_vio, --Grenzwert
    probe_out4 => r_U_ZK_max_vio, --Grenzwert
    probe_out5 => r_U_S_max_vio, --Grenzwert
    probe_out6 => r_U_ZK_min_zuschalten_vio,  --Grenzwert
	probe_out7 => r_U_ZK_zuruecksetzen_vio --Grenzwert
  );

--# KOMBINATORIK #

--# PROZESSE

process_Conversion : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
        variable v_I_RN_max : integer range 0 to 1023;
        variable v_I_C_max : integer range 0 to 1023;
        variable v_U_UN_max : integer range 0 to 1023;
        variable v_U_ZK_min : integer range 0 to 1023;
        variable v_U_ZK_max : integer range 0 to 1023;
        variable v_U_S_max : integer range 0 to 1023;
        variable v_U_ZK_min_zuschalten : integer range 0 to 1023;
        variable v_U_ZK_zuruecksetzen : integer range 0 to 1023;

        
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO
                v_I_RN_max := to_integer(unsigned(r_I_RN_max_vio));
                v_I_C_max := to_integer(unsigned(r_I_C_max_vio));
                v_U_UN_max := to_integer(unsigned(r_U_UN_max_vio));
                v_U_ZK_min := to_integer(unsigned(r_U_ZK_min_vio));
                v_U_ZK_max := to_integer(unsigned(r_U_ZK_max_vio));
                v_U_S_max := to_integer(unsigned(r_U_S_max_vio));
				v_U_ZK_min_zuschalten := to_integer(unsigned(r_U_ZK_min_zuschalten_vio));
				v_U_ZK_zuruecksetzen := to_integer(unsigned(r_U_ZK_zuruecksetzen_vio));

				r_I_RN_max <= resize( to_sfixed(v_I_RN_max,10,0) ,10,-13);
				r_I_C_max <= resize( to_sfixed(v_I_C_max,10,0) ,10,-13);
				r_U_UN_max <= resize( to_sfixed(v_U_UN_max,10,0) ,10,-13);
				r_U_ZK_min <= resize( to_sfixed(v_U_ZK_min,10,0) ,10,-13);
				r_U_ZK_max <= resize( to_sfixed(v_U_ZK_max,10,0) ,10,-13);
				r_U_S_max <= resize( to_sfixed(v_U_S_max,10,0) ,10,-13);
				r_U_ZK_min_zuschalten <= resize( to_sfixed(v_U_ZK_min_zuschalten,10,0) ,10,-13);
				r_U_ZK_zuruecksetzen <= resize( to_sfixed(v_U_ZK_zuruecksetzen,10,0) ,10,-13);

		end if;
end process process_Conversion;

o_I_RN_max <= r_I_RN_max; 
o_I_C_max <= r_I_C_max; 
o_U_UN_max <= r_U_UN_max; 
o_U_ZK_min <= r_U_ZK_min;  
o_U_ZK_max <= r_U_ZK_max; 
o_U_S_max <= r_U_S_max; 
o_U_ZK_min_zuschalten <= r_U_ZK_min_zuschalten; 
o_U_ZK_zuruecksetzen <= r_U_ZK_zuruecksetzen; 

end VIO_Interf;

