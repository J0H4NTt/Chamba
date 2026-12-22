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

entity VIO_interface_Control_Par_HN is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        --Aktive Daempfung
        o_kAD : out sfixed (10 downto -13);
        -- Stromregler
        o_kp : out sfixed (8 downto -1);
        o_ki : out sfixed (19 downto 5);
        o_limVal_i_Soll : out sfixed(10 downto -13);
        --PLL
        o_Wahl_Spannung_PLL : out std_logic_vector(2 downto 0)
    );
end VIO_interface_Control_Par_HN;

architecture VIO_Interf of VIO_interface_Control_Par_HN is

--# COMPONENT #

component vio_Reglerpar_HN
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 6 downto 0 );
    probe_out1 : out STD_LOGIC_VECTOR ( 7 downto 0 );
    probe_out2 : out STD_LOGIC_VECTOR ( 13 downto 0 );
    probe_out3 : out STD_LOGIC_VECTOR ( 10 downto 0 );
    probe_out4 : out STD_LOGIC_VECTOR ( 2 downto 0 )
  );
end component;


--# SIGNALE #

--vio Reglerparameter
signal r_kAD_vio : STD_LOGIC_VECTOR ( 6 downto 0 ) := (others => '0');

signal r_kp_man_vio            : STD_LOGIC_VECTOR ( 7 downto 0 ) := (others => '0');
signal r_ki_man_vio            : STD_LOGIC_VECTOR ( 13 downto 0 ) := (others => '0');
signal r_limVal_vio            : STD_LOGIC_VECTOR ( 9 downto 0 ) := (others => '0');

signal r_kp_UZK_vio            : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_ki_UZK_vio            : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_limVal_i_Soll_vio     : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');

signal r_Wartezeit_sanft_Zuschalten_vio : STD_LOGIC_VECTOR ( 16 downto 0 ) := (others => '0');
signal r_Offset_U_ZK_Zuschalten_vio : STD_LOGIC_VECTOR ( 9 downto 0 ) := (others => '0');
signal r_Offset_U_ZK_Zuschalten_Vz : STD_LOGIC_VECTOR ( 0 downto 0 ) := (others => '0');

signal r_Wahl_Spannung_PLL : STD_LOGIC_VECTOR ( 2 downto 0 ) := (others => '0');

begin

--# INSTANZEN #

vio_Set_Reglerpar : vio_Reglerpar_HN
  Port map ( 
    clk => i_Clk,
    probe_out0 => r_kAD_vio, --k_D/10
    probe_out1 => r_kp_man_vio,  --k_p/10
    probe_out2 => r_ki_man_vio,  --k_i*10
    probe_out3 => r_limVal_i_Soll_vio,   --Limiting Wert Stromsollwert
    probe_out4 => r_Wahl_Spannung_PLL      --Wert Spannungsebene PLL
  );

--# KOMBINATORIK #

--# PROZESSE

process_Conversion : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
        variable v_kAD_vio : integer range 0 to 127 := 0;
        variable v_kp_man_vio : integer range 0 to 255 := 0;
        variable v_ki_man_vio : integer range 0 to 16383 := 0;
        variable v_limVal_i_Soll_vio : integer range 0 to 2047 := 0;
        variable v_Offset_U_ZK_Zuschalten_Vz : std_logic := '0';
        
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO
                v_kAD_vio := to_integer(unsigned(r_kAD_vio));
                v_kp_man_vio := to_integer(unsigned(r_kp_man_vio));
                v_ki_man_vio := to_integer(unsigned(r_ki_man_vio));
                v_limVal_i_Soll_vio := to_integer(unsigned(r_limVal_i_Soll_vio));
                v_Offset_U_ZK_Zuschalten_Vz := r_Offset_U_ZK_Zuschalten_Vz(0);
				
				-- Nachfolgende Operationen pruefen u.a. getaetigte Eingabewerte vom Benutzer, die hier ausgegeben werden
				-- z.B. ob unzulaessige Werte eingegeben wurden - wobei dann bestimmte Grenzwerte hier fest vorgegeben sind
				
				-- check output from VIO
                o_kAD <= resize( to_sfixed(0.1,0,-10) * to_sfixed(v_kAD_vio,7,0) ,10,-13);
                o_kp <= resize( to_sfixed(-0.1,0,-10) * to_sfixed(v_kp_man_vio,8,0) ,8,-1); --Negatives Vz durch Zaehlpfeilrichtung Strom in Umrichter
                o_ki <= resize( to_sfixed(-10,4,0) * to_sfixed(v_ki_man_vio,14,0) ,19,5); --Negatives Vz durch Zaehlpfeilrichtung Strom in Umrichter
                o_limVal_i_Soll <= resize(to_sfixed(v_limVal_i_Soll_vio,11,0) ,10,-13);
                o_Wahl_Spannung_PLL <= r_Wahl_Spannung_PLL;
                
		end if;
end process process_Conversion;

end VIO_Interf;

