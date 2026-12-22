----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 22.04.2026 14:26:22 
-- Design Name: 
-- Module Name: convert_ADC_to_absolute - Behavioral
-- Project Name: DFIG - Umbau nach Standardisierung 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: -> Basierend auf der Signalkonditionierung von B. Spichartz an den AFE 
--                      -> Übertragen auf die Konditionierung am DFIG 2L Pruefstand 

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

entity convert_ADC_to_absolute_ZK_Regler is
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
    o_I_C_1   : out sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter - Prüfen, ob Strom zwischen Kondensatoren ODER im Strang (C sind im Dreieck!)
    o_I_C_2   : out sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter
    o_I_C_3   : out sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter
    o_I_x_x   : out sfixed (10 downto -13); -- unbelegt
    o_U_UN_12 : out sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    o_U_UN_23 : out sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    o_U_UN_31 : out sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    o_U_ZK_1  : out sfixed (10 downto -13); -- Spannung am ZK-Kondensator 1 = TOP (???)
    o_U_ZK_2  : out sfixed (10 downto -13); -- Spannung am ZK-Kondensator 2 = BOT (???)
    o_U_S_12  : out sfixed (10 downto -13); -- verkettete Spannung Stator Leiter 1-2
   -- o_ana3_umg: out sfixed (10 downto -13); -- ana3 nach Umrechung
--    o_ana4_umg: out sfixed (10 downto -13); -- ana4 nach Umrechung
    o_iq_soll_OPAL : out sfixed (10 downto -13); -- Soll-Blindstrom über OPAL RTS3
    o_U_M     : out sfixed (10 downto -13); -- später Drehmoment
    o_U_N     : out sfixed (10 downto -13); -- später Drehzahl
    o_U_x_x   : out sfixed (10 downto -13); -- unbelegt    
    o_Fertig  : out STD_LOGIC
  );
end convert_ADC_to_absolute_ZK_Regler;

architecture Behavioral of convert_ADC_to_absolute_ZK_Regler is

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
		i_start					: in STD_LOGIC;
        o_absolute_value1_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value2_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value3_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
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

component signal_offsetfrei is
Generic (
        in_sig_range_from       : integer:= -8192;
        in_sig_range_to         : integer:= 8191
);
Port ( 
        i_clk                   : in STD_LOGIC;
		i_start					: in STD_LOGIC;
        i_signal                : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 1
        i_offset                : in integer range in_sig_range_from to in_sig_range_to;     --Offset (Additiv)
        
        o_signal                : out integer range in_sig_range_from to in_sig_range_to;     --Ausgangswert 1
		o_fertig				: out STD_LOGIC
);
end component; 

component SR_latch_sum_12 is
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
  i_in_12 : in std_logic; 

  o_Q   : out std_logic
  );
end component;

component SR_latch_sum_16 is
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
  i_in_10  : in std_logic;
  i_in_11  : in std_logic;
  i_in_12  : in std_logic;
  i_in_13  : in std_logic;
  i_in_14  : in std_logic;
  i_in_15  : in std_logic;
  i_in_16  : in std_logic;
  o_fertig_ges   : out std_logic
  );
end component;

-- ################################################################################################################
--# SIGNALE #

-- signale von ADC zu Berechnungen
signal r_UL_4, r_UL_5, r_UL_6, r_UL_1, r_UL_2, r_UL_3, r_ana_3, r_ana_4   : integer range -8192 to 8191 := 0; -- ADC1. Bezeichnung auf Mutterplatine
signal r_N_U , r_M_U, r_IL_1, r_IL_2, r_IL_3, r_IL_4, r_IL_5, r_IL_6    : integer range -8192 to 8191 := 0; -- ADC2. Bezeichnung auf Mutterplatine

-- signale nach OFFSet Berechnungen 
signal r_UL_4_osf, r_UL_5_osf, r_UL_6_osf, r_UL_1_osf, r_UL_2_osf, r_UL_3_osf, r_ana_3_osf, r_ana_4_osf   : integer range -8192 to 8191 := 0; -- ADC1. Bezeichnung auf Mutterplatine
signal r_N_U_osf , r_M_U_osf, r_IL_1_osf, r_IL_2_osf, r_IL_3_osf, r_IL_4_osf, r_IL_5_osf, r_IL_6_osf    : integer range -8192 to 8191 := 0; -- ADC2. Bezeichnung auf Mutterplatine

-- signale nach Berechnung
signal r_I_RN_1, r_I_RN_2, r_I_RN_3                 : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- Netzströme
signal r_I_C_1, r_I_C_2, r_I_C_3                    : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- Kondensatorsträme
signal r_I_x_x                                      : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- frei
signal r_U_UN_12, r_U_UN_23, r_U_UN_31              : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- verkettete Netzspannungen
signal r_U_ZK_1, r_U_ZK_2                           : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- ZK-Spannungen
signal r_U_x_x                                      : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- frei
signal r_U_S_12                                     : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- Statorspanung U_S_1signal r_ana3_umgerechnet                           : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- Sollwerte ana3 und ana4
signal r_ana3_umgerechnet                           : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- Sollwerte ana3 und ana4
--signal r_ana4_umgerechnet                           : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- Sollwerte ana3 und ana4
signal r_iq_soll_OPAL                               : sfixed (10 downto -13) := to_sfixed(0.0,10,-13);
signal r_U_M, r_U_N                                 : sfixed (10 downto -13) := to_sfixed(0.0,10,-13); -- Sollwerte
        
-- Entity Signale
signal r_clk, r_Eingang_Start, r_Fertig            : STD_LOGIC := '0';
signal r_trig                                      : STD_LOGIC := '0';
signal r_Start_Conversion                          : STD_LOGIC := '0';  

-- Fertig und StartSignale 

signal r_Fertig_US1, r_Fertig_US2, r_Fertig_U_N, r_Fertig_U_M            : STD_LOGIC := '0';
signal r_Fertig_ana3, r_Fertig_ana4 : STD_LOGIC := '0';
signal r_Fertig_UZK1, r_Fertig_UZK2 : STD_LOGIC := '0';
signal r_Fertig_I_RN, r_Fertig_I_C, r_Fertig_U_UN : STD_LOGIC := '0'; 
signal r_Fertig_IL6 : STD_LOGIC := '0'; 

-- Fertig OffsetFrei 

signal r_fertig_UL_1_osf,r_fertig_UL_2_osf,r_fertig_UL_3_osf,r_fertig_UL_4_osf,r_fertig_UL_5_osf,r_fertig_UL_6_osf : STD_LOGIC := '0'; 
signal r_fertig_IL_1_osf,r_fertig_IL_2_osf,r_fertig_IL_3_osf,r_fertig_IL_4_osf,r_fertig_IL_5_osf,r_fertig_IL_6_osf : STD_LOGIC := '0'; 
signal r_fertig_ana_3_osf,r_fertig_ana_4_osf,r_fertig_N_U_osf,r_fertig_M_U_osf : STD_LOGIC := '0'; 


-- ################################################################################################
-- debug signals

--attribute mark_debug : string;
--attribute mark_debug of i_Start, r_Eingang_Start, r_Fertig: signal is "true";

-- ################################################################################################################
--# INSTANZEN #
begin
-- OffsetFrei UL1-6
UL_1_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_1,
    i_offset                    => 0,
    o_signal                    => r_UL_1_osf,
    o_fertig                    => r_fertig_UL_1_osf
); 
UL_2_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_2,
    i_offset                    => 0,
    o_signal                    => r_UL_2_osf,
    o_fertig                    => r_fertig_UL_2_osf
); 
UL_3_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_3,
    i_offset                    => 0,
    o_signal                    => r_UL_3_osf,
    o_fertig                    => r_fertig_UL_3_osf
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
    i_offset                    => 0,
    o_signal                    => r_UL_4_osf,
    o_fertig                    => r_fertig_UL_4_osf
); 
UL_5_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_UL_5,
    i_offset                    => 0,
    o_signal                    => r_UL_5_osf,
    o_fertig                    => r_fertig_UL_5_osf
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
    i_offset                    => 0,
    o_signal                    => r_UL_6_osf,
    o_fertig                    => r_fertig_UL_6_osf
); 


-- OffsetFrei IL1-6
IL_1_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_1,
    i_offset                    => 0,
    o_signal                    => r_IL_1_osf,
    o_fertig                    => r_fertig_IL_1_osf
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
    i_offset                    => 0,
    o_signal                    => r_IL_2_osf,
    o_fertig                    => r_fertig_IL_2_osf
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
    i_offset                    => 0,
    o_signal                    => r_IL_3_osf,
    o_fertig                    => r_fertig_IL_3_osf
);

IL_4_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_4,
    i_offset                    => 0,
    o_signal                    => r_IL_4_osf,
    o_fertig                    => r_fertig_IL_4_osf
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
    i_offset                    => 0,
    o_signal                    => r_IL_5_osf,
    o_fertig                    => r_fertig_IL_5_osf
);

IL_6_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_IL_6,
    i_offset                    => 0,
    o_signal                    => r_IL_6_osf,
    o_fertig                    => r_fertig_IL_6_osf
);

-- OffsetFrei ana
ana_3_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_ana_3,
    i_offset                    => 0,
    o_signal                    => r_ana_3_osf,
    o_fertig                    => r_fertig_ana_3_osf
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
    i_offset                    => 0,
    o_signal                    => r_ana_4_osf,
    o_fertig                    => r_fertig_ana_4_osf
);

-- OffsetFrei N_U;M_U
N_U_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_N_U,
    i_offset                    => 0,
    o_signal                    => r_N_U_osf,
    o_fertig                    => r_fertig_N_U_osf
);
M_U_signal_offsetfrei : signal_offsetfrei
generic map (
    in_sig_range_from           => -8192,
    in_sig_range_to             => 8191
)
port map (
    i_clk                       => r_clk,
    i_start					    => i_Start,
    i_signal                    => r_M_U,
    i_offset                    => 0,
    o_signal                    => r_M_U_osf,
    o_fertig                    => r_fertig_M_U_osf
);

-- Latch Fertig Offsetfrei 
Sammeln_Fertig_offsetfrei:  SR_latch_sum_16 
  Port map( 
  i_clk         =>  r_clk,
  i_in_1        =>  r_fertig_UL_1_osf,
  i_in_2        =>  r_fertig_UL_2_osf,
  i_in_3        =>  r_fertig_UL_3_osf,
  i_in_4        =>  r_fertig_UL_4_osf,
  i_in_5        =>  r_fertig_UL_5_osf,
  i_in_6        =>  r_fertig_UL_6_osf,
  i_in_7        =>  r_fertig_IL_1_osf,
  i_in_8        =>  r_fertig_IL_2_osf,
  i_in_9        =>  r_fertig_IL_3_osf,
  i_in_10       =>  r_fertig_IL_4_osf,
  i_in_11       =>  r_fertig_IL_5_osf,
  i_in_12       =>  r_fertig_IL_6_osf,
  i_in_13       =>  r_fertig_ana_3_osf,
  i_in_14       =>  r_fertig_ana_4_osf,
  i_in_15       =>  r_fertig_N_U_osf,
  i_in_16       =>  r_fertig_M_U_osf,
  o_fertig_ges  =>  r_Start_Conversion
  );

-- r_IL_1, r_IL_2, r_IL_3
I_RN_signal_conversion_3ph_3inputs : signal_conversion_3ph_3inputs_startFertig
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
    i_factor_sf                 => to_sfixed(-0.01635331461,10,-13), -- to do: Faktor anpassen und validieren ==> misst etwas zu viel (31,6A statt 30A); daher ursprünglichen Faktor 0.01721401538 mit *0.95 verkleinern ==> 0.01635331461
    i_Start                     => r_Start_Conversion,
    o_absolute_value1_sf        => r_I_RN_1,
    o_absolute_value2_sf        => r_I_RN_2,
    o_absolute_value3_sf        => r_I_RN_3, 
    o_Fertig                    => r_Fertig_I_RN
);


-- r_IL_4, r_IL_5
I_C_signal_conversion_3ph_2inputs : signal_conversion_3ph_2inputs_startFertig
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
    i_signal2_int               => r_IL_5_osf ,
    i_factor_sf                 => to_sfixed(0.01721401538,10,-13), -- to do: Faktor anpassen und validieren ==> passt sehr gut
    i_Start                     => r_Start_Conversion, 
    o_absolute_value1_sf        => r_I_C_1,
    o_absolute_value2_sf        => r_I_C_2,
    o_absolute_value3_sf        => r_I_C_3,
    o_Fertig                    => r_Fertig_I_C
);


-- an r_IL_6 aktuell kein Sensor angeschlossen
IL6_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_signal_int                => r_IL_6_osf,
    i_factor_sf                 => to_sfixed(0.01721401538,10,-13), -- to do: Faktor anpassen und validieren
    i_Start                     => r_Start_Conversion, 
    o_absolute_value_sf         => r_I_x_x, 
    o_Fertig                    => r_Fertig_IL6
);


-- r_UL_1, r_UL_2
U_N_signal_conversion_3ph_2inputs : signal_conversion_3ph_2inputs_startFertig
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
    i_signal1_int               => r_UL_1_osf,
    i_signal2_int               => r_UL_2_osf,
    i_factor_sf                 => to_sfixed(0.09979248047,10,-13), -- to do: Faktor anpassen und validieren. Messung: Werte sind um etwa 1.09 zu klein. Daher: Ursprünglichen Umrechnungsfaktor von 0.09155273438 um *1.09 vergrößern ==> 0.09979248047
    i_Start                     => r_Start_Conversion, 
    o_absolute_value1_sf        => r_U_UN_12,
    o_absolute_value2_sf        => r_U_UN_23,
    o_absolute_value3_sf        => r_U_UN_31,
    o_Fertig                    => r_Fertig_U_UN
);


-- r_UL_3
U_ZK_1_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_signal_int                => r_UL_3_osf,
    i_factor_sf                 => to_sfixed(0.1220703125,10,-13), 
    i_Start                     => r_Start_Conversion, 
    o_absolute_value_sf         => r_U_ZK_1, 
    o_Fertig                    => r_Fertig_UZK1
);


-- r_UL_4
U_ZK_2_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_signal_int                => r_UL_4_osf,
    i_factor_sf                 => to_sfixed(0.1220703125,10,-13),
    i_Start                     => r_Start_Conversion,
    o_absolute_value_sf         => r_U_ZK_2,
    o_Fertig                    => r_Fertig_UZK2
);


-- r_UL_5
U_S_1_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_signal_int                => r_UL_5_osf,
    i_factor_sf                 => to_sfixed(0.09155273438,10,-13), -- to do: Faktor anpassen und validieren
    i_Start                     => r_Start_Conversion, 
    o_absolute_value_sf         => r_U_S_12, 
    o_Fertig                    => r_Fertig_US1
);


-- an r_UL_6 aktuell kein Sensor angeschlossen
UL6_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_signal_int                => r_UL_6_osf,
    i_factor_sf                 => to_sfixed(0.09155273438,10,-13), -- to do: Faktor anpassen und validieren
    i_Start                     => r_Start_Conversion, 
    o_absolute_value_sf         => r_U_x_x, 
    o_Fertig                    => r_Fertig_US2
);

-- i_ana3
ana_3_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_signal_int                => r_ana_3_osf,
    i_factor_sf                 => to_sfixed(0.01721401538,10,-13), -- to do: Faktor anpassen sofern dieser Eingang verwendet werden soll. Hinweis: OpAmp ist nichtinvertierend mit Verstärkung = 2! 5V OPAL --> 10V auf FPGA
    i_Start                     => r_Start_Conversion,
    o_absolute_value_sf         => r_ana3_umgerechnet, 
    o_Fertig                    => r_Fertig_ana3
);


-- i_ana4 wird Soll-Blindstrom
ana_4_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_signal_int                => r_ana_4_osf,
    i_factor_sf                 => to_sfixed(0.0055,10,-13), -- -10V...10V = iq -45A (peak) ... 45A (peak) = -8192...8191 ==> Fatkor=45/8191=0,0054938347. Hinweis: OpAmp ist nichtinvertierend mit Verstärkung = 2! 5V OPAL --> 10V auf FPGA
    i_Start                     => r_Start_Conversion, 
    o_absolute_value_sf         => r_iq_soll_OPAL, -- r_ana4_umgerechnet
    o_Fertig                    => r_Fertig_ana4
);


-- M_U
U_M_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_signal_int                => r_M_U_osf,
    i_factor_sf                 => to_sfixed(0.00610351562,10,-13), -- to do: Faktor anpassen und validieren. 
    i_Start                     => r_Start_Conversion,
    o_absolute_value_sf         => r_U_M,
    o_Fertig                    => r_Fertig_U_M
);


-- N_U
U_N_signal_conversion_1ph : signal_conversion_1ph_startFertig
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
    i_factor_sf                 => to_sfixed(0.1220703125,10,-13), -- to do: Faktor anpassen und validieren
    i_Start                     => r_Start_Conversion,
    o_absolute_value_sf         => r_U_N,
    o_Fertig                    => r_Fertig_U_N
);

-- Fertig Sammeln Converesion 

Fertig_Sammeln_Conversion : SR_latch_sum_12 
  Port map( 
  i_clk     => r_clk,
  i_in_1    => r_Fertig_US1, 
  i_in_2    => r_Fertig_US2,
  i_in_3    => r_Fertig_U_N, 
  i_in_4    => r_Fertig_U_M, 
  i_in_5    => r_Fertig_ana3,
  i_in_6    => r_Fertig_ana4,
  i_in_7    => r_Fertig_UZK1,
  i_in_8    => r_Fertig_UZK2,
  i_in_9    => r_Fertig_I_RN,
  i_in_10   => r_Fertig_I_C,
  i_in_11   => r_Fertig_U_UN,
  i_in_12   => r_Fertig_IL6,

  o_Q       => r_Fertig
  );


-- ################################################################################################################
--# KOMBINATORIK #

o_Fertig <= r_Fertig; -- fertig-Signal ausgeben
r_clk    <= i_clk;


o_I_RN_1    <= r_I_RN_1;
o_I_RN_2    <= r_I_RN_2;
o_I_RN_3    <= r_I_RN_3;
o_I_C_1     <= r_I_C_1 ;
o_I_C_2     <= r_I_C_2 ;
o_I_C_3     <= r_I_C_3 ;
o_I_x_x     <= r_I_x_x;
o_U_UN_12   <= r_U_UN_12;
o_U_UN_23   <= r_U_UN_23;
o_U_UN_31   <= r_U_UN_31;
o_U_ZK_1    <= r_U_ZK_1;
o_U_ZK_2    <= r_U_ZK_2;
o_U_S_12    <= r_U_S_12;
--o_ana3_umg  <= r_ana3_umgerechnet;
--o_ana4_umg  <= r_ana4_umgerechnet;
o_iq_soll_OPAL <= r_iq_soll_OPAL;
o_U_M       <= r_U_M   ;
o_U_N       <= r_U_N   ;
o_U_x_x     <= r_U_x_x;


r_UL_1 <= i_UL_1;
r_UL_2 <= i_UL_2;
r_UL_3 <= i_UL_3;
r_UL_4 <= i_UL_4;
r_UL_5 <= i_UL_5;
r_UL_6 <= i_UL_6;
r_IL_1 <= i_IL_1; 
r_IL_2 <= i_IL_2;
r_IL_3 <= i_IL_3;
r_IL_4 <= i_IL_4;
r_IL_5 <= i_IL_5;
r_IL_6 <= i_IL_6;
r_ana_3 <= i_ana3;
r_ana_4 <= i_ana4;
r_N_U  <= i_N_U ;
r_M_U  <= i_M_U ;     
            

end Behavioral;
