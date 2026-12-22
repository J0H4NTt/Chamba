----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 2021/2022
-- Design Name: 
-- Module Name: CtrlSys - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: control algorithm top module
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
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity CtrlSys_UN_U_ZK is
    Port ( 
        i_clk, i_clk_10kHz : in std_logic;
        i_Clk_5MHz_Debug      : in std_logic; 
        i_Start : in std_logic;
        i_Regelungszyklus_Trigger : in std_logic;
        i_freigabe_PWM, i_reset_PLL : in std_logic;       --Steuersignale fuer die Regler
        
        i_I_Netz_alpha, i_I_Netz_beta  : in sfixed (10 downto -13);
        i_U_Netz_alpha, i_U_Netz_beta  : in sfixed (10 downto -13);
        i_I_C_1, i_I_C_2, i_I_C_3 : in sfixed (10 downto -13); -- Currents Grid (A)
        i_U_ZK : in sfixed (10 downto -13);
        i_I_d_Soll, i_I_q_Soll : in sfixed (10 downto -13); -- Gemessene Sollwerte in (V)
        i_U_Netz_1 : in sfixed (10 downto -13);
        
        o_mSa_1, o_mSa_2, o_mSb_1, o_mSb_2, o_mSc_1, o_mSc_2                    : out STD_LOGIC;
        o_theta_Netz : out sfixed (2 downto -21);
        o_freigabe_Discon : out std_logic;
        o_PLL_not_locked : out std_logic
        );
end CtrlSys_UN_U_ZK;

architecture STRUCTURE of CtrlSys_UN_U_ZK is



-- ################################################################################################
-- component declaration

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

component SVEPLL is
  Port ( 
    i_Clk     : in  STD_LOGIC; -- 100 MHz, da Regelungszyklus mit 20 us festgelegt ist!
    i_Reset   : in  STD_LOGIC; 
    i_Start   : in  STD_LOGIC;
    i_w_alpha : in  sfixed (10 downto -7);
    i_w_beta  : in  sfixed (10 downto -7);
    i_Wahl_Spannung : in std_logic_vector(2 downto 0);
    o_theta   : out sfixed (2 downto -21);
    o_Fertig  : out STD_LOGIC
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

--component Reset_Trigger_logic is
--Port ( 
--	i_clk		: in STD_LOGIC;
--	i_Start     : in STD_LOGIC;
--	i_Freigabe	: in STD_LOGIC;
--	o_Reset		: out STD_LOGIC;
--	o_Freigabe  : out STD_LOGIC;
--	o_Fertig	: out STD_LOGIC;
--	o_test : out std_logic_vector(2 downto 0)
--);
--end component;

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

component Strombegrenzung_Pythagoras is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_i_Soll_Komp_1  : in sfixed(10 downto -13); --A
    i_i_max     : in sfixed(10 downto -13); --A und nur positive Werte erlaubt
    o_i_max_Komp_2     : out sfixed (10 downto -13);
    o_Fertig    : out STD_LOGIC
  );
end component;

component Regler_ZK_Spannung is
  Generic(
	Wartezeit_sanft_Zuschalten_max : integer --Maximalwert fuer Zeit wo der Sollwert auf Startwert des Istwerts gehalten wird -> Bsp. 100000*0,1 ms = 10 s
  );
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Clk_5MHz_Deb : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    
    --i_Wartezeit_sanft_Zuschalten : in integer range 0 to Wartezeit_sanft_Zuschalten_max;
    --i_Offset_U_ZK_Zuschalten : in sfixed (10 downto -13);
    
    i_U_ZK_Soll  : in sfixed(10 downto -13);
    i_U_ZK : in sfixed(10 downto -13);
    i_U_ZK_gegl : in sfixed(10 downto -13);
    i_lim_d_flag : in STD_LOGIC;
    i_kp_U_ZK : in sfixed (-9 downto -19) := to_sfixed(-0.0002569326731159284,-9,-19);
    i_ki_U_ZK : in sfixed (-3 downto -13) := to_sfixed(-0.011113511480224,-3,-13);
    
    o_i_d_Soll : out sfixed(10 downto -13);
    o_Fertig    : out STD_LOGIC
  );
end component;

component Stromsollwertbegrenzung is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_i_d_Soll  : in sfixed(10 downto -13);
    i_i_q_Soll  : in sfixed(10 downto -13);
    i_i_d_max     : in sfixed(10 downto -13); --A und nur positive Werte erlaubt
    i_i_q_max     : in sfixed(10 downto -13); --A und nur positive Werte erlaubt
    o_i_d_Soll_lim      : out sfixed (10 downto -13);
    o_i_q_Soll_lim      : out sfixed (10 downto -13);
    o_lim_d_flag    : out STD_LOGIC;
    o_lim_q_flag    : out STD_LOGIC;
    o_Fertig    : out STD_LOGIC
  );
end component;

component Regler_Strom_Netz_dq is
Port(
	i_clk			: in  STD_LOGIC;
	i_clk_Debug		: in  STD_LOGIC;
	i_Reset			: in  STD_LOGIC;
	i_Start			: in  STD_LOGIC;
	
	i_kp : in sfixed ( 8 downto -1);
    i_ki : in sfixed (19 downto 5);
    --i_limVal : in integer range 0 to 1023;
	
	i_I_Soll_d, i_I_Soll_q : in sfixed (10 downto -13); --Netzstrme d,q
	i_I_Netz_d, i_I_Netz_q : in sfixed (10 downto -13); --Netzstrme d,q
	i_U_Netz_d, i_U_Netz_q : in sfixed (10 downto -13); --Netzspannungen d,q
	i_U_ZK : in sfixed (10 downto -13); --ZK-Spannung
	
	o_U_RM_d_soll	: out sfixed (10 downto -13);
	o_U_RM_q_soll	: out sfixed (10 downto -13);
	o_Fertig		: out STD_LOGIC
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

component ActiveDamping is
Port ( 
    i_clk                           : in std_logic;
    i_Reset                         : in  STD_LOGIC;
    i_Start                         : in  STD_LOGIC;
    i_kAD                           : in sfixed (10 downto -13);
    i_iC_1, i_iC_2, i_iC_3          : in sfixed (10 downto -13);
    o_u_a_des_AD,
    o_u_b_des_AD,
    o_u_c_des_AD                    : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
);
end component;

component Sum_AD_Contr is
Port ( 
    i_clk                           : in std_logic;
    i_Reset                         : in  STD_LOGIC;
    i_Start_AD                      : in  STD_LOGIC;
    i_Start_Control                      : in  STD_LOGIC;
    i_u_a_des_Controller,
    i_u_b_des_Controller,
    i_u_c_des_Controller            : in sfixed (10 downto -13);
    i_u_a_des_AD,
    i_u_b_des_AD,
    i_u_c_des_AD                    : in sfixed (10 downto -13);
    o_u_a_ges,
    o_u_b_ges,
    o_u_c_ges                    : out sfixed (10 downto -13);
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
        --Aktive Daempfung
        o_kAD : out sfixed (10 downto -13);
        -- Stromregler
        o_kp : out sfixed (8 downto -1);
        o_ki : out sfixed (19 downto 5);
        -- ZK-Regler
        o_kp_UZK : out sfixed (-9 downto -19);
        o_ki_UZK : out sfixed (-3 downto -13);
        o_limVal_i_Soll : out sfixed(10 downto -13);
        --PLL
        o_Wahl_Spannung_PLL : out std_logic_vector(2 downto 0)
    );
end component;

component Reglerparameter_fest_UN is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        --Aktive Daempfung
        o_kAD : out sfixed (10 downto -13);
        -- Stromregler
        o_kp : out sfixed (8 downto -1);
        o_ki : out sfixed (19 downto 5);
        -- ZK-Regler
        o_kp_UZK : out sfixed (-9 downto -19);
        o_ki_UZK : out sfixed (-3 downto -13);
        o_limVal_i_Soll : out sfixed(10 downto -13);
        --PLL
        o_Wahl_Spannung_PLL : out std_logic_vector(2 downto 0)
    );
end component;

component Debug_Contr_Netz is
    Port (
        i_clk : in STD_LOGIC;
        i_I_Netz_d     : in sfixed (10 downto -13);
        i_I_Netz_q     : in sfixed (10 downto -13);
        i_U_Netz_d     : in sfixed (10 downto -13);
        i_U_Netz_q     : in sfixed (10 downto -13);    
        i_I_Netz_alpha : in sfixed (10 downto -13);
        i_I_Netz_beta : in sfixed (10 downto -13);
        i_U_Netz_alpha : in sfixed (10 downto -13);
        i_U_Netz_beta : in sfixed (10 downto -13);
        i_U_a_Soll  : in sfixed (10 downto -13);
        i_U_b_Soll  : in sfixed (10 downto -13);
        i_U_c_Soll  : in sfixed (10 downto -13);
        i_U_AD_a_Soll  : in sfixed (10 downto -13);
        i_U_AD_b_Soll  : in sfixed (10 downto -13);
        i_U_AD_c_Soll  : in sfixed (10 downto -13);
        i_theta_PLL : in sfixed (2 downto -21);
        i_Trigger_Freigabe : in std_logic;
        i_Trigger_Start_HN : in std_logic;
	    i_Trigger_reset_Regler: in std_logic;
	    i_Trigger_freigabe_PWM : in std_logic
--        i_timer_Durchlauf_Ende : in std_logic;
--        i_Regelungszyklus_Trigger : in std_logic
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
i_I_d_Soll, i_I_q_Soll : in sfixed (10 downto -13);
i_U_Netz_1 : in sfixed (10 downto -13);

o_I_Netz_alpha, o_I_Netz_beta : out sfixed (10 downto -13);
o_U_ZK : out sfixed (10 downto -13);
o_U_Netz_alpha, o_U_Netz_beta : out sfixed (10 downto -13);
o_I_C_1, o_I_C_2, o_I_C_3 : out sfixed (10 downto -13);
o_I_d_Soll, o_I_q_Soll : out sfixed (10 downto -13);
o_U_Netz_1 : out sfixed (10 downto -13);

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

-- ################################################################################################
-- signal declaration

-- clocks and associated
signal clk, r_clk_10kHz : std_logic; 

-- signals from ADC
--signal I_Netz_1, I_Netz_2, I_Netz_3, U_Netz_1, U_Netz_2, U_Netz_3: sfixed (10 downto -13); -- BS 20210910
signal I_C_1, I_C_2, I_C_3, U_ZK, I_d_Soll, I_q_Soll : sfixed (10 downto -13); -- BS 20210910
signal r_I_Netz_alpha, r_I_Netz_beta : sfixed (10 downto -13); -- Currents Grid (A)
signal r_U_Netz_alpha, r_U_Netz_beta: sfixed (10 downto -13);  -- Voltages Grid (V)
signal U_Netz_1 : sfixed (10 downto -13);

-- state machine control signals
signal freigabe_PWM, halt_pwm, reset_Regler, rstSVPLL                            : std_logic;

--DQ_Transformationen
signal r_I_WR_d, r_I_WR_q : sfixed (10 downto -13):= (others=>'0'); --Nicht angeschlossen
signal r_I_Netz_d, r_I_Netz_q : sfixed (10 downto -13):= (others=>'0');
signal r_U_Netz_d, r_U_Netz_q : sfixed (10 downto -13):= (others=>'0');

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
signal r_alpha_soll : sfixed (10 downto -13) := to_sfixed(0, 10, -13); 
signal r_beta_soll  : sfixed (10 downto -13) := to_sfixed(0, 10, -13);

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
signal r_PLL_locked_thresh_U : sfixed (10 downto 0) := (others => '0'); --Spannungsbereich außerhalb wird PLL locked geprueft
signal r_PLL_is_locked : std_logic := '0';

--Timings
signal r_PWM_Rampe_HL_Wert : std_logic;
signal r_Start_Reading_Signals : std_logic;
signal r_Finish_Reading_Signals : std_logic;
signal r_Fertig_PLL : std_logic;
signal r_Fertig_locked : std_logic;
signal r_Fertig_dq : STD_LOGIC := '0';
signal r_Fertig_Reglerfreigabelogik : std_logic;

--signal r_Fertig_AWU : std_logic;
signal r_Fertig_ZK_Filter : STD_LOGIC := '0';
signal r_Fertig_vor_U_ZK_Regler : std_logic;
signal r_Fertig_Regler_U_ZK : std_logic;
signal r_Fertig_i_q_max_Ber : std_logic;
--signal r_Start_Begrenzung : std_logic;
--signal r_Fertig_lim_Strom_d : std_logic;
--signal r_Fertig_lim_Strom_q : std_logic;
signal r_Fertig_lim_Strom : std_logic;
signal r_Fertig_vor_Stromreg : std_logic;
signal r_Fertig_Regler_dq : STD_LOGIC := '0';
signal r_Fertig_AD : STD_LOGIC := '0';
signal r_Fertig_Rotation_dq_soll : STD_LOGIC := '0';
signal r_Fertig_Clarce_Inv : STD_LOGIC := '0';
signal r_Fertig_symmSin : STD_LOGIC := '0';
signal r_Fertig_AD_ges  : STD_LOGIC := '0';





-- ################################################################################################
-- component instantiation
begin

PLL_res_U_Netz_alpha : resize_sfixed
Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -13,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -7
)
Port map (
i_ab => r_U_Netz_alpha,
o_cd  => r_w_alpha
);

PLL_res_U_Netz_beta : resize_sfixed
Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -13,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -7
)
Port map (
i_ab => r_U_Netz_beta,
o_cd  => r_w_beta
);

PLL : SVEPLL
Port map ( 
    i_Clk     => clk,
    i_Reset   => rstSVPLL,
    i_Start   => r_Finish_Reading_Signals,
    i_w_alpha => r_w_alpha,
    i_w_beta  => r_w_beta,
    i_Wahl_Spannung => r_Wahl_Spannung_PLL,
    o_theta   => r_theta_PLL,
    o_Fertig  => r_Fertig_PLL
  );

DQ_Transf : DQ_Transformationen
Port map
( 
    i_Clk => clk,
    i_Reset => '0',
    i_Start => r_Fertig_PLL,--r_Finish_Reading_Signals,
    -- Input sf
    i_theta => r_theta_PLL,--r_ramp2pi,
    i_I_WR_alpha => to_sfixed(0,10,-13), --Nicht angeschlossen
    i_I_WR_beta => to_sfixed(0,10,-13), --Nicht angeschlossen
    i_I_Netz_alpha => r_I_Netz_alpha,
    i_I_Netz_beta => r_I_Netz_beta,
    i_U_Netz_alpha => r_U_Netz_alpha,
    i_U_Netz_beta => r_U_Netz_beta,
    --outputs
    o_I_WR_d => r_I_WR_d, --Nicht angeschlossen
    o_I_WR_q => r_I_WR_q, --Nicht angeschlossen
    o_I_Netz_d => r_I_Netz_d,
    o_I_Netz_q => r_I_Netz_q,
    o_U_Netz_d  => r_U_Netz_d,
    o_U_Netz_q  => r_U_Netz_q,
    --
    o_Fertig => r_Fertig_dq
);

Reset_Trig_Logic : Reset_Trigger_logic_V2
Port map ( 
	i_clk		=> clk,
	i_Start     => r_Finish_Reading_Signals,
	i_Freigabe	=> i_freigabe_PWM,
	o_Reset		=> reset_Regler,
	o_Freigabe_Regler  => freigabe_PWM,
	o_Freigabe_Discon  => o_freigabe_Discon,
	o_Fertig	=> r_Fertig_Reglerfreigabelogik
);

Fertig_Sammeln_vor_U_ZK_Regler : SR_latch_sum_2
Port map(
    i_clk   => i_Clk,
    i_S1    => r_Fertig_Reglerfreigabelogik,
    i_S2    => r_Fertig_ZK_Filter,
    o_Q     => r_Fertig_vor_U_ZK_Regler
);

U_ZK_Regler : Regler_ZK_Spannung
  Generic map(
	Wartezeit_sanft_Zuschalten_max => 100000 --Maximalwert fuer Zeit wo der Sollwert auf Startwert des Istwerts gehalten wird -> Bsp. 100000*0,1 ms = 10 s
  )
  Port map ( 
    i_Clk => clk,
    i_Clk_5MHz_Deb => i_Clk_5MHz_Debug,
    i_Reset => reset_Regler,
    i_Start => r_Fertig_vor_U_ZK_Regler,
    
    --i_Wartezeit_sanft_Zuschalten => r_Wartezeit_sanft_Zuschalten, --5s Einschaltzeit
    --i_Offset_U_ZK_Zuschalten => r_Offset_U_ZK_Zuschalten,
    
    i_U_ZK_Soll => r_U_ZK_Soll,
    i_U_ZK => U_ZK,
    i_U_ZK_gegl => U_ZK_gegl,
    i_lim_d_flag => r_lim_d_flag, 
    i_kp_U_ZK => r_kp_U_ZK,
    i_ki_U_ZK => r_ki_U_ZK,
    
    o_i_d_Soll => r_I_d_Soll,
    o_Fertig => r_Fertig_Regler_U_ZK
  );
  
Maximalstrom_i_Q : Strombegrenzung_Pythagoras
Port map ( 
    i_Clk => clk,
    i_Reset => reset_Regler,
    i_Start => r_Fertig_Regler_U_ZK,
    i_i_Soll_Komp_1 => r_I_d_Soll, --I_d_Soll,
    i_i_max => r_I_max, --Maximale Stromamplitude in A
    o_i_max_Komp_2 => r_I_max_q,
    o_Fertig => r_Fertig_i_q_max_Ber
);

Begrenzung_Stromsollw : Stromsollwertbegrenzung
  Port map ( 
    i_Clk => clk,
    i_Reset => reset_Regler,
    i_Start => r_Fertig_i_q_max_Ber,
    i_i_d_Soll => r_I_d_Soll,
    i_i_q_Soll => r_I_q_Soll,
    i_i_d_max => r_I_max,
    i_i_q_max => r_I_max_q,
    o_i_d_Soll_lim => r_I_d_Soll_lim,
    o_i_q_Soll_lim => r_I_q_Soll_lim,
    o_lim_d_flag => r_lim_d_flag,
    o_lim_q_flag => r_lim_q_flag,
    o_Fertig => r_Fertig_lim_Strom
  );

Fertig_Sammeln_vor_Stromreg : SR_latch_sum_2
Port map(
    i_clk   => i_Clk,
    i_S1    => r_Fertig_dq,
    i_S2    => r_Fertig_lim_Strom,
    o_Q     => r_Fertig_vor_Stromreg
);

Regler_I_Netz_dq : Regler_Strom_Netz_dq
Port map(
	i_clk			=> clk,
	i_clk_Debug		=> i_Clk_5MHz_Debug,
	i_Reset			=> reset_Regler,
	i_Start			=> r_Fertig_vor_Stromreg,
	
	i_kp => r_kp_man,
    i_ki => r_ki_man,
	
	i_I_Soll_d => r_I_d_Soll_lim,--I_d_Soll,
	i_I_Soll_q => r_I_q_Soll_lim,--I_q_Soll,
	
	i_I_Netz_d => r_I_Netz_d,
	i_I_Netz_q => r_I_Netz_q,
	i_U_Netz_d  => r_U_Netz_d,
	i_U_Netz_q  => r_U_Netz_q,
	i_U_ZK => U_ZK_gegl,
	
	o_U_RM_d_soll	=> r_U_RM_d_soll,
	o_U_RM_q_soll	=> r_U_RM_q_soll,
	o_Fertig		=> r_Fertig_Regler_dq
);

-- Start signal for the discrete control (ADC and PWM triangle sync)
sync_PWM_ADC : sync_PWM_ADC_Control 
port map
(
   -- inputs
   i_clk                => clk,
   i_ADC_Status         => i_Start,
   i_PWM_Rampe_HL_Wert  => r_PWM_Rampe_HL_Wert,
   o_Start_Calculation  => r_Start_Reading_Signals
 );
 
 --
AD : ActiveDamping 
port map
(
   -- inputs
    i_clk => clk,        
    i_Reset => '0',  
    i_Start => r_Finish_Reading_Signals,    
    i_kAD => r_kAD,          
    i_iC_1 => I_C_1,
    i_iC_2 => I_C_2,
    i_iC_3 => I_C_3,
    o_u_a_des_AD => r_u_1_des_AD,
    o_u_b_des_AD => r_u_2_des_AD,
    o_u_c_des_AD => r_u_3_des_AD,              
    o_Fertig => r_Fertig_AD
);

AD_Sum : Sum_AD_Contr
Port map ( 
    i_clk => clk,        
    i_Reset => '0',  
    i_Start_AD => r_Fertig_AD, 
    i_Start_Control => r_Fertig_symmSin, --r_Fertig_Clarce_Inv, 
    i_u_a_des_Controller => r_U_WR_sym_1,--r_U_WR_soll_1,
    i_u_b_des_Controller => r_U_WR_sym_2,--r_U_WR_soll_2,
    i_u_c_des_Controller => r_U_WR_sym_3,--r_U_WR_soll_3, 
    i_u_a_des_AD => r_u_1_des_AD,
    i_u_b_des_AD => r_u_2_des_AD,
    i_u_c_des_AD => r_u_3_des_AD,
    o_u_a_ges => r_u_soll_ges_1,
    o_u_b_ges => r_u_soll_ges_2,
    o_u_c_ges => r_u_soll_ges_3,
    o_Fertig => r_Fertig_AD_ges
);
 
-- ramp : ramp2pi 
--Port map ( 
--    i_clk_10kHz => r_clk_10kHz,
--    o_ramp2pi   => r_ramp2pi
--);
 
 KS_Rotation_Rueck : KS_Rotation
  Port map( 
    i_Clk     => clk,
    i_Reset   => reset_Regler,
    i_Start   => r_Fertig_Regler_dq,--r_Finish_Reading_Signals,--r_Regelungszyklus_Trigger,
    i_X       => r_U_RM_d_soll,--u_Soll_Fin,--r_d_soll,
    i_Y       => r_U_RM_q_soll,--v_Soll_Fin,--r_q_soll,
    i_theta   => r_theta_PLL,
    o_A       => r_alpha_soll,
    o_B       => r_beta_soll,
    o_Fertig  => r_Fertig_Rotation_dq_soll
  );
 
 Clarke_Inverse_abc_soll : Clarke_Inverse
  Port map( 
    i_Clk     => clk,
    i_Reset   => reset_Regler,
    i_Start   => r_Fertig_Rotation_dq_soll,
    i_X_alpha => r_alpha_soll,
    i_X_beta  => r_beta_soll,
    o_X_A     => r_U_WR_soll_1,
    o_X_B     => r_U_WR_soll_2,
    o_X_C     => r_U_WR_soll_3,
    o_Fertig  => r_Fertig_Clarce_Inv
  );
  
Symm_Sinus_Mod : thirdHarmonicInjection
Port map ( 
    i_clk  => clk,
    i_Reset => '0',
    i_Start => r_Fertig_Clarce_Inv,
    i_ua => r_U_WR_soll_1,
    i_ub => r_U_WR_soll_2,
    i_uc => r_U_WR_soll_3,
    o_ua => r_U_WR_sym_1,
    o_ub => r_U_WR_sym_2,
    o_uc => r_U_WR_sym_3,
    o_Fertig  => r_Fertig_symmSin
);

--Sollwerte
vio_Sollwerte : VIO_interface_Set_Values
Port map ( 
    i_Clk => clk,
    o_u_Soll => u_Soll_Fin,
    o_v_Soll => v_Soll_Fin,
    o_w_Soll => w_Soll_Fin
);

r_U_ZK_Soll <= u_Soll_Fin;
--r_I_q_Soll <= v_Soll_Fin;

--Reglerparameter
--vio_Controlpar : VIO_interface_Control_Par
--Port map ( 
--    i_Clk => clk,
--    o_kAD => r_kAD,
--    o_kp => r_kp_man,
--    o_ki => r_ki_man,
--    o_kp_UZK => r_kp_U_ZK,
--    o_ki_UZK => r_ki_U_ZK,
--    o_limVal_i_Soll => r_I_max,
--    o_Wahl_Spannung_PLL => r_Wahl_Spannung_PLL
--);

Reglerparameter_fest : Reglerparameter_fest_UN
Port map ( 
    i_Clk => clk,
    o_kAD => r_kAD,
    o_kp => r_kp_man,
    o_ki => r_ki_man,
    o_kp_UZK => r_kp_U_ZK,
    o_ki_UZK => r_ki_U_ZK,
    o_limVal_i_Soll => r_I_max,
    o_Wahl_Spannung_PLL => r_Wahl_Spannung_PLL
);

Debug_Meas_Values : Debug_Contr_Netz
Port map (
        i_clk => i_Clk_5MHz_Debug,
        
        i_I_Netz_d => r_I_Netz_d,
        i_I_Netz_q => r_I_Netz_q,
        i_U_Netz_d => r_U_Netz_d,
        i_U_Netz_q => r_U_Netz_q,        
        i_I_Netz_alpha => r_I_Netz_alpha,
        i_I_Netz_beta => r_I_Netz_beta,
        i_U_Netz_alpha => r_U_Netz_alpha,
        i_U_Netz_beta => r_U_Netz_beta,
        i_U_a_Soll => r_u_soll_ges_1,
        i_U_b_Soll => r_u_soll_ges_2,
        i_U_c_Soll => r_u_soll_ges_3,
        i_U_AD_a_Soll => r_u_1_des_AD,
        i_U_AD_b_Soll => r_u_2_des_AD,
        i_U_AD_c_Soll => r_u_3_des_AD,
        
        i_theta_PLL => r_theta_PLL,
        
        i_Trigger_Freigabe => i_freigabe_PWM,
        
        i_Trigger_Start_HN => i_freigabe_PWM,
	    i_Trigger_reset_Regler => reset_Regler,
	    i_Trigger_freigabe_PWM => freigabe_PWM
--        i_timer_Durchlauf_Ende => r_Fertig_symmSin,
--        i_Regelungszyklus_Trigger => i_Regelungszyklus_Trigger
);

-- ################################## PWM ############################################### 

-- pulse width modulation for a 2 level converter
PWM_2L : PWM_2L_ges                           -- Eingefgt BS 20210817
generic map(
g_zaehl_halb => 5000,
g_wechselsperr => 300
)--
port map
(
   -- inputs
   i_clk                => clk,    
   i_Start              => r_Fertig_AD_ges,       
   i_halt_ctrl          => halt_pwm,                     -- Anm_BS: Start- und Stopp-PWM noch passend zuordnen 20210817
   i_r_a                => r_u_soll_ges_1,--r_U_WR_soll_1,--u_Soll_Fin,
   i_r_b                => r_u_soll_ges_2,--r_U_WR_soll_2,--v_Soll_Fin,
   i_r_c                => r_u_soll_ges_3,--r_U_WR_soll_3,--w_Soll_Fin,
   i_u_ZK               => U_ZK_gegl,--iU_ZK_transf,  -- Anm_BS: Eingelesene ZK-Spannung noch passend zuordnen 20210817
   -- outputs
   o_SHa                => Sa1_VBA,
   o_SLa                => Sa2_VBA,
   o_SHb                => Sb1_VBA,
   o_SLb                => Sb2_VBA,
   o_SHc                => Sc1_VBA,
   o_SLc                => Sc2_VBA,
   
   o_Dreieckref_HL => r_PWM_Rampe_HL_Wert
   
);

SH : Sample_Hold
Port map ( 
i_clk => clk,
i_Reset => '0',
i_Start => r_Start_Reading_Signals,
i_I_Netz_alpha => i_I_Netz_alpha,
i_I_Netz_beta => i_I_Netz_beta,
i_U_ZK => i_U_ZK,
i_U_Netz_alpha => i_U_Netz_alpha,
i_U_Netz_beta => i_U_Netz_beta,
i_I_C_1 => i_I_C_1,
i_I_C_2 => i_I_C_2,
i_I_C_3 => i_I_C_3,
i_I_d_Soll => i_I_d_Soll,
i_I_q_Soll => i_I_q_Soll,
i_U_Netz_1 => i_U_Netz_1,
o_I_Netz_alpha => r_I_Netz_alpha,
o_I_Netz_beta => r_I_Netz_beta,
o_U_ZK => U_ZK,
o_U_Netz_alpha => r_U_Netz_alpha,
o_U_Netz_beta => r_U_Netz_beta,
o_I_C_1 => I_C_1,
o_I_C_2 => I_C_2,
o_I_C_3 => I_C_3,
o_I_d_Soll => I_d_Soll,
o_I_q_Soll => I_q_Soll,
o_U_Netz_1 => U_Netz_1,
o_Fertig => r_Finish_Reading_Signals
);
r_I_q_Soll <= I_q_Soll;

U_ZK_1_Tiefpass : Tiefpass_generic
generic map(
    in_from     => 10,
    in_downto   => -13,
    out_from    => 10,
    out_downto  => -13,
    i_T         => to_sfixed(0.00031830989, 0, -32),
    i_T_sampling  => to_sfixed (0.0001, 0, -32)
)
Port map( 
    i_clk       => clk,
    i_Start     => r_Finish_Reading_Signals,
    i_Reset     => '0', --Kein Reset da U_ZK dauerhaft anliegt
    i_sig       => U_ZK,
    o_filtered  => U_ZK_gegl,
    o_Fertig    => r_Fertig_ZK_Filter
);

PLL_locked_1 : PLL_locked_pipeline
generic map(
    decimalBits_theta    => 2,
    fractionalBits_theta => -21,
    decimalBits_U_N_1    => 10,
    fractionalBits_U_N_1 => -13
    )
Port map (
    i_clk 		    => clk,
    i_PLL_theta     => r_theta_PLL,
    i_U_N           => U_Netz_1,
    i_threshold_U_N => r_PLL_locked_thresh_U,
    i_start => r_Fertig_PLL,
    o_PLL_is_locked => r_PLL_is_locked,
    o_Fertig => r_Fertig_locked --Nicht weiter verwendet
);

-- ################################## END PWM ############################################### 
  
    
-- ################################################################################################
-- signal assignment

-- clock
clk <= i_clk;
r_clk_10kHz <= i_clk_10kHz;

-- read controlling signals
halt_pwm <= not freigabe_PWM;     --BS 20210902
rstSVPLL <= i_reset_PLL;     --BS 20210902

-- connect 6S switching signals to main outputs:
o_mSa_1 <= Sa1_VBA;         
o_mSa_2 <= Sa2_VBA;         
o_mSb_1 <= Sb1_VBA;         
o_mSb_2 <= Sb2_VBA;         
o_mSc_1 <= Sc1_VBA;         
o_mSc_2 <= Sc2_VBA;         

--Ausgabe des Phasenwinkels der PLL
o_theta_Netz <= r_theta_PLL;

--PLL locked
o_PLL_not_locked <= not r_PLL_is_locked;
r_PLL_locked_thresh_U <= to_sfixed(130,10,0);

--################################################################################################
-- Parameters


-- ############################### processes #################################################################

 
end STRUCTURE;
