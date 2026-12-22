---------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: TODO
-- Design Name: 
-- Module Name: GS_ZK_main
-- Project Name: Netzemultor - Zwischenkreissspannungsregler 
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


entity GS_ZK_main is
Port (
    -- Clock:
    i_clk_100MHz        : in std_logic; 
    --i_clk_10MHz         : in std_logic;    
    i_Debug_5MHz          : in std_logic;  
    --i_clk_cd2           : in std_logic;  
    
    -- Reset:
	o_global_reset      : out STD_LOGIC;
    
    -- ADC:
    o_ADC_Sample        : out STD_LOGIC;
	i_ADC_Messwerte		: in t_ADC_Messwerte;
    i_ADC_Status        : in t_ADC_Status;
	
	-- Inputs:
    i_Bus_V2            : in STD_LOGIC_VECTOR(2 downto 0); -- 3 Bit von uC (X1) zum FPGA (SV2) => 10. bit => Index 9
    i_dig_FPGA_OPAL     : in STD_LOGIC_VECTOR(9 downto 0); -- digitale Einhänge über OPAL. 10 bit vorhanden, aber nur 0...5 angeschlossen (s. Anschlussbelegung MPN)
    i_ext_fault         : in STD_LOGIC_VECTOR(5 downto 0); -- weitere Fehlersignale an MPN anschließbar und hier einlesbar (s. FPGA SV6)
    i_Bus_X6_SV1        : in STD_LOGIC_VECTOR(19 downto 0); -- 20 bits von uC (X6) in FPGA (SV1) einlesen

    -- Outputs:
    o_FPGA_HW_quit      : out STD_LOGIC; -- "clear_faults_uC" ==> geht auf HW-Fehlerlogik für Impulssperre!
    o_FPGA_HW_Freigabe  : out STD_LOGIC; -- "Freigabe_uC" ==> geht auf HW-Logik für Impulssperre!
    o_dig_FPGA_OPAL     : out STD_LOGIC_VECTOR(9 downto 0); -- digitale Ausgänge zu OPAL. 10 bit vorhanden, aber nur 0...7 angeschlossen (s. Anschlussbelegung MPN)
    o_Bus_V2            : out STD_LOGIC_VECTOR(6 downto 0); -- Bussystem mit 9 bits von FPGA (SV2) zu uC (X1)
    o_LWL               : out STD_LOGIC_VECTOR(11 downto 0)	-- Gate-Signale
    );
end GS_ZK_main;


architecture STRUCTURE of GS_ZK_main is


-- ################################################################################################################
-- component declaration

component CtrlSys_U_ZK_Limiter is
    Port ( 
        i_clk : in std_logic;
        i_Clk_5MHz_Debug      : in std_logic; 
        i_Start : in std_logic;
        i_freigabe_PWM : in std_logic;       --Steuersignale fuer die Regler
        
        i_I_Netz_alpha, i_I_Netz_beta  : in sfixed (10 downto -13);
        i_U_Netz_alpha, i_U_Netz_beta  : in sfixed (10 downto -13);
        i_I_C_1, i_I_C_2, i_I_C_3 : in sfixed (10 downto -13); -- Currents Grid (A)
        i_U_ZK : in sfixed (10 downto -13);
        i_I_q_Soll : in sfixed (10 downto -13); -- Gemessene Sollwerte in (V)
        --i_I_d_Limit : in sfixed (10 downto -13); -- Vorgabe Strombegrenzung Stromregler (A)
        i_theta_HN : in sfixed (2 downto -21);
        o_mSa_1, o_mSa_2, o_mSb_1, o_mSb_2, o_mSc_1, o_mSc_2                    : out STD_LOGIC;

        o_freigabe_Discon : out std_logic
        --o_PLL_not_locked : out std_logic
        );
end component;
attribute DONT_TOUCH : string;
--attribute DONT_TOUCH of d_clk   : label is "TRUE";

component trigger_generator is
Port (
    i_clk_100MHz                : in STD_LOGIC; -- 100 MHz
    o_ADC_Sample_Trigger        : out STD_LOGIC;
    o_Regelungszyklus_Trigger   : out STD_LOGIC
     );
end component;


component convert_ADC_to_absolute is
  Port ( 
    i_clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC; -- Start-Impuls (!), kein enable (welches dauerhaft high sein müsste)
    -- Eingänge: Messwerte aus ADC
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
    -- Ausgänge: Absolutwerte
    o_I_RN_1  : out sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters
    o_I_RN_2  : out sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters
    o_I_RN_3  : out sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters
    o_I_C_1   : out sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter
    o_I_C_2   : out sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter
    o_I_C_3   : out sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter
    o_I_x_x   : out sfixed (10 downto -13); -- unbelegt
    o_U_UN_12 : out sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    o_U_UN_23 : out sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    o_U_UN_31 : out sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    o_U_ZK_1  : out sfixed (10 downto -13); -- Spannung am ZK-Kondensator 1 = TOP (???)
    o_U_ZK_2  : out sfixed (10 downto -13); -- Spannung am ZK-Kondensator 2 = BOT (???). Gibt es beim 2L nicht mehr
    o_U_S_12  : out sfixed (10 downto -13); -- verkettete Spannung Stator Leiter 1-2
    -- o_ana3_umg: out sfixed (10 downto -13); -- ana3 nach Umrechung
--    o_ana4_umg: out sfixed (10 downto -13); -- ana4 nach Umrechung
    o_iq_soll_OPAL : out sfixed (10 downto -13); -- Soll-Blindstrom über OPAL RTS3
    o_U_M     : out sfixed (10 downto -13); -- Sollwert Tür
    o_U_N     : out sfixed (10 downto -13); -- Sollwert Tür
    o_U_x_x   : out sfixed (10 downto -13); -- unbelegt    
    o_Fertig  : out STD_LOGIC
  );
end component;

component debug_SignalKonditionierung is
port ( -- Signale 1:1 zu den Ausgängen der Signalkonditionierung
    i_clk     : in std_logic;
    i_I_RN_1    : in sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters             
    i_I_RN_2    : in sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters             
    i_I_RN_3    : in sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters             
    i_I_C_1     : in sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter - Strang!
    i_I_C_2     : in sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter                
    i_I_C_3     : in sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter                
    i_I_x_x     : in sfixed (10 downto -13); -- unbelegt                                      
    i_U_UN_12   : in sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    i_U_UN_23   : in sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    i_U_UN_31   : in sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    i_U_ZK_1    : in sfixed (10 downto -13); -- Spannung am ZK-Kondensator 1 = TOP (???)      
    i_U_ZK_2    : in sfixed (10 downto -13); -- Spannung am ZK-Kondensator 2 = BOT (???)      
    i_U_S_12    : in sfixed (10 downto -13); -- verkettete Spannung Stator Leiter 1-2         
    i_ana3_umg  : in sfixed (10 downto -13); -- ana3 nach Umrechung                           
    i_ana4_umg  : in sfixed (10 downto -13); -- ana4 nach Umrechung                           
    i_U_M       : in sfixed (10 downto -13); -- später Drehmoment                                  
    i_U_N       : in sfixed (10 downto -13); -- später Drehzahl                                    
    i_U_x_x     : in sfixed (10 downto -13)  -- unbelegt                                     
    );
end component;

component Signaltransformationen is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    -- INPUT sf
    i_I_RN_1     : in sfixed (10 downto -13); -- Wechselrichterstrom (GSC, Grid Side Converter)
    i_I_RN_2     : in sfixed (10 downto -13);
    i_I_RN_3     : in sfixed (10 downto -13);
    i_I_C_1      : in sfixed (10 downto -13); -- (Filter-) Kondensatorstroeme. Ströme im Strang!
    i_I_C_2      : in sfixed (10 downto -13);
    i_I_C_3      : in sfixed (10 downto -13);
    i_U_UN_12    : in sfixed (10 downto -13); -- verkettete Spannungen
    i_U_UN_23    : in sfixed (10 downto -13);
    i_U_UN_31    : in sfixed (10 downto -13);
--    i_U_ZK_1     : in sfixed (10 downto -13); -- ZK Spannungen
--    i_U_ZK_2     : in sfixed (10 downto -13);
    -- OUTPUT sf     
    o_I_WR_alpha : out sfixed (10 downto -13); -- stationäre alpha-beta Koordinatensystem
    o_I_WR_beta  : out sfixed (10 downto -13);
    o_I_C_alpha  : out sfixed (10 downto -13);
    o_I_C_beta   : out sfixed (10 downto -13);
    o_U_UN_alpha : out sfixed (10 downto -13);
    o_U_UN_beta  : out sfixed (10 downto -13);
    o_U_UN_1     : out sfixed (10 downto -13); -- abc Koordinatensystem, Umrechnung in Stranggrößen
    o_U_UN_2     : out sfixed (10 downto -13);
    o_U_UN_3     : out sfixed (10 downto -13);
--    o_U_ZK_ges   : out sfixed (10 downto -13); -- gesamte Zwischenkreisspannung
    o_I_C_12     : out sfixed (10 downto -13); -- Strom durch je einen Kondensator für Stromüberwachung
    o_I_C_23     : out sfixed (10 downto -13);
    o_I_C_31     : out sfixed (10 downto -13);
    o_I_N_1      : out sfixed (10 downto -13); -- Netzstrom hinter dem LCL-Filter (ohne Statorstrom!)
    o_I_N_2      : out sfixed (10 downto -13);
    o_I_N_3      : out sfixed (10 downto -13);
    o_I_N_alpha  : out sfixed (10 downto -13);
    o_I_N_beta   : out sfixed (10 downto -13)
  );
end component;

COMPONENT debug_Signaltransformationen is
Port (-- Signale 1:1 zu den Ausgängen der Signaltransformationen
    i_clk        : in std_logic;
    i_I_WR_alpha : in sfixed (10 downto -13);
    i_I_WR_beta  : in sfixed (10 downto -13);
    i_I_C_alpha  : in sfixed (10 downto -13);
    i_I_C_beta   : in sfixed (10 downto -13);
    i_U_UN_alpha : in sfixed (10 downto -13);
    i_U_UN_beta  : in sfixed (10 downto -13);
    i_U_UN_1     : in sfixed (10 downto -13);
    i_U_UN_2     : in sfixed (10 downto -13);
    i_U_UN_3     : in sfixed (10 downto -13);
--    i_U_ZK_ges   : in sfixed (10 downto -13);
    i_I_C_12     : in sfixed (10 downto -13);
    i_I_C_23     : in sfixed (10 downto -13);
    i_I_C_31     : in sfixed (10 downto -13);
    i_I_N_1      : in sfixed (10 downto -13);
    i_I_N_2      : in sfixed (10 downto -13);
    i_I_N_3      : in sfixed (10 downto -13);
    i_I_N_alpha  : in sfixed (10 downto -13);
    i_I_N_beta   : in sfixed (10 downto -13)
     );
end COMPONENT;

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

--attribute DONT_TOUCH of ZA   : label is "TRUE";
component Zustandsautomat is
Port (
    i_clk                   : in STD_LOGIC;
    i_collective_fault      : in STD_LOGIC; -- Sammelfehler
    i_no_fault_uC           : in STD_LOGIC; -- "kein Fehler" von uC
    i_Freigabe_ZA_OPAL      : in STD_LOGIC; -- Freigabesignal von RTS3
    i_quit_ZA_OPAL          : in STD_LOGIC; -- Quittierungs-Anforderung von Fehlern durch RTS3
    i_reset_PLL_OPAL        : in STD_LOGIC; -- Anforderung, PLL zurückzusetzen durch RTS3. Nur in bestimmten Zuständen möglich
    i_U_ZK_ges              : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_U_ZK_min_zuschalten   : in sfixed (10 downto -13); -- Spannungen in (V)
    i_U_ZK_ruecksetzen      : in sfixed (10 downto -13); -- Spannungen in (V)
    o_reset_PLL_FPGA        : out STD_LOGIC; -- Anforderung, PLL zurückzusetzen durch RTS3. Nur in bestimmten Zuständen möglich
    o_quit_FD_FPGA          : out STD_LOGIC; -- zum Quittieren von Fehlern in der Failure Detection
    o_Reglerfreigabe_FPGA     : out STD_LOGIC; -- Pulsfreigabe seitens FPGA => Impulssperre
    o_ZK_vorgeladen         : out STD_LOGIC; -- Information, ob ZK vorgeladen ist. Geht zum uC zur Steuerung der Leuchte
    o_Zustand_FPGA          : out STD_LOGIC_VECTOR(2 downto 0)
    );
end component;

component Zustandsautomat_Structure_DFIG_2L is
Port (
	-- 
	i_clk					: in STD_LOGIC; 
	i_Start                 : in STD_LOGIC; 
	-- Fehlereingabe 
	i_Failure_sum 			: in STD_LOGIC; 
	i_no_failure_uC			: in STD_LOGIC; 
	-- Freigaben Opal	
	i_Freig_Opal			: in STD_LOGIC; 
	i_quit_Opal				: in STD_LOGIC; 
	i_Reset_PLL_Opal		: in STD_LOGIC; 
	-- Messsignale 
	i_U_ZK_ges				: in sfixed (10 downto -13);
	i_U_ZK_min_zuschalten	: in sfixed (10 downto -13);	
	-- Ausgaben 
	o_state 				: out std_logic_vector (2 downto 0); 
	o_Freig_FPGA			: out STD_LOGIC; 
	o_Quit 					: out STD_LOGIC;
	o_ZK_Vorgeladen         : out STD_LOGIC;  
	o_Reset_PLL				: out STD_LOGIC 
);
end component;

component Debug_ZA_and_Triggersignals is
Port (
    clk : in std_logic;
    failure : in std_logic_vector (8 downto 0); 
    failure_sum : in std_logic;
    fertig_Signaltrafo : in std_logic;  
    fertig_PLL : in std_logic;  
    state : in std_logic_vector(2 downto 0); 
    Freig_FPGA : in std_logic; 
    quit_FPGA : in std_logic; 
    reset_PLL : in std_logic; 
    digital_IN_gef : in std_logic_vector (9 downto 0); 
    ext_Failure_IN_gef : in std_logic_vector (5 downto 0)
); 
end component;

component Pulsfreigabe is
Port ( 
    i_clk_100MHz               : in STD_LOGIC; -- 100 MHz clock
	i_Regelungszyklus_Trigger  : in STD_LOGIC;
	i_Reglerfreigabe           : in STD_LOGIC;
	o_Pulsfreigabe             : out STD_LOGIC
	);
end component;

component VIO_interface_Set_Limit_Values_FD_DFIG_N is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        --Aktive Daempfung
        o_I_RN_max : out sfixed (10 downto -13); -- Amplitudenwert
		o_I_C_max  :  out sfixed (10 downto -13); -- 0x00A = 10A
		o_U_UN_max : out sfixed (10 downto -13); -- 0x172 = 370V (vorher: 350, werden aber bei viel Blindstrom überschritten)
		o_U_ZK_min : out sfixed (10 downto -13);  -- DC-Wert : 0x21C = 540V
        o_U_ZK_max            : out sfixed (10 downto -13);  -- DC-Wert : 0x2EE = 750V 
		o_U_S_max             :  out sfixed (10 downto -13); -- 0x172 = 370V (vorher: 350, werden aber bei viel Blindstrom überschritten)
		o_U_ZK_min_zuschalten : out sfixed (10 downto -13) -- 0x1E5 = 485V
    );
end component;
-- Komponenten für Fehlerdetektion und Ringspeicher 
component Fault_Detection is
Port ( 
    i_clk               : in std_logic;
    i_start             : in std_logic;
    i_reset             : in std_logic;
    i_quit              : in std_logic; -- Fehler quittieren. Fehlersignal geht erst auf 0, wenn keine Fehler mehr anliegen UND i_quit='1' ist
    i_Zustand_FPGA      : in STD_LOGIC_VECTOR(2 downto 0); -- Zustand des Zustandsautomaten einlesen
    i_I_RN_max          : in sfixed (10 downto -13);
    i_I_C_max           : in sfixed (10 downto -13);
    i_U_N_max           : in sfixed (10 downto -13);
    i_U_ZK_min          : in sfixed (10 downto -13);
    i_U_ZK_max          : in sfixed (10 downto -13);
    i_U_S_max           : in sfixed (10 downto -13);
    i_I_RN_1            : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_RN_2            : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_RN_3            : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_C_1             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_C_2             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_C_3             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_U_N_1             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_U_N_2             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_U_N_3             : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_U_ZK_1            : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_U_ZK_2            : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_U_S_12            : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_PLL_not_locked    : in std_logic;    
    o_fault             : out std_logic_vector (9 downto 0);  -- nicht binär kodiert, da mehrere Fehler gleichzeitig auftreten können
    o_collective_fault  : out std_logic
);
end component;

component Failure_Detection_variabel_DFIG_N_2L is
Port ( 
i_clk   : in std_logic;
i_Reset                         : in  STD_LOGIC;
i_Start                         : in  STD_LOGIC;
i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
i_I_UN_1, i_I_UN_2, i_I_UN_3, i_I_C_UN_12, i_I_C_UN_23, i_I_C_UN_31 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
i_U_UN_1, i_U_UN_2, i_U_UN_3 : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
i_FE_LWL : in std_logic;
i_I_UN_max : in sfixed (10 downto -13); -- Amplitudenwert
i_U_UN_min : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_U_UN_max : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_I_C_UN_max : in sfixed (10 downto -13); -- Amplitudenwert
i_U_ZK_min : in sfixed (10 downto -13);  -- DC-Wert
i_U_ZK_max : in sfixed (10 downto -13);  -- DC-Wert
o_failure : out std_logic_vector (6 downto 0);
o_Fertig  : out STD_LOGIC
);
end component;

component Failure_Storage_DFIG_N_2L is
Port ( 
i_clk   : in std_logic;
i_Reset                         : in  STD_LOGIC;
i_Start                         : in  STD_LOGIC;
i_quit   : in std_logic;
i_failure : in std_logic_vector (8 downto 0);
o_failure : out std_logic_vector (8 downto 0);
o_failure_sum : out std_logic;
o_Fertig  : out STD_LOGIC
);
end component;


component debug_FaultDetection is
  Port (     
    i_clk               : in std_logic;             
    i_start             : in std_logic;             
    i_reset             : in std_logic;             
    i_quit              : in std_logic;
    i_Zustand_FPGA      : in STD_LOGIC_VECTOR(2 downto 0);
    i_I_RN_max          : in sfixed (10 downto -13);
    i_I_C_max           : in sfixed (10 downto -13);
    i_U_N_max           : in sfixed (10 downto -13);
    i_U_ZK_min          : in sfixed (10 downto -13);
    i_U_ZK_max          : in sfixed (10 downto -13);
    i_U_S_max           : in sfixed (10 downto -13);
    i_I_RN_1            : in sfixed (10 downto -13);
    i_I_RN_2            : in sfixed (10 downto -13);
    i_I_RN_3            : in sfixed (10 downto -13);
    i_I_C_1             : in sfixed (10 downto -13);
    i_I_C_2             : in sfixed (10 downto -13);
    i_I_C_3             : in sfixed (10 downto -13);
    i_U_N_1             : in sfixed (10 downto -13);
    i_U_N_2             : in sfixed (10 downto -13);
    i_U_N_3             : in sfixed (10 downto -13);
    i_U_ZK_1            : in sfixed (10 downto -13);
    i_U_ZK_2            : in sfixed (10 downto -13);
    i_U_S_12            : in sfixed (10 downto -13);
    i_PLL_not_locked    : in std_logic;
    i_fault             : in std_logic_vector (9 downto 0);
    i_collective_fault  : in std_logic;
    i_ext_fault_in      : in STD_LOGIC_VECTOR(5 downto 0)       
  );
end component;

component DigOut_BUS_2StBit is --Implementierung für ein Steuerbit (Mehrere Steuerbits durch weitere case-Anweisungen definierbar)
Generic (
    L_BusBits : integer; -- Breite des Busses in Bits
    L_dataAnz : integer -- Erzielte Anzahl Signalbit-Werte am Ausgang:    (2^L_steuerBits)*(L_BusBits-L_steuerBits) mit L_steuerBits = Anzahl Steuerbits (hier 2)
);
Port (
    i_clk  : in std_logic;
    i_data_in : in std_logic_vector (L_dataAnz - 1 downto 0);
    
    o_steuerBits : out std_logic_vector (1 downto 0); -- Zwei Steuerbit
    o_dataBits : out std_logic_vector (L_BusBits - 2 - 1 downto 0) -- Zwei Steuerbit fällt für die Daten weg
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

component main_Regelung is
 Port (
    i_clk_100MHz    : in STD_LOGIC; -- 100 MHz clock
    i_clk_5MHz      : in STD_LOGIC; -- 5 MHz clock
    i_clk_10kHz     : in STD_LOGIC; -- 10 kHz 
	i_clk_cd2       : in STD_LOGIC; -- clock domain 2
--    i_Reset_global  : in  STD_LOGIC; -- alles zurücksetzen
    i_Reset_PLL     : in STD_LOGIC; -- PLL zurücksetzen
    i_Regelungszyklus_Trigger         : in  STD_LOGIC; -- Start-Impuls (!), kein enable (welches dauerhaft high sein müsste)
    i_Fertig_Signalkonditionierung  : in STD_LOGIC; -- Impuls == HIGH wenn Umrechnung der Signale in absolute Werte abgeschlossen ist
    i_Reglerfreigabe  : in STD_LOGIC;
    i_ext_fault_in  : in STD_LOGIC_VECTOR (5 downto 0);
    i_I_RN_1        : in sfixed (10 downto -13);
    i_I_RN_2        : in sfixed (10 downto -13);
    i_I_RN_3        : in sfixed (10 downto -13);
    i_I_C_1         : in sfixed (10 downto -13);
    i_I_C_2         : in sfixed (10 downto -13);
    i_I_C_3         : in sfixed (10 downto -13);
--    i_I_x_x         : in sfixed (10 downto -13);
    i_U_N_1         : in sfixed (10 downto -13);
    i_U_N_2         : in sfixed (10 downto -13);
    i_U_N_3         : in sfixed (10 downto -13);
--    i_U_ZK_1        : in sfixed (10 downto -13);
--    i_U_ZK_2        : in sfixed (10 downto -13);
    i_U_ZK_ges      : in sfixed (10 downto -13);
    i_U_S_12        : in sfixed (10 downto -13);
    i_ana3_umg      : in sfixed (10 downto -13);
--    i_ana4_umg          => r_ana4_umg,
    i_iq_soll_OPAL  : in sfixed (10 downto -13);
    i_U_M           : in sfixed (10 downto -13);
    i_U_N           : in sfixed (10 downto -13);
--    i_U_x_x         : in sfixed (10 downto -13)
    i_I_WR_alpha    : in sfixed (10 downto -13);
    i_I_WR_beta     : in sfixed (10 downto -13);
    i_I_C_alpha     : in sfixed (10 downto -13);
    i_I_C_beta      : in sfixed (10 downto -13);
    i_I_N_alpha     : in sfixed (10 downto -13);
    i_I_N_beta      : in sfixed (10 downto -13);
    i_U_N_alpha     : in sfixed (10 downto -13);
    i_U_N_beta      : in sfixed (10 downto -13);
    o_LWL_S6        : out STD_LOGIC_VECTOR(5 downto 0);	-- Gate-Signale
    o_PLL_not_locked : out STD_LOGIC;
    o_Komparator    : out STD_LOGIC
    );
end component;

component PLL_UN_ges is
    Port ( 
        i_clk : in std_logic;
        i_Start : in std_logic;
		i_Reset : in std_logic;
		i_U_alpha_UN, i_U_beta_UN  : in sfixed (10 downto -13);
        i_U_UN_1 : in sfixed (10 downto -13);
		o_Fertig : out std_logic;
		o_theta_UN   : out sfixed (2 downto -21);
		o_PLL_not_locked_UN : out std_logic
        );
end component;

component debug_Watchdog is
    Port ( sig_1 : in STD_LOGIC;
           sig_2 : in STD_LOGIC;
           sig_3 : in STD_LOGIC;
           debug_CLK : in STD_LOGIC);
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
    
    --o_counter_test : out integer range 0 to counter_maximalwert
    );
end component;

component stretchPulse is
Port ( 
    i_clk_100MHz       : in STD_LOGIC; -- 100 MHz clock
    i_delay_counts     : in integer range 0 to 2047; -- Anzahl der Verzögerungen bezogen auf i_clk_100MHz
    i_signal           : in STD_LOGIC; -- Eingangssignal
    o_signal_streched  : out STD_LOGIC  -- Ausgangssignal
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

component SR_latch_sum_3 is
  Port ( 
  i_clk : in std_logic;
  i_in_1  : in std_logic;
  i_in_2  : in std_logic;
  i_in_3  : in std_logic;

  o_Q   : out std_logic
  );
end component;

-- ################################################################################################################
--# signals declaration



--signal r_global_reset                                                   : std_logic := '0';


-- clocks (clk wiz)
signal r_clk_100_MHz : std_logic := '0';
--signal r_clk_10_MHz  : std_logic := '0';
signal r_clk_5_MHz   : std_logic := '0';
--signal r_clk_cd2   : std_logic := '0';

      
                                                                                    
-- ADC related
signal r_ADC_fertig, r_ARC_AuslesenFertig                               : std_logic := '0';
signal r_ARC_FehlerKeinBusy, r_ARC_FehlerKeinFirstDataSync              : std_logic := '0';
signal r_ADC_Sample_Trigger                                             : std_logic := '0';
signal r_UL_4, r_UL_5, r_UL_6, r_UL_1, r_UL_2, r_UL_3, r_ana3, r_ana4   : integer range -8192 to 8191 := 0; -- ADC1. Bezeichnung auf Mutterplatine
signal r_N_U , r_M_U, r_IL_1, r_IL_2, r_IL_3, r_IL_4, r_IL_5, r_IL_6    : integer range -8192 to 8191 := 0; -- ADC2. Bezeichnung auf Mutterplatine


-- digitale Eingangssignale
signal r_dig_in_FPGA_OPAL           : STD_LOGIC_VECTOR(9 downto 0) := (others => '0'); -- nur 0 bis 5 sind angeschlossen!
signal r_in_dig_FPGA_OPAL_no_noice : std_logic_vector (9 downto 0);
signal r_in_ext_failure_no_noice    : STD_LOGIC_VECTOR(5 downto 0); 
signal r_Fertig_Rauschfilter        : STD_LOGIC; 

-- digitaler BUS uC und FPGA
signal r_Watchdogbit_Zielhardware   : STD_LOGIC;

signal r_Bus_in_X1_SV2_9            : STD_LOGIC := '0';
signal r_Bus_in_V2                  : STD_LOGIC_VECTOR(2 downto 0) := (others => '0'); -- 3 Bit Bus von uC nach FGPA 
signal r_in_Bus_V2_8                : STD_LOGIC := '0'; 
signal r_in_Bus_V2_9                : STD_LOGIC := '0'; 
signal r_Bus_in_X6_SV1              : STD_LOGIC_VECTOR(19 downto 0) := (others => '0');

-- digitale Ausgangssignale
--signal r_FPGA_clear_faults_HW_out   : STD_LOGIC := '0'; -- NIE über FPGA quittieren. Immer manuell über Taster auf MPN oder über OPAL
signal r_Bus_out_SV9_X1             : STD_LOGIC_VECTOR(6 downto 0) := (others => '0');
signal r_Bus_V2                     : std_logic_vector(6 downto 0) := (others => '0'); 
signal r_dig_out_FPGA_OPAL          : STD_LOGIC_VECTOR(9 downto 0) := (others => '0'); -- nur 0 bis 7 sind angeschlossen!
-- digitale Einganssignale filtern
signal r_Freigabe_ZA_OPAL_dig_filter_in     : std_logic := '0';
signal r_quit_ZA_OPAL_dig_filter_in         : std_logic := '0';
signal r_reset_PLL_OPAL_dig_filter_in       : std_logic := '0';                        
signal r_Freigabe_ZA_OPAL_dig_filter_out    : std_logic := '0';     
signal r_quit_ZA_OPAL_dig_filter_out        : std_logic := '0';
signal r_reset_PLL_OPAL_dig_filter_out      : std_logic := '0';


signal r_no_fault_uC_dig_filter_in          : std_logic := '0';
signal r_no_fault_uC_dig_filter_out         : std_logic := '0';


-- analoge signale nach Umrechnung
signal r_I_RN_1, r_I_RN_2, r_I_RN_3     : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_C_1, r_I_C_2, r_I_C_3        : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_x_x                          : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_N_12, r_U_N_23, r_U_N_31     : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_ZK_1                         : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_ZK_2                         : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_S_12                         : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_ana3_umg                       : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
--signal r_ana4_umg                       : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_iq_soll_OPAL                   : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_M, r_U_N                     : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_x_x                          : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_absolute_conversion_Fertig     : std_logic := '0';

-- Signaltransformationen (alpha/beta, Dreieck=>Stern etc)
signal r_Fertig_Signaltransformationen  : std_logic := '0';
signal r_I_WR_alpha     : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_WR_beta      : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_C_alpha      : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_C_beta       : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_N_alpha      : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_N_beta       : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_N_1          : sfixed (10 downto -13) := to_sfixed(0, 10, -13); -- Strang
signal r_U_N_2          : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_N_3          : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
--signal r_U_ZK_ges       : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_C_12         : sfixed (10 downto -13) := to_sfixed(0, 10, -13); -- Strom durch einen Kondensator im Dreieck
signal r_I_C_23         : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_C_31         : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_N_1          : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_N_2          : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_N_3          : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_N_alpha      : sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_I_N_beta       : sfixed (10 downto -13) := to_sfixed(0, 10, -13);


--IGBT switching signals
signal r_LWL_S6_out                    : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
signal r_LWL_S6_out_V2                 : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');


signal r_ext_fault_in                 : STD_LOGIC_VECTOR(5 downto 0);  -- weitere Fehlersignale an MPN anschließbar und hier einlesbar (s. FPGA SV6)

-- Digitale Signale an uC 
signal  r_Watchdogbit_FPGA          : STD_LOGIC; 
signal  r_failure_Watchdog          : STD_LOGIC; 
signal  r_Fertig_Watchdog           : STD_LOGIC; 



-- Fehlererkennung / Fault Detection (gecastet in Zieltyp)
signal r_I_RN_max               : sfixed (10 downto -13) := (others => '0');
signal r_I_C_max                : sfixed (10 downto -13) := (others => '0');
signal r_U_N_min                : sfixed (10 downto -13) := (others => '0');
signal r_U_N_max                : sfixed (10 downto -13) := (others => '0');
signal r_U_ZK_min               : sfixed (10 downto -13) := (others => '0');
signal r_U_ZK_max               : sfixed (10 downto -13) := (others => '0');
signal r_U_S_max                : sfixed (10 downto -13) := (others => '0');
signal r_Fertig_FD              : std_logic := '0'; 
signal r_PLL_not_locked         : std_logic := '0';
signal Start_FehlerAutomat      : std_logic := '0'; 
signal Start_Zustandsautomat    : std_logic := '0';
signal stretch_Start_ZA         : std_logic := '0'; 

attribute mark_debug : string;

attribute mark_debug of stretch_Start_ZA : signal is "true";

signal r_Failure_Sammlung       : std_logic_vector (8 downto 0) := (others => '0');
signal r_Failure_to_OPAL        : std_logic_vector (8 downto 0) := (others => '0');
signal r_fault                  : std_logic_vector (9 downto 0) := (others => '0');     
signal r_fault_NEW              : std_logic_vector (6 downto 0) := (others => '0'); 
signal r_collective_fault_NEW   : std_logic := '0';
signal r_collective_fault       : std_logic := '0';


-- Zustandsautomat
-- to do: Wie verhält sich der FPGA, wenn das gesamte System eingeschaltet wird? Sollte ggf. nicht direkt im Fehlerzustand starten
signal r_no_fault_uC            : STD_LOGIC := '0'; -- "kein Fehler" von uC                                                                            
signal r_Freigabe_ZA_OPAL       : STD_LOGIC := '0'; -- Freigabesignal von RTS3                                                                         
signal r_quit_ZA_OPAL           : STD_LOGIC := '0'; -- Quittierungs-Anforderung von Fehlern durch RTS3                                                 
signal r_reset_PLL_OPAL         : STD_LOGIC := '0'; -- Anforderung von RTS3 PLL zurückzusetzen                                          
signal r_reset_PLL_FPGA         : STD_LOGIC := '0'; -- PLL-Reset-Anforderung durch RTS3 erst in ZA prüfen, dann je nach Zustand weiterleiten
signal r_quit_FD_FPGA           : STD_LOGIC := '0'; -- zum Quittieren von Fehlern in der Fault Detection                                            
signal r_Reglerfreigabe_FPGA    : STD_LOGIC := '0'; -- Regler freigeben
signal r_Freigabe_Discon        : STD_LOGIC := '0'; -- Freigabe durch Regler -> Gleichzeitiger Reset der Regler 

-- Ausgaben Zustandsautomat    
signal r_ZK_vorgeladen          : STD_LOGIC := '0';
signal r_out_FPGA_freig         : STD_LOGIC := '0'; -- Freigabe Ausgabe, sodass Mutterplatine die Pulsfreigabe gibt 
signal r_Freigabe_FPGA_new      : STD_LOGIC := '0';     
signal r_Quit_FPGA_new          : STD_LOGIC := '0'; 
signal r_reset_PLL_FPGA_new     : STD_LOGIC := '0';                                         
signal r_Zustand_FPGA           : STD_LOGIC_VECTOR(2 downto 0) := (others => '0'); 
signal r_Zustand_FPGA_New       : STD_LOGIC_VECTOR(2 downto 0) := (others => '0');   
signal r_U_ZK_min_zuschalten    : sfixed (10 downto -13) := to_sfixed(540,10,-13);

-- Regler
signal r_Regelungszyklus_Trigger            : STD_LOGIC := '0';

-- PLL_UN 
signal r_fertig_pll_UN : std_logic := '0';
signal r_theta_UN : sfixed (2 downto -21) := (others => '0');
signal r_PLL_UN_not_locked : std_logic := '0';

-- für debugging
--signal r_Regelungszyklus_Trigger_offDelay   : STD_LOGIC := '0';
--signal r_Reglerfreigabe_FPGA_debug2         : STD_LOGIC := '0';
--signal r_Pulsfreigabe_FPGA_debug2           : STD_LOGIC := '0';
--signal r_Regelungszyklus_Trigger_debug2     : STD_LOGIC := '0';


signal r_Pulsfreigabe_FPGA      : STD_LOGIC := '0'; -- Pulsfreigabe seitens FPGA => Impulssperre       

--Bussystem_FPGA_OPAL

signal r_Komparator : STD_LOGIC := '0';


---- VIO 1: 4 Zustände stellen, damit auc uC und OPAL getestet werden kann
--signal r_no_fault_uC_vio          : STD_LOGIC_VECTOR(0 downto 0) := (others => '0');
--signal r_Freigabe_ZA_OPAL_vio     : STD_LOGIC_VECTOR(0 downto 0) := (others => '0');
--signal r_quit_ZA_OPAL_vio         : STD_LOGIC_VECTOR(0 downto 0) := (others => '0');
--signal r_reset_PLL_OPAL_vio       : STD_LOGIC_VECTOR(0 downto 0) := (others => '0');



-- VIO 2
-- Maximalwerte für Fehlererkennung: aus vio
signal r_I_RN_max_vio   : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');
signal r_I_C_max_vio    : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');
signal r_U_UN_max_vio   : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');
signal r_U_ZK_min_vio   : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');
signal r_U_ZK_max_vio   : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');
signal r_U_S_max_vio    : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');
--signal r_quit_faultDetection_vio  : STD_LOGIC_VECTOR(0 downto 0) := (others => '0');
--signal r_quit_faultDetection_manuell : std_logic := '0';
signal r_U_ZK_min_zuschalten_vio : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');
signal r_U_ZK_ruecksetzen_vio    : STD_LOGIC_VECTOR(9 downto 0) := (others => '0');


--
-- #Bussystem zu OPAL#
signal data_in              : std_logic_vector(23 downto 0) := (others => '0'); 
signal steuerBits           : std_logic_vector(1 downto 0)  := (others => '0'); 
signal dataBits             : std_logic_vector(5 downto 0)  := (others => '0'); 
signal r_100_Hz             : std_Logic; 
signal d_Bus                : std_logic_vector(8 downto 0)  := (others => '0'); 

-- ################################################################################################
-- Fertig-Signale debuggen
--attribute mark_debug of r_ADC_fertig                    : signal is "true";
--attribute mark_debug of r_ADC_Sample_Trigger            : signal is "true";
--attribute mark_debug of r_absolute_conversion_Fertig    : signal is "true";
--attribute mark_debug of r_Fertig_Signaltransformationen : signal is "true";

--attribute mark_debug of r_Regelungszyklus_Trigger   : signal is "true"; -- mit voller clk debuggen
--attribute mark_debug of r_Reglerfreigabe_FPGA       : signal is "true"; -- mit voller clk debuggen
--attribute mark_debug of r_Pulsfreigabe_FPGA         : signal is "true"; -- mit voller clk debuggen


--attribute mark_debug of r_Reglerfreigabe_FPGA_debug2       : signal is "true"; -- mit geringerer clk debuggen
--attribute mark_debug of r_Pulsfreigabe_FPGA_debug2         : signal is "true"; -- mit geringerer clk debuggen
--attribute mark_debug of r_Regelungszyklus_Trigger_debug2   : signal is "true"; -- mit geringerer clk debuggen
--attribute mark_debug of r_Regelungszyklus_Trigger_offDelay : signal is "true"; -- mit geringerer clk debuggen

--attribute mark_debug of r_ext_fault_in : signal is "true";


-- ################################################################################################################

begin

-- ################################################################################################################
--# components instantiation

Stoerfilter_Eingaenge :  Medianfilter_Eingaenge
Generic map (
    anzahl_zaehlende_Bits => 5
)
Port map(
    i_clk   => r_clk_100_MHz,
    i_Start => r_ADC_fertig,
    i_Reset => '0',
    i_dig_FPGA => r_dig_in_FPGA_OPAL,
    i_ext_failure => r_ext_fault_in,
    o_dig_FPGA_gef => r_in_dig_FPGA_OPAL_no_noice,
    o_ext_failure_gef => r_in_ext_failure_no_noice,
    o_Fertig => r_Fertig_Rauschfilter
);
-- Zuordnung Messrauschfilter
r_Freigabe_ZA_OPAL_dig_filter_in  <= r_dig_in_FPGA_OPAL (0);
r_quit_ZA_OPAL_dig_filter_in      <= r_dig_in_FPGA_OPAL (1);
r_reset_PLL_OPAL_dig_filter_in    <= r_dig_in_FPGA_OPAL (2);

r_Pulsfreigabe_FPGA <= r_out_FPGA_freig; 
r_Freigabe_ZA_OPAL  <= r_in_dig_FPGA_OPAL_NO_noice(0); --r_dig_in_FPGA_OPAL(0);
r_quit_ZA_OPAL      <= r_in_dig_FPGA_OPAL_NO_noice(1); --r_dig_in_FPGA_OPAL(1);
r_reset_PLL_OPAL    <= r_in_dig_FPGA_OPAL_NO_noice(2); -- r_dig_in_FPGA_OPAL(2);


Watchdog_to_uC : Watchdog --Taktfrequenz der Zielhardware uC 100us
Generic map(
    counter_maximalwert => 50 --Maximal 250us Wartezeit einstellbar
)
Port map(
    i_clk => r_clk_100_MHz,
    i_Starttakt => r_ADC_fertig,
    i_Reset => '0', --Reset-Anweisung
    i_Watchdogbit_Zielhardware => r_Watchdogbit_Zielhardware, 
    i_counter_max => 40, --40*5us=200us Antwortzeit des uC erlaubt
    o_Watchdogbit_FPGA => r_Watchdogbit_FPGA,
    o_failure_Watchdog => r_failure_Watchdog,
    o_Fertig => r_Fertig_Watchdog
 );



SKond : convert_ADC_to_absolute
  Port map( 
    i_clk     => r_clk_100_MHz,
    i_Reset   => '0',
    i_Start   => r_ADC_fertig, -- beginnen, sobald ADC fertig ist
    i_IL_1    => r_IL_1,
    i_IL_2    => r_IL_2,
    i_IL_3    => r_IL_3,
    i_IL_4    => r_IL_4,
    i_IL_5    => r_IL_5,
    i_IL_6    => r_IL_6,
    i_UL_1    => r_UL_1,
    i_UL_2    => r_UL_2,
    i_UL_3    => r_UL_3,
    i_UL_4    => r_UL_4,
    i_UL_5    => r_UL_5,
    i_UL_6    => r_UL_6,
    i_ana3    => r_ana3,
    i_ana4    => r_ana4,
    i_N_U     => r_N_U,
    i_M_U     => r_M_U,
    o_I_RN_1  => r_I_RN_1,
    o_I_RN_2  => r_I_RN_2,
    o_I_RN_3  => r_I_RN_3,
    o_I_C_1   => r_I_C_1, -- im Strang!
    o_I_C_2   => r_I_C_2,
    o_I_C_3   => r_I_C_3,
    o_I_x_x   => r_I_x_x,
    o_U_UN_12 => r_U_N_12,
    o_U_UN_23 => r_U_N_23,
    o_U_UN_31 => r_U_N_31,
    o_U_ZK_1  => r_U_ZK_1,
    o_U_ZK_2  => r_U_ZK_2,
    o_U_S_12  => r_U_S_12,    
    -- o_ana3_umg => r_ana3_umg,
--    o_ana4_umg => r_ana4_umg,
    o_iq_soll_OPAL => r_iq_soll_OPAL,
    o_U_N     => r_U_N,
    o_U_x_x   => r_U_x_x,
    o_Fertig  => r_absolute_conversion_Fertig
  );

--d_SKond : debug_SignalKonditionierung
--port map( -- Signale 1:1 zu den Ausgängen der Signalkonditionierung
--    i_clk       => r_clk_5_MHz     ,
--    i_I_RN_1    => r_I_RN_1  ,
--    i_I_RN_2    => r_I_RN_2  ,
--    i_I_RN_3    => r_I_RN_3  ,
--    i_I_C_1     => r_I_C_1   ,
--    i_I_C_2     => r_I_C_2   ,
--    i_I_C_3     => r_I_C_3   ,
--    i_I_x_x     => r_I_x_x   ,
--    i_U_UN_12   => r_U_N_12  ,
--    i_U_UN_23   => r_U_N_23  ,
--    i_U_UN_31   => r_U_N_31  ,
--    i_U_ZK_1    => r_U_ZK_1  ,
--    i_U_ZK_2    => r_U_ZK_2  ,
--    i_U_S_12    => r_U_S_12  ,
--    i_ana3_umg  => r_ana3_umg,
----    i_ana4_umg  => r_ana4_umg,
--    i_ana4_umg  => r_iq_soll_OPAL,
--    i_U_M       => r_U_M     ,
--    i_U_N       => r_U_N     ,
--    i_U_x_x     => r_U_x_x           
--    );

STrafo : Signaltransformationen
  Port map ( 
    i_Clk        => r_clk_100_MHz,
    i_Reset      => '0',
    i_Start      => r_absolute_conversion_Fertig,
    o_Fertig     => r_Fertig_Signaltransformationen,
    -- INPUT sf
    i_I_RN_1     => r_I_RN_1,  -- Wechselrichterstrom (GSC, Grid Side Converter)
    i_I_RN_2     => r_I_RN_2, 
    i_I_RN_3     => r_I_RN_3, 
    i_I_C_1      => r_I_C_1,  -- (Filter-) Kondensatorstroeme. Ströme im Strang!
    i_I_C_2      => r_I_C_2, 
    i_I_C_3      => r_I_C_3, 
    i_U_UN_12    => r_U_N_12,  -- verkettete Spannungen
    i_U_UN_23    => r_U_N_23, 
    i_U_UN_31    => r_U_N_31, 
--    i_U_ZK_1     => r_U_ZK_1,  -- ZK Spannungen
--    i_U_ZK_2     => r_U_ZK_2, 
    -- OUTPUT sf     
    o_I_WR_alpha => r_I_WR_alpha, -- stationäre alpha-beta Koordinatensystem
    o_I_WR_beta  => r_I_WR_beta ,
    o_I_C_alpha  => r_I_C_alpha ,
    o_I_C_beta   => r_I_C_beta  ,
    o_U_UN_alpha => r_U_N_alpha,
    o_U_UN_beta  => r_U_N_beta ,
    o_U_UN_1     => r_U_N_1    , -- abc Koordinatensystem, Umrechnung in Stranggrößen
    o_U_UN_2     => r_U_N_2    ,
    o_U_UN_3     => r_U_N_3    ,
--    o_U_ZK_ges   => r_U_ZK_ges  , -- gesamte Zwischenkreisspannung
    o_I_C_12     => r_I_C_12    , -- Strom durch je einen Kondensator für Stromüberwachung
    o_I_C_23     => r_I_C_23    ,
    o_I_C_31     => r_I_C_31    ,
    o_I_N_1      => r_I_N_1     , -- Netzstrom hinter dem LCL-Filter (ohne Statorstrom!)
    o_I_N_2      => r_I_N_2     ,
    o_I_N_3      => r_I_N_3     ,
    o_I_N_alpha  => r_I_N_alpha ,
    o_I_N_beta   => r_I_N_beta  
  );
  
  
-- d_STrafo : debug_Signaltransformationen
--Port map(-- Signale 1:1 zu den Ausgängen der Signaltransformationen
--    i_clk        => r_clk_5_MHz,
--    i_I_WR_alpha => r_I_WR_alpha,
--    i_I_WR_beta  => r_I_WR_beta ,
--    i_I_C_alpha  => r_I_C_alpha ,
--    i_I_C_beta   => r_I_C_beta  ,
--    i_U_UN_alpha => r_U_N_alpha ,
--    i_U_UN_beta  => r_U_N_beta  ,
--    i_U_UN_1     => r_U_N_1     ,
--    i_U_UN_2     => r_U_N_2     ,
--    i_U_UN_3     => r_U_N_3     ,
----    i_U_ZK_ges   => r_U_ZK_ges  ,
--    i_I_C_12     => r_I_C_12    ,
--    i_I_C_23     => r_I_C_23    ,
--    i_I_C_31     => r_I_C_31    ,
--    i_I_N_1      => r_I_N_1     ,
--    i_I_N_2      => r_I_N_2     ,
--    i_I_N_3      => r_I_N_3     ,
--    i_I_N_alpha  => r_I_N_alpha ,
--    i_I_N_beta   => r_I_N_beta  
-- );

PLL_UN : PLL_UN_ges 
    Port map( 
        i_clk => r_clk_100_MHz, 
        i_Start => r_Fertig_Signaltransformationen, 
		i_Reset => r_reset_PLL_FPGA_New, 
		i_U_alpha_UN => r_U_N_alpha, 
		i_U_beta_UN  => r_U_N_beta,
        i_U_UN_1 => r_U_N_1, 
		o_Fertig => r_fertig_pll_UN, 
		o_theta_UN =>  r_theta_UN,
		o_PLL_not_locked_UN => r_PLL_UN_not_locked
     );


trigGen : trigger_generator
Port map(
    i_clk_100MHz                => r_clk_100_MHz, -- 100 MHz
    o_ADC_Sample_Trigger        => r_ADC_Sample_Trigger,
    o_Regelungszyklus_Trigger   => r_Regelungszyklus_Trigger
    );

stretch_Start_Zustandsautomat :  stretchPulse 
Port map( 
    i_clk_100MHz       => r_clk_100_MHz,
    i_delay_counts     => 30, 
    i_signal           => Start_Zustandsautomat,
    o_signal_streched  => stretch_Start_ZA
);


ZA_DFIG_2L : Zustandsautomat_Structure_DFIG_2L
Port map( 
    i_clk					=> r_clk_5_MHz,  
	i_Start                 => stretch_Start_ZA,  
	-- Fehlereingabe 
	i_Failure_sum 			=> r_collective_fault_NEW, 
	i_no_failure_uC			=> r_no_fault_uC, 
	-- Freigaben Opal	
	i_Freig_Opal			=> r_Freigabe_ZA_OPAL, 
	i_quit_Opal				=> r_quit_ZA_OPAL,
	i_Reset_PLL_Opal		=> r_reset_PLL_OPAL, 
	-- Messsignale 
	i_U_ZK_ges				=> r_U_ZK_1,
	i_U_ZK_min_zuschalten	=> r_U_ZK_min_zuschalten,	
	-- Ausgaben 
	o_state 				=> r_Zustand_FPGA_New, 
	o_Freig_FPGA			=> r_Freigabe_FPGA_new, 
	o_Quit 					=> r_Quit_FPGA_new,
	o_ZK_Vorgeladen         => r_ZK_vorgeladen,
	o_Reset_PLL				=> r_reset_PLL_FPGA_new
); 

d_ZA_DFIG_2L :  Debug_ZA_and_Triggersignals 
Port map(
    clk => r_clk_5_MHz, 
    failure => d_Bus, 
    failure_sum => r_collective_fault_NEW, 
    fertig_Signaltrafo => r_Fertig_Signaltransformationen,  
    fertig_PLL  => r_fertig_pll_UN, 
    state => r_Zustand_FPGA_New, 
    Freig_FPGA => r_Freigabe_FPGA_new, 
    quit_FPGA => r_Quit_FPGA_new, 
    reset_PLL => r_reset_PLL_FPGA_new, 
    digital_IN_gef => r_in_dig_FPGA_OPAL_no_noice,
    ext_Failure_IN_gef => r_in_ext_Failure_no_noice
); 

FD_Variable_no_Storage : Failure_Detection_variabel_DFIG_N_2L 
Port map ( 
i_clk                           => r_clk_100_MHz, 
i_Reset                         => '0',
i_Start                         => r_Fertig_Signaltransformationen,
i_U_ZK                          => r_U_ZK_1, 

i_I_UN_1                        => r_I_RN_1, 
i_I_UN_2                        => r_I_RN_2, 
i_I_UN_3                        => r_I_RN_3, 
i_I_C_UN_12                     => r_I_C_12, 
i_I_C_UN_23                     => r_I_C_23, 
i_I_C_UN_31                     => r_I_C_31, 

i_U_UN_1                        => r_U_N_1,
i_U_UN_2                        => r_U_N_2,
i_U_UN_3                        => r_U_N_3,
i_FE_LWL                        => r_in_ext_failure_no_noice(0),
i_I_UN_max                      => r_I_RN_max,
i_U_UN_min                      => r_U_N_min, 
i_U_UN_max                      => r_U_N_max, 
i_I_C_UN_max                    => r_I_C_max,
i_U_ZK_min                      => r_U_ZK_min, 
i_U_ZK_max                      => r_U_ZK_max, 
o_failure                       => r_fault_NEW,
o_Fertig                        => r_Fertig_FD 
);

Failure_Storage :  Failure_Storage_DFIG_N_2L 
Port map( 
i_clk                           => r_clk_100_MHz, 
i_Reset                         => '0',
i_Start                         => Start_FehlerAutomat, 
i_quit                          => r_Quit_FPGA_new, 
i_failure                       => r_Failure_Sammlung,  
o_failure                       => r_Failure_to_OPAL,
o_failure_sum                   => r_collective_fault_NEW, 
o_Fertig                        => Start_Zustandsautomat
);

Sammeln_fuer_FehlerAutomat :  SR_latch_sum_3 
Port map( 
  i_clk                         => r_clk_100_MHz,
  i_in_1                        => r_Fertig_FD,
  i_in_2                        => r_Fertig_Watchdog,
  i_in_3                        => r_fertig_pll_UN,

  o_Q                           => Start_FehlerAutomat
  );
  
DC_Voltage_Control : CtrlSys_U_ZK_Limiter
Port map (
        i_clk => r_clk_100_MHz,
        i_Clk_5MHz_Debug => r_clk_5_MHz, 
        i_Start => r_Fertig_Signaltransformationen,
        i_freigabe_PWM => r_Freigabe_FPGA_new,     --Steuersignale fuer die Regler
        
        i_I_Netz_alpha => r_I_N_alpha,
        i_I_Netz_beta => r_I_N_beta,
        i_U_Netz_alpha => r_U_N_alpha,
        i_U_Netz_beta  => r_U_N_beta,
        i_I_C_1 => r_I_C_1,
        i_I_C_2 => r_I_C_2,
        i_I_C_3 => r_I_C_3,
        i_U_ZK => r_U_ZK_1,
        i_I_q_Soll => r_iq_soll_OPAL, 
        i_theta_HN => r_theta_UN,
        o_mSa_1 => r_LWL_S6_out_V2(0),
        o_mSa_2 => r_LWL_S6_out_V2(1),
        o_mSb_1 => r_LWL_S6_out_V2(2),
        o_mSb_2 => r_LWL_S6_out_V2(3),
        o_mSc_1 => r_LWL_S6_out_V2(4),
        o_mSc_2 => r_LWL_S6_out_V2(5),       

        o_freigabe_Discon => r_Freigabe_Discon
);

Freigabe_Logik : AND_Gatter
Port map (
        i_clk       => r_clk_100_MHz, 
        i_bit_1     => r_Freigabe_FPGA_new, 
        i_bit_2     => r_Freigabe_Discon, 
        o_ergebnis  => r_out_FPGA_freig
);

interface_Schwellenwerte_FD : VIO_interface_Set_Limit_Values_FD_DFIG_N 
    Port map( 
        i_Clk		=> r_clk_5_MHz,
        o_I_RN_max  => r_I_RN_max, 
		o_I_C_max   => r_I_C_max, 
		o_U_UN_max  => r_U_N_max, 
		o_U_ZK_min  => r_U_ZK_min, 
        o_U_ZK_max  => r_U_ZK_max, 
		o_U_S_max   => r_U_S_max, 
		o_U_ZK_min_zuschalten => r_U_ZK_min_zuschalten
    );

Steuer_Clock : clock_divider 
Generic map(
    divider_half => 50000 -- f_Low = f_High / (2*divider_half)
)
Port map(
    i_clk_High  => r_clk_5_MHz,
    o_clk_Low   => r_100_Hz
);



Bussystem : DigOut_BUS_2StBit
generic map
(
    L_BusBits => 8,
    L_dataAnz => 24 --(2^L_steuerBits)*(L_BusBits-L_steuerBits)=(2^1)*(8-1)=14
    
    --L_BusBits => 20,
    --L_dataAnz => 38 --(2^L_steuerBits)*(L_BusBits-L_steuerBits)=(2^1)*(20-1)=38
)
port map
(
    i_clk => r_100_Hz,--clk_10kHz,
    i_data_in => data_in,
    o_steuerBits => steuerBits,
    o_dataBits => dataBits
);
-- ################################################################################################################
--# combinational assignments

-- ################################################################################################################
-- 'DFIG_WK1_N_main' INPUTS to r_signals

-- clock
r_clk_100_MHz                   <= i_clk_100MHz;
--r_clk_10_MHz                    <= i_clk_10MHz;
r_clk_5_MHz                     <= i_Debug_5MHz;
--r_clk_cd2                       <= i_clk_cd2;

-- ADC
r_ADC_fertig                    <= i_ADC_Status.SamplingFertig;
r_ARC_AuslesenFertig            <= i_ADC_Status.AuslesenFertig;
r_ARC_FehlerKeinBusy            <= i_ADC_Status.FehlerKeinBusy;
r_ARC_FehlerKeinFirstDataSync   <= i_ADC_Status.FehlerKeinFirstDataSync;
-- ADC-Werte. Nomenklatur entsprechend Schaltplan MPN
r_UL_4                          <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_1);
r_UL_5                          <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_2);
r_UL_6                          <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_3);
r_UL_1                          <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_4);
r_UL_2                          <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_5);
r_UL_3                          <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_6);
r_ana3                          <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_7);
r_ana4                          <= to_integer(i_ADC_Messwerte.ADC_1_Kanal_8);
r_N_U                           <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_1);
r_M_U                           <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_2);
r_IL_1                          <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_3);
r_IL_2                          <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_4);
r_IL_3                          <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_5);
r_IL_4                          <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_6);
r_IL_5                          <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_7);
r_IL_6                          <= to_integer(i_ADC_Messwerte.ADC_2_Kanal_8);

-- uC -> FPGA
--r_Bus_in_X1_SV2_9   <= i_Bus_X1_SV2_9; -- 1 bit
r_Bus_in_V2         <= i_Bus_V2; 
r_in_Bus_V2_8       <= i_Bus_V2(1);
r_in_Bus_V2_9       <= i_Bus_V2(2);
r_Bus_in_X6_SV1     <= i_Bus_X6_SV1;   -- 20 bit Bus

-- OPAL -> FPGA
r_dig_in_FPGA_OPAL  <= i_dig_FPGA_OPAL;   -- alle digitalen FPGA-Eingänge von extern=OPAL einlesen

-- weitere externe Fehler
r_ext_fault_in    <= i_ext_fault;


-- 'DFIG_WK1_N_main' r_signals to OUTPUTS
--o_global_reset         <= r_global_reset_FPGA; -- r_global_reset heraussenden für ADC reset
o_global_reset      <= '0';    
o_ADC_Sample        <= r_ADC_Sample_Trigger; -- start ADC sampling cycle 
                    
--o_FPGA_HW_quit         <= r_FPGA_clear_faults_HW_out; -- Fehler in HW-Logik quittieren


--r_Pulsfreigabe_FPGA     <= r_Reglerfreigabe_FPGA; -- Übergangsweise, bis Verzögerungs-Komponente eingebunden ist
o_FPGA_HW_Freigabe     <= r_Pulsfreigabe_FPGA; -- Impulssperre lösen


o_dig_FPGA_OPAL        <= r_dig_out_FPGA_OPAL; -- digital out zu OPAL
o_Bus_V2               <= r_Bus_out_SV9_X1; -- digital out zu uC
o_LWL(5 downto 0)      <= r_LWL_S6_out_V2; -- digital out zu Gate-Treibern
o_LWL(11 downto 6)     <= (others => '0'); 


-- ################################################################################################################
-- andere Kombinatorik

-- Zuordnung der Eingangssignale

-- glitches filtern
--r_no_fault_uC_dig_filter_in         <= r_Bus_in_X1_SV2_9;
--r_no_fault_uC_dig_filter_in           <= r_in_Bus_V2_9; 

r_Watchdogbit_Zielhardware <= r_in_Bus_V2_8; 
r_no_fault_uC       <= r_in_Bus_V2_9; -- r_Bus_in_X1_SV2_9; -- weiterleiten auf Signal r_no_fault_uC
--r_no_fault_uC       <= r_no_fault_uC_vio(0); -- zum testen aus VIO
-- xxx <= r_Bus_in_X6_SV1

-- Fehler Sammlung 
r_Failure_Sammlung(6 downto 0)  <= r_fault_NEW; 
r_Failure_Sammlung(7)           <= r_failure_Watchdog; 
r_Failure_Sammlung(8)           <= r_PLL_UN_not_locked; 

-- digitale Signale an OPAL
--r_dig_out_FPGA_OPAL(2 downto 0) <= r_Zustand_FPGA_New; -- FPGA-Zustand mit 3 bit an OPAL
--r_dig_out_FPGA_OPAL(3)          <= r_collective_fault_New; -- Sammelfehler
--r_dig_out_FPGA_OPAL(4)          <= r_PLL_UN_not_locked; -- PLL nicht eingerastet

-- digitale Signale an uC
r_Bus_out_SV9_X1(2 downto 0) <= r_Zustand_FPGA_New; -- FPGA-Zustand mit 3 bit an uC
r_Bus_out_SV9_X1(3)          <= r_ZK_vorgeladen; -- ZK-Zustand an uC senden
r_Bus_out_SV9_X1(4)          <= r_Watchdogbit_FPGA;

-- Digitaler Bus an OPAL 
data_in(2 downto 0)             <= r_Zustand_FPGA_New; 
data_in(11 downto 3)            <= r_Failure_to_OPAL;
data_in(12)                     <= r_collective_fault_New; 
d_Bus(1 downto 0)               <= steuerBits;
d_Bus(7 downto 2)               <= dataBits; 

r_dig_out_FPGA_OPAL(1 downto 0) <= steuerBits;
r_dig_out_FPGA_OPAL(7 downto 2) <= dataBits; 
-- ################################################################################################################
-- ################################################################################################################
--# debug signals


end architecture STRUCTURE;