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

entity VIO_interface_Control_Par is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        --Aktive Daempfung
        o_kAD : out sfixed (10 downto -13);
        -- Stromregler
        o_kp : out sfixed (8 downto -1);
        o_ki : out sfixed (19 downto 5);
        o_ruecktrafo_vordrehen_offset : out sfixed (2 downto -21);
        -- ZK-Regler
        o_kp_UZK : out sfixed (-9 downto -19);
        o_ki_UZK : out sfixed (-3 downto -13);
        o_limVal_i_Soll : out sfixed(10 downto -13); 
        o_U_ZK_soll : out sfixed(10 downto -13) 
    );
end VIO_interface_Control_Par;

architecture VIO_Interf of VIO_interface_Control_Par is

--# COMPONENT #

component vio_Reglerpar is
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 6 downto 0 );
    probe_out1 : out STD_LOGIC_VECTOR ( 7 downto 0 );
    probe_out2 : out STD_LOGIC_VECTOR ( 13 downto 0 );
    probe_out3 : out STD_LOGIC_VECTOR ( 11 downto 0 );
    probe_out4 : out STD_LOGIC_VECTOR ( 10 downto 0 );
    probe_out5 : out STD_LOGIC_VECTOR ( 10 downto 0 );
    probe_out6 : out STD_LOGIC_VECTOR ( 10 downto 0 ); 
    probe_out7: out STD_LOGIC_VECTOR ( 10 downto 0 )
  );
end component;


--# SIGNALE #

--vio Reglerparameter
signal r_kAD_vio               : STD_LOGIC_VECTOR ( 6 downto 0 ) := (others => '0');

signal r_kp_man_vio            : STD_LOGIC_VECTOR ( 7 downto 0 ) := (others => '0');
signal r_ki_man_vio            : STD_LOGIC_VECTOR ( 13 downto 0 ) := (others => '0');
signal r_TrafoVordrehen_vio            : STD_LOGIC_VECTOR ( 11 downto 0 ) := (others => '0');

signal r_kp_UZK_vio            : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_ki_UZK_vio            : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_limVal_i_Soll_vio     : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_U_ZK_soll_vio         : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');


begin

--# INSTANZEN #

vio_Set_Reglerpar : vio_Reglerpar
  Port map ( 
    clk => i_Clk,
    probe_out0 => r_kAD_vio,            --k_d/10                                         0x0A = 10 ==> 1        probe_out0 : out STD_LOGIC_VECTOR ( 6 downto 0 );
    probe_out1 => r_kp_man_vio,         --IReg_k_p/10                                    0x32 = 50 ==> 5        probe_out1 : out STD_LOGIC_VECTOR ( 7 downto 0 );
    probe_out2 => r_ki_man_vio,         --IReg_k_i*10                                    0x0064 = 100 ==> 1000  probe_out2 : out STD_LOGIC_VECTOR ( 13 downto 0 )
    probe_out3 => r_TrafoVordrehen_vio,        -- Winkel für Rücktrafo vordrehen              0x1F4 ==> 500 (=0,5)                  probe_out3 : out STD_LOGIC_VECTOR ( 9 downto 0 );
    probe_out4 => r_kp_UZK_vio,         --Wert fr UReg_k_p am ZK-Regler:  Wert*(2^-19)   0x0B0 = 176 ==> 0.0003356  probe_out4 : out STD_LOGIC_VECTOR ( 10 downto 0 )
    probe_out5 => r_ki_UZK_vio,         --Wert fr UReg_k_i am ZK-Regler:  Wert*(2^-13)   0x09B = 155 ==> 0,01892    probe_out5 : out STD_LOGIC_VECTOR ( 10 downto 0 )
    probe_out6 => r_limVal_i_Soll_vio,   --Limiting Wert Stromsollwert limVal_i in A      0x02D = 45 ==> 45A         probe_out6 : out STD_LOGIC_VECTOR ( 10 downto 0 )
    probe_out7 => r_U_ZK_soll_vio       -- Sollwert für die Zwischenkreissspannung in V
  );

--# KOMBINATORIK #

--# PROZESSE

process_Conversion : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
        variable v_kAD_vio : integer range 0 to 127 := 0;
        variable v_kp_man_vio : integer range 0 to 255 := 0;
        variable v_ki_man_vio : integer range 0 to 16383 := 0;
        variable v_TrafoVordrehen_vio : integer range 0 to 4095 := 0;
        
        variable v_kp_UZK_vio : integer range 0 to 2047 := 0;
        variable v_ki_UZK_vio : integer range 0 to 2047 := 0;
        variable v_limVal_i_Soll_vio : integer range 0 to 2047 := 0;
        variable v_U_ZK_soll_vio : integer range 0 to 2047 := 0; 
        
        
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO -- alle als UNSIGNED
                v_kAD_vio := to_integer(unsigned(r_kAD_vio));
                v_kp_man_vio := to_integer(unsigned(r_kp_man_vio));
                v_ki_man_vio := to_integer(unsigned(r_ki_man_vio));
                v_TrafoVordrehen_vio := to_integer(unsigned(r_TrafoVordrehen_vio));
                v_kp_UZK_vio := to_integer(unsigned(r_kp_UZK_vio));
                v_ki_UZK_vio := to_integer(unsigned(r_ki_UZK_vio));
                v_limVal_i_Soll_vio := to_integer(unsigned(r_limVal_i_Soll_vio));
                v_U_ZK_soll_vio := to_integer(unsigned(r_U_ZK_soll_vio));

				
				-- Nachfolgende Operationen pruefen u.a. getaetigte Eingabewerte vom Benutzer, die hier ausgegeben werden
				-- z.B. ob unzulaessige Werte eingegeben wurden - wobei dann bestimmte Grenzwerte hier fest vorgegeben sind
				
				-- check output from VIO
                o_kAD               <= resize( to_sfixed(0.1,0,-10) * to_sfixed(v_kAD_vio,7,0) ,10,-13);
                o_kp                <= resize( to_sfixed(0.1,0,-10) * to_sfixed(v_kp_man_vio,8,0) ,8,-1);
                o_ki                <= resize( to_sfixed(10,4,0) * to_sfixed(v_ki_man_vio,14,0) ,19,5);
                o_ruecktrafo_vordrehen_offset   <= resize (to_sfixed(0.0001,2,-21) * to_sfixed(v_TrafoVordrehen_vio, 12, 0), 2, -21); -- DURCH 10.000 --> max. 0,1024
                o_kp_UZK            <= to_sfixed(-v_kp_UZK_vio, 10, 0); --Dezimalwert wird in o_kp_UZK als -9 downto -19 gewertet
                o_ki_UZK            <= to_sfixed(-v_ki_UZK_vio, 10, 0); --Dezimalwert wird in o_kp_UZK als -3 downto -13 gewertet
                o_limVal_i_Soll     <= to_sfixed(v_limVal_i_Soll_vio, 10, -13);
                o_U_ZK_soll <= to_sfixed(v_U_ZK_soll_vio, 10, -13); 
                      
		end if;
end process process_Conversion;

end VIO_Interf;

