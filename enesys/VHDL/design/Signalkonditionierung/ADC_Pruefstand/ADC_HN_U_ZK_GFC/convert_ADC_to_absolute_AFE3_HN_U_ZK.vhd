----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz, Yusuf B. Kuecuek
-- 
-- Create Date: 16.12.2021 20:39:35
-- Design Name: 
-- Module Name: convert_ADC_to_absolute - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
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

-- synthesis, implementaion and bitstream generation work with this
use ieee.fixed_pkg.all;

-- according to ug900, this should be used for simulation
--library ieee_proposed;
--use ieee_proposed.fixed_pkg.all;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity convert_ADC_to_absolute_AFE3_HN_U_ZK is
  Port ( 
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
end convert_ADC_to_absolute_AFE3_HN_U_ZK;

architecture Behavioral of convert_ADC_to_absolute_AFE3_HN_U_ZK is

-- ################################################################################################################
-- component declaration

component signal_conversion_1ph_startFertig is
    Generic (
        in_sig_range_from       : integer;
        in_sig_range_to         : integer;
        in_sig_width            : integer;
        in_factor_digits_left   : integer;
        in_factor_digits_right  : integer;
        out_sig_digits_left     : integer;
        out_sig_digits_right    : integer
    );
    Port ( 
        i_clk                   : in STD_LOGIC;
        i_signal_int            : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert
        i_factor_sf             : in sfixed (in_factor_digits_left downto in_factor_digits_right);      --Multiplikator
		i_start					: in STD_LOGIC;
        o_absolute_value_sf     : out sfixed (out_sig_digits_left downto out_sig_digits_right);
		o_fertig				: out STD_LOGIC
    );
end component; 


component signal_conversion_3ph_2inputs_startFertig is
    Generic (
        in_sig_range_from       : integer;
        in_sig_range_to         : integer;
        in_sig_width            : integer;
        in_factor_digits_left   : integer;
        in_factor_digits_right  : integer;
        out_sig_digits_left     : integer;
        out_sig_digits_right    : integer
    );
    Port ( 
        i_clk                   : in STD_LOGIC;
        i_signal1_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 1
        i_signal2_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 2
        i_factor_sf             : in sfixed (in_factor_digits_left downto in_factor_digits_right);      --Multiplikator
        i_start					: in STD_LOGIC;
        o_absolute_value1_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value2_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value3_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_fertig				: out STD_LOGIC
    );
end component;

component signal_conversion_3ph_2inputs_2Faktoren_startFertig is
    Generic (
        in_sig_range_from       : integer;
        in_sig_range_to         : integer;
        in_sig_width            : integer;
        in_factor_digits_left   : integer;
        in_factor_digits_right  : integer;
        out_sig_digits_left     : integer;
        out_sig_digits_right    : integer
    );
    Port ( 
        i_clk                   : in STD_LOGIC;
        i_signal1_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 1
        i_signal2_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 2
        i_factor_sf_1             : in sfixed (in_factor_digits_left downto in_factor_digits_right);      --Multiplikator
        i_factor_sf_2             : in sfixed (in_factor_digits_left downto in_factor_digits_right);      --Multiplikator
        i_start                 : in STD_Logic;
        o_absolute_value1_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value2_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value3_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_fertig                : out STD_LOGIC
    );
end component;


component signal_conversion_3ph_3inputs_startFertig is
    Generic (
        in_sig_range_from       : integer;
        in_sig_range_to         : integer;
        in_sig_width            : integer;
        in_factor_digits_left   : integer;
        in_factor_digits_right  : integer;
        out_sig_digits_left     : integer;
        out_sig_digits_right    : integer
    );
    Port ( 
        i_clk                   : in STD_LOGIC;
        i_signal1_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 1
        i_signal2_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 2
        i_signal3_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 3
        i_factor_sf             : in sfixed (in_factor_digits_left downto in_factor_digits_right);      --Multiplikator
        i_start                 : in STD_LOGIC;
        o_absolute_value1_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value2_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value3_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_fertig                : out STD_LOGIC
        );
end component;


component signal_offsetfrei is
    Generic (
        in_sig_range_from       : integer;
        in_sig_range_to         : integer
    );
    Port (
        i_clk                   : in STD_LOGIC;
		i_start					: in STD_LOGIC;
        i_signal                : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert
        i_offset                : in integer range in_sig_range_from to in_sig_range_to;     --Offset (Additiv)
        o_signal                : out integer range in_sig_range_from to in_sig_range_to;     --Ausgangswert
        o_fertig                : out STD_LOGIC
    );

end component;

component SR_latch_sum_11 is
  Port ( 
  i_clk : in std_logic;
  i_in_1  : in std_logic;
  i_in_2  : in std_logic;
  i_in_3  : in std_logic;
  i_in_4  : in std_logic;
  i_in_5  : in std_logic;
  i_in_6  : in std_logic;
  i_in_7  : in std_logic;
  i_in_8  : in std_logic;
  i_in_9  : in std_logic;
  i_in_10 : in std_logic;
  i_in_11 : in std_logic;
  o_Q   : out std_logic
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
--# SIGNALE #

--Offsets und Faktoren einstellen
signal c_offset_IL_1 : integer range -8192 to 8191 := 0; --I_UN_1
signal c_offset_IL_2 : integer range -8192 to 8191 := 1; --I_UN_2
signal c_offset_IL_3 : integer range -8192 to 8191 := -1; --I_UN_3
signal c_fakt_I_UN_1_2_3 : sfixed(10 downto -13) := to_sfixed(0.016817914,10,-13);

signal c_offset_IL_4 : integer range -8192 to 8191 := 2; --I_HN_1
signal c_offset_IL_5 : integer range -8192 to 8191 := 0; --I_HN_2
signal c_fakt_I_HN_1_2 : sfixed(10 downto -13) := to_sfixed(0.016646148,10,-13);

signal c_offset_UL_1 : integer range -8192 to 8191 := 21; --U_a_Soll (Messung BS 19.03.2025)
--signal c_faktor_I_D_Soll_HN : sfixed(10 downto -13) := to_sfixed(0.00684898058,10,-13);
signal c_offset_UL_2 : integer range -8192 to 8191 := 21; --U_b_Soll (Messung BS 19.03.2025)
--signal c_faktor_I_Q_Soll_HN : sfixed(10 downto -13) := to_sfixed(0.00684898058,10,-13);
--signal c_faktor_U_Soll : sfixed(10 downto -13) := to_sfixed(0.05179637025,10,-13); --300*sqrt(2)/8191
--signal c_faktor_U_Soll : sfixed(10 downto -13) := to_sfixed(0.049308948207526,10,-13); --(300*sqrt(2)/8191)/Faktor; Faktor = 1.050445652


signal c_offset_UL_3 : integer range -8192 to 8191 := -9; --U_UN_12
signal c_offset_UL_4 : integer range -8192 to 8191 := 27; --U_UN_23
signal c_fakt_U_UN_12_23 : sfixed(10 downto -13) := to_sfixed(0.092667389,10,-13);

signal c_offset_N_U : integer range -8192 to 8191 := -11; --U_ZK
signal c_faktor_U_ZK : sfixed(10 downto -13) := to_sfixed(0.117382038435389,10,-13);

signal c_offset_UL_5 : integer range -8192 to 8191 := 31; --U_HN_12
signal c_offset_UL_6 : integer range -8192 to 8191 := 28; --U_HN_23
signal c_fakt_U_HN_12_23 : sfixed(10 downto -13) := to_sfixed(0.093095662,10,-13);

signal c_offset_M_U : integer range -8192 to 8191 := 10; --I_C_UN_1
signal c_offset_IL_6 : integer range -8192 to 8191 := 2; --I_C_UN_2
signal c_fakt_I_C_UN_1 : sfixed(10 downto -13) := to_sfixed(0.006109178,10,-13);
signal c_fakt_I_C_UN_2 : sfixed(10 downto -13) := to_sfixed(0.017305538,10,-13);

signal c_offset_ana_3 : integer range -8192 to 8191 := 10; --I_C_HN_1
signal c_offset_ana_4 : integer range -8192 to 8191 := 10; --I_C_HN_2
signal c_fakt_I_C_HN_1_2 : sfixed(10 downto -13) := to_sfixed(0.0059845,10,-13);

signal c_offset_temp_1 : integer range 0 to 1023 := 0; --temp1
signal c_faktor_temp_1 : sfixed(10 downto -13) := to_sfixed(0.25,10,-13); --r_i_d_Limit_HN: 70A/1023 --Wenn Skalierung über die Digitale Schnittstelle einfach durch 2 Teilen

signal c_offset_temp_2 : integer range 0 to 1023 := 0; --temp2
signal c_faktor_temp_2 : sfixed(10 downto -13) := to_sfixed(0.09784735812,10,-13);

--Signale Analoge Sollwerteingaenge
signal r_U_Soll_UN_1 : sfixed (10 downto -13):= to_sfixed(0,10,-13);
signal r_U_Soll_UN_2 : sfixed (10 downto -13):= to_sfixed(0,10,-13);
signal r_U_Soll_UN_3 : sfixed (10 downto -13):= to_sfixed(0,10,-13);

--Signale Sollwerteingaben ueber uC
signal r_i_d_Limit_HN : sfixed (10 downto -13);


-- signale von ADC zu Berechnungen
signal r_UL_4, r_UL_5, r_UL_6, r_UL_1, r_UL_2, r_UL_3, r_ana_3, r_ana_4   : integer range -8192 to 8191 := 0; -- ADC1. Bezeichnung auf Mutterplatine
signal r_N_U , r_M_U, r_IL_1, r_IL_2, r_IL_3, r_IL_4, r_IL_5, r_IL_6    : integer range -8192 to 8191 := 0; -- ADC2. Bezeichnung auf Mutterplatine

--Signale vom uC
signal r_temp_1, r_temp_2 : integer range 0 to 1023;

-- signale von ADC offsetfrei
signal r_UL_4_osf, r_UL_5_osf, r_UL_6_osf, r_UL_1_osf, r_UL_2_osf, r_UL_3_osf, r_ana_3_osf, r_ana_4_osf   : integer range -8192 to 8191 := 0; -- ADC1. Bezeichnung auf Mutterplatine
signal r_N_U_osf , r_M_U_osf, r_IL_1_osf, r_IL_2_osf, r_IL_3_osf, r_IL_4_osf, r_IL_5_osf, r_IL_6_osf    : integer range -8192 to 8191 := 0; -- ADC2. Bezeichnung auf Mutterplatine

-- Signale vom uC offsetfrei
signal r_temp_1_osf, r_temp_2_osf   : integer range -8192 to 8191 := 0;

-- signale nach Berechnung
signal r_I_HN_1, r_I_HN_2, r_I_HN_3, r_I_UN_1, r_I_UN_2, r_I_UN_3, r_I_C_HN_1, r_I_C_HN_2, r_I_C_HN_3, r_I_C_UN_1, r_I_C_UN_2, r_I_C_UN_3 : sfixed (10 downto -13) := to_sfixed(0.0,10,-13);
signal r_U_HN_12, r_U_HN_23, r_U_HN_31, r_U_UN_12, r_U_UN_23, r_U_UN_31, r_U_ZK : sfixed (10 downto -13) := to_sfixed(0.0,10,-13);
signal r_I_d_Soll_HN, r_I_q_Soll_HN : sfixed (10 downto -13) := to_sfixed(0.0,10,-13);
signal r_I_d_Soll_UN, r_I_q_Soll_UN : sfixed (10 downto -13) := to_sfixed(0.0,10,-13);


-- Ba Schierholz
signal r_I_PCC_ref_alpha_UN, r_I_PCC_ref_beta_UN :  sfixed (10 downto -13) :=to_sfixed(0.0,10,-13);
signal r_U_WR_ref_alpha_UN, r_U_WR_ref_beta_UN  : sfixed (10 downto -13) :=to_sfixed(0.0,10,-13);
--signal r_U_PLL_ver_alpha, r_U_PLL_ver_beta : sfixed (10 downto -13) := to_sfixed(0.0,10,-13);
        
signal c_faktor_U_Soll : sfixed (10 downto -13) := to_sfixed(0.05179637025,10,-13); --(300*sqrt(2)/8191)/Faktor;
signal c_faktor_I_Soll : sfixed (10 downto -13) := to_sfixed(0.01035927405,10,-13); -- (60*sqrt(2)/8191) Faktor zur Umrichtung
        
-- Entity Signale
signal r_clk, r_Fertig            : STD_LOGIC := '0';

--Fertig signale _osf
signal r_Fertig_1_osf : std_logic;
signal r_Fertig_2_osf : std_logic;
signal r_Fertig_3_osf : std_logic;
signal r_Fertig_4_osf : std_logic;
signal r_Fertig_5_osf : std_logic;
signal r_Fertig_6_osf : std_logic;
signal r_Fertig_7_osf : std_logic;
signal r_Fertig_8_osf : std_logic;
signal r_Fertig_9_osf : std_logic;
signal r_Fertig_10_osf : std_logic;
signal r_Fertig_11_osf : std_logic;
signal r_Fertig_12_osf : std_logic;
signal r_Fertig_13_osf : std_logic;
signal r_Fertig_14_osf : std_logic;
signal r_Fertig_15_osf : std_logic;
signal r_Fertig_16_osf : std_logic;
signal r_Fertig_17_osf : std_logic;
signal r_Fertig_18_osf : std_logic;

--Start signale
signal r_Start_1 : std_logic;
signal r_Start_2 : std_logic;
signal r_Start_3 : std_logic;
signal r_Start_4 : std_logic;
signal r_Start_5 : std_logic;
signal r_Start_6 : std_logic;
signal r_Start_7 : std_logic;
signal r_Start_8 : std_logic;
signal r_Start_9 : std_logic;
signal r_Start_10 : std_logic;
signal r_Start_11 : std_logic;
signal r_Start_34 : std_logic;

--Fertig signale
signal r_Fertig_1 : std_logic;
signal r_Fertig_2 : std_logic;
signal r_Fertig_3 : std_logic;
signal r_Fertig_4 : std_logic;
signal r_Fertig_5 : std_logic;
signal r_Fertig_6 : std_logic;
signal r_Fertig_7 : std_logic;
signal r_Fertig_8 : std_logic;
signal r_Fertig_9 : std_logic;
signal r_Fertig_10 : std_logic;
signal r_Fertig_11 : std_logic;


-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
                     S_WARTE,
                     S_FERTIG 
                    );
signal r_state, r_next_state : state_type   := S_WARTE_START;


-- ################################################################################################################
--# INSTANZEN #
begin

------- r_IL_1, r_IL_2, r_IL_3 -> r_I_UN_1, r_I_UN_2, r_I_UN_3

IL_1_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_1,
    i_offset                    => c_offset_IL_1,
    o_signal                    => r_IL_1_osf,
    o_fertig                    => r_fertig_1_osf
);

IL_2_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_2,
    i_offset                    => c_offset_IL_2,
    o_signal                    => r_IL_2_osf,
    o_fertig                    => r_fertig_2_osf
);

IL_3_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_3,
    i_offset                    => c_offset_IL_3,
    o_signal                    => r_IL_3_osf,
    o_fertig                    => r_fertig_3_osf
);

I_UN_Latch : SR_latch_sum_3
    port map (
    i_clk                       => r_clk,
    i_in_1                      => r_fertig_1_osf,
    i_in_2                      => r_fertig_2_osf,
    i_in_3                      => r_fertig_3_osf,
    o_Q                         => r_Start_1
);

I_UN_signal_conversion_3ph_3inputs : signal_conversion_3ph_3inputs_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal1_int               => r_IL_1_osf,
    i_signal2_int               => r_IL_2_osf,
    i_signal3_int               => r_IL_3_osf,
    i_factor_sf                 => c_fakt_I_UN_1_2_3,
    i_start                     => r_Start_1,
    o_absolute_value1_sf        => r_I_UN_1,
    o_absolute_value2_sf        => r_I_UN_2,
    o_absolute_value3_sf        => r_I_UN_3,
    o_Fertig                    => r_Fertig_1
);


-------- r_IL_4, r_IL_5 -> r_I_HN_1, r_I_HN_2

IL_4_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_4,
    i_offset                    => c_offset_IL_4,
    o_signal                    => r_IL_4_osf,
    o_fertig                    => r_fertig_4_osf
);

IL_5_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_5,
    i_offset                    => c_offset_IL_5,
    o_signal                    => r_IL_5_osf,
    o_fertig                    => r_fertig_5_osf
);

I_HN_Latch : SR_latch_sum_2
port map (
    i_clk                       => r_clk,
    i_S1                      => r_fertig_4_osf,
    i_S2                      => r_fertig_5_osf,
    o_Q                         => r_Start_2
);

I_HN_signal_conversion_3ph_2inputs : signal_conversion_3ph_2inputs_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal1_int               => r_IL_4_osf,
    i_signal2_int               => r_IL_5_osf,
    i_factor_sf                 => c_fakt_I_HN_1_2,
    i_start                     => r_Start_2,
    o_absolute_value1_sf        => r_I_HN_1,
    o_absolute_value2_sf        => r_I_HN_2,
    o_absolute_value3_sf        => r_I_HN_3,
    o_Fertig                    => r_Fertig_2
);

------------ r_UL_1 -> r_U_Soll_UN_1, r_UL_2 -> r_U_Soll_UN_2,

UL_1_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_1,
    i_offset                    => c_offset_UL_1,
    o_signal                    => r_UL_1_osf,
    o_fertig                    => r_fertig_6_osf
);

r_start_3 <= r_fertig_6_osf;

UL_2_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_2,
    i_offset                    => c_offset_UL_2,
    o_signal                    => r_UL_2_osf,
    o_fertig                    => r_fertig_7_osf
);

r_start_4 <= r_fertig_7_osf;

Sammle_Fertig_RT_Uebertrag : SR_latch_sum_2
  Port map ( 
  i_clk => r_clk,
  i_S1  => r_Fertig_3,
  i_S2  => r_Fertig_4,
  o_Q   => r_Fertig_11
  );
  
--U_UN_Soll_conversion_3ph_2inputs : signal_conversion_3ph_2inputs_startFertig
--generic map (
--    in_sig_range_from           => -8192,
--    in_sig_range_to             => 8191,
--    in_sig_width                => 14,
--    in_factor_digits_left       => 10,
--    in_factor_digits_right      => -13,
--    out_sig_digits_left         => 10,
--    out_sig_digits_right        => -13
--)                                
--port map (                       
--    i_clk                       => r_clk,
--    i_signal1_int               => r_UL_1_osf,
--    i_signal2_int               => r_UL_2_osf,
--    i_factor_sf                 => c_faktor_U_Soll,
--    i_start                     => r_Start_34,
--    o_absolute_value1_sf        => r_U_Soll_UN_1,
--    o_absolute_value2_sf        => r_U_Soll_UN_2,
--    o_absolute_value3_sf        => r_U_Soll_UN_3,
--    o_Fertig                    => r_Fertig_3
--);
--I_D_Soll_UN_signal_conversion_1ph : signal_conversion_1ph_startFertig
U_WR_alpha_Component : signal_conversion_1ph_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal_int                => r_UL_1_osf,
    i_factor_sf                 => c_faktor_U_Soll, --c_faktor_U_Soll, --c_faktor_I_D_Soll_HN, --to_sfixed(0.00684898058,10,-13),
    i_start                     => r_Start_3,
    o_absolute_value_sf         => r_U_WR_ref_alpha_UN, --r_I_d_Soll_UN, 
    o_Fertig                    => r_Fertig_3
);

U_WR_beta_Component : signal_conversion_1ph_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal_int                => r_UL_2_osf,
    i_factor_sf                 => c_faktor_U_Soll, --c_faktor_U_Soll, --c_faktor_I_D_Soll_HN, --to_sfixed(0.00684898058,10,-13),
    i_start                     => r_Start_4,
    o_absolute_value_sf         => r_U_WR_ref_beta_UN, --r_I_d_Soll_UN, 
    o_Fertig                    => r_fertig_4
);

--I_Q_Soll_HN_signal_conversion_1ph : signal_conversion_1ph_startFertig
--I_PCC_ref_beta_signal_conversion_1ph : signal_conversion_1ph_startFertig
--generic map (
--    in_sig_range_from           => -8192,
--    in_sig_range_to             => 8191,
--    in_sig_width                => 14,
--    in_factor_digits_left       => 10,
--    in_factor_digits_right      => -13,
--    out_sig_digits_left         => 10,
--    out_sig_digits_right        => -13
--)                                
--port map (                       
--    i_clk                       => r_clk,
--    i_signal_int                => r_UL_2_osf,
--    i_factor_sf                 => c_faktor_I_Soll, --c_faktor_U_Soll, --c_faktor_I_Q_Soll_HN, --to_sfixed(0.00684898058,10,-13),
--    i_start                     => r_Start_4,
--    o_absolute_value_sf         => r_I_PCC_ref_beta_UN, -- r_I_q_Soll_UN, 
--    o_Fertig                    => r_Fertig_4
--);

									 
			 
				 
					 
					 
					 
	
  
--U_PLL_ver_alpha_db_signal_conversion_1ph : signal_conversion_1ph_startFertig
--generic map (
--    in_sig_range_from           => -8192,
--    in_sig_range_to             => 8191,
--    in_sig_width                => 14,
--    in_factor_digits_left       => 10,
--    in_factor_digits_right      => -13,
--    out_sig_digits_left         => 10,
--    out_sig_digits_right        => -13
--)                                
--port map (                       
--    i_clk                       => r_clk,
--    i_signal_int                => r_UL_1_osf,
--    i_factor_sf                 => c_faktor_U_Soll, --c_faktor_I_D_Soll_HN, --to_sfixed(0.00684898058,10,-13),
												   
--    i_start                     => r_Start_3,
--    o_absolute_value_sf         => r_U_PLL_ver_alpha, --r_I_d_Soll_UN, 
--    o_Fertig                    => open
												 
											 
--);
--U_PLL_ver_beta_db_signal_conversion_1ph : signal_conversion_1ph_startFertig
--generic map (
--    in_sig_range_from           => -8192,
--    in_sig_range_to             => 8191,
--    in_sig_width                => 14,
--    in_factor_digits_left       => 10,
--    in_factor_digits_right      => -13,
--    out_sig_digits_left         => 10,
--    out_sig_digits_right        => -13
--)                                
--port map (                       
--    i_clk                       => r_clk,
--    i_signal_int                => r_UL_2_osf,
--    i_factor_sf                 => c_faktor_U_Soll, --c_faktor_I_D_Soll_HN, --to_sfixed(0.00684898058,10,-13),
--    i_start                     => r_Start_3,
--    o_absolute_value_sf         => r_U_PLL_ver_beta, --r_I_d_Soll_UN, 
--    o_Fertig                    => open
--);							 

--r_Fertig_4 <= r_Fertig_3;

--I_D_Soll_UN_signal_conversion_1ph : signal_conversion_1ph_startFertig
--generic map (
--    in_sig_range_from           => -8192,
--    in_sig_range_to             => 8191,
--    in_sig_width                => 14,
--    in_factor_digits_left       => 10,
--    in_factor_digits_right      => -13,
--    out_sig_digits_left         => 10,
--    out_sig_digits_right        => -13
--)                                
--port map (                       
--    i_clk                       => r_clk,
--    i_signal_int                => r_UL_1_osf,
--    i_factor_sf                 => c_faktor_I_D_Soll_HN, --to_sfixed(0.00684898058,10,-13),
--    i_start                     => r_Start_3,
--    o_absolute_value_sf         => r_I_d_Soll_UN,
--    o_Fertig                    => r_Fertig_3
--);


--I_Q_Soll_HN_signal_conversion_1ph : signal_conversion_1ph_startFertig
--generic map (
--    in_sig_range_from           => -8192,
--    in_sig_range_to             => 8191,
--    in_sig_width                => 14,
--    in_factor_digits_left       => 10,
--    in_factor_digits_right      => -13,
--    out_sig_digits_left         => 10,
--    out_sig_digits_right        => -13
--)                                
--port map (                       
--    i_clk                       => r_clk,
--    i_signal_int                => r_UL_2_osf,
--    i_factor_sf                 => c_faktor_I_Q_Soll_HN, --to_sfixed(0.00684898058,10,-13),
--    i_start                     => r_Start_4,
--    o_absolute_value_sf         => r_I_q_Soll_UN,
--    o_Fertig                    => r_Fertig_4
--);


--------------------- r_UL_3, r_UL_4 -> U_UN_12, U_UN_23
UL_3_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_3,
    i_offset                    => c_offset_UL_3,
    o_signal                    => r_UL_3_osf,
    o_fertig                    => r_fertig_8_osf
);

UL_4_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_4,
    i_offset                    => c_offset_UL_4,
    o_signal                    => r_UL_4_osf,
    o_fertig                    => r_fertig_9_osf
);

U_UN_Latch : SR_latch_sum_2
    port map (
    i_clk                       => r_clk,
    i_S1                      => r_fertig_8_osf,
    i_S2                      => r_fertig_9_osf,
    o_Q                         => r_Start_5
);

U_UN_signal_conversion_3ph_2inputs : signal_conversion_3ph_2inputs_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal1_int               => r_UL_3_osf,
    i_signal2_int               => r_UL_4_osf,
    i_factor_sf                 => c_fakt_U_UN_12_23, --to_sfixed(0.092667389,10,-13),
    i_start                     => r_Start_5,
    o_absolute_value1_sf        => r_U_UN_12,
    o_absolute_value2_sf        => r_U_UN_23,
    o_absolute_value3_sf        => r_U_UN_31,
    o_Fertig                    => r_Fertig_5
);


------------------- r_N_U -> U_ZK

N_U_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_N_U,
    i_offset                    => c_offset_N_U,
    o_signal                    => r_N_U_osf,
    o_fertig                    => r_fertig_10_osf
);

r_start_6 <= r_fertig_10_osf;

U_ZK_signal_conversion_1ph : signal_conversion_1ph_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal_int                => r_N_U_osf,
    i_factor_sf                 => c_faktor_U_ZK, --to_sfixed(0.113372093023,10,-13),
    i_start                     => r_start_6,
    o_absolute_value_sf         => r_U_ZK,
    o_Fertig                    => r_Fertig_6
);


-------------------------------- r_UL_5, r_UL_6 -> U_HN_12, U_HN_23

UL_5_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_5,
    i_offset                    => c_offset_UL_5,
    o_signal                    => r_UL_5_osf,
    o_fertig                    => r_fertig_11_osf
);

UL_6_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_6,
    i_offset                    => c_offset_UL_6,
    o_signal                    => r_UL_6_osf,
    o_fertig                    => r_fertig_12_osf
);

U_HN_Latch : SR_latch_sum_2
    port map (
    i_clk                       => r_clk,
    i_S1                      => r_fertig_11_osf,
    i_S2                      => r_fertig_12_osf,
    o_Q                         => r_Start_7
);

U_HN_signal_conversion_3ph_2inputs : signal_conversion_3ph_2inputs_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal1_int               => r_UL_5_osf,
    i_signal2_int               => r_UL_6_osf,
    i_factor_sf                 => c_fakt_U_HN_12_23, --to_sfixed(0.093095662,10,-13),
    i_start                     => r_Start_7,
    o_absolute_value1_sf        => r_U_HN_12,
    o_absolute_value2_sf        => r_U_HN_23,
    o_absolute_value3_sf        => r_U_HN_31,
    o_Fertig                    => r_Fertig_7
);


--------------------------------- M_U und IL_6 -> I_C_UN_1, I_C_UN_2

M_U_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_M_U,
    i_offset                    => c_offset_M_U,
    o_signal                    => r_M_U_osf,
    o_fertig                    => r_fertig_13_osf
);

I_L_6_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_6,
    i_offset                    => c_offset_IL_6,
    o_signal                    => r_IL_6_osf,
    o_fertig                    => r_fertig_14_osf
);

I_C_UN_Latch : SR_latch_sum_2
    port map (
    i_clk                       => r_clk,
    i_S1                        => r_fertig_13_osf,
    i_S2                        => r_fertig_14_osf,
    o_Q                         => r_Start_8
);


I_C_UN_signal_conversion_3ph_2inputs : signal_conversion_3ph_2inputs_2Faktoren_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal1_int               => r_M_U_osf,
    i_signal2_int               => r_IL_6_osf,
    i_factor_sf_1               => c_fakt_I_C_UN_1, --to_sfixed(0.006104261,10,-13),
    i_factor_sf_2               => c_fakt_I_C_UN_2, --to_sfixed(0.017235057,10,-13),
    i_start                     => r_Start_8,
    o_absolute_value1_sf        => r_I_C_UN_1,
    o_absolute_value2_sf        => r_I_C_UN_2,
    o_absolute_value3_sf        => r_I_C_UN_3,
    o_Fertig                    => r_Fertig_8
);


-------- ana3 und ana4 -> I_C_HN_1, I_C_HN_2

ana_3_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_ana_3,
    i_offset                    => c_offset_ana_3,
    o_signal                    => r_ana_3_osf,
    o_fertig                    => r_fertig_15_osf
);

ana_4_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_ana_4,
    i_offset                    => c_offset_ana_4,
    o_signal                    => r_ana_4_osf,
    o_fertig                    => r_fertig_16_osf
);

I_C_HN_Latch : SR_latch_sum_2
    port map (
    i_clk                       => r_clk,
    i_S1                      => r_fertig_15_osf,
    i_S2                      => r_fertig_16_osf,
    o_Q                         => r_Start_9
);

I_C_HN_signal_conversion_3ph_2inputs : signal_conversion_3ph_2inputs_startFertig
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191,
    in_sig_width                => 14,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal1_int               => r_ana_3_osf,
    i_signal2_int               => r_ana_4_osf,
    i_factor_sf                 => c_fakt_I_C_HN_1_2, --to_sfixed(0.005997772,10,-13),
    i_start                     => r_Start_9, 
    o_absolute_value1_sf        => r_I_C_HN_1,
    o_absolute_value2_sf        => r_I_C_HN_2,
    o_absolute_value3_sf        => r_I_C_HN_3,
    o_Fertig                    => r_Fertig_9
);


---- Übertragung des Maximal Stromes vom uc entspricht einem 7 bit Signal 
uc_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => 0,
    in_sig_range_to             => 127

)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => i_temp_1,
    i_offset                    => c_offset_temp_1,
    o_signal                    => r_temp_1_osf,
    o_fertig                    => r_fertig_17_osf
);

r_Start_10 <= r_fertig_17_osf;

i_P_Sollwert_Conversion : signal_conversion_1ph_startFertig
generic map (
    in_sig_range_from           => 0,
    in_sig_range_to             => 127,
    in_sig_width                => 10,
    in_factor_digits_left       => 10,
    in_factor_digits_right      => -13,
    out_sig_digits_left         => 10,
    out_sig_digits_right        => -13
)                                
port map (                       
    i_clk                       => r_clk,
    i_signal_int                => r_temp_1_osf,
    i_factor_sf                 => c_faktor_temp_1, --to_sfixed(0.22971652004,10,-13),
    i_start                     => r_Start_10,
    o_absolute_value_sf         => r_i_d_Limit_HN,
    o_Fertig                    => r_Fertig_10
);

----------------------- Sollwert von uC temp2 -> unbelegt derzeit

--temp_2_signal_offsetfrei : signal_offsetfrei
--generic map (
--    in_sig_range_from           => 0,
--    in_sig_range_to             => 1023

--)
--port map (
--    i_clk                       => r_clk,
--    i_start					    => i_Start,
--    i_signal                    => i_temp_2,
--    i_offset                    => c_offset_temp_2,
--    o_signal                    => r_temp_2_osf,
--    o_fertig                    => r_fertig_18_osf
--);																 


r_Start_11 <= r_fertig_18_osf;

--I_q_Soll_Gen_signal_conversion_1ph : signal_conversion_1ph_startFertig
--generic map (
--    in_sig_range_from           => -511,
--    in_sig_range_to             => 512,
--    in_sig_width                => 10,
--    in_factor_digits_left       => 10,
--    in_factor_digits_right      => -13,
--    out_sig_digits_left         => 10,
--    out_sig_digits_right        => -13
--)                                
--port map (                       
--    i_clk                       => r_clk,
--    i_signal_int                => r_temp_2_osf,
--    i_factor_sf                 => c_faktor_temp_2, --to_sfixed(0.09784735812,10,-13),
--    i_start                     => r_Start_11,
--    o_absolute_value_sf         => open, --r_I_q_Soll_UN
--    o_Fertig                    => r_Fertig_11
--);





Fertig_Sammeln : SR_latch_sum_11
  Port map ( 
  i_clk => r_clk,
  i_in_1  => r_Fertig_1,
  i_in_2  => r_Fertig_2,
  i_in_3  => r_Fertig_3,
  i_in_4  => r_Fertig_4,
  i_in_5  => r_Fertig_5,
  i_in_6  => r_Fertig_6,
  i_in_7  => r_Fertig_7,
  i_in_8  => r_Fertig_8,
  i_in_9  => r_Fertig_9,
  i_in_10 => r_Fertig_10,
  i_in_11 => r_Fertig_11,
  o_Q   => r_Fertig
  );



-- ################################################################################################################
--# KOMBINATORIK #

o_Fertig <= r_Fertig; -- fertig-Signal ausgeben
r_clk    <= i_clk;

r_IL_1 <= i_IL_1;
r_IL_2 <= i_IL_2;
r_IL_3 <= i_IL_3;
r_IL_4 <= i_IL_4;
r_IL_5 <= i_IL_5;
r_IL_6 <= i_IL_6;
r_UL_1 <= i_UL_1;
r_UL_2 <= i_UL_2;
r_UL_3 <= i_UL_3;
r_UL_4 <= i_UL_4;
r_UL_5 <= i_UL_5;
r_UL_6 <= i_UL_6;
r_ana_3 <= i_ana_3;
r_ana_4 <= i_ana_4;
r_N_U  <= i_N_U ;
r_M_U  <= i_M_U ;  


o_I_HN_1 <= r_I_HN_1;
o_I_HN_2 <= r_I_HN_2;
o_I_HN_3 <= r_I_HN_3;
o_I_UN_1 <= r_I_UN_1;
o_I_UN_2 <= r_I_UN_2;
o_I_UN_3 <= r_I_UN_3;
o_I_C_HN_1 <= r_I_C_HN_1;
o_I_C_HN_2 <= r_I_C_HN_2;
o_I_C_HN_3 <= r_I_C_HN_3;
o_I_C_UN_1 <= r_I_C_UN_1;
o_I_C_UN_2 <= r_I_C_UN_2;
o_I_C_UN_3 <= r_I_C_UN_3;
o_U_HN_12 <= r_U_HN_12;
o_U_HN_23 <= r_U_HN_23;
o_U_HN_31 <= r_U_HN_31;
o_U_UN_12 <= r_U_UN_12;
o_U_UN_23 <= r_U_UN_23;
o_U_UN_31 <= r_U_UN_31;
o_U_ZK <= r_U_ZK;
--o_I_d_Soll_HN <= r_I_d_Soll_HN;
--o_I_q_Soll_HN <= r_I_q_Soll_HN;
--o_I_d_Soll_UN <= r_I_d_Soll_UN;
--o_I_q_Soll_UN <= r_I_q_Soll_UN;
--o_U_Soll_UN_1 <= r_U_Soll_UN_1;
--o_U_Soll_UN_2 <= r_U_Soll_UN_2;
--o_U_Soll_UN_3 <= r_U_Soll_UN_3;
--##Mehrgroessenregler##--
o_i_P_Soll_dig <= r_i_d_Limit_HN;
o_U_WR_ref_alpha <= r_U_WR_ref_alpha_UN; 
o_U_WR_ref_beta <= r_U_WR_ref_beta_UN; 

--	-- Ba Schierholz
--o_I_PCC_ref_alpha_UN    <= r_I_PCC_ref_alpha_UN;
--o_I_PCC_ref_beta_UN     <= r_I_PCC_ref_beta_UN;
--d_U_PLL_vergleich_alpha <= r_U_PLL_ver_alpha; 
--d_U_PLL_vergleich_beta  <= r_U_PLL_ver_beta; 
--o_I_PCC_ref_alpha_UN <= r_I_d_Soll_UN; 
--o_I_PCC_ref_beta_UN  <= r_I_q_Soll_UN; 		   

end Behavioral;
