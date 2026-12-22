----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz, Jan Goericke
-- 
-- Create Date: 29.04.2024
-- Design Name: 
-- Module Name: 
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Kotrollalgorithmus mit 1us Rechenzeit

-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Ctrl_UN_MAJG_HN_ZK is
    Port (  
        i_clk: in std_logic;
        i_Clk_5MHz_Debug      : in std_logic; 
        i_Start : in std_logic;
        i_Regelungszyklus_Trigger : in std_logic;
        i_freigabe_PWM, i_reset_PLL, i_Umschaltung_DFT : in std_logic;       --Steuersignale fuer die Regler
        i_I_WR_UN_1, i_I_WR_UN_2, i_I_WR_UN_3 : in sfixed (10 downto -13); 
        i_I_Netz_alpha, i_I_Netz_beta  : in sfixed (10 downto -13);
        i_U_Netz_alpha, i_U_Netz_beta  : in sfixed (10 downto -13);
        --i_I_C_1, i_I_C_2, i_I_C_3 : in sfixed (10 downto -13); -- Capacitor Currents Grid (A)
        i_U_ZK : in sfixed (10 downto -13);
        --i_I_d_Soll, i_I_q_Soll : in sfixed (10 downto -13); -- Gemessene Sollwerte in (V)
        i_U_Netz_1 : in sfixed (10 downto -13);
        i_theta_UN : in sfixed (2 downto -21);
        --i_U_Soll_a, i_U_Soll_b, i_U_Soll_c  : in sfixed (10 downto -13);

		-- Ba Schierholz 
        i_U_WR_UN_alpha_ref, i_U_WR_UN_beta_ref    : in sfixed (10 downto -13); -- Spannungsvorsteuerung (extern)
        i_U_PLL_UN_alpha, i_jU_PLL_UN_beta : in sfixed ( 10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
        i_i_P_UN : in sfixed(10 downto -13); -- Referenzwert für die Generierung eines Sollstromwertes in d_Richtung der internen PLL
		i_I_WR_UN_alpha : in sfixed (10 downto -13);
        i_I_WR_UN_beta : in sfixed (10 downto -13);


        o_mSa_1, o_mSa_2, o_mSb_1, o_mSb_2, o_mSc_1, o_mSc_2                    : out STD_LOGIC;
        o_theta_Netz : out sfixed (2 downto -21);
        o_freigabe_Discon : out std_logic;
        o_PLL_not_locked : out std_logic
        );
end Ctrl_UN_MAJG_HN_ZK;

architecture STRUCTURE of Ctrl_UN_MAJG_HN_ZK is



-- ################################################################################################
-- component declaration

-- signal crossing compensation!
component stretchPulse is
Port ( 
    i_clk_100MHz       : in STD_LOGIC; -- 100 MHz clock
    i_delay_counts     : in integer range 0 to 2047; -- Anzahl der Verzögerungen bezogen auf i_clk_100MHz
    i_signal           : in STD_LOGIC; -- Eingangssignal
    o_signal_streched  : out STD_LOGIC  -- Ausgangssignal
);
end component;

component FIFO_sfixed is
    generic (
        decimalBits : integer;
        fractionalBits: integer
        );
    Port (
        i_clkWriting : in STD_LOGIC;
        i_clkReading : in STD_LOGIC;
        i_data       : in  sfixed (decimalBits downto fractionalBits);
        o_data       : out sfixed (decimalBits downto fractionalBits)
    );
end component;



--PWM_2L_Kipke
component sync_PWM_zu_Freigabe is
  Port ( 
   i_clk : in std_logic;
   i_adc_fertig : in std_logic;
   i_edge_impulse : in std_logic;
   o_trigger_reset_trig : out std_logic;
   o_adc_fertig : out std_logic
 );
end component;

component Freigabe_PWM_2L is
  Port (
	i_clk_100MHz       : in STD_LOGIC; -- 100 MHz clock
	i_freigabe     : in STD_LOGIC; -- PWM starten (i_halt_ctrl=0) oder PWM stoppen und Ventile auf Null ziehen (i_halt_ctrl=1)
           i_Sa6                : in STD_LOGIC_VECTOR (1 downto 0); --Schaltsignale Eingang fuer Strang A
           i_Sb6                : in STD_LOGIC_VECTOR (1 downto 0); --Schaltsignale Eingang fuer Strang B
           i_Sc6                : in STD_LOGIC_VECTOR (1 downto 0); --Schaltsignale Eingang fuer Strang C
   o_SHa, o_SLa         : out std_logic; --Ausgabe Schaltworte IGBTs Phase a
   o_SHb, o_SLb         : out std_logic; --Ausgabe Schaltworte IGBTs Phase b
   o_SHc, o_SLc         : out std_logic --Ausgabe Schaltworte IGBTs Phase c 
);
end component;

component PWM_BlankingTime_S6 is
Port (
    i_clk                : in STD_LOGIC; -- 100 MHz
    i_delay_counts       : in integer range 0 to 1023; -- Anzahl der Verzögerungen bezogen auf i_clk_100MHz
    i_Sa6                : in STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang a
    i_Sb6                : in STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang b
    i_Sc6                : in STD_LOGIC_VECTOR (1 downto 0);  -- S12 Schaltsignale für Strang c    
    o_Sa6_BT             : out STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang a mit WSZ versehen
    o_Sb6_BT             : out STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang b mit WSZ versehen
    o_Sc6_BT             : out STD_LOGIC_VECTOR (1 downto 0)  -- S12 Schaltsignale für Strang c mit WSZ versehen  
   );
end component;


component PWM_2L_FT is
    Port ( 
           i_clk                : in STD_LOGIC; -- 100 MHz
           i_clk_5_MHz          : in STD_LOGIC; -- 5 MHz
           i_compBlankingTime   : in STD_LOGIC; -- WSZ-Kompensation aktivieren oder deaktivieren
           i_WSZ_in_us          : in sfixed (4 downto -4); -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden)
           --i_U_ZK_1_TP          : in sfixed (10 downto -5); -- U_ZK1 Spannung in 10 downto -5 (tiefpass-gefiltert)
           --i_U_ZK_2_TP          : in sfixed (10 downto -5); -- U_ZK2 Spannung in 10 downto -5 (tiefpass-gefiltert)
           i_U_ZK_TP            : in sfixed (10 downto -13); -- U_ZK Spannung in 10 downto -5 (tiefpass-gefiltert)
           i_U_soll_1           : in sfixed (10 downto -13); -- Sollwert a
           i_U_soll_2           : in sfixed (10 downto -13); -- Sollwert b
           i_U_soll_3           : in sfixed (10 downto -13); -- Sollwert c
           i_I_RN_1             : in sfixed (10 downto -13); -- WR-Strom a (für WSZ-Kompensation)
           i_I_RN_2             : in sfixed (10 downto -13); -- WR-Strom b (für WSZ-Kompensation)
           i_I_RN_3             : in sfixed (10 downto -13); -- WR-Strom c (für WSZ-Kompensation)
           i_I_RN_threshold     : in sfixed (10 downto -5); -- Schwellenwert für WSZ-Kompensation (Messrauschen herausfiltern)
           o_Sa6                : out STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang a
           o_Sb6                : out STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang b
           o_Sc6                : out STD_LOGIC_VECTOR (1 downto 0);  -- S12 Schaltsignale für Strang c   
           o_edge_impuls        : out STD_LOGIC
          );
end component;

--PLL

component resize_sfixed is
    Generic
(
    a : integer;        -- Eingangswert im Q-Format Qa.b
    b : integer;
    c : integer;        -- Ausgangswert im Q-Format Qc.d
    d : integer
);
Port (
i_ab  : in sfixed (a downto b);     --Eingangswert
o_cd  : out sfixed (c downto d)    --Ausgangswert
);
end component;

component Multiport_Switch_2_Werte is
Generic (
	signal_from		: integer	:=  10;
	signal_downto	: integer	:= -13
);
Port ( 
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Auswahl : in std_logic; --Wert 0 -> Signal 1 durchleiten, Wert 1 -> Signal 2 durchleiten, 
    i_signal_in_1 : in sfixed (signal_from downto signal_downto);
    i_signal_in_2 : in sfixed (signal_from downto signal_downto);
    o_signal_out : out sfixed (signal_from downto signal_downto);
    o_Fertig  : out STD_LOGIC
);
end component;

component Counter_0_to_5 is
    Port (
        clk     : in  std_logic;         -- 100 MHz Clock
        reset   : in  std_logic;         -- Asynchroner Reset
        enable  : in  std_logic;         -- Freigabe Signal
        count   : out std_logic_vector(2 downto 0) -- Zählerwert (0 bis 5)
    );
end component;

component  Multiport_Reglergain is
Generic (
	signal_from		: integer	:=  10;
	signal_downto	: integer	:= -13
);
Port ( 
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Auswahl : in std_logic_vector(2 downto 0); --Wert 0 -> Signal 1 durchleiten, Wert 1 -> Signal 2 durchleiten, 
    i_signal_in_1 : in sfixed (signal_from downto signal_downto);
    i_signal_in_2 : in sfixed (signal_from downto signal_downto);
    o_signal_out : out sfixed (signal_from downto signal_downto);
    o_Fertig  : out STD_LOGIC
);
end component;

component switch_Vorsteuerung is
    Port (
        clk : in std_logic;         -- ClockSignal 
        rst : in std_logic;         -- Reset Signal
        i_Start   : in  STD_LOGIC;  -- Start Signal 
        sel : in STD_LOGIC;         -- Steuersignal
        in_alpha_intern : in sfixed(10 downto -7);         -- Interne Alpha Spannung
        in_beta_intern  : in sfixed(10 downto -7);         -- Interne Beta Spannung
        in_alpha_extern : in sfixed(10 downto -13);         -- Externe Alpha Spannung
        in_beta_extern  : in sfixed(10 downto -13);         -- Externe Beta Spannung 
        o_alpha         : out sfixed(10 downto -7);        -- Ausgangs Alpha Spannung
        o_beta          : out sfixed(10 downto -7);          -- Ausgangs Beta Spannung
        o_fertig_switch : out std_logic   
    );
end component;

component DQ_Transformationen is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    -- Input sf
    i_theta      : in  sfixed ( 2 downto -21); -- Phasenwinkel fr Transformation z.B. aus PLL
    i_I_WR_alpha : in  sfixed (10 downto -13); -- stationre alpha-beta Koordinatensystem
    i_I_WR_beta  : in  sfixed (10 downto -13);
--    i_I_C_alpha  : in  sfixed (10 downto -13);
--    i_I_C_beta   : in  sfixed (10 downto -13);
    i_I_Netz_alpha : in  sfixed (10 downto -13); -- ggf. selbststaendig umbenennen << gemeint ist der LCL Ausgangsstrom
    i_I_Netz_beta  : in  sfixed (10 downto -13); -- "
    i_U_Netz_alpha : in  sfixed (10 downto -13); 
    i_U_Netz_beta  : in  sfixed (10 downto -13);
    -- Output sf
    o_I_WR_d     : out sfixed (10 downto -13); -- synchrones dq Koordinatensystem (virtueller Netzfluss)
    o_I_WR_q     : out sfixed (10 downto -13);
--    o_I_C_d      : out sfixed (10 downto -13);
--    o_I_C_q      : out sfixed (10 downto -13);
    o_I_Netz_d     : out sfixed (10 downto -13);
    o_I_Netz_q     : out sfixed (10 downto -13);
    o_U_Netz_d     : out sfixed (10 downto -13);
    o_U_Netz_q     : out sfixed (10 downto -13);
    --
    o_Fertig  : out STD_LOGIC
  );
end component;

component ramp2pi is
    Port ( 
    i_clk_10kHz : in STD_LOGIC; -- 100 MHz
    o_ramp2pi   : out sfixed (2 downto -21)
    );
end component;


component PWM_2L_ges is
generic(
g_zaehl_halb : natural; -- Zu Taktfrequenzen passende halbe Wert-Breite der ansteigenden und abfallen Dreieckreferenzrampe: g_zaehl_halb=0.25*(Basisfrequ/Taktfrequenz)=0.25*(100e6/5e3)=5000
g_wechselsperr : natural -- Angabe der Wechselsperrzeit als Vielfache der Basisfrequenz: g_wechselsperr=Basisfrequ*Wechselsperrzeut = 100e6*3us = 300
);
Port (
   -- inputs
   i_clk                : in std_logic; -- Basisclock mit Basisfrequenz
   i_Start              : in  STD_LOGIC;
   i_halt_ctrl          : in std_logic; -- PWM starten (i_halt_ctrl=0) oder PWM stoppen und Ventile auf Null ziehen (i_halt_ctrl=1)   
   i_r_a, i_r_b, i_r_c  : in sfixed (10 downto -13); -- Sollwerte Phasen a,b,c in Volt im Wertebereich [-U_ZK/2, U_ZK/2] als sfix
   i_u_ZK               : in sfixed (10 downto -13); -- Istwert fr die Zwischenkreisspannung in Volt als sfix
   -- outputs
   o_SHa, o_SLa         : out std_logic; --Ausgabe Schaltworte IGBTs Phase a
   o_SHb, o_SLb         : out std_logic; --Ausgabe Schaltworte IGBTs Phase b
   o_SHc, o_SLc         : out std_logic; --Ausgabe Schaltworte IGBTs Phase c
   --Wert Rampe fallend (Hochpunkt Dreieckrefsignal ueberschritten: 0; Wert Rampe steigend (Tiefpunkt Dreieckrefsignal ueberschritten: 1
   o_Dreieckref_HL : out std_logic
   );
end component;

component KS_Rotation is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X       : in  sfixed (10 downto -13);
    i_Y       : in  sfixed (10 downto -13);
    i_theta   : in  sfixed ( 2 downto -21); -- in [-pi,pi], Ableitung entscheidet ber Rotationsrichtung?? << pruefen!
    o_A       : out sfixed (10 downto -13);
    o_B       : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end component;

component Reset_Trigger_logic_V2 is
Port ( 
	i_clk		: in STD_LOGIC;
	i_Start     : in STD_LOGIC;
	i_Freigabe	: in STD_LOGIC;
	o_Reset		: out STD_LOGIC;
	o_Freigabe_Regler  : out STD_LOGIC;
	o_Freigabe_Discon  : out STD_LOGIC;
	o_Fertig	: out STD_LOGIC
);
end component;

component Clarke_Inverse is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X_alpha : in  sfixed (10 downto -13);
    i_X_beta  : in  sfixed (10 downto -13);
    o_X_A     : out sfixed (10 downto -13);
    o_X_B     : out sfixed (10 downto -13);
    o_X_C     : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end component;

component thirdHarmonicInjection is
Port ( 
    i_clk               : in STD_LOGIC;
    i_Reset             : in  STD_LOGIC;
    i_Start                : in STD_LOGIC; --i_en
    i_ua, i_ub, i_uc    : in sfixed (10 downto -13);
    o_ua, o_ub, o_uc    : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
);
end component;


component sync_PWM_ADC_Control is
    Port (
        i_clk : in STD_LOGIC;
        i_ADC_Status : in STD_LOGIC;
        i_PWM_Rampe_HL_Wert : in STD_LOGIC;
        
        o_Start_Calculation : out STD_LOGIC
    );
end component;

-- vio fr Eingabe Spannungswerte
component VIO_interface_Set_Values is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        
        o_u_Soll, o_v_Soll, o_w_Soll : out sfixed (10 downto -13)
    );
end component;

--vio fuer Eingabe Reglerparameter
component VIO_interface_Control_Par is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        
        o_k_Zustandsregler_1 : out sfixed (7 downto -5);
		
		o_k_Zustandsregler_2	: out sfixed (7 downto -5);

        o_hc_enabled : out std_logic;
        o_BTC_enabled : out STD_LOGIC
    );
end component;

component Reglerparameter_fest_UN_I_Reg is
    Port ( 
        i_Clk : out STD_LOGIC; 
        --Aktive Daempfung
        o_kAD : out sfixed (10 downto -13);
        -- Stromregler
        o_kp : out sfixed (8 downto -1);
        o_ki : out sfixed (19 downto 5);
        o_limVal_i_Soll : out sfixed(10 downto -13);
        --PLL
        o_Wahl_Spannung_PLL : out std_logic_vector(2 downto 0)
    );
end component;

component Debug_Contr_Netz is
    Port (
        i_clk : in STD_LOGIC;
        
        i_I_Netz_alpha : in sfixed (10 downto -13);
        i_I_Netz_beta : in sfixed (10 downto -13);
        
        i_I_PCC_soll_alpha : in sfixed (10 downto -13); 
        i_I_PCC_soll_beta  : in sfixed (10 downto -13); 
        
        -- externe Vorsteuerung
        i_U_WR_UN_alpha_ref : in sfixed (10 downto -13);
        i_U_WR_UN_beta_ref : in sfixed (10 downto -13);
        -- interne Vorsteuerung
        i_U_PLL_alpha       : in sfixed (10 downto -7); 
        i_U_PLL_beta        : in sfixed (10 downto -7); 
        
        
        i_U_a_Soll  : in sfixed (10 downto -13);
        i_U_b_Soll  : in sfixed (10 downto -13);
        i_U_c_Soll  : in sfixed (10 downto -13);

        i_Trigger_Freigabe : in std_logic;
        --i_Trigger_Start_HN : in std_logic;
	    --i_Trigger_reset_Regler: in std_logic;
	    --i_Trigger_freigabe_PWM : in std_logic;

        i_hc_enabled : in std_logic;
        i_BTC_enabled : in STD_LOGIC;
        i_U_ZK_TP  : in sfixed (10 downto -13);
--        i_timer_Durchlauf_Ende : in std_logic;
--        i_Regelungszyklus_Trigger : in std_logic

		-- Ba Schierholz
        i_theta_Un  : in sfixed (2 downto -21);
        
            -- Ausgangssignale 
        i_U_ref_mod_UN_a            : in sfixed (10 downto -13);
        i_U_ref_mod_UN_b            : in sfixed (10 downto -13);
        i_U_ref_mod_UN_c            : in sfixed (10 downto -13);
        
        i_U_Netz_beta               : in sfixed (10 downto -13); 
        i_Start                     : in STD_LOGIC;
        --i_I_PCC_ref_alpha_UN        : in sfixed (10 downto -13);
        --i_I_PCC_ref_beta_UN         : in sfixed (10 downto -13); 
        
        i_Reglerverst_1             : in sfixed (7 downto -5); 
        i_Reglerverst_2             : in sfixed (7 downto -5) 
    );
end component;

component Sample_Hold is
Port ( 
i_clk   : in std_logic;
i_Reset                         : in  STD_LOGIC;
i_Start                         : in  STD_LOGIC;

i_I_Netz_alpha, i_I_Netz_beta : in sfixed (10 downto -13);
i_U_ZK : in sfixed (10 downto -13);
i_U_Netz_alpha, i_U_Netz_beta : in sfixed (10 downto -13);
i_I_C_1, i_I_C_2, i_I_C_3 : in sfixed (10 downto -13);
--i_I_d_Soll, i_I_q_Soll : in sfixed (10 downto -13);
i_U_Netz_1 : in sfixed (10 downto -13);
--i_u_a_Soll, i_u_b_Soll, i_u_c_Soll : in sfixed (10 downto -13);

o_I_Netz_alpha, o_I_Netz_beta : out sfixed (10 downto -13);
o_U_ZK : out sfixed (10 downto -13);
o_U_Netz_alpha, o_U_Netz_beta : out sfixed (10 downto -13);
o_I_C_1, o_I_C_2, o_I_C_3 : out sfixed (10 downto -13);
o_I_d_Soll, o_I_q_Soll : out sfixed (10 downto -13);
o_U_Netz_1 : out sfixed (10 downto -13);
o_u_a_Soll, o_u_b_Soll, o_u_c_Soll : out sfixed (10 downto -13);

o_Fertig  : out STD_LOGIC
);
end component;

component Tiefpass_generic is
generic (
    in_from     : integer;
    in_downto   : integer;
    out_from    : integer;
    out_downto  : integer;
    i_T         : sfixed (0 downto -32); -- Zeitkonstante T = 1/(2*pi*f_eck). f= 200 Hz ==> 0.00079577472    
    i_T_sampling  : sfixed (0 downto -32) -- Periodendauer der Samplingrate. 10 kHz ==> 100us = 0.0001
);
Port ( 
    i_clk       : in STD_LOGIC;
    i_Start     : in STD_LOGIC;
    i_Reset     : in STD_LOGIC;
    i_sig       : in sfixed (in_from downto in_downto);
    o_filtered  : out sfixed (out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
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

component PLL_locked_pipeline is
    generic (
        decimalBits_theta    : integer;
        fractionalBits_theta : integer;
        decimalBits_U_N_1    : integer;
        fractionalBits_U_N_1 : integer
        );
    Port (
        i_clk 		    : in STD_LOGIC;
	    i_PLL_theta     : in sfixed (decimalBits_theta downto fractionalBits_theta);
	    i_U_N           : in sfixed (decimalBits_U_N_1 downto fractionalBits_U_N_1);
	    i_threshold_U_N : in sfixed (10 downto 0);
	    i_start : in std_logic;
        o_PLL_is_locked : out STD_LOGIC;
        o_Fertig : out STD_LOGIC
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

-- ################################################################################################
component Control_Zu_Soll is
    Port ( 
            i_clk                   : in std_logic;
            i_Start                 : in std_logic;
            i_reset                 : in std_logic;
            
            -- Eingangssignale
            i_I_PCC_ref_alpha_UN    : in sfixed (10 downto -13); -- Referenzgröße Strom alpha Netzseitig
            i_I_PCC_ref_beta_UN     : in sfixed (10 downto -13); -- Referenzgröße Strom beta Netzseitig
            i_I_WR_UN_alpha         : in sfixed (10 downto -13); --Strom Wechselrichter
            i_I_WR_UN_beta          : in sfixed (10 downto -13); --Strom Wechselrichter       
            i_U_PLL_UN_alpha        : in sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_jU_PLL_UN_beta        : in sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_theta_UN              : in sfixed (2 downto -21);     --Phasenwinkel des Netzes
			i_Zustandsreglerkonstante : in sfixed (7 downto -5);
			
            -- Debugsignale
            --d_U_PLL_Betrag_db       : out sfixed (10 downto -13);
            --d_theta_dreht_db        : out sfixed (2 downto -21);
            --d_U_C_ref_dreh_alpha_db : out sfixed (10 downto -13);
            --d_U_C_ref_dreh_beta_db  : out sfixed (10 downto -13);
            --d_U_WR_UN_alpha_db      : out sfixed (10 downto -13);
            --d_U_WR_UN_beta_db       : out sfixed (10 downto -13);
            --d_I_WR_ref_UN_alpha_db  : out sfixed (10 downto -13);
            --d_I_WR_ref_UN_beta_db   : out sfixed (10 downto -13);
            --d_I_WR_UN_alpha_db      : out sfixed (10 downto -13);
            --d_I_WR_UN_beta_db       : out sfixed (10 downto -13);
            --d_test_theta_SH_X_db    : out sfixed (10 downto -13); 
            --d_test_theta_SH_Y_db    : out sfixed (10 downto -13); 
            
            --d_fertig_SH             : out std_logic; 
            --d_fertig_sollwertgnerator : out std_logic; 
             
            
            -- Ausgangssignale 
            o_fertig_zustandsregler : out std_logic;
            o_U_ref_mod_UN_a        : out sfixed (10 downto -13);
            o_U_ref_mod_UN_b        : out sfixed (10 downto -13);
            o_U_ref_mod_UN_c        : out sfixed (10 downto -13)
          );
end component;


-- ##################################################################################################################################
-- signal declaration

-- Blanking Time Compensation
signal r_compBlankingTime : STD_LOGIC := '0';
signal r_WSZ_in_us : sfixed (4 downto -4) := to_sfixed(3, 4, -4);
signal r_I_RN_threshold : sfixed (10 downto -5) := to_sfixed(4, 10, -5);
signal r_Sa6                : STD_LOGIC_VECTOR (1 downto 0);
signal r_Sb6                : STD_LOGIC_VECTOR (1 downto 0);
signal r_Sc6                : STD_LOGIC_VECTOR (1 downto 0);
signal r_Sa6_BT                : STD_LOGIC_VECTOR (1 downto 0);
signal r_Sb6_BT                : STD_LOGIC_VECTOR (1 downto 0);
signal r_Sc6_BT                : STD_LOGIC_VECTOR (1 downto 0);
signal r_edge_impuls        : STD_LOGIC;

--signal r_U_ZK_TP            : sfixed (10 downto -13);


-- clocks and associated
signal clk, r_clk_10kHz, r_clk_1MHz,r_clk_312_5MHz : std_logic; 

-- signals from ADC
--signal I_Netz_1, I_Netz_2, I_Netz_3, U_Netz_1, U_Netz_2, U_Netz_3: sfixed (10 downto -13); -- BS 20210910
signal I_C_1, I_C_2, I_C_3, U_ZK, I_d_Soll, I_q_Soll : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- BS 20210910
signal r_I_WR_UN_1, r_I_WR_UN_2, r_I_WR_UN_3 : sfixed (10 downto -13);

signal r_I_WR_UN_1_inv, r_I_WR_UN_2_inv, r_I_WR_UN_3_inv : sfixed (10 downto -13);

signal r_I_Netz_alpha, r_I_Netz_beta : sfixed (10 downto -13); -- Currents Grid (A)
signal r_U_Netz_alpha, r_U_Netz_beta: sfixed (10 downto -13);  -- Voltages Grid (V)
signal U_Netz_1 : sfixed (10 downto -13);

--attribute mark_debug : string;
--attribute mark_debug of r_U_Netz_beta : signal  is "true"; 

signal r_I_Netz_a_soll, r_I_Netz_b_soll,r_I_Netz_c_soll : sfixed (10 downto -13); -- Currents Grid (A)


-- state machine control signals
signal freigabe_PWM, halt_pwm, reset_Regler, rstSVPLL                            : std_logic;
signal r_freigabe_Discon : std_logic;

--DQ_Transformationen
signal r_I_WR_d, r_I_WR_q : sfixed (10 downto -13):= (others=>'0'); --Nicht angeschlossen
signal r_I_Netz_d, r_I_Netz_q : sfixed (10 downto -13):= (others=>'0');
signal r_U_Netz_d, r_U_Netz_q : sfixed (10 downto -13):= (others=>'0');

signal r_I_Netz_a, r_I_Netz_b,r_I_Netz_c : sfixed (10 downto -13):= (others=>'0');


--Glaettung ZK_Spannung
signal U_ZK_gegl : sfixed (10 downto -13);

-- Active Damping
signal r_kAD : sfixed (10 downto -13):= (others=>'0');
--signal r_u_a_des_Controller, r_u_b_des_Controller, r_u_c_des_Controller : sfixed (10 downto -13):= (others=>'0');
signal r_u_1_des_AD, r_u_2_des_AD, r_u_3_des_AD : sfixed (10 downto -13);
signal r_u_soll_ges_1, r_u_soll_ges_2, r_u_soll_ges_3 : sfixed (10 downto -13);

-- Rampengenerator
signal r_ramp2pi            : sfixed (2 downto -21) := to_sfixed(0, 2, -21);
--PLL
signal r_w_alpha, r_w_beta : sfixed (10 downto -7)  := to_sfixed(0, 10, -7);
signal r_theta_PLL          : sfixed (2 downto -21) := to_sfixed(0, 2, -21);
signal r_Wahl_Spannung_PLL : std_logic_vector(2 downto 0);

--KS-Rotation (dq to alpha_beta)
signal r_d_soll     : sfixed (10 downto -13) := to_sfixed(0, 10, -13); -- Strom- oder Spannungssollwert 
signal r_q_soll     : sfixed (10 downto -13) := to_sfixed(40, 10, -13); --  "

signal r_i_alpha_soll : sfixed (10 downto -13) := to_sfixed(0, 10, -13); 
signal r_i_beta_soll  : sfixed (10 downto -13) := to_sfixed(0, 10, -13);

--Clarke Inverse
signal r_U_WR_soll_1, r_U_WR_soll_2, r_U_WR_soll_3 : sfixed (10 downto -13) := to_sfixed(0, 10, -13); -- Stellgre

--Symmetrierte Sinusmod
signal r_U_WR_sym_1, r_U_WR_sym_2, r_U_WR_sym_3 : sfixed (10 downto -13) := to_sfixed(0, 10, -13); -- Stellgre


-- Schaltworte IGBTS
signal Sa1_VBA, Sa2_VBA, Sb1_VBA, Sb2_VBA, Sc1_VBA, Sc2_VBA                     : std_logic := '0';


--Vio Sollwertgenerierung
signal u_Soll_Fin, v_Soll_Fin, w_Soll_Fin : sfixed (10 downto -13);

--Reglerparameter (Spannungsregler)
--signal r_e_U_ZK, r_e_AWU_U_ZK : sfixed(20 downto -3) := to_sfixed(0,20,-3);
--signal c_Ts : sfixed (0 downto -23) := to_sfixed(0.0001,0,-23);
signal r_kp_U_ZK : sfixed (-9 downto -19) := to_sfixed(0,-9,-19);
signal r_ki_U_ZK : sfixed (-3 downto -13) := to_sfixed(0,-3,-13);
signal r_U_ZK_Soll : sfixed(10 downto -13);
signal r_I_d_Soll, r_I_q_Soll : sfixed(10 downto -13);

--Stromsollwertbegrenzungen
signal r_I_d_Soll_lim, r_I_q_Soll_lim : sfixed(10 downto -13);
signal r_lim_d_flag, r_lim_q_flag : STD_LOGIC;
signal r_I_max_q : sfixed(10 downto -13);
signal r_I_max : sfixed(10 downto -13) := to_sfixed(50,10,-13);

-- Reglerparameter (Stromregler)
signal r_kp_man : sfixed (8 downto -1);
signal r_ki_man : sfixed (19 downto 5);


--Stellgroesse Regler (Stromregler)
signal r_U_RM_d_soll		: sfixed (10 downto -13) := to_sfixed(0, 10, -13);
signal r_U_RM_q_soll		: sfixed (10 downto -13) := to_sfixed(0, 10, -13);

--PLL locked Detection
signal r_PLL_locked_thresh_U : sfixed (10 downto 0) := (others => '0'); --Spannungsbereich auÃŸerhalb wird PLL locked geprueft
signal r_PLL_is_locked : std_logic := '0';

--Timings
signal r_PWM_Rampe_HL_Wert : std_logic;
signal r_Start_Reading_Signals : std_logic;
signal r_Finish_Reading_Signals : std_logic := '1';
signal r_Fertig_PLL : std_logic;
signal r_Fertig_locked : std_logic;
signal r_Fertig_dq : STD_LOGIC := '0';
signal r_Fertig_Reglerfreigabelogik : std_logic;

signal r_trigger_reset_trig : STD_LOGIC := '0';

--signal r_Fertig_AWU : std_logic;
signal r_Fertig_ZK_Filter : STD_LOGIC := '0';
--signal r_Fertig_vor_U_ZK_Regler : std_logic;
--signal r_Fertig_Regler_U_ZK : std_logic;
signal r_Fertig_i_q_max_Ber : std_logic;
--signal r_Start_Begrenzung : std_logic;
--signal r_Fertig_lim_Strom_d : std_logic;
--signal r_Fertig_lim_Strom_q : std_logic;
signal r_Fertig_lim_Strom : std_logic;
signal r_Fertig_vor_Stromreg_1 : std_logic;
signal r_Fertig_vor_Stromreg_2 : std_logic;
signal r_Fertig_vor_Stromreg_3 : std_logic;
signal r_Fertig_Regler_dq : STD_LOGIC := '0';
signal r_Fertig_AD : STD_LOGIC := '0';
signal r_Fertig_Rotation_dq_soll : STD_LOGIC := '0';

signal r_Fertig_Rotation_dq_I_abc : STD_LOGIC := '0';

signal r_Fertig_Clarce_Inv : STD_LOGIC := '0';

signal r_Fertig_Clarce_Inv_I_abc_soll : STD_LOGIC := '0';

signal r_Fertig_symmSin : STD_LOGIC := '0';
signal r_Fertig_AD_ges  : STD_LOGIC := '0';
signal r_fertig_sync : std_logic := '0';

signal r_ki_res : sfixed(19 downto 5) := to_sfixed(1000.0,19,5);
signal r_hc_enabled : std_logic := '0';
signal r_BTC_enabled : std_logic := '0';
signal r_fertig_i_netz : std_logic := '0';
signal r_reset_i_netz : std_logic := '0';

signal r_delay_counts : integer range 0 to 1023 := 300;

--clock domain crossing
signal r_delay_counts_to_100MHz : integer range 0 to 2047 := 4;
signal r_Fertig_PLL_FIFO : std_logic;
signal r_theta_PLL_FIFO     : sfixed (2 downto -21) := to_sfixed(0, 2, -21);

signal r_freigabe_PWM : std_logic := '0';

--###############
-- Ba Schierholz
--Sollwertgenerator und Zustandsregler
signal r_i_P_Amplitude : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- Amplitude zur D-Wert

signal r_I_WR_UN_alpha              : sfixed (10 downto -13);
signal r_I_WR_UN_beta               : sfixed (10 downto -13);
signal r_I_PCC_ref_alpha_UN, r_I_PCC_ref_beta_UN :  sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
signal r_U_ref_mod_UN_a, r_U_ref_mod_UN_b, r_U_ref_mod_UN_c : sfixed (10 downto -13) :=to_sfixed(0,10,-13);
signal r_U_PLL_Betrag_db            : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_theta_dreht_db             : sfixed ( 2 downto -21) := to_sfixed(0,10,-13);
signal r_U_C_ref_dreh_alpha_db      : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_U_C_ref_dreh_beta_db       : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_U_WR_UN_alpha_db           : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_U_WR_UN_beta_db            : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_I_WR_ref_UN_alpha_db       : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_I_WR_ref_UN_beta_db        : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_I_WR_UN_alpha_db           : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_I_WR_UN_beta_db            : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_test_theta_SH_X_db         : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_test_theta_SH_Y_db         : sfixed (10 downto -13) := to_sfixed(0,10,-13);
-- Debug der Umschaltung der Vorsteuerung
signal test_Alpha                   : sfixed (10 downto -7) := to_sfixed(0,10,-7);
signal test_Beta                    : sfixed (10 downto -7) := to_sfixed(0,10,-7);
signal r_Fertig_Switch              : std_logic; 

signal r_Umschaltung_DFT            : std_logic; 
signal r_SoftStarter_GFC            : std_logic_vector(2 downto 0); 

signal rd_fertig_SH                 : std_logic := '0';
signal rd_fertig_sollwertgnerator   : std_logic := '0';
signal rd_fertig_zustandsregler     : std_logic := '0';
signal r_fertig_SH_Zustand_start_PWM : std_logic := '0';
signal r_Zustandsreglerkonstante_1 	: sfixed(7 downto -5) := to_sfixed(4,7,-5);
signal r_Zustandsreglerkonstante_2 	: sfixed(7 downto -5) := to_sfixed(0.4,7,-5);
signal r_Zustandsreglerkonstante_Auswahl : sfixed (7 downto -5) := to_sfixed (0, 7, -5);
signal r_fertig_Wahl                : std_logic := '0'; 
signal r_Wahl_Reglerverst           : std_logic := '0';  



-- ################################################################################################
-- component instantiation
begin


 PWM_halt_ctrl : Freigabe_PWM_2L 
  Port map(
	i_clk_100MHz       => clk,
	i_freigabe     => halt_pwm, -- PWM starten (i_halt_ctrl=0) oder PWM stoppen und Ventile auf Null ziehen (i_halt_ctrl=1)
           i_Sa6   =>r_Sa6_BT, --Schaltsignale Eingang fuer Strang A
           i_Sb6   =>r_Sb6_BT, --Schaltsignale Eingang fuer Strang B
           i_Sc6   =>r_Sc6_BT, --Schaltsignale Eingang fuer Strang C
   o_SHa                => Sa1_VBA,
   o_SLa                => Sa2_VBA,
   o_SHb                => Sb1_VBA,
   o_SLb                => Sb2_VBA,
   o_SHc                => Sc1_VBA,
   o_SLc                => Sc2_VBA
);


PWM_2L_BTC : PWM_2L_FT
    Port map( 
           i_clk                => clk,
           i_clk_5_MHz          =>i_Clk_5MHz_Debug,
           i_compBlankingTime   => r_BTC_enabled, -- WSZ-Kompensation aktivieren oder deaktivieren
           i_WSZ_in_us          => r_WSZ_in_us, -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden)
           --i_U_ZK_1_TP          : in sfixed (10 downto -5); -- U_ZK1 Spannung in 10 downto -5 (tiefpass-gefiltert)
           --i_U_ZK_2_TP          : in sfixed (10 downto -5); -- U_ZK2 Spannung in 10 downto -5 (tiefpass-gefiltert)
           i_U_ZK_TP            =>U_ZK_gegl, -- U_ZK Spannung in 10 downto -5 (tiefpass-gefiltert)
           i_U_soll_1           =>r_U_WR_sym_1, -- Sollwert a
           i_U_soll_2           =>r_U_WR_sym_2, -- Sollwert b
           i_U_soll_3           =>r_U_WR_sym_3, -- Sollwert c
           i_I_RN_1             => r_I_WR_UN_1, -- WR-Strom a (für WSZ-Kompensation) resize(-r_I_WR_UN_1,r_I_WR_UN_1)
           i_I_RN_2             => r_I_WR_UN_2, -- WR-Strom b (für WSZ-Kompensation)
           i_I_RN_3             => r_I_WR_UN_3, -- WR-Strom c (für WSZ-Kompensation)
           i_I_RN_threshold     => r_I_RN_threshold, -- Schwellenwert für WSZ-Kompensation (Messrauschen herausfiltern)
           o_Sa6                => r_Sa6, -- S12 Schaltsignale für Strang a
           o_Sb6                => r_Sb6,-- S12 Schaltsignale für Strang b
           o_Sc6                =>r_Sc6,  -- S12 Schaltsignale für Strang c   
           o_edge_impuls        => r_edge_impuls
);

PWM_BT : PWM_BlankingTime_S6 
Port map(
    i_clk                => clk,
    i_delay_counts       => r_delay_counts,
    i_Sa6                =>r_Sa6, -- S12 Schaltsignale für Strang a
    i_Sb6                =>r_Sb6, -- S12 Schaltsignale für Strang b
    i_Sc6                =>r_Sc6,  -- S12 Schaltsignale für Strang c    
    o_Sa6_BT             =>r_Sa6_BT, -- S12 Schaltsignale für Strang a mit WSZ versehen
    o_Sb6_BT             =>r_Sb6_BT, -- S12 Schaltsignale für Strang b mit WSZ versehen
    o_Sc6_BT             =>r_Sc6_BT  -- S12 Schaltsignale für Strang c mit WSZ versehen  
   );

Reset_Trig_Logic : Reset_Trigger_logic_V2
Port map ( 
	i_clk		=> clk,
	i_Start     => r_edge_impuls,
	i_Freigabe	=> i_freigabe_PWM,
	o_Reset		=> reset_Regler,
	o_Freigabe_Regler  => freigabe_PWM,
	o_Freigabe_Discon  => r_freigabe_Discon,
	o_Fertig	=> r_Fertig_Reglerfreigabelogik
);

  
Symm_Sinus_Mod : thirdHarmonicInjection
Port map ( 
    i_clk  => clk,
    i_Reset => '0',
    i_Start => rd_fertig_zustandsregler,--r_Fertig_Clarce_Inv,
    i_ua => r_U_ref_mod_UN_a,
    i_ub => r_U_ref_mod_UN_b,
    i_uc => r_U_ref_mod_UN_c,
    o_ua => r_U_WR_sym_1,
    o_ub => r_U_WR_sym_2,
    o_uc => r_U_WR_sym_3,
    o_Fertig  => r_Fertig_symmSin
);

--Reglerparameter
vio_Controlpar : VIO_interface_Control_Par
Port map ( 
    i_Clk => clk,
    o_k_Zustandsregler_1 => r_Zustandsreglerkonstante_1,
	o_k_Zustandsregler_2 => r_Zustandsreglerkonstante_2, 
    o_hc_enabled => r_hc_enabled,
    o_BTC_enabled => r_BTC_enabled
);

stromSollwert_Generator_IPCC : KS_Rotation
  Port map( 
    i_Clk     => clk,
    i_Reset   => reset_Regler,
    i_Start   => i_Start,--r_Finish_Reading_Signals,--r_Regelungszyklus_Trigger,
    i_X       => r_i_P_Amplitude,--u_Soll_Fin,--r_d_soll,
    i_Y       => I_q_Soll,--v_Soll_Fin,--r_q_soll,
    i_theta   => i_theta_UN,
    o_A       => r_i_alpha_soll,
    o_B       => r_i_beta_soll,
    o_Fertig  => r_Fertig_Rotation_dq_soll
  );
  

soft_Starter :  Counter_0_to_5

Port map(
        clk     => clk,     -- 100 MHz Clock
        reset   => '0',         -- Asynchroner Reset
        enable  => r_Umschaltung_DFT,        -- Freigabe Signal
        count   => r_SoftStarter_GFC
    );

Wechsel_Verstaerkung : Multiport_Reglergain
Generic map (
signal_from => 7, 
signal_downto => -5
)
Port map (
    i_clk   => clk, 
    i_Start => i_Start, 
    i_Auswahl => r_SoftStarter_GFC,  --Wert 0 -> Signal 1 durchleiten, Wert 1 -> Signal 2 durchleiten, 
    i_signal_in_1 => r_Zustandsreglerkonstante_1, 
    i_signal_in_2 => r_Zustandsreglerkonstante_2, 
    o_signal_out => r_Zustandsreglerkonstante_Auswahl,
    o_Fertig  => r_fertig_Wahl



);
Wechsel_Vorsteuerung : switch_Vorsteuerung
Port map (
        clk  => clk, 
        rst => '0',
        i_Start => i_Start,   -- Start Signal 
        sel => r_Umschaltung_DFT,         -- Steuersignal
        in_alpha_intern => i_U_PLL_UN_alpha,         -- Interne Alpha Spannung
        in_beta_intern  => i_jU_PLL_UN_beta,        -- Interne Beta Spannung
        in_alpha_extern => i_U_WR_UN_alpha_ref,        -- Externe Alpha Spannung
        in_beta_extern  => i_U_WR_UN_beta_ref,          -- Externe Beta Spannung 
        o_alpha         => test_Alpha,     -- Ausgangs Alpha Spannung
        o_beta          => test_Beta,          -- Ausgangs Beta Spannung
        o_fertig_switch => r_Fertig_Switch
)
; 
  
Aufbau_Sollwertgenrator_Zustandsregler : Control_Zu_Soll 
Port map ( 
            i_clk => clk,               
            i_Start => i_Start,  --Überlegen ob richtig eventuell Sync der daten davor, von dor aus Start Signal          
            i_reset => '0',
            
            i_I_PCC_ref_alpha_UN    => r_i_alpha_soll,
            i_I_PCC_ref_beta_UN     => r_i_beta_soll,  
            
            i_I_WR_UN_alpha         => r_I_WR_UN_alpha,      
            i_I_WR_UN_beta          => r_I_WR_UN_beta,       
		
            i_U_PLL_UN_alpha        => test_Alpha,    
            i_jU_PLL_UN_beta        => test_Beta, 
            i_theta_UN              => i_theta_UN,      
			
			i_Zustandsreglerkonstante => r_Zustandsreglerkonstante_Auswahl,
		  
            -- Debugsignale
            --d_U_PLL_Betrag_db       => r_U_PLL_Betrag_db,
            --d_theta_dreht_db        => r_theta_dreht_db,
            --d_U_C_ref_dreh_alpha_db => r_U_C_ref_dreh_alpha_db,
            --d_U_C_ref_dreh_beta_db  => r_U_C_ref_dreh_beta_db,
            --d_U_WR_UN_alpha_db      => r_U_WR_UN_alpha_db,
            --d_U_WR_UN_beta_db       => r_U_WR_UN_beta_db,
            --d_I_WR_ref_UN_alpha_db  => r_I_WR_ref_UN_alpha_db, 
									
            --d_I_WR_ref_UN_beta_db   => r_I_WR_ref_UN_beta_db,
            --d_I_WR_UN_alpha_db      => r_I_WR_UN_alpha_db, 
            --d_I_WR_UN_beta_db       => r_I_WR_UN_beta_db, 
					  
						   
            --d_test_theta_SH_X_db    => r_test_theta_SH_X_db, 
            --d_test_theta_SH_Y_db    => r_test_theta_SH_Y_db, 
            --d_fertig_SH             => rd_fertig_SH,
            --d_fertig_sollwertgnerator => rd_fertig_sollwertgnerator,
            o_fertig_zustandsregler => rd_fertig_zustandsregler,
            
            -- Ausgangssignale  
            o_U_ref_mod_UN_a        => r_U_ref_mod_UN_a,
            o_U_ref_mod_UN_b        => r_U_ref_mod_UN_b,
            o_U_ref_mod_UN_c        => r_U_ref_mod_UN_c
);

--Fertig_Zustandsregler_SH : SR_latch_sum_2
--Port map(
--    i_clk   => i_Clk,
--    i_S1    => rd_fertig_zustandsregler,
--    i_S2    => r_Finish_Reading_Signals,
--    o_Q     => r_fertig_SH_Zustand_start_PWM
--);



-- ###################################### WIEDER EINKOMMENTIEREN ###################################

Debug_UN : Debug_Contr_Netz
Port map (
        i_clk => i_Clk_5MHz_Debug,
             
        i_I_Netz_alpha => r_I_Netz_alpha,
        i_I_Netz_beta => r_I_Netz_beta,
        
        i_I_PCC_soll_alpha => r_i_alpha_soll,  
        i_I_PCC_soll_beta  => r_i_beta_soll,  

        
        i_U_WR_UN_alpha_ref => r_U_WR_UN_alpha_db,
        i_U_WR_UN_beta_ref => r_U_WR_UN_beta_db,
        
        i_U_PLL_alpha =>test_Alpha, 
        i_U_PLL_beta =>test_Beta, 
        
        i_U_a_Soll => r_u_soll_ges_1,
        i_U_b_Soll => r_u_soll_ges_2,
        i_U_c_Soll => r_u_soll_ges_3,
        
        i_U_ZK_TP => U_ZK_gegl,
        --i_limVal_i_Soll => r_I_max,
        --i_ki_res => r_ki_res,
        i_hc_enabled => r_hc_enabled,
        i_BTC_enabled => r_BTC_enabled,
        


        
        --i_theta_PLL => r_theta_PLL,
        
        i_Trigger_Freigabe => i_freigabe_PWM,
        
        --i_Trigger_Start_HN => r_freigabe_Discon,--i_freigabe_PWM,
	    --i_Trigger_reset_Regler => reset_Regler,
	    --i_Trigger_freigabe_PWM => freigabe_PWM,
--        i_timer_Durchlauf_Ende => r_Fertig_symmSin,
--        i_Regelungszyklus_Trigger => i_Regelungszyklus_Trigger
		--Ba Schierholz
        i_theta_Un => i_theta_Un,
        --i_Zustandsreglerkonstante_db => r_Zustandsreglerkonstante, 

        --i_U_C_ref_dreh_alpha_db  => r_U_C_ref_dreh_alpha_db, 
        --i_U_C_ref_dreh_beta_db   => r_U_C_ref_dreh_beta_db, 
        --i_U_WR_UN_alpha_db       => r_U_WR_UN_alpha_db, 
        --i_U_WR_UN_beta_db        => r_U_WR_UN_beta_db, 
        --i_I_WR_ref_UN_alpha_db   => r_I_WR_ref_UN_alpha_db, 
        --i_I_WR_ref_UN_beta_db    => r_I_WR_ref_UN_beta_db, 
        --i_I_WR_UN_alpha_db       => r_I_WR_UN_alpha_db, 
        --i_I_WR_UN_beta_db        => r_I_WR_UN_beta_db, 
        --i_test_theta_SH_X_db     => r_test_theta_SH_X_db, 
        --i_test_theta_SH_Y_db     => r_test_theta_SH_Y_db, 
        --i_fertig_SH_db              => rd_fertig_SH, 
        --i_fertig_sollwertgnerator_db => rd_fertig_sollwertgnerator, 
        --i_fertig_zustandsregler_db  => rd_fertig_zustandsregler, 

        
            -- Ausgangssignale 
        i_U_ref_mod_UN_a         => r_U_ref_mod_UN_a, 
        i_U_ref_mod_UN_b         => r_U_ref_mod_UN_b, 
        i_U_ref_mod_UN_c         => r_U_ref_mod_UN_c, 
        
        i_U_Netz_beta            => r_U_Netz_beta, 
        i_Start                  => i_Start, 
        --i_I_PCC_ref_alpha_UN     => r_I_PCC_ref_alpha_UN, 
        --i_I_PCC_ref_beta_UN      => r_I_PCC_ref_beta_UN, 
        i_Reglerverst_1          => r_Zustandsreglerkonstante_1,  
        i_Reglerverst_2          => r_Zustandsreglerkonstante_2

);

-- ################################## PWM ############################################### 

U_ZK_1_Tiefpass : Tiefpass_generic
generic map(
    in_from     => 10,
    in_downto   => -13,
    out_from    => 10,
    out_downto  => -13,
    i_T         => to_sfixed(0.00031830989, 0, -32),
    i_T_sampling  => to_sfixed (0.000005, 0, -32) --Aenderung von 0.0001 auf 0.000001
)
Port map( 
    i_clk       => clk,
    i_Start     => i_Start, --Wird jetzt jede 1us getriggert
    i_Reset     => '0', --Kein Reset da U_ZK dauerhaft anliegt
    i_sig       => U_ZK,
    o_filtered  => U_ZK_gegl,
    o_Fertig    => r_Fertig_ZK_Filter
);

-- ################################## END PWM ############################################### 
  
    
-- ################################################################################################
-- signal assignment

-- clock
clk <= i_clk;

-- read controlling signals
halt_pwm <= not freigabe_PWM;     --BS 20210902
rstSVPLL <= i_reset_PLL;     --BS 20210902
o_freigabe_Discon <= r_freigabe_Discon;

-- connect 6S switching signals to main outputs:
o_mSa_1 <= Sa1_VBA;         
o_mSa_2 <= Sa2_VBA;         
o_mSb_1 <= Sb1_VBA;         
o_mSb_2 <= Sb2_VBA;         
o_mSc_1 <= Sc1_VBA;         
o_mSc_2 <= Sc2_VBA;         

--Ausgabe des Phasenwinkels der PLL
o_theta_Netz <= i_theta_UN;

--PLL locked
o_PLL_not_locked <= not r_PLL_is_locked;
r_PLL_locked_thresh_U <= to_sfixed(130,10,0);

r_I_WR_UN_1 <= i_I_WR_UN_1;
r_I_WR_UN_2 <= i_I_WR_UN_2;
r_I_WR_UN_3 <= i_I_WR_UN_3;

-- Ba Schierholz
r_I_WR_UN_alpha <= i_I_WR_UN_alpha;
r_I_WR_UN_beta <= i_I_WR_UN_beta;
U_ZK <= i_U_ZK; 
r_i_P_Amplitude <= i_i_P_UN; 
r_I_Netz_alpha <= i_I_Netz_alpha; 
r_I_Netz_beta <= i_I_Netz_beta; 

r_U_WR_UN_alpha_db <= i_U_WR_UN_alpha_ref;  
r_U_WR_UN_beta_db <= i_U_WR_UN_beta_ref; 

r_Umschaltung_DFT <= i_Umschaltung_DFT; 
--r_I_PCC_ref_alpha_UN <= i_I_PCC_ref_alpha_UN;
--r_I_PCC_ref_beta_UN <= i_I_PCC_ref_beta_UN;


r_U_Netz_beta <= i_U_Netz_beta; 

--r_I_WR_UN_1_inv <= resize(-r_I_WR_UN_1,r_I_WR_UN_1);
--r_I_WR_UN_2_inv <= resize(-r_I_WR_UN_2,r_I_WR_UN_2);
--r_I_WR_UN_3_inv <= resize(-r_I_WR_UN_3,r_I_WR_UN_3);

--################################################################################################
-- Parameters


-- ############################### processes #################################################################

 
end STRUCTURE;
