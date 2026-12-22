----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: TODO
-- Design Name: 
-- Module Name: AFE_main
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: TODO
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
use IEEE.NUMERIC_STD.ALL;

library UNISIM;
use UNISIM.VComponents.all;
use ieee.fixed_pkg.all;
use work.EigeneTypen_pkg.All;


entity AFE_main is
Port (
    -- Clock:
    i_Clk                  : in std_logic; 
    i_Clk_5MHz            : in std_logic;    
    -- Reset:
	o_Reset 			   : out STD_LOGIC;
    
    -- ADC:
    o_ADC_Sample           : out STD_LOGIC;
	i_ADC_Messwerte		   : in t_ADC_Messwerte;
    i_ADC_Status           : in t_ADC_Status;
	
	-- Insert your generated port definition from the .xdc file here:
	-- Inputs:
	--i_Bus_V2_8       : in STD_LOGIC;
    --i_Bus_V2_9       : in STD_LOGIC;
    i_Bus_V2       : in STD_LOGIC_VECTOR(2 downto 0);
    i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
    i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 0);
    i_Bus            : in STD_LOGIC_VECTOR(19 downto 0);

    -- Outputs:
    o_FPGA_quit      : out STD_LOGIC;
    o_FPGA_Freigabe  : out STD_LOGIC;
    o_dig_FPGA       : out STD_LOGIC_VECTOR(9 downto 0);
    o_Bus_V2         : out STD_LOGIC_VECTOR(6 downto 0);
    o_LWL            : out STD_LOGIC_VECTOR(11 downto 0)
	
	
    );
end AFE_main;


architecture STRUCTURE of AFE_main is

component Sollwert_syncPLL is
    Port ( 
        i_clk : in std_logic;
		i_PLL_is_null : in std_logic;
		i_freigabe_opal : in std_logic;
		i_Sollwert : in sfixed (10 downto -13);
		o_sollwert : out sfixed (10 downto -13);
		o_trigger_sprung : out std_logic
        );
end component;



component PLL_AFE_Structure is
    Port ( 
        i_clk : in std_logic;
        i_Start : in std_logic;
		i_Reset : in std_logic;
        i_U_alpha_HN, i_U_beta_HN  : in sfixed (10 downto -13);
		i_U_alpha_UN, i_U_beta_UN  : in sfixed (10 downto -13);
		i_U_HN_1, I_U_UN_1 : in sfixed (10 downto -13);
		i_i_d_UN_soll  : in sfixed (10 downto -13);
		i_freigabe_opal : in std_logic;
		o_Fertig : out std_logic;
		o_theta_HN, o_theta_UN   : out sfixed (2 downto -21);
		-- Ba Schierholz
		o_U_UN_PLL_alpha    : out sfixed (10 downto -7); --#######################################################
        o_jU_UN_PLL_beta    : out sfixed (10 downto -7); --#######################################################
		o_U_PSE_UN			: out sfixed (10 downto -7);
		o_PLL_not_locked_HN : out std_logic;
		o_PLL_not_locked_UN : out std_logic;
		o_i_d_UN_soll : out sfixed (10 downto -13);
		o_trigger_sprung : out std_logic
        );
end component;

component trigger_generator is
  Port (
    i_clk_100MHz                : in STD_LOGIC; -- 100 MHz
    o_ADC_Sample_Trigger        : out STD_LOGIC;
    o_Regelungszyklus_Trigger   : out STD_LOGIC
  );
end component;

component convert_ADC_to_absolute_AFE1_HN_U_ZK is
Port(
i_clk  : in std_logic;
i_Reset   : in  STD_LOGIC;
i_Start   : in  STD_LOGIC; -- Start-Impuls (!), kein enable (welches dauerhaft high sein müsste)
i_IL_1, i_IL_2, i_IL_3, i_IL_4, i_IL_5, i_IL_6 : in integer range -8192 to 8191;
i_UL_1 , i_UL_2 , i_UL_3, i_UL_4, i_UL_5, i_UL_6  : in integer range -8192 to 8191;
i_ANA_3, i_ANA_4, i_N_U, i_M_U : in integer range -8192 to 8191;
i_temp_1: in integer range 0 to 127;

o_I_HN_1, o_I_HN_2, o_I_HN_3, o_I_UN_1, o_I_UN_2, o_I_UN_3, o_I_C_HN_1, o_I_C_HN_2, o_I_C_HN_3, o_I_C_UN_1, o_I_C_UN_2, o_I_C_UN_3 : out sfixed (10 downto -13);
o_U_HN_12, o_U_HN_23, o_U_HN_31, o_U_UN_12, o_U_UN_23, o_U_UN_31, o_U_ZK : out sfixed (10 downto -13);
--o_I_d_Soll_HN, o_I_q_Soll_HN : out sfixed (10 downto -13);
--o_I_d_Soll_UN, o_I_q_Soll_UN : out sfixed (10 downto -13);
--o_U_Soll_UN_1 : out sfixed (10 downto -13);
--o_U_Soll_UN_2 : out sfixed (10 downto -13);
--o_U_Soll_UN_3 : out sfixed (10 downto -13);
o_i_P_Soll_dig : out sfixed (10 downto -13);

-- Ba Schierholz
o_U_WR_ref_alpha, o_U_WR_ref_beta : out sfixed (10 downto -13);
--d_U_PLL_vergleich_alpha, d_U_PLL_vergleich_beta : out sfixed (10 downto -13);

o_Fertig  : out STD_LOGIC
);
end component;

component Signaltransformationen_AFE is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    -- INPUT sf
    i_I_WR_HN_1     : in sfixed (10 downto -13); -- Wechselrichterstrom Hilfsnetz
    i_I_WR_HN_2     : in sfixed (10 downto -13);
    i_I_WR_HN_3     : in sfixed (10 downto -13);
    i_I_C_HN_1      : in sfixed (10 downto -13); -- (Filter-) Kondensatorstroeme Hilfsnetz. Ströme im Strang!
    i_I_C_HN_2      : in sfixed (10 downto -13);
    i_I_C_HN_3      : in sfixed (10 downto -13);
    i_I_C_UN_1      : in sfixed (10 downto -13); -- (Filter-) Kondensatorstroeme Untersuchungsnetz. Ströme im Strang!
    i_I_C_UN_2      : in sfixed (10 downto -13);
    i_I_C_UN_3      : in sfixed (10 downto -13);
    i_I_WR_UN_1     : in sfixed (10 downto -13); -- Wechselrichterstrom Generator
    i_I_WR_UN_2     : in sfixed (10 downto -13);
    i_I_WR_UN_3     : in sfixed (10 downto -13);
    i_U_HN_12   : in sfixed (10 downto -13); -- Sternspannungen Netz
    i_U_HN_23    : in sfixed (10 downto -13);
    i_U_HN_31    : in sfixed (10 downto -13);
    i_U_UN_12    : in sfixed (10 downto -13); -- Sternspannungen Generator
    i_U_UN_23    : in sfixed (10 downto -13);
    i_U_UN_31    : in sfixed (10 downto -13);
    i_U_ZK     : in sfixed (10 downto -13); -- ZK Spannung
    
    -- OUTPUT sf     
    o_I_WR_HN_alpha : out sfixed (10 downto -13); -- stationäre alpha-beta Koordinatensystem
    o_I_WR_HN_beta  : out sfixed (10 downto -13);
    o_I_C_HN_alpha  : out sfixed (10 downto -13);
    o_I_C_HN_beta   : out sfixed (10 downto -13);
--    o_I_HN_1     : out sfixed (10 downto -13); -- Netzstrom Hilfsnetz
--    o_I_HN_2     : out sfixed (10 downto -13);
--    o_I_HN_3     : out sfixed (10 downto -13);
    o_I_HN_alpha : out sfixed (10 downto -13); -- stationäre alpha-beta Koordinatensystem
    o_I_HN_beta  : out sfixed (10 downto -13);
    o_U_HN_alpha : out sfixed (10 downto -13);
    o_U_HN_beta  : out sfixed (10 downto -13);
    o_I_C_HN_12     : out sfixed (10 downto -13); -- Strom durch je einen Kondensator für Stromüberwachung
    o_I_C_HN_23     : out sfixed (10 downto -13);
    o_I_C_HN_31     : out sfixed (10 downto -13);
    o_U_ZK   : out sfixed (10 downto -13); -- gesamte Zwischenkreisspannung
    o_I_WR_UN_alpha : out sfixed (10 downto -13);
    o_I_WR_UN_beta : out sfixed (10 downto -13);
    o_I_C_UN_alpha  : out sfixed (10 downto -13);
    o_I_C_UN_beta   : out sfixed (10 downto -13);
--    o_I_UN_1     : out sfixed (10 downto -13); -- Netzstrom Untersuchungsnetz
--    o_I_UN_2     : out sfixed (10 downto -13);
--    o_I_UN_3     : out sfixed (10 downto -13);
    o_I_UN_alpha : out sfixed (10 downto -13); -- stationäre alpha-beta Koordinatensystem
    o_I_UN_beta  : out sfixed (10 downto -13);
    o_U_UN_alpha : out sfixed (10 downto -13);
    o_U_UN_beta  : out sfixed (10 downto -13);
    o_I_C_UN_12     : out sfixed (10 downto -13); -- Strom durch je einen Kondensator für Stromüberwachung
    o_I_C_UN_23     : out sfixed (10 downto -13);
    o_I_C_UN_31     : out sfixed (10 downto -13);
    o_U_HN_1    : out sfixed (10 downto -13); -- Sternspannungen Hilfsnetz
    o_U_HN_2    : out sfixed (10 downto -13);
    o_U_HN_3    : out sfixed (10 downto -13);
    o_U_UN_1    : out sfixed (10 downto -13); -- Sternspannungen Untersuchungsnetz
    o_U_UN_2    : out sfixed (10 downto -13);
    o_U_UN_3    : out sfixed (10 downto -13)
  );
end component;

--component Failure_Detection_AFE is
--Port ( 
--i_clk   : in std_logic;
--i_Reset                         : in  STD_LOGIC;
--i_Start                         : in  STD_LOGIC;
----i_quit   : in std_logic;
----HN Side elements
--i_I_HN_1, i_I_HN_2, i_I_HN_3, i_I_C_HN_12, i_I_C_HN_23, i_I_C_HN_31 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
--i_U_HN_1, i_U_HN_2, i_U_HN_3: in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
----DC Link
--i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
----UN Side elements
--i_I_UN_1, i_I_UN_2, i_I_UN_3, i_I_C_UN_12, i_I_C_UN_23, i_I_C_UN_31 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
--i_U_UN_1, i_U_UN_2, i_U_UN_3 : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
----Failure from Power Converter (/FE_LWL)
--i_FE_LWL : in std_logic;

--o_failure : out std_logic_vector (10 downto 0);
--o_Fertig  : out STD_LOGIC
----o_failure_sum : out std_logic
--);
--end component;

component Failure_Detection_variabel_AFE is
Port ( 
i_clk   : in std_logic;
i_Reset                         : in  STD_LOGIC;
i_Start                         : in  STD_LOGIC;
--i_quit   : in std_logic;
--HN Side elements
i_I_HN_1, i_I_HN_2, i_I_HN_3, i_I_C_HN_12, i_I_C_HN_23, i_I_C_HN_31 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
i_U_HN_1, i_U_HN_2, i_U_HN_3: in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
--DC Link
i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
--UN Side elements
i_I_UN_1, i_I_UN_2, i_I_UN_3, i_I_C_UN_12, i_I_C_UN_23, i_I_C_UN_31 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
i_U_UN_1, i_U_UN_2, i_U_UN_3 : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
--Failure from Power Converter (/FE_LWL)
i_FE_LWL : in std_logic;
--Grenzwerte
i_I_UN_max : in sfixed (10 downto -13); -- Amplitudenwert
i_U_UN_min : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_U_UN_max : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_I_C_UN_max : in sfixed (10 downto -13); -- Amplitudenwert
i_U_ZK_min : in sfixed (10 downto -13);  -- DC-Wert
i_U_ZK_max : in sfixed (10 downto -13);  -- DC-Wert
i_I_HN_max : in sfixed (10 downto -13); -- Amplitudenwert
i_U_HN_min : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_U_HN_max : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_I_C_HN_max : in sfixed (10 downto -13); -- Amplitudenwert
--Output sind die Fehlerbits
o_failure : out std_logic_vector (10 downto 0);
o_Fertig  : out STD_LOGIC
--o_failure_sum : out std_logic
);
end component;

component Failure_Storage_AFE is
Port ( 
i_clk   : in std_logic;
i_Reset                         : in  STD_LOGIC;
i_Start                         : in  STD_LOGIC;
i_quit   : in std_logic;
--Grid Side elements
i_failure : in std_logic_vector (13 downto 0);
o_failure : out std_logic_vector (13 downto 0);
o_failure_sum : out std_logic;
o_Fertig  : out STD_LOGIC
);
end component;

--component state_machine is
--Port (
--    i_clk   : in std_logic;
--    -- Fehlereingaben
--    i_failure_sum : in std_logic;
--    i_no_failure_uC : in std_logic;
--    -- Freigaben OPAL
--    i_freig_OPAL_Zusch_HN : in std_logic;
--    i_freig_OPAL_UN : in std_logic;
--    i_freig_OPAL_HN : in std_logic;
--    i_quit_OPAL : in std_logic;
--    i_reset_PLL_OPAL : in std_logic;
--    -- ZK Spannung
--    i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
--    -- Grenzwerte
--    i_U_ZK_min_Zusch : in sfixed (10 downto -13);
    
--    o_state : out std_logic_vector (2 downto 0);
--    o_freig_FPGA : out std_logic;
--    o_freig_Reg_UN : out std_logic;
--    o_freig_Reg_HN : out std_logic;
--    o_quit : out std_logic;
--    o_reset_PLL : out std_logic
--);
--end component;

component DigOut_BUS_2StBit is   --Bussystem mit zwei Steuerbit
Generic (
    L_BusBits : integer; -- Breite des Busses in Bits
    L_dataAnz : integer -- Erzielte Anzahl Signalbit-Werte am Ausgang:    (2^L_steuerBits)*(L_BusBits-L_steuerBits) mit L_steuerBits = Anzahl Steuerbits (hier 1)
);
Port (
    i_clk  : in std_logic;
    i_data_in : in std_logic_vector (L_dataAnz - 1 downto 0);
    
    o_steuerBits : out std_logic_vector (1 downto 0); -- Zwei Steuerbit
    o_dataBits : out std_logic_vector (L_BusBits - 2 - 1 downto 0) -- Ein Steuerbit fällt für die Daten weg
);
end component;

component clock_divider is
Generic (
    divider_half : integer -- f_Low = f_High / (2*divider_half)
);
Port (
    i_clk_High  : in std_logic;
    o_clk_Low  : out std_logic
);
end component;

component Gesamtregler_HN_U_ZK_UN_MGR is
    Port ( 
        --Clocks
        i_clk_5MHz, i_clk_100MHz : in std_logic;
        i_Start : in std_logic;
        i_Regelungszyklus_Trigger : in std_logic;
        --Control Signals for the Controllers
        i_freig_Reg_HN, i_freig_Reg_UN, i_reset_Reg_HN, i_reset_Reg_UN, i_reset_PLL_HN, i_reset_PLL_UN, i_Umschaltung_DFT: in std_logic; -- Control Signals
        --Measured Signals
        i_I_WR_UN_1, i_I_WR_UN_2, i_I_WR_UN_3 : in sfixed (10 downto -13);
        i_I_HN_alpha, i_I_HN_beta  : in sfixed (10 downto -13);
        i_U_HN_alpha, i_U_HN_beta  : in sfixed (10 downto -13);
        i_I_C_HN_1, i_I_C_HN_2, i_I_C_HN_3 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
        i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
        i_I_UN_alpha, i_I_UN_beta  : in sfixed (10 downto -13);
        i_U_UN_alpha, i_U_UN_beta  : in sfixed (10 downto -13);
        i_I_C_UN_1, i_I_C_UN_2, i_I_C_UN_3 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
        i_U_HN_1, i_U_UN_1 : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
        i_theta_HN, i_theta_UN   : in sfixed (2 downto -21);
        -- Set Values
        --i_I_d_Soll_HN, i_I_q_Soll_HN : in sfixed (10 downto -13);             -- SetValues HN (V)
        i_i_P_UN : in sfixed (10 downto -13); -- Vorgabe Strombegrenzung Stromregler (A)
        --i_U_ZK_Soll_UN, i_I_q_Soll_UN : in sfixed (10 downto -13);             -- SetValues UN (V)
        --i_U_Soll_UN_1, i_U_Soll_UN_2, i_U_Soll_UN_3 : in sfixed (10 downto -13);
		
		-- Ba Schierholz
		i_I_WR_UN_alpha : in sfixed (10 downto -13);
        i_I_WR_UN_beta : in sfixed (10 downto -13);
        --i_I_PCC_ref_alpha_UN, i_I_PCC_ref_beta_UN : in sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
        i_U_PLL_UN_alpha, i_jU_PLL_UN_beta : in sfixed ( 10 downto -7);               -- Spannungsvorgabe Netz für Vorsteuerung ######################################
		i_U_WR_alpha_ref, i_U_WR_beta_ref : in sfixed (10 downto -13);   -- Spannungsreferenzvorsteuerung vom Echtzeitrechner
		
        --Switching Signals IGBT
        o_HN_aH, o_HN_aL, o_HN_bH, o_HN_bL, o_HN_cH, o_HN_cL    : out STD_LOGIC; --HN
        o_UN_aH, o_UN_aL, o_UN_bH, o_UN_bL, o_UN_cH, o_UN_cL    : out STD_LOGIC;  --UN
        o_freigabe_Discon : out std_logic;
        o_PLL_HN_not_locked : out std_logic;
        o_PLL_UN_not_locked : out std_logic;
 
        o_theta_HN : out sfixed (2 downto -21);
        o_theta_UN : out sfixed (2 downto -21)
        );
end component;

--component Dig_In_Noice_Control is
--Port ( 
--i_clk   : in std_logic;
----i_Dig_Signal_Status :  in std_logic;
--i_dig_signal   : in std_logic;
--o_dig_signal : out std_logic
--);
--end component;

--component state_machine_sollwerte_sf is
--  Port (
--    i_clk   : in std_logic;
--    i_Starttakt : in std_logic;
--    i_Reset : in std_logic;
    
--    i_state_controller : in std_logic_vector (1 downto 0);
--    i_state_AFE : in std_logic_vector (2 downto 0);
--    i_UL_1 : in integer range -8192 to 8191;
--    i_UL_2 : in integer range -8192 to 8191;
--    i_temp_1 : in integer range 0 to 1023;
--    i_temp_2 : in integer range 0 to 1023;
    
--    o_UL_1 : out integer range -8192 to 8191;
--    o_UL_2 : out integer range -8192 to 8191;
--    o_temp_1 : out integer range 0 to 1023;
--    o_temp_2 : out integer range 0 to 1023;
    
--    o_Fertig : out std_logic
--  );
--end component;

component Debug_Messsign_main is
    Port (
        i_clk : in STD_LOGIC;
		i_I_C_HN_1        : in sfixed (10 downto -13);
		i_I_C_HN_2        : in sfixed (10 downto -13);
		i_I_C_HN_3        : in sfixed (10 downto -13);
		i_I_WR_HN_1       : in sfixed (10 downto -13);
		i_I_WR_HN_2       : in sfixed (10 downto -13);
		i_I_WR_HN_3       : in sfixed (10 downto -13);
        i_U_HN_1          : in sfixed (10 downto -13);
        i_U_HN_2          : in sfixed (10 downto -13);
		i_U_HN_3          : in sfixed (10 downto -13);
		i_I_C_UN_1        : in sfixed (10 downto -13);
		i_I_C_UN_2        : in sfixed (10 downto -13);
		i_I_C_UN_3        : in sfixed (10 downto -13);
		i_I_WR_UN_1       : in sfixed (10 downto -13);
		i_I_WR_UN_2       : in sfixed (10 downto -13);
		i_I_WR_UN_3       : in sfixed (10 downto -13);
        i_U_UN_1          : in sfixed (10 downto -13);
        i_U_UN_2          : in sfixed (10 downto -13);
		i_U_UN_3          : in sfixed (10 downto -13);
		i_U_ZK            : in sfixed (10 downto -13);
		
		i_theta_HN        : in sfixed (2 downto -21);
		
		i_i_d_Soll_HN     : in sfixed (10 downto -13);
		i_i_q_Soll_HN     : in sfixed (10 downto -13);
		i_i_d_Soll_UN     : in sfixed (10 downto -13);
		i_i_q_Soll_UN     : in sfixed (10 downto -13);
		
        i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
        i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 0);
--        i_state_controller : in STD_LOGIC_VECTOR(1 downto 0);
        
        i_failure_sum : in std_logic;
        i_failure : in std_logic_vector(13 downto 0 );
        i_state : in std_logic_vector (2 downto 0);
        i_freig_Zustandsaut_HN : in std_logic;
        i_freig_Zustandsaut_UN : in std_logic;
        i_freig_Zustandsaut_FPGA : in std_logic;
        i_freig_Contr_FPGA : in std_logic;
        i_freig_Discon : in std_logic;
        i_trigger_sprung : in std_logic;
        i_pll_null : in std_logic;
        
        i_Bus            : in STD_LOGIC_VECTOR(19 downto 0); 
        i_HN_max         : in sfixed(10 downto -13);

		-- Ba Schierholz
		i_theta_UN        : in sfixed (2 downto -21);

		i_U_PLL_UN_alpha_Db  : in sfixed (10 downto -7);  --##############################################
		i_jU_PLL_UN_beta_Db  : in sfixed (10 downto -7)  --##############################################
		--i_U_PSE_UN			: in sfixed (10 downto -7);
        --i_U_PLL_ver_alpha   : in sfixed (10 downto -13); 
        --i_U_PLL_ver_beta    : in sfixed (10 downto -13)
    );
end component;

component VIO_interface_Set_Limit_Values_FD is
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
end component;

component Watchdog is
Generic(
    counter_maximalwert : integer --Maximal Einstellbarer Wert i_counter_max
);
Port(
    i_clk : in STD_LOGIC; -- Clk
    i_Starttakt : in STD_LOGIC; -- Takt mit dem Eingabe Zielhardware abgefragt wird
    i_Reset : in STD_LOGIC; --Reset-Anweisung
    i_Watchdogbit_Zielhardware : in STD_LOGIC; --Antwort der Zielhardware
    i_counter_max : in integer range 0 to counter_maximalwert; --Zeit die Zielhardware bis zur naechsten Antwort brauchen darf: i_counter_max = Vielfaches von Abtastzeit in i_Starttakt
    o_Watchdogbit_FPGA : out STD_LOGIC; --Ausgabebit Antwort FPGA
    o_failure_Watchdog : out STD_LOGIC; --Fehler = 1: Zielhardware antwortet nicht, Fehler = 0: Ziehlhardware erreichbar
    o_Fertig  : out STD_LOGIC --Fertig-Signal
    );
end component;

component Medianfilter_Eingaenge is
Generic(
    anzahl_zaehlende_Bits : integer := 5 --Ungerade Zahl benoetigt
);
Port(
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Reset : in std_logic;

    i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
    i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 0);
    o_dig_FPGA_gef       : out STD_LOGIC_VECTOR(9 downto 0);
    o_ext_failure_gef    : out STD_LOGIC_VECTOR(5 downto 0);
    
    o_Fertig : out std_logic
);
end component;

component SR_latch_sum_2 is
  Port ( 
  i_clk : in std_logic;
  i_S1  : in std_logic;
  i_S2  : in std_logic;
  o_Q   : out std_logic
  );
end component;

component Debug_Analog_In
    Port (
        i_clk : in STD_LOGIC;
        
		i_IL_1    : in  integer range -8192 to 8191;
		i_IL_2    : in  integer range -8192 to 8191;
		i_IL_3    : in  integer range -8192 to 8191;
		i_IL_4    : in  integer range -8192 to 8191;
		i_IL_5    : in  integer range -8192 to 8191;
		i_IL_6    : in  integer range -8192 to 8191;
		i_UL_1    : in  integer range -8192 to 8191;
		i_UL_2    : in  integer range -8192 to 8191;
		i_UL_3    : in  integer range -8192 to 8191;
		i_UL_4    : in  integer range -8192 to 8191;
		i_UL_5    : in  integer range -8192 to 8191;
		i_UL_6    : in  integer range -8192 to 8191;
		i_ana3    : in  integer range -8192 to 8191;
		i_ana4    : in  integer range -8192 to 8191;
		i_N_U     : in  integer range -8192 to 8191;
		i_M_U     : in  integer range -8192 to 8191;
		i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0)
    );
end component;

component Zustandsautomat_Structure_HN_U_ZK is
Port (
    i_clk   : in std_logic;
    i_clk_5MHz_debug : in std_logic;
    -- Fehlereingaben
    i_failure_sum : in std_logic;
    i_no_failure_uC : in std_logic;
    -- Freigaben OPAL
    i_freig_OPAL_Zusch_HN : in std_logic;
    i_freig_OPAL_UN : in std_logic;
    i_freig_OPAL_HN : in std_logic;
    i_quit_OPAL : in std_logic;
    i_reset_PLL_OPAL : in std_logic;
    -- ZK Spannung
    i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    -- Grenzwerte
    i_U_ZK_min_Zusch : in sfixed (10 downto -13);
	-- Startsignal
	i_Start : in std_logic;
    
    --Ausgaben
    o_state : out std_logic_vector (2 downto 0);
    o_freig_FPGA : out std_logic;
    o_freig_Reg_UN : out std_logic;
    o_freig_Reg_HN : out std_logic;
    o_quit : out std_logic;
    o_reset_PLL : out std_logic
);
end component;

component AND_Gatter is
Port (
	i_clk : in std_logic;
	i_bit_1  : in std_logic;
	i_bit_2  : in std_logic;
	o_ergebnis : out std_logic
);
end component;


--# signals declaration
signal clk : std_logic;
signal clk_5MHz : std_logic;
signal clk_10kHz : std_logic;
signal clk_100Hz : std_logic;
signal clk_100kHz : std_logic;

--Inputs (digital)
signal r_in_dig_FPGA : std_logic_vector (9 downto 0); --FPGA Digital In
signal r_in_dig_FPGA_no_noice : std_logic_vector (9 downto 0);
signal r_in_Bus : std_logic_vector (19 downto 0); --BUS from uC
signal r_in_ext_failure : std_logic_vector (5 downto 0); --Extern failure signals
signal r_in_ext_failure_no_noice : std_logic_vector (5 downto 0); --Extern failure signals störungsbereinigt
--Outputs (digital)
signal r_out_LWL : std_logic_vector (11 downto 0); --LWL signals
signal r_out_dig_FPGA : std_logic_vector (9 downto 0); --Digital out FPGA
signal r_out_Bus_V2 : std_logic_vector (6 downto 0); --BUS V2 to uC
signal r_in_Bus_V2_8 : STD_LOGIC; --BUS V2 to uC Pin 8
signal r_in_Bus_V2_9 : STD_LOGIC; --BUS V2 to uC Pin 9
signal r_out_FPGA_freig : STD_LOGIC; --Freigabe_uC
signal r_FPGA_quit : STD_LOGIC; --Quit_FPGA

--Input signals from uC by Bus
signal r_temp_1 : integer range 0 to 127;
--signal r_temp_2 : integer range 0 to 1023;

--Sollwerte nach state machine
signal r_state_controller : std_logic_vector (1 downto 0);
--signal r_UL_1_sm, r_UL_2_sm : integer range -8192 to 8191;
--signal r_temp_1_sm, r_temp_2_sm : integer range 0 to 1023;

--Analog signals after conversion
signal I_HN_1, I_HN_2, I_HN_3, I_UN_1, I_UN_2, I_UN_3, I_C_HN_1, I_C_HN_2, I_C_HN_3, I_C_UN_1, I_C_UN_2, I_C_UN_3, U_HN_12, U_HN_23, U_HN_31, U_UN_12, U_UN_23, U_UN_31, U_ZK, I_d_Soll_HN, I_q_Soll_HN, I_d_Soll_UN, I_q_Soll_UN : sfixed (10 downto -13);
signal U_HN_1, U_HN_2, U_HN_3, U_UN_1, U_UN_2, U_UN_3 : sfixed (10 downto -13);
-- signal I_HN_1_vorl, I_HN_2_vorl, I_HN_3_vorl, I_UN_1_vorl, I_UN_2_vorl, I_UN_3_vorl, I_C_HN_1_vorl, I_C_HN_2_vorl, I_C_HN_3_vorl, I_C_UN_1_vorl, I_C_UN_2_vorl, I_C_UN_3_vorl, U_HN_1_vorl, U_HN_2_vorl, U_HN_3_vorl, U_UN_1_vorl, U_UN_2_vorl, U_UN_3_vorl, U_ZK_vorl, I_d_Soll_HN_vorl, I_q_Soll_HN_vorl, I_d_Soll_UN_vorl, I_q_Soll_UN_vorl : sfixed (10 downto -13);

--Signaltransformation
signal r_I_WR_HN_alpha  : sfixed (10 downto -13);
signal r_I_WR_HN_beta  : sfixed (10 downto -13);
signal r_I_C_HN_alpha  : sfixed (10 downto -13);
signal r_I_C_HN_beta  : sfixed (10 downto -13);
--signal r_I_HN_1  : sfixed (10 downto -13);
--signal r_I_HN_2  : sfixed (10 downto -13);
--signal r_I_HN_3  : sfixed (10 downto -13);
signal r_I_HN_alpha  : sfixed (10 downto -13);
signal r_I_HN_beta  : sfixed (10 downto -13);
signal r_U_HN_alpha  : sfixed (10 downto -13);
signal r_U_HN_beta  : sfixed (10 downto -13);
signal r_I_C_HN_12  : sfixed (10 downto -13);
signal r_I_C_HN_23  : sfixed (10 downto -13);
signal r_I_C_HN_31  : sfixed (10 downto -13);
signal r_U_ZK  : sfixed (10 downto -13);
signal r_I_WR_UN_alpha  : sfixed (10 downto -13);
signal r_I_WR_UN_beta  : sfixed (10 downto -13);
signal r_I_C_UN_alpha  : sfixed (10 downto -13);
signal r_I_C_UN_beta  : sfixed (10 downto -13);
--signal r_I_UN_1  : sfixed (10 downto -13);
--signal r_I_UN_2  : sfixed (10 downto -13);
--signal r_I_UN_3  : sfixed (10 downto -13);
signal r_I_UN_alpha  : sfixed (10 downto -13);
signal r_I_UN_beta  : sfixed (10 downto -13);
signal r_U_UN_alpha  : sfixed (10 downto -13);
signal r_U_UN_beta  : sfixed (10 downto -13);
signal r_I_C_UN_12  : sfixed (10 downto -13);
signal r_I_C_UN_23  : sfixed (10 downto -13);
signal r_I_C_UN_31  : sfixed (10 downto -13);

--IGBT switching signals
signal r_SHa_Gr, r_SLa_Gr, r_SHb_Gr, r_SLb_Gr, r_SHc_Gr, r_SLc_Gr : std_logic := '0';
signal r_SHa_Gen, r_SLa_Gen, r_SHb_Gen, r_SLb_Gen, r_SHc_Gen, r_SLc_Gen : std_logic := '0';

--failure detection
signal failure : STD_LOGIC_VECTOR (13 downto 0 );
signal failure_detec : STD_LOGIC_VECTOR (10 downto 0 );
signal failure_Sammlung : STD_LOGIC_VECTOR (13 downto 0 );
signal failure_no_noice : STD_LOGIC_VECTOR (10 downto 0 );
signal failure_sum : STD_LOGIC;

signal r_I_UN_max_vio   : sfixed(10 downto -13) := (others=> '0');
signal r_U_UN_max_vio   : sfixed(10 downto -13) := (others=> '0');
signal r_U_UN_min_vio   : sfixed(10 downto -13) := (others=> '0');
signal r_I_C_UN_max_vio : sfixed(10 downto -13) := (others=> '0');
signal r_U_ZK_min_vio   : sfixed(10 downto -13) := (others=> '0');
signal r_U_ZK_max_vio   : sfixed(10 downto -13) := (others=> '0');
signal r_I_HN_max_vio   : sfixed(10 downto -13) := (others=> '0');
signal r_U_HN_min_vio   : sfixed(10 downto -13) := (others=> '0');
signal r_U_HN_max_vio   : sfixed(10 downto -13) := (others=> '0');
signal r_I_C_HN_max_vio : sfixed(10 downto -13) := (others=> '0');
signal r_U_ZK_min_Zusch_vio : sfixed(10 downto -13) := (others=> '0');

--failure detection by uC
signal no_failure_uC : STD_LOGIC;


--state machine
signal state : std_logic_vector (2 downto 0);
signal freig_FPGA : std_logic;
signal freig_Reg_UN : std_logic;
signal freig_Reg_HN : std_logic;
signal quit : std_logic;
signal reset_PLL : std_logic;
signal reset_Reg_Gen : std_logic;
signal reset_Reg_Netz : std_logic;

signal r_freig_Discon_Controller : std_logic;

--Digital signals from OPAL system
signal freig_UN_no_noice : std_logic;
signal freig_HN_no_noice : std_logic;
signal quit_no_noice : std_logic;
signal reset_PLL_no_noice : std_logic;
signal zuschalten_HN_no_noice : std_logic;

--Pipelining
--signal r_ADC_Status : STD_LOGIC := '0';
signal r_Conv_Status : STD_LOGIC := '0';
signal r_counter_value : integer range 0 to 1000;
signal r_test : integer range 0 to 3;

--Watchdog
signal r_failure_Watchdog : std_logic := '0';
signal r_Watchdogbit_Zielhardware : std_logic := '0';
signal r_Watchdogbit_FPGA : std_logic := '0';

--Fehler PLL
signal r_PLL_HN_not_locked : std_logic := '0';
signal r_PLL_UN_not_locked : std_logic := '0';

--Winkellagen PLL
signal r_theta_HN : sfixed (2 downto -21) := (others => '0');
signal r_theta_UN : sfixed (2 downto -21) := (others => '0');

--PLL eingerastet hilfsvariable
signal r_PLL_HN_not_locked_ges : std_logic := '0';
signal r_PLL_UN_not_locked_ges : std_logic := '0';

-- Vorgabe Spannungssollwerte fuer UN Seite
signal r_U_Soll_UN_1 : sfixed(10 downto -13) := to_sfixed(0,10,-13);
signal r_U_Soll_UN_2 : sfixed(10 downto -13) := to_sfixed(0,10,-13);
signal r_U_Soll_UN_3 : sfixed(10 downto -13) := to_sfixed(0,10,-13);
signal r_i_P_dig : sfixed(10 downto -13) := to_sfixed(0,10,-13);

-- Ba Schierholz 
--Spannungsamplitude Untersuchungsnetz nach PLL
signal r_U_PLL_UN_alpha       :  sfixed (10 downto -7);
signal r_jU_PLL_UN_beta      :  sfixed (10 downto -7);
signal r_U_PSE_UN				: sfixed (10 downto -7);
signal r_U_WR_alpha_ref, r_U_WR_beta_ref     : sfixed (10 downto -13) := (others => '0');
signal r_U_PLL_ver_alpha, r_U_PLL_ver_beta      : sfixed (10 downto -13) := (others => '0');



--Timing
signal r_ADC_Sample_Trigger : std_logic := '0';
signal r_Stoerfilterung_Fertig : std_logic := '0';
signal r_Conv_Fertig : STD_LOGIC := '0';
signal r_Signaltrafo_Fertig : STD_LOGIC := '0';
signal r_Fertig_Sammeln_Eingangssig : STD_LOGIC := '0';
signal r_Failure_Det_Fertig : STD_LOGIC := '0';
signal r_Regelungszyklus_Trigger : std_logic := '0';
signal r_Fertig_vor_Failure_Storage : std_logic := '0';
signal r_Failure_Storage_Fertig : STD_LOGIC := '0';
signal r_Fertig_Watchdog : std_logic := '0';
signal r_Fertig_Vorver_Zustandsautomat : std_logic := '0';
signal r_Fertig_Zustandsautomat : std_logic := '0';

--Bussystem_FPGA_OPAL
--signal data_in : std_logic_vector (17 downto 0);
signal data_in : std_logic_vector (31 downto 0);
signal steuerBits : std_logic_vector (1 downto 0);
signal dataBits : std_logic_vector (7 downto 0);

--ADC-Messwerte
signal r_IL_1, r_IL_2, r_IL_3, r_IL_4, r_IL_5, r_IL_6 : integer range -8192 to 8191;
signal r_UL_1 , r_UL_2 , r_UL_3, r_UL_4, r_UL_5, r_UL_6  : integer range -8192 to 8191;
signal r_ana_3, r_ana_4, r_N_U, r_M_U : integer range -8192 to 8191;

--Moegliche vio_Eingaben und Ausgaben
signal vio_in_failure : STD_LOGIC_VECTOR (10 downto 0 );
signal vio_out_Freig_Gen, vio_out_Freig_Netz, vio_out_Quit, vio_out_Reset_PLL, vio_VorgabeOPALFBPGA :  STD_LOGIC_VECTOR (0 downto 0 );

signal r_freig_OPAL_Netz, r_freig_OPAL_Gen, r_quit_OPAL, r_reset_PLL_OPAL : std_logic;
signal r_fertig_pll_failure_storage : std_logic;

--ADC
signal ADC_Sample : std_logic;

--PLL gesamt

signal r_theta_HN_ges : sfixed (2 downto -21) := (others => '0');
signal r_theta_UN_ges : sfixed (2 downto -21) := (others => '0');
signal r_fertig_pll_ges : std_logic := '0';

signal r_sollwert : sfixed (10 downto -13) := (others => '0');
signal d_trigger_sprung :  std_logic := '0';
signal r_sollwert_sync : sfixed (10 downto -13) := (others => '0');
signal r_trigger_sprung : std_logic := '0';
signal r_PLL_is_null : std_logic := '0';
begin

PLL_gesamt : PLL_AFE_Structure
    Port map ( 
        i_clk => i_clk, 
        i_Start => r_Signaltrafo_Fertig,
		i_Reset => reset_PLL,
        i_U_alpha_HN => r_U_HN_alpha,
        i_U_beta_HN => r_U_HN_beta,
		i_U_alpha_UN => r_U_uN_alpha,
		i_U_beta_UN => r_U_UN_beta,
		o_Fertig => r_fertig_pll_ges,
		o_theta_HN => r_theta_HN_ges,
		o_theta_UN => r_theta_UN_ges,
		-- Ba Schierholz
		o_U_UN_PLL_alpha  => r_U_PLL_UN_alpha,
        o_jU_UN_PLL_beta  => r_jU_PLL_UN_beta,
		o_U_PSE_UN		  => r_U_PSE_UN, 
		o_PLL_not_locked_HN => r_PLL_HN_not_locked_ges,
		o_PLL_not_locked_UN =>r_PLL_UN_not_locked_ges,
		i_U_HN_1 => U_HN_1, 
		I_U_UN_1 =>U_UN_1,
		i_i_d_UN_soll => r_sollwert,
		i_freigabe_opal =>r_in_dig_FPGA_no_noice(5),
		o_trigger_sprung => r_trigger_sprung,
		o_i_d_UN_soll => r_sollwert_sync
        );


Trigger_ADC : trigger_generator
Port map (
    i_clk_100MHz                => clk,
    o_ADC_Sample_Trigger        => r_ADC_Sample_Trigger,
    o_Regelungszyklus_Trigger   => r_Regelungszyklus_Trigger
);

--Debug_Analog_Inputs : Debug_Analog_In
--Port map (
--    i_clk => i_Clk_5MHz,
    
--    i_IL_1 => to_integer(i_ADC_Messwerte.ADC_2_Kanal_3),
--    i_IL_2 => to_integer(i_ADC_Messwerte.ADC_2_Kanal_4),
--    i_IL_3 => to_integer(i_ADC_Messwerte.ADC_2_Kanal_5),
--    i_IL_4 => to_integer(i_ADC_Messwerte.ADC_2_Kanal_6),
--    i_IL_5 => to_integer(i_ADC_Messwerte.ADC_2_Kanal_7),
--    i_IL_6 => to_integer(i_ADC_Messwerte.ADC_2_Kanal_8),
--    i_UL_1 => to_integer(i_ADC_Messwerte.ADC_1_Kanal_4),
--    i_UL_2 => to_integer(i_ADC_Messwerte.ADC_1_Kanal_5),
--    i_UL_3 => to_integer(i_ADC_Messwerte.ADC_1_Kanal_6),
--    i_UL_4 => to_integer(i_ADC_Messwerte.ADC_1_Kanal_1),
--    i_UL_5 => to_integer(i_ADC_Messwerte.ADC_1_Kanal_2),
--    i_UL_6 => to_integer(i_ADC_Messwerte.ADC_1_Kanal_3),
--    i_ana3 => to_integer(i_ADC_Messwerte.ADC_1_Kanal_7),
--    i_ana4 => to_integer(i_ADC_Messwerte.ADC_1_Kanal_8),
--    i_M_U => to_integer(i_ADC_Messwerte.ADC_2_Kanal_2),
--    i_N_U => to_integer(i_ADC_Messwerte.ADC_2_Kanal_1),
    
--    i_dig_FPGA => r_in_dig_FPGA_no_noice
--);

--Sollwerte_state_machine : state_machine_sollwerte_sf
--Port map (
--    i_clk               => clk,
--    i_Starttakt         => clk_5MHz,
--    i_Reset             => '0',
--    i_state_controller  => r_state_controller,
--    i_state_AFE         => state,
--    i_UL_1              => r_UL_1,
--    i_UL_2              => r_UL_2,
--    i_temp_1            => r_temp_1,
--    i_temp_2            => r_temp_2,
--    o_UL_1              => r_UL_1_sm,
--    o_UL_2              => r_UL_2_sm,
--    o_temp_1            => r_temp_1_sm,
--    o_temp_2            => r_temp_2_sm,
--    o_Fertig            => open
--);

Conversion_AFE : convert_ADC_to_absolute_AFE1_HN_U_ZK
Port map(
i_clk => clk,
i_Reset => '0',
i_Start => i_ADC_Status.SamplingFertig,
i_IL_1 => r_IL_1,
i_IL_2 => r_IL_2,
i_IL_3 => r_IL_3,
i_IL_4 => r_IL_4,
i_IL_5 => r_IL_5,
i_IL_6 => r_IL_6,
i_UL_1 => r_UL_1,
i_UL_2 => r_UL_2,
i_UL_3 => r_UL_3,
i_UL_4 => r_UL_4,
i_UL_5 => r_UL_5,
i_UL_6 => r_UL_6,
i_ana_3 => r_ana_3,
i_ana_4 => r_ana_4,
i_N_U => r_N_U,
i_M_U => r_M_U,
i_temp_1 => r_temp_1,
--i_temp_2 => r_temp_2,

o_I_HN_1 => I_HN_1,
o_I_HN_2 => I_HN_2,
o_I_HN_3 => I_HN_3,
o_I_UN_1 => I_UN_1,
o_I_UN_2 => I_UN_2,
o_I_UN_3 => I_UN_3,
o_I_C_HN_1 => I_C_HN_1,
o_I_C_HN_2 => I_C_HN_2,
o_I_C_HN_3 => I_C_HN_3,
o_I_C_UN_1 => I_C_UN_1,
o_I_C_UN_2 => I_C_UN_2,
o_I_C_UN_3 => I_C_UN_3,
o_U_HN_12 => U_HN_12,
o_U_HN_23 => U_HN_23,
o_U_HN_31 => U_HN_31,
o_U_UN_12 => U_UN_12,
o_U_UN_23 => U_UN_23,
o_U_UN_31 => U_UN_31,
o_U_ZK => U_ZK,
--o_I_d_Soll_HN => I_d_Soll_HN,
--o_I_q_Soll_HN => I_q_Soll_HN,
-- Ba Schierholz 
o_U_WR_ref_alpha     => r_U_WR_alpha_ref,
o_U_WR_ref_beta      => r_U_WR_beta_ref,
--d_U_PLL_vergleich_alpha => r_U_PLL_ver_alpha, 
--d_U_PLL_vergleich_beta  => r_U_PLL_ver_beta, 
--o_I_d_Soll_UN => r_sollwert,  --I_d_Soll_UN
--o_I_q_Soll_UN => I_q_Soll_UN,
o_Fertig => r_Conv_Fertig,
--o_U_Soll_UN_1 => r_U_Soll_UN_1,
--o_U_Soll_UN_2 => r_U_Soll_UN_2,
--o_U_Soll_UN_3 => r_U_Soll_UN_3,
o_i_P_Soll_dig =>  r_i_P_dig
);

Watchdog_to_uC : Watchdog --Taktfrequenz der Zielhardware uC 100us
Generic map(
    counter_maximalwert => 50 --Maximal 250us Wartezeit einstellbar
)
Port map(
    i_clk => clk,
    i_Starttakt => i_ADC_Status.SamplingFertig, -- Neue Abfrage alle 5us
    i_Reset => '0', --Reset-Anweisung
    i_Watchdogbit_Zielhardware => r_Watchdogbit_Zielhardware, --Antwort der Zielhardware: Nocg verdrahten
    i_counter_max => 40, --40*5us=200us Antwortzeit des uC erlaubt
    o_Watchdogbit_FPGA => r_Watchdogbit_FPGA, --Noch weiter verdrahten
    o_failure_Watchdog => r_failure_Watchdog,
    o_Fertig => r_Fertig_Watchdog
    
    --o_counter_test => r_counter_test
);

Signaltrafo : Signaltransformationen_AFE
Port map(
    i_Clk => clk,
    i_Reset => '0',
    i_Start => r_Conv_Fertig,
    i_I_WR_HN_1 => I_HN_1,
    i_I_WR_HN_2 => I_HN_2,
    i_I_WR_HN_3 => I_HN_3,
    i_I_C_HN_1 => I_C_HN_1,
    i_I_C_HN_2 => I_C_HN_2,
    i_I_C_HN_3 => I_C_HN_3,
    i_I_C_UN_1 => I_C_UN_1,
    i_I_C_UN_2 => I_C_UN_2,
    i_I_C_UN_3 => I_C_UN_3,
    i_I_WR_UN_1 => I_UN_1,
    i_I_WR_UN_2 => I_UN_2,
    i_I_WR_UN_3 => I_UN_3,
    i_U_HN_12 => U_HN_12,
    i_U_HN_23 => U_HN_23,
    i_U_HN_31 => U_HN_31,
    i_U_UN_12 => U_UN_12,
    i_U_UN_23 => U_UN_23,
    i_U_UN_31 => U_UN_31,
    i_U_ZK => U_ZK,
    
    o_I_WR_HN_alpha => r_I_WR_HN_alpha,
    o_I_WR_HN_beta => r_I_WR_HN_beta,
    o_I_C_HN_alpha => r_I_C_HN_alpha,
    o_I_C_HN_beta => r_I_C_HN_beta,
--    o_I_HN_1 => r_I_HN_1,
--    o_I_HN_2 => r_I_HN_2,
--    o_I_HN_3 => r_I_HN_3,
    o_I_HN_alpha => r_I_HN_alpha,
    o_I_HN_beta  => r_I_HN_beta,
    o_U_HN_alpha => r_U_HN_alpha,
    o_U_HN_beta  => r_U_HN_beta,
    o_I_C_HN_12 => r_I_C_HN_12,
    o_I_C_HN_23 => r_I_C_HN_23,
    o_I_C_HN_31 => r_I_C_HN_31,
    o_U_ZK => r_U_ZK,
    o_I_WR_UN_alpha => r_I_WR_UN_alpha,
    o_I_WR_UN_beta  => r_I_WR_UN_beta,
    o_I_C_UN_alpha => r_I_C_UN_alpha,
    o_I_C_UN_beta  => r_I_C_UN_beta, 
--    o_I_UN_1 => r_I_UN_1,
--    o_I_UN_2 => r_I_UN_2,
--    o_I_UN_3 => r_I_UN_3,
    o_I_UN_alpha => r_I_UN_alpha,
    o_I_UN_beta  => r_I_UN_beta,
    o_U_UN_alpha => r_U_UN_alpha,
    o_U_UN_beta  => r_U_UN_beta,
    o_I_C_UN_12 => r_I_C_UN_12,
    o_I_C_UN_23 => r_I_C_UN_23,
    o_I_C_UN_31 => r_I_C_UN_31,
    o_U_HN_1 => U_HN_1,
    o_U_HN_2 => U_HN_2,
    o_U_HN_3 => U_HN_3,
    o_U_UN_1 => U_UN_1,
    o_U_UN_2 => U_UN_2,
    o_U_UN_3 => U_UN_3,
    o_Fertig => r_Signaltrafo_Fertig
);

Stoerfilterung_Eingaenge : Medianfilter_Eingaenge
Generic map(
    anzahl_zaehlende_Bits => 5 --Ungerade Zahl benoetigt
)
Port map(
    i_clk   => clk,
    i_Start => i_ADC_Status.SamplingFertig,
    i_Reset => '0',
    i_dig_FPGA => r_in_dig_FPGA,
    i_ext_failure => r_in_ext_failure,
    o_dig_FPGA_gef => r_in_dig_FPGA_no_noice,
    o_ext_failure_gef => r_in_ext_failure_no_noice,
    o_Fertig => r_Stoerfilterung_Fertig
);

freig_UN_no_noice <= r_in_dig_FPGA_no_noice(0);
freig_HN_no_noice <= r_in_dig_FPGA_no_noice(1);
quit_no_noice <= r_in_dig_FPGA_no_noice(2);
reset_PLL_no_noice <= r_in_dig_FPGA_no_noice(3);
zuschalten_HN_no_noice <= r_in_dig_FPGA_no_noice(4);

Fertig_Sammeln_Eingangssignale : SR_latch_sum_2
Port map(
    i_clk   => i_Clk,
    i_S1    => r_Stoerfilterung_Fertig,
    i_S2    => r_Signaltrafo_Fertig,
    o_Q     => r_Fertig_Sammeln_Eingangssig
);

Failure_Det : Failure_Detection_variabel_AFE
Port map ( 
    i_clk => clk,
    i_Reset => '0',
    i_Start => r_Fertig_Sammeln_Eingangssig,
    --i_quit => quit,
    --HN Side elements
    i_I_HN_1 => I_HN_1,
    i_I_HN_2 => I_HN_2,
    i_I_HN_3 => I_HN_3,
    i_I_C_HN_12 => r_I_C_HN_12,
    i_I_C_HN_23 => r_I_C_HN_23,
    i_I_C_HN_31 => r_I_C_HN_31,
    i_U_HN_1 => U_HN_1,
    i_U_HN_2 => U_HN_2,
    i_U_HN_3 => U_HN_3,
    --DC Link
    i_U_ZK => U_ZK,
    --UN Side elements
    i_I_UN_1 => I_UN_1,
    i_I_UN_2 => I_UN_2,
    i_I_UN_3 => I_UN_3,
    i_I_C_UN_12 => r_I_C_UN_12,
    i_I_C_UN_23 => r_I_C_UN_23,
    i_I_C_UN_31 => r_I_C_UN_31,
    i_U_UN_1 => U_UN_1,
    i_U_UN_2 => U_UN_2,
    i_U_UN_3 => U_UN_3,
    --Failure from Power Converter
    i_FE_LWL => r_in_ext_failure_no_noice(0),
    --Grenzwerte
    i_I_UN_max   => r_I_UN_max_vio,  
    i_U_UN_max   => r_U_UN_max_vio,  
    i_U_UN_min   => r_U_UN_min_vio,
    i_I_C_UN_max => r_I_C_UN_max_vio,
    i_U_ZK_min   => r_U_ZK_min_vio,
    i_U_ZK_max   => r_U_ZK_max_vio,
    i_I_HN_max   => r_I_HN_max_vio,
    i_U_HN_min   => r_U_HN_min_vio,
    i_U_HN_max   => r_U_HN_max_vio,
    i_I_C_HN_max => r_I_C_HN_max_vio,
    --Output sind die Fehlerbits
    o_failure => failure_detec,
    o_Fertig => r_Failure_Det_Fertig
    --o_failure_sum => failure_sum
);

VIO_Eingabe_FD : VIO_interface_Set_Limit_Values_FD
Port map ( 
        i_Clk => clk,
        --Aktive Daempfung
        o_I_UN_max   => r_I_UN_max_vio,  
        o_U_UN_max   => r_U_UN_max_vio,  
        o_U_UN_min   => r_U_UN_min_vio,
        o_I_C_UN_max => r_I_C_UN_max_vio,
        o_U_ZK_min   => r_U_ZK_min_vio,
        o_U_ZK_max   => r_U_ZK_max_vio,
        o_I_HN_max   => r_I_HN_max_vio,
        o_U_HN_min   => r_U_HN_min_vio,
        o_U_HN_max   => r_U_HN_max_vio,
        o_I_C_HN_max => r_I_C_HN_max_vio,
		o_U_ZK_min_Zusch => r_U_ZK_min_Zusch_vio
);

Fertig_vor_Failure_Storage : SR_latch_sum_2
  Port map ( 
  i_clk   => i_Clk,
  i_S1    => r_Failure_Det_Fertig,
  i_S2    => r_Fertig_Watchdog,
  o_Q     => r_Fertig_vor_Failure_Storage
  );
  
  Fertig_pll_failure_storage : SR_latch_sum_2
  Port map ( 
  i_clk   => i_Clk,
  i_S1    => r_Fertig_vor_Failure_Storage,
  i_S2    => r_fertig_pll_ges,
  o_Q     => r_fertig_pll_failure_storage
  );
  
  
failure_Sammlung(10 downto 0) <= failure_detec;
failure_Sammlung(11) <= r_failure_Watchdog;
failure_Sammlung(12) <= r_PLL_HN_not_locked_ges;
failure_Sammlung(13) <= r_PLL_UN_not_locked_ges;
  
  


Failure_Stor : Failure_Storage_AFE
Port map ( 
i_clk   => clk,
i_Reset => '0',
i_Start => r_fertig_pll_failure_storage,
i_quit  => quit,
i_failure => failure_Sammlung,--failure_detec,
o_failure => failure,
o_failure_sum => failure_sum,
o_Fertig => r_Failure_Storage_Fertig
);

Zustandsautomat : Zustandsautomat_Structure_HN_U_ZK
Port map (
    i_clk  => clk,
    i_clk_5MHz_debug => i_Clk_5MHz,
    -- Fehlereingaben
    i_failure_sum => failure_sum,
    i_no_failure_uC => no_failure_uC,
    -- Freigaben OPAL
    i_freig_OPAL_Zusch_HN => zuschalten_HN_no_noice,
    i_freig_OPAL_UN => freig_UN_no_noice,
    i_freig_OPAL_HN => freig_HN_no_noice,
    i_quit_OPAL => quit_no_noice,
    i_reset_PLL_OPAL => reset_PLL_no_noice,
    -- ZK Spannung
    i_U_ZK => U_ZK,
    -- Grenzwerte
    i_U_ZK_min_Zusch => r_U_ZK_min_Zusch_vio,
	-- Startsignal
	i_Start => r_Failure_Storage_Fertig,
    
    --Ausgaben
    o_state => state,
    o_freig_FPGA => freig_FPGA,
    o_freig_Reg_UN => freig_Reg_UN,
    o_freig_Reg_HN => freig_Reg_HN,
    o_quit => quit,
    o_reset_PLL => reset_PLL
);


--clock_divide_1 : clock_divider
--Generic map
--(
--    divider_half => 5
--)
--Port map
--(
--    i_clk_High => clk_100kHz,  -- 100kHz
--    o_clk_Low => clk_10kHz   -- 10kHz
--);

clock_divide_2 : clock_divider
Generic map
(
    divider_half => 25
)
Port map
(
    i_clk_High => clk_5MHz,  -- 5MHz
    o_clk_Low => clk_100kHz   -- 10kHz
);

clock_divide_3 : clock_divider
Generic map
(
    divider_half => 500
)
Port map
(
    i_clk_High => clk_100kHz,  -- 100kHz
    o_clk_Low => clk_100Hz   -- 10kHz
);

Bussystem : DigOut_BUS_2StBit
generic map
(
    L_BusBits => 10,
    L_dataAnz => 32 --(2^L_steuerBits)*(L_BusBits-L_steuerBits)=(2^1)*(8-1)=14
    
    --L_BusBits => 20,
    --L_dataAnz => 38 --(2^L_steuerBits)*(L_BusBits-L_steuerBits)=(2^1)*(20-1)=38
)
port map
(
    i_clk => clk_100Hz,--clk_10kHz,
    i_data_in => data_in,
    o_steuerBits => steuerBits,
    o_dataBits => dataBits
);

Controller : Gesamtregler_HN_U_ZK_UN_MGR
Port map ( 
        --Clocks
        i_clk_5MHz  => clk_5MHz,
        i_clk_100MHz => clk,
        --Startsignal
        i_Start => r_Signaltrafo_Fertig,
        i_Regelungszyklus_Trigger => r_Regelungszyklus_Trigger,
        --Control Signals for the Controllers
        i_freig_Reg_HN => freig_Reg_HN,
        i_freig_Reg_UN => freig_Reg_UN,
        i_reset_Reg_HN => reset_Reg_Gen,
        i_reset_Reg_UN => reset_Reg_Netz,
        i_reset_PLL_HN => reset_PLL,
        i_reset_PLL_UN => reset_PLL,
        i_umschaltung_DFT => r_in_dig_FPGA(6), 
        --Measured Signals
        i_I_WR_UN_1 => I_UN_1,
        i_I_WR_UN_2 => I_UN_2,
        i_I_WR_UN_3 => I_UN_3,
        i_I_HN_alpha => r_I_HN_alpha,
        i_I_HN_beta  => r_I_HN_beta,
        i_U_HN_alpha => r_U_HN_alpha,
        i_U_HN_beta  => r_U_HN_beta,
        i_I_C_HN_1 => I_C_HN_1,
        i_I_C_HN_2 => I_C_HN_2,
        i_I_C_HN_3 => I_C_HN_3,
        i_U_ZK => U_ZK,
        i_I_UN_alpha => r_I_UN_alpha,
        i_I_UN_beta  => r_I_UN_beta,
        i_U_UN_alpha => r_U_UN_alpha,
        i_U_UN_beta  => r_U_UN_beta,
        i_I_C_UN_1 => I_C_UN_1,
        i_I_C_UN_2 => I_C_UN_2,
        i_I_C_UN_3 => I_C_UN_3,
        i_U_HN_1 => U_HN_1,
        i_U_UN_1 => U_UN_1,
        i_theta_HN => r_theta_HN_ges, 
        i_theta_UN => r_theta_UN_ges,
        --Set Values
        --i_I_d_Soll_HN => I_d_Soll_HN,
        --i_I_q_Soll_HN => I_q_Soll_HN,
        i_i_P_UN => r_i_P_dig, --geandert LS 22102025
        --i_U_ZK_Soll_UN => r_sollwert_sync,
        --i_I_q_Soll_UN => I_q_Soll_UN,
        --i_U_Soll_UN_1 => r_U_Soll_UN_1,
        --i_U_Soll_UN_2 => r_U_Soll_UN_2,
        --i_U_Soll_UN_3 => r_U_Soll_UN_3,
        
        -- Ba Schierholz 
		i_U_PLL_UN_alpha  => r_U_PLL_UN_alpha, 
        i_jU_PLL_UN_beta => r_jU_PLL_UN_beta,
        i_U_WR_alpha_ref => r_U_WR_alpha_ref, 
        i_U_WR_beta_ref => r_U_WR_beta_ref, 
        i_I_WR_UN_alpha => r_I_WR_UN_alpha,
        i_I_WR_UN_beta => r_I_WR_UN_beta,
        
        --Switching Signals IGBT
        o_HN_aH => r_SHa_Gr,
        o_HN_aL => r_SLa_Gr,
        o_HN_bH => r_SHb_Gr,
        o_HN_bL => r_SLb_Gr,
        o_HN_cH => r_SHc_Gr,
        o_HN_cL => r_SLc_Gr,
        o_UN_aH =>  r_SHa_Gen,
        o_UN_aL =>  r_SLa_Gen,
        o_UN_bH =>  r_SHb_Gen,
        o_UN_bL =>  r_SLb_Gen,
        o_UN_cH =>  r_SHc_Gen,
        o_UN_cL =>  r_SLc_Gen,
        
        o_freigabe_Discon => r_freig_Discon_Controller,
        o_PLL_HN_not_locked => r_PLL_HN_not_locked,
        o_PLL_UN_not_locked => r_PLL_UN_not_locked,
        o_theta_HN => r_theta_HN,
        o_theta_UN => r_theta_UN
);

-- ################################ WIEDER EINKOMMENTIEREN !!! ###########################

Debug_Messignale : Debug_Messsign_main
Port map (
        i_clk             => clk_5MHz, 
		i_I_C_HN_1        => I_C_HN_1,
		i_I_C_HN_2        => I_C_HN_2,
		i_I_C_HN_3        => I_C_HN_3,
		i_I_WR_HN_1       => I_HN_1,
		i_I_WR_HN_2       => I_HN_2,
		i_I_WR_HN_3       => I_HN_3,
        i_U_HN_1          => U_HN_1,
        i_U_HN_2          => U_HN_2,
		i_U_HN_3          => U_HN_3,
		i_I_C_UN_1        => I_C_UN_1,
		i_I_C_UN_2        => I_C_UN_2,
		i_I_C_UN_3        => I_C_UN_3,
		i_I_WR_UN_1       => I_UN_1,
		i_I_WR_UN_2       => I_UN_2,
		i_I_WR_UN_3       => I_UN_3,
        i_U_UN_1          => U_UN_1,
        i_U_UN_2          => U_UN_2,
		i_U_UN_3          => U_UN_3,
		i_U_ZK            => U_ZK,
		i_theta_HN        => r_theta_HN_ges,
        i_i_d_Soll_HN => I_d_Soll_HN,
		i_i_q_Soll_HN => I_q_Soll_HN,
		i_i_d_Soll_UN => r_sollwert_sync, --I_d_Soll_UN
		i_i_q_Soll_UN => I_q_Soll_UN,
        i_dig_FPGA        => r_in_dig_FPGA,
        i_ext_failure     => r_in_ext_failure,
        --i_state_controller => r_state_controller
        i_failure_sum => failure_sum,
        i_failure => failure,
        i_state => state,
        i_freig_Zustandsaut_HN => freig_Reg_HN,
        i_freig_Zustandsaut_UN => freig_Reg_UN,
        i_freig_Zustandsaut_FPGA => freig_FPGA,
        i_freig_Contr_FPGA => r_freig_Discon_Controller,
        i_freig_Discon => r_out_FPGA_freig,
        i_trigger_sprung => r_trigger_sprung,
        i_pll_null => r_PLL_is_null,
        i_Bus => i_Bus,
        i_HN_max => r_i_P_dig,
		
		-- Ba Schierholz #####################
		i_theta_UN 			=> r_theta_UN_ges,
		i_U_PLL_UN_alpha_Db	=> r_U_PLL_UN_alpha, 
		i_jU_PLL_UN_beta_Db	=> r_jU_PLL_UN_beta 
		--i_U_PSE_UN			=> r_U_PSE_UN, 
        --i_U_PLL_ver_alpha  	=> r_U_PLL_ver_alpha, 
        --i_U_PLL_ver_beta   	=> r_U_PLL_ver_beta 
		
    );
    
AND_Logic_Freigabe : AND_Gatter
Port map (
	i_clk => clk,
	i_bit_1 => freig_FPGA,
	i_bit_2 => r_freig_Discon_Controller,
	o_ergebnis => r_out_FPGA_freig
);




                       			
--# combinational assignments
-- Port -> Signal
    --Clock
clk <= i_clk;
clk_5MHz <= i_clk_5MHz;
    --Inputs digtal
r_in_dig_FPGA <=  i_dig_FPGA;
--r_state_controller <= r_in_dig_FPGA(6 downto 5);
r_in_Bus <= i_Bus;
r_in_ext_failure <= i_ext_failure;
r_in_Bus_V2_8 <= i_Bus_V2(1);
r_in_Bus_V2_9 <= i_Bus_V2(2);

-- Signal -> Port
    --Outputs (digital)
o_LWL <= r_out_LWL;
o_dig_FPGA  <= r_out_dig_FPGA;
o_Bus_V2 <= r_out_Bus_V2;
o_FPGA_Freigabe <= r_out_FPGA_freig;
o_FPGA_quit <= r_FPGA_quit;

--Signal routing
    --state to uC
r_out_Bus_V2(2 downto 0) <= state;
    -- Watchdog
r_out_Bus_V2(3) <= r_Watchdogbit_FPGA;


    --Switching signals Grid
r_out_LWL(6) <= r_SLa_Gr;
r_out_LWL(7) <= r_SLb_Gr;
r_out_LWL(8) <= r_SLc_Gr;
r_out_LWL(9) <= r_SHa_Gr;
r_out_LWL(10) <= r_SHb_Gr;
r_out_LWL(11) <= r_SHc_Gr;
--r_out_LWL(0) <= r_SLa_Gr;
--r_out_LWL(1) <= r_SLb_Gr;
--r_out_LWL(2) <= r_SLc_Gr;
--r_out_LWL(3) <= r_SHa_Gr;
--r_out_LWL(4) <= r_SHb_Gr;
--r_out_LWL(5) <= r_SHc_Gr;
    --Switching signals Generator
r_out_LWL(0) <= r_SLa_Gen;
r_out_LWL(1) <= r_SLb_Gen;
r_out_LWL(2) <= r_SLc_Gen;
r_out_LWL(3) <= r_SHa_Gen;
r_out_LWL(4) <= r_SHb_Gen;
r_out_LWL(5) <= r_SHc_Gen;
--r_out_LWL(6) <= r_SLa_Gen;
--r_out_LWL(7) <= r_SLb_Gen;
--r_out_LWL(8) <= r_SLc_Gen;
--r_out_LWL(9) <= r_SHa_Gen;
--r_out_LWL(10) <= r_SHb_Gen;
--r_out_LWL(11) <= r_SHc_Gen;
    --Bus digital signals to OPAL
data_in(2 downto 0) <= state;
--data_in(12 downto 3) <= failure; --failure PMSM
--data_in(31 downto 13) <= "1111000000001111101";  --Testsignale PMSM
data_in(5 downto 3) <= failure(2 downto 0);
data_in(13 downto 8) <= failure(8 downto 3);
data_in(20 downto 16) <= failure(13 downto 9);
data_in(21) <= '0';  --Testsignale
data_in(29 downto 24) <= "110011";  --Testsignale
    --Reglerfreigabe_uC
--r_out_FPGA_freig <= freig_FPGA and r_freig_Discon_Controller;
--Digital out to OPAL
r_out_dig_FPGA(1 downto 0) <= steuerBits;
r_out_dig_FPGA(9 downto 2) <= dataBits;
--Meldung von OPAL: UN freigegeben
--Meldung von uC: Schütz K3 geschaltet
r_Watchdogbit_Zielhardware <= r_in_Bus_V2_8;
--Failure detection uC
no_failure_uC <= r_in_Bus_V2_9;
--signals with Bus
r_temp_1 <= to_integer(unsigned(r_in_Bus(6 downto 0)));   
--r_temp_2 <= to_integer(unsigned(r_in_Bus(19 downto 10)));  

--ADC
o_Reset <= '0';
o_ADC_Sample <= r_ADC_Sample_Trigger;

--ADC Values
r_IL_1 <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_3);
r_IL_2 <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_4);
r_IL_3 <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_5);
r_IL_4 <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_6);
r_IL_5 <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_7);
r_IL_6 <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_8);
r_UL_1 <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_4);
r_UL_2 <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_5);
r_UL_3 <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_6);
r_UL_4 <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_1);
r_UL_5 <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_2);
r_UL_6 <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_3);
r_ana_3 <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_7);
r_ana_4 <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_8);
r_N_U <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_1);
r_M_U <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_2);

--# processes
----ADC Einlesen so schnell wie möglich takten
--sample : process(clk)
--begin
--    if rising_edge(clk) then
--        o_ADC_Sample <= not i_ADC_Status.SamplingFertig;
--    end if;
--end process;

end architecture STRUCTURE;
