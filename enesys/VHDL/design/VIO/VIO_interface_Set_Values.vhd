----------------------------------------------------------------------------------
-- Company: EneSys
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 18.03.2022
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

use ieee.fixed_pkg.all;

use IEEE.NUMERIC_STD.ALL;

entity VIO_interface_Set_Values is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        
        o_u_Soll, o_v_Soll, o_w_Soll : out sfixed (10 downto -13)
    );
end VIO_interface_Set_Values;

architecture VIO_Interf of VIO_interface_Set_Values is

--# COMPONENT #

component vio_1 is
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 9 downto 0 );
    probe_out1 : out STD_LOGIC_VECTOR ( 0 to 0 );
    probe_out2 : out STD_LOGIC_VECTOR ( 9 downto 0 );
    probe_out3 : out STD_LOGIC_VECTOR ( 0 to 0 );
    probe_out4 : out STD_LOGIC_VECTOR ( 9 downto 0 );
    probe_out5 : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
end component;


--# SIGNALE #

--vio Reglerparameter
signal r_u_Soll_vio, r_v_Soll_vio, r_w_Soll_vio : STD_LOGIC_VECTOR ( 9 downto 0 ) := (others => '0');
signal r_u_Soll_Vz, r_v_Soll_Vz, r_w_Soll_Vz : STD_LOGIC_VECTOR ( 0 downto 0 ) := (others => '0');

signal r_u_Soll, r_v_Soll, r_w_Soll : sfixed (10 downto -13);

begin

--# INSTANZEN #

vio_Set_Value_PWM : vio_1
  Port map ( 
    clk => i_clk,
    probe_out0 => r_u_Soll_vio,
    probe_out1 => r_u_Soll_Vz,
    probe_out2 => r_v_Soll_vio,
    probe_out3 => r_v_Soll_Vz,
    probe_out4 => r_w_Soll_vio,
    probe_out5 => r_w_Soll_Vz
  );

--# KOMBINATORIK #

--# PROZESSE

o_u_Soll <= r_u_Soll;
o_v_Soll <= r_v_Soll;
o_w_Soll <= r_w_Soll;

process_Conversion : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
		variable v_u_Soll_vio, v_v_Soll_vio, v_w_Soll_vio : integer range 0 to 1023 := 0;
        variable v_u_Soll_Vz, v_v_Soll_Vz, v_w_Soll_Vz : STD_LOGIC := '0';
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO
                v_u_Soll_vio := to_integer(unsigned(r_u_Soll_vio));
                v_v_Soll_vio := to_integer(unsigned(r_v_Soll_vio));
                v_w_Soll_vio := to_integer(unsigned(r_w_Soll_vio));
                v_u_Soll_Vz := r_u_Soll_Vz(0);
                v_v_Soll_Vz := r_v_Soll_Vz(0);
                v_w_Soll_Vz := r_w_Soll_Vz(0);
				
				-- Nachfolgende Operationen pruefen u.a. getaetigte Eingabewerte vom Benutzer, die hier ausgegeben werden
				-- z.B. ob unzulaessige Werte eingegeben wurden - wobei dann bestimmte Grenzwerte hier fest vorgegeben sind
				
				-- check output from VIO
--				if v_u_Soll_Vz = '1' then --Negatives Vz
--				    r_u_Soll <= resize( to_sfixed(-0.1,0,-10)*to_sfixed(v_u_Soll_vio,10,0) ,10,-13);
--				else
--				    r_u_Soll <= resize( to_sfixed(0.1,0,-10)*to_sfixed(v_u_Soll_vio,10,0) ,10,-13);
--				end if;
				
				if v_v_Soll_Vz = '1' then --Negatives Vz
				    r_v_Soll <= resize( to_sfixed(-0.1,0,-10)*to_sfixed(v_v_Soll_vio,10,0) ,10,-13);
				else
				    r_v_Soll <= resize( to_sfixed(0.1,0,-10)*to_sfixed(v_v_Soll_vio,10,0) ,10,-13);
				end if;
				
--				if v_w_Soll_Vz = '1' then --Negatives Vz
--				    r_w_Soll <= resize( to_sfixed(-0.1,0,-10)*to_sfixed(v_w_Soll_vio,10,0) ,10,-13);
--				else
--				    r_w_Soll <= resize( to_sfixed(0.1,0,-10)*to_sfixed(v_w_Soll_vio,10,0) ,10,-13);
--				end if;
				
				r_u_Soll <= resize(to_sfixed(v_u_Soll_vio,10,0) ,10,-13);
				--r_v_Soll <= resize( to_sfixed(0.1,0,-10)*to_sfixed(v_v_Soll_vio,10,0) ,10,-13);
				r_w_Soll <= resize(to_sfixed(v_w_Soll_vio,10,0) ,10,-13);
					
		end if;
end process process_Conversion;

end VIO_Interf;
