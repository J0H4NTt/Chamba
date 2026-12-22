
-- VIO Eingabe fuer Reglerparameter ZK-Regler Netzseitig

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;
use IEEE.NUMERIC_STD.ALL;


entity VIO_Control_Par_ESR is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        --Aktive Daempfung
        o_kAD : out sfixed (10 downto -13);
        -- Stromregler
        o_kp : out sfixed (4 downto -5);
        o_ki : out sfixed (14 downto 0);
        --o_limVal : out integer range 0 to 1023;
        -- ZK-Regler
        o_kp_UZK : out sfixed (-4 downto -14);
        o_ki_UZK : out sfixed (0 downto -10);
        o_limVal_i_Soll : out sfixed(10 downto -13);
        o_u_zk_soll : out sfixed(10 downto -13)
    );
end VIO_Control_Par_ESR;


architecture VIO_Interface of VIO_Control_Par_ESR is

-- ### components ###

component vio_Reglerpar_ESR is
  Port ( 
    clk : in STD_LOGIC;
    probe_out0 : out STD_LOGIC_VECTOR ( 6 downto 0 );
    probe_out1 : out STD_LOGIC_VECTOR ( 7 downto 0 );
    probe_out2 : out STD_LOGIC_VECTOR ( 13 downto 0 );
    probe_out3 : out STD_LOGIC_VECTOR ( 10 downto 0 );
    probe_out4 : out STD_LOGIC_VECTOR ( 10 downto 0 );
    probe_out5 : out STD_LOGIC_VECTOR ( 10 downto 0 );
    probe_out6 : out STD_LOGIC_VECTOR ( 10 downto 0 )
  );
end component;


--### signals ###

--vio Reglerparameter Umrichter
signal r_kAD_vio : STD_LOGIC_VECTOR ( 6 downto 0 ) := (others => '0'); 
signal r_kp_man_vio            : STD_LOGIC_VECTOR ( 7 downto 0 ) := (others => '0');
signal r_ki_man_vio            : STD_LOGIC_VECTOR ( 13 downto 0 ) := (others => '0');

--vio Reglerparameter Zwischenkreis
signal r_kp_UZK_vio            : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_ki_UZK_vio            : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
signal r_limVal_i_Soll_vio     : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');
-- U_ZK Sollwert
signal r_u_zk_soll     : STD_LOGIC_VECTOR ( 10 downto 0 ) := (others => '0');

-- ### instances ###

begin

vio_Set_Reglerpar_ESR : vio_Reglerpar_ESR
  Port map ( 
    clk => i_Clk,
    probe_out0 => r_kAD_vio,            --k_D/100
    probe_out1 => r_kp_man_vio,         --k_p/100
    probe_out2 => r_ki_man_vio,         --k_i
    probe_out3 => r_kp_UZK_vio,         --Wert fuer k_p am ZK-Regler:  Wert*(2^-14)
    probe_out4 => r_ki_UZK_vio,         --Wert fuer k_i am ZK-Regler:  Wert*(2^-10)
    probe_out5 => r_limVal_i_Soll_vio,  --Limiting Wert Stromsollwert in A
    probe_out6 => r_u_zk_soll           --U_ZK Spannungssollwert in V
  );
  
  
  -- ### processes ###
  
  process_Conversion_HN : process(i_Clk)
		-- Einige temporaere Signale als Variablen definiert
        variable v_kAD_vio : integer range 0 to 127 := 0;
        variable v_kp_man_vio : integer range 0 to 255 := 0;
        variable v_ki_man_vio : integer range 0 to 16383 := 0;
        
        variable v_kp_UZK_vio : integer range 0 to 2047 := 0;
        variable v_ki_UZK_vio : integer range 0 to 2047 := 0;
        variable v_limVal_i_Soll_vio : integer range 0 to 2047 := 0;
        variable v_u_zk_soll : integer range 0 to 2047 := 0;
        
begin
		if rising_edge(i_Clk) then
				
				-- Reihenfolge der Operationen entsprechend der oben konfigurierten VIO Core:
				
				-- INPUTS: set values to VIO
				
				-- OUTPUTS: fetch values from VIO
                v_kAD_vio := to_integer(unsigned(r_kAD_vio));
                v_kp_man_vio := to_integer(unsigned(r_kp_man_vio));
                v_ki_man_vio := to_integer(unsigned(r_ki_man_vio));
                --v_limVal_vio := to_integer(unsigned(r_limVal_vio));
                v_kp_UZK_vio := to_integer(unsigned(r_kp_UZK_vio));
                v_ki_UZK_vio := to_integer(unsigned(r_ki_UZK_vio));
                v_limVal_i_Soll_vio := to_integer(unsigned(r_limVal_i_Soll_vio));
                v_u_zk_soll := to_integer(unsigned(r_u_zk_soll));
				-- check output from VIO
                o_kAD <= resize( to_sfixed(0.01,0,-10) * to_sfixed(v_kAD_vio,7,0) ,10,-13);
                o_kp <= resize( to_sfixed(0.01,0,-10) * to_sfixed(v_kp_man_vio,8,0) ,4,-5); -- evtl. VZ ändern
                o_ki <= resize( to_sfixed(1,4,0) * to_sfixed(v_ki_man_vio,14,0) ,14,0); -- evtl. VZ ändern

                o_kp_UZK <= to_sfixed(v_kp_UZK_vio, 10, 0); --Dezimalwert wird in o_kp_UZK als -4 downto -14 gewertet
                o_ki_UZK <= to_sfixed(v_ki_UZK_vio, 10, 0); --Dezimalwert wird in o_kp_UZK als 0 downto -10 gewertet
                o_limVal_i_Soll <= resize(to_sfixed(v_limVal_i_Soll_vio,11,0) ,10,-13);
                o_u_zk_soll <= resize(to_sfixed(v_u_zk_soll,11,0) ,10,-13);
		end if;
end process process_Conversion_HN;

end VIO_Interface;