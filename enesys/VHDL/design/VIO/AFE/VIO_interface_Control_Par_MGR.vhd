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

entity VIO_interface_Control_Par_MGR is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        o_k_Zustandsregler_1 : out sfixed (7 downto -5);
		o_k_Zustandsregler_2	: out sfixed (7 downto -5);

        o_hc_enabled : out std_logic;
        o_BTC_enabled : out STD_LOGIC
    );
end VIO_interface_Control_Par_MGR;

architecture VIO_Interf of VIO_interface_Control_Par_MGR is

--# COMPONENT #

component vio_Reglerpar is
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 20 downto 0 );
    probe_out1 : out STD_LOGIC_VECTOR ( 20 downto 0 );
    probe_out2 : out STD_LOGIC_VECTOR ( 0 to 0 );
    probe_out3 : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
end component;

--# SIGNALE #

--vio Reglerparameter
signal r_kAD_vio : STD_LOGIC_VECTOR ( 6 downto 0 ) := (others => '0');

signal r_kp_man_vio            : STD_LOGIC_VECTOR ( 7 downto 0 ) := (others => '0');
signal r_ki_man_vio            : STD_LOGIC_VECTOR ( 13 downto 0 ) := (others => '0');
--signal r_limVal_vio            : STD_LOGIC_VECTOR ( 9 downto 0 ) := (others => '0');

signal r_kp_UZK_vio            : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_ki_UZK_vio            : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_limVal_i_Soll_vio     : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_ki_res_vio     : STD_LOGIC_VECTOR ( 13 downto 0 ) := (others => '0');
signal r_hc_enabled_vio     : STD_LOGIC_VECTOR (0 downto 0) := (others => '0');
signal r_BTC_enabled_vio : STD_LOGIC_VECTOR ( 0 downto 0) := (others => '0');

--signal r_Wartezeit_sanft_Zuschalten_vio : STD_LOGIC_VECTOR ( 16 downto 0 ) := (others => '0');
--signal r_Offset_U_ZK_Zuschalten_vio : STD_LOGIC_VECTOR ( 9 downto 0 ) := (others => '0');
--signal r_Offset_U_ZK_Zuschalten_Vz : STD_LOGIC_VECTOR ( 0 downto 0 ) := (others => '0');

signal r_Wahl_Spannung_PLL : STD_LOGIC_VECTOR ( 2 downto 0 ) := (others => '0');
signal r_Zustandsreglerparameter_1, r_Zustandsreglerparameter_2    : STD_LOGIC_VECTOR ( 20 downto 0) := (others => '0');
begin

--# INSTANZEN #

vio_Set_Reglerpar : vio_Reglerpar
  Port map ( 
    clk => i_Clk,
    probe_out0 => r_Zustandsreglerparameter_1, -- Große Verstärkung 
    probe_out1 => r_Zustandsreglerparameter_2, -- Kleine Verstärkung 
    probe_out2 => r_hc_enabled_vio,
    probe_out3 => r_BTC_enabled_vio

  );

--# KOMBINATORIK #

--# PROZESSE

process_Conversion : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
        variable v_kAD_vio : integer range 0 to 127 := 0;
        variable v_Zustandsreglerparameter_1 : integer range 0 to 2097151 := 0;
        variable v_Zustandsreglerparameter_2 : integer range 0 to 2097151 := 0;
        
		variable v_BTC_enabled_vio : STD_LOGIC := '0';
		variable v_hc_enabled_vio : STD_LOGIC := '0';
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO
                v_kAD_vio := to_integer(unsigned(r_kAD_vio));
				v_Zustandsreglerparameter_1 := to_integer(unsigned(r_Zustandsreglerparameter_1));
				v_Zustandsreglerparameter_2 := to_integer(unsigned(r_Zustandsreglerparameter_2));
				v_BTC_enabled_vio := r_BTC_enabled_vio(0);
				v_hc_enabled_vio := r_hc_enabled_vio(0);
				
				-- Nachfolgende Operationen pruefen u.a. getaetigte Eingabewerte vom Benutzer, die hier ausgegeben werden
				-- z.B. ob unzulaessige Werte eingegeben wurden - wobei dann bestimmte Grenzwerte hier fest vorgegeben sind
				
				-- check output from VIO
                o_k_Zustandsregler_1 <= resize (to_sfixed(0.00001,1,-21) * to_sfixed(v_Zustandsreglerparameter_1,20,0),7,-5);
                o_k_Zustandsregler_2 <= resize (to_sfixed(0.00001,1,-21) * to_sfixed(v_Zustandsreglerparameter_2,20,0),7,-5);

                
                o_hc_enabled <= v_hc_enabled_vio;
                o_BTC_enabled <= v_BTC_enabled_vio;
                
				
                
		end if;
end process process_Conversion;

end VIO_Interf;

