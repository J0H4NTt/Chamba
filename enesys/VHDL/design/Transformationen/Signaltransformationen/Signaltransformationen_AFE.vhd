----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 04.02.2022 11:01:06
-- Design Name: 
-- Module Name: Signaltransformationen - Structural
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Initial nur Clarke-Transformationen und Strangspannungsumwandlung implementiert.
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Signaltransformationen_AFE is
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
end Signaltransformationen_AFE;

architecture Structural of Signaltransformationen_AFE is

--# COMPONENT #
COMPONENT U_star_transf is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    -- INPUT sf
    i_U_AB : in  sfixed (10 downto -13);
    i_U_BC : in  sfixed (10 downto -13);
    o_U_A  : out sfixed (10 downto -13);
    o_U_B  : out sfixed (10 downto -13);
    o_U_C  : out sfixed (10 downto -13)
  );
end COMPONENT;

COMPONENT I_Dreieck_transf is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    i_I_1  : in  sfixed (10 downto -13);
    i_I_2  : in  sfixed (10 downto -13);
    i_I_3  : in  sfixed (10 downto -13);
    o_I_12 : out sfixed (10 downto -13);
    o_I_23 : out sfixed (10 downto -13);
    o_I_31 : out sfixed (10 downto -13)
  );
end COMPONENT;


COMPONENT Clarke is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X_A     : in  sfixed (10 downto -13);
    i_X_B     : in  sfixed (10 downto -13);
    i_X_C     : in  sfixed (10 downto -13);
    o_X_alpha : out sfixed (10 downto -13);
    o_X_beta  : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

component addierer_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
    out_from        : integer:=  10;
    out_downto      : integer:= -13
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Summand_1     : in  sfixed (in_from1 downto in_downto1);
    i_Summand_2     : in  sfixed (in_from2 downto in_downto2);
    o_Summe         : out sfixed (out_from downto out_downto)
     );
end component;


COMPONENT Subtrahierer_sfixed is
Generic(
    sig_range_from       : integer;
    sig_range_downto     : integer
);
    Port (
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    i_minuend    : in  sfixed (sig_range_from downto -sig_range_downto);
    i_subtrahent    : in  sfixed (sig_range_from downto -sig_range_downto);
    o_out_1   : out sfixed (sig_range_from downto -sig_range_downto)
     );
end COMPONENT;

component invertierung_sf_generic is
  Generic(
    sig_range_from         : integer;
    sig_range_downto       : integer
  );
  Port (
    i_clk           : in STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_in            : in  sfixed (sig_range_from downto -sig_range_downto);
    o_out           : out sfixed (sig_range_from downto -sig_range_downto)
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

component SR_Latch_Sum_8 is
  Port ( 
    i_Clk  : in  STD_LOGIC;
	i_S1 : in STD_LOGIC;
	i_S2 : in STD_LOGIC;
	i_S3 : in STD_LOGIC;
	i_S4 : in STD_LOGIC;
	i_S5 : in STD_LOGIC;
	i_S6 : in STD_LOGIC;
	i_S7 : in STD_LOGIC;
	i_S8 : in STD_LOGIC;
	o_Q : out STD_LOGIC
  );
end component;

--# SIGNALE #
signal r_Fertig_ges : STD_LOGIC := '0';

-- I_Dreieck_transf Signale
signal r_Fertig_I_C_HN_transf : STD_LOGIC := '0';
signal r_Fertig_I_C_UN_transf : STD_LOGIC := '0';

-- Clarke Timing Signale
signal r_Fertig_Clarke_I_WR_HN : STD_LOGIC := '0';
signal r_Fertig_Clarke_I_WR_UN : STD_LOGIC := '0';
signal r_Fertig_Clarke_I_C_HN : STD_LOGIC := '0';
signal r_Fertig_Clarke_I_C_UN : STD_LOGIC := '0';
signal r_Fertig_Clarke_U_HN : STD_LOGIC := '0';
signal r_Fertig_Clarke_U_UN : STD_LOGIC := '0';

--Sammelsignale vor Stromberechnung Netz
signal r_Fertig_vor_I_HN_Ber : STD_LOGIC := '0';
signal r_Fertig_vor_I_UN_Ber : STD_LOGIC := '0';

--Sterntrafo Spannung Timing
signal r_Fertig_U_HN_transf : STD_LOGIC := '0';
signal r_Fertig_U_UN_transf : STD_LOGIC := '0';

--Berechnung Netzstrom Timing Signale
signal r_Fertig_Calc_I_HN_1 : STD_LOGIC := '0';
signal r_Fertig_Calc_I_HN_2 : STD_LOGIC := '0';
signal r_Fertig_Calc_I_HN_3 : STD_LOGIC := '0';

-- Alpha Beta Netzstrom Timing
signal r_Fertig_I_HN_alpha : STD_LOGIC := '0';
signal r_Fertig_I_HN_beta : STD_LOGIC := '0';

--Berechnung Netzstrom Timing Signale
signal r_Fertig_Calc_I_UN_1 : STD_LOGIC := '0';
signal r_Fertig_Calc_I_UN_2 : STD_LOGIC := '0';
signal r_Fertig_Calc_I_UN_3 : STD_LOGIC := '0';
signal r_Fertig_Inv_I_UN_1  : STD_LOGIC := '0';
signal r_Fertig_Inv_I_UN_2  : STD_LOGIC := '0';
signal r_Fertig_Inv_I_UN_3  : STD_LOGIC := '0';

-- Alpha Beta Netzstrom Timing
signal r_Fertig_I_UN_alpha_neg : STD_LOGIC := '0';
signal r_Fertig_I_UN_beta_neg  : STD_LOGIC := '0';
signal r_Fertig_I_UN_alpha     : STD_LOGIC := '0';
signal r_Fertig_I_UN_beta      : STD_LOGIC := '0';

-- Entity Signale
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

-- Output Signale
-- alpha-beta
signal r_I_WR_HN_alpha : sfixed (10 downto -13) := (others=>'0'); -- Initialisierung mit "Messwert 0".
signal r_I_WR_HN_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_I_C_HN_alpha  : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_HN_beta   : sfixed (10 downto -13) := (others=>'0');

signal r_U_HN_alpha : sfixed (10 downto -13) := (others=>'0');
signal r_U_HN_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_I_HN_alpha : sfixed (10 downto -13) := (others=>'0');
signal r_I_HN_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_I_WR_UN_alpha : sfixed (10 downto -13) := (others=>'0');
signal r_I_WR_UN_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_I_C_UN_alpha  : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_UN_beta   : sfixed (10 downto -13) := (others=>'0');

signal r_U_UN_alpha : sfixed (10 downto -13) := (others=>'0');
signal r_U_UN_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_I_UN_alpha_neg : sfixed (10 downto -13) := (others=>'0');
signal r_I_UN_beta_neg  : sfixed (10 downto -13) := (others=>'0');
signal r_I_UN_alpha     : sfixed (10 downto -13) := (others=>'0');
signal r_I_UN_beta      : sfixed (10 downto -13) := (others=>'0');

---- a-b-c
signal r_U_HN_1     : sfixed (10 downto -13) := (others=>'0');
signal r_U_HN_2     : sfixed (10 downto -13) := (others=>'0');
signal r_U_HN_3     : sfixed (10 downto -13) := (others=>'0');

signal r_U_UN_1     : sfixed (10 downto -13) := (others=>'0');
signal r_U_UN_2     : sfixed (10 downto -13) := (others=>'0');
signal r_U_UN_3     : sfixed (10 downto -13) := (others=>'0');
---- U_ZK
--signal r_U_ZK_ges   : sfixed (10 downto -13) := (others=>'0');
---- I_C
signal r_I_C_HN_12     : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_HN_23     : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_HN_31     : sfixed (10 downto -13) := (others=>'0');

signal r_I_C_UN_12     : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_UN_23     : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_UN_31     : sfixed (10 downto -13) := (others=>'0');
-- I_Netz  
--signal r_I_HN_1      : sfixed (10 downto -13) := (others=>'0');
--signal r_I_HN_2      : sfixed (10 downto -13) := (others=>'0');
--signal r_I_HN_3      : sfixed (10 downto -13) := (others=>'0');

--signal r_I_UN_1_neg  : sfixed (10 downto -13) := (others=>'0');
--signal r_I_UN_2_neg  : sfixed (10 downto -13) := (others=>'0');
--signal r_I_UN_3_neg  : sfixed (10 downto -13) := (others=>'0');
--signal r_I_UN_1      : sfixed (10 downto -13) := (others=>'0');
--signal r_I_UN_2      : sfixed (10 downto -13) := (others=>'0');
--signal r_I_UN_3      : sfixed (10 downto -13) := (others=>'0');

--signal r_Fertig_I_N_alpha : STD_LOGIC := '0';
--signal r_Fertig_I_N_beta  : STD_LOGIC := '0';



begin --# BEGIN #

--# INSTANZEN Berechnungsstufe 1 #
U_transf_HN : U_star_transf
  Port map( 
    i_Clk    => i_Clk,
    i_Reset  => i_Reset,
    i_Start  => i_Start,
    o_Fertig => r_Fertig_U_HN_transf,
    i_U_AB   => i_U_HN_12,
    i_U_BC   => i_U_HN_23,
    o_U_A    => r_U_HN_1,
    o_U_B    => r_U_HN_2,
    o_U_C    => r_U_HN_3
  );
  
U_transf_UN : U_star_transf
  Port map( 
    i_Clk    => i_Clk,
    i_Reset  => i_Reset,
    i_Start  => i_Start,
    o_Fertig => r_Fertig_U_UN_transf,
    i_U_AB   => i_U_UN_12,
    i_U_BC   => i_U_UN_23,
    o_U_A    => r_U_UN_1,
    o_U_B    => r_U_UN_2,
    o_U_C    => r_U_UN_3
  );
  
I_Dreieck_transf_C_HN : I_Dreieck_transf
  Port map( 
    i_Clk       => i_Clk,            
    i_Reset     => i_Reset,          
    i_Start     => i_Start,          
    o_Fertig    => r_Fertig_I_C_HN_transf,
    i_I_1       => i_I_C_HN_1,
    i_I_2       => i_I_C_HN_2,
    i_I_3       => i_I_C_HN_3,
    o_I_12      => r_I_C_HN_12,
    o_I_23      => r_I_C_HN_23,
    o_I_31      => r_I_C_HN_31
  );
  
  I_Dreieck_transf_C_UN : I_Dreieck_transf
  Port map( 
    i_Clk       => i_Clk,            
    i_Reset     => i_Reset,          
    i_Start     => i_Start,          
    o_Fertig    => r_Fertig_I_C_UN_transf,
    i_I_1       => i_I_C_UN_1,
    i_I_2       => i_I_C_UN_2,
    i_I_3       => i_I_C_UN_3,
    o_I_12      => r_I_C_UN_12,
    o_I_23      => r_I_C_UN_23,
    o_I_31      => r_I_C_UN_31
  );

-- Clarce Transformationen

Clarke_I_WR_HN : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_X_A     => i_I_WR_HN_1,
    i_X_B     => i_I_WR_HN_2,
    i_X_C     => i_I_WR_HN_3,
    o_X_alpha => r_I_WR_HN_alpha,
    o_X_beta  => r_I_WR_HN_beta,
    o_Fertig  => r_Fertig_Clarke_I_WR_HN
  );
  
Clarke_I_C_HN : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_X_A     => i_I_C_HN_1,
    i_X_B     => i_I_C_HN_2,
    i_X_C     => i_I_C_HN_3,
    o_X_alpha => r_I_C_HN_alpha,
    o_X_beta  => r_I_C_HN_beta,
    o_Fertig  => r_Fertig_Clarke_I_C_HN
  );
  
Clarke_I_C_UN : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_X_A     => i_I_C_UN_1,
    i_X_B     => i_I_C_UN_2,
    i_X_C     => i_I_C_UN_3,
    o_X_alpha => r_I_C_UN_alpha,
    o_X_beta  => r_I_C_UN_beta,
    o_Fertig  => r_Fertig_Clarke_I_C_UN
  );
  
Clarke_I_WR_UN : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_X_A     => i_I_WR_UN_1,
    i_X_B     => i_I_WR_UN_2,
    i_X_C     => i_I_WR_UN_3,
    o_X_alpha => r_I_WR_UN_alpha,
    o_X_beta  => r_I_WR_UN_beta,
    o_Fertig  => r_Fertig_Clarke_I_WR_UN
  );
  
--Istwerte der Netzstroeme
--Berechnung_I_HN_1 : Addierer_sfixed
--Generic map(
--    sig_range_from      => 10,
--    sig_range_downto    => 13
--)
--Port map(
--    i_Clk               => i_Clk,   
--    i_Reset             => i_Reset, 
--    i_Start             => i_Start, 
--    o_Fertig            => r_Fertig_Calc_I_HN_1,    
--    i_in_1              => i_I_WR_HN_1,
--    i_in_2              => i_I_C_HN_1,
--    o_out_1             => r_I_HN_1
--);

--Berechnung_I_HN_2 : Addierer_sfixed
--Generic map(
--    sig_range_from      => 10,
--    sig_range_downto    => 13
--)
--Port map(
--    i_Clk               => i_Clk,   
--    i_Reset             => i_Reset, 
--    i_Start             => i_Start, 
--    o_Fertig            => r_Fertig_Calc_I_HN_2,    
--    i_in_1              => i_I_WR_HN_2,
--    i_in_2              => i_I_C_HN_2,
--    o_out_1             => r_I_HN_2
--);

--Berechnung_I_HN_3 : Addierer_sfixed
--Generic map(
--    sig_range_from      => 10,
--    sig_range_downto    => 13
--)
--Port map(
--    i_Clk               => i_Clk,   
--    i_Reset             => i_Reset, 
--    i_Start             => i_Start, 
--    o_Fertig            => r_Fertig_Calc_I_HN_3,    
--    i_in_1              => i_I_WR_HN_3,
--    i_in_2              => i_I_C_HN_3,
--    o_out_1             => r_I_HN_3
--);

--Berechnung_I_UN_1 : Addierer_sfixed
--Generic map(
--    sig_range_from      => 10,
--    sig_range_downto    => 13
--)
--Port map(
--    i_Clk               => i_Clk,   
--    i_Reset             => i_Reset, 
--    i_Start             => i_Start, 
--    o_Fertig            => r_Fertig_Calc_I_UN_1,    
--    i_in_1              => i_I_WR_UN_1,
--    i_in_2              => i_I_C_UN_1,
--    o_out_1             => r_I_UN_1_neg
--);

--Berechnung_I_UN_2 : Addierer_sfixed
--Generic map(
--    sig_range_from      => 10,
--    sig_range_downto    => 13
--)
--Port map(
--    i_Clk               => i_Clk,   
--    i_Reset             => i_Reset, 
--    i_Start             => i_Start, 
--    o_Fertig            => r_Fertig_Calc_I_UN_2,    
--    i_in_1              => i_I_WR_UN_2,
--    i_in_2              => i_I_C_UN_2,
--    o_out_1             => r_I_UN_2_neg
--);

--Berechnung_I_UN_3 : Addierer_sfixed
--Generic map(
--    sig_range_from      => 10,
--    sig_range_downto    => 13
--)
--Port map(
--    i_Clk               => i_Clk,   
--    i_Reset             => i_Reset, 
--    i_Start             => i_Start, 
--    o_Fertig            => r_Fertig_Calc_I_UN_3,    
--    i_in_1              => i_I_WR_UN_3,
--    i_in_2              => i_I_C_UN_3,
--    o_out_1             => r_I_UN_3_neg
--);

--# Sammlung Fertig-Signale nach Berechnungsstufe 1 #
Fertig_vor_I_HN_Berechnung : SR_latch_sum_2
Port map(
    i_clk   => i_Clk,
    i_S1    => r_Fertig_Clarke_I_WR_HN,
    i_S2    => r_Fertig_Clarke_I_C_HN,
    o_Q     => r_Fertig_vor_I_HN_Ber
);

Fertig_vor_I_UN_Berechnung : SR_latch_sum_2
Port map(
    i_clk   => i_Clk,
    i_S1    => r_Fertig_Clarke_I_WR_UN,
    i_S2    => r_Fertig_Clarke_I_C_UN,
    o_Q     => r_Fertig_vor_I_UN_Ber
);
  
  
--# INSTANZEN Berechnungsstufe 2 #
  
Clarke_U_HN : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => r_Fertig_U_HN_transf,
    i_X_A     => r_U_HN_1,
    i_X_B     => r_U_HN_2,
    i_X_C     => r_U_HN_3,
    o_X_alpha => r_U_HN_alpha,
    o_X_beta  => r_U_HN_beta,
    o_Fertig  => r_Fertig_Clarke_U_HN
  );
  
Clarke_U_UN : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => r_Fertig_U_UN_transf,
    i_X_A     => r_U_UN_1,
    i_X_B     => r_U_UN_2,
    i_X_C     => r_U_UN_3,
    o_X_alpha => r_U_UN_alpha,
    o_X_beta  => r_U_UN_beta,
    o_Fertig  => r_Fertig_Clarke_U_UN
  );


I_HN_alpha : addierer_sf_generic
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => r_Fertig_vor_I_HN_Ber, 
    o_Fertig            => r_Fertig_I_HN_alpha,    
    i_Summand_1         => r_I_WR_HN_alpha,
    i_Summand_2         => r_I_C_HN_alpha,
    o_Summe             => r_I_HN_alpha
);


I_HN_beta : addierer_sf_generic
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => r_Fertig_vor_I_HN_Ber, 
    o_Fertig            => r_Fertig_I_HN_beta,    
    i_Summand_1         => r_I_WR_HN_beta,
    i_Summand_2         => r_I_C_HN_beta,
    o_Summe             => r_I_HN_beta
);

I_UN_alpha : addierer_sf_generic
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => r_Fertig_vor_I_UN_Ber, 
    o_Fertig            => r_Fertig_I_UN_alpha_neg,    
    i_Summand_1         => r_I_WR_UN_alpha,
    i_Summand_2         => r_I_C_UN_alpha,
    o_Summe             => r_I_UN_alpha_neg
);

I_UN_beta : addierer_sf_generic
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => r_Fertig_vor_I_UN_Ber, 
    o_Fertig            => r_Fertig_I_UN_beta_neg,    
    i_Summand_1         => r_I_WR_UN_beta,
    i_Summand_2         => r_I_C_UN_beta,
    o_Summe             => r_I_UN_beta_neg
);


--# INSTANZEN Berechnungsstufe 3 #

Invertierung_I_UN_alpha : invertierung_sf_generic
Generic map(
    sig_range_from      => 10,
    sig_range_downto    => 13
)
Port map(
    i_clk               => i_Clk,
    i_Reset             => i_Reset,
    i_Start             => r_Fertig_I_UN_alpha_neg,
    o_Fertig            => r_Fertig_I_UN_alpha,
    i_in                => r_I_UN_alpha_neg,
    o_out               => r_I_UN_alpha
  );

Invertierung_I_UN_beta : invertierung_sf_generic
Generic map(
    sig_range_from      => 10,
    sig_range_downto    => 13
)
Port map(
    i_clk               => i_Clk,
    i_Reset             => i_Reset,
    i_Start             => r_Fertig_I_UN_beta_neg,
    o_Fertig            => r_Fertig_I_UN_beta,
    i_in                => r_I_UN_beta_neg,
    o_out               => r_I_UN_beta
  );
  
--# Sammlung Fertig-Signale nach Berechnungsstufe 3 #

Sammlung_Fertig_Signale : SR_Latch_Sum_8
  Port map ( 
    i_Clk => i_Clk,
	i_S1  => r_Fertig_I_C_HN_transf,
	i_S2  => r_Fertig_I_C_UN_transf,
	i_S3  => r_Fertig_Clarke_U_HN,
	i_S4  => r_Fertig_Clarke_U_UN,
	i_S5 => r_Fertig_I_HN_alpha,
	i_S6 => r_Fertig_I_HN_beta,
	i_S7 => r_Fertig_I_UN_alpha,
	i_S8 => r_Fertig_I_UN_beta,
	o_Q => r_Fertig_ges
  );

     
--# KOMBINATORIK #
o_Fertig <= r_Fertig_ges;--r_Fertig_I_Netz_alpha; -- Fertig-Signale von U_HN zaehlt, braucht am längsten (noch prüfen)

o_I_WR_HN_alpha <= r_I_WR_HN_alpha;
o_I_WR_HN_beta  <= r_I_WR_HN_beta;
o_I_C_HN_alpha <= r_I_C_HN_alpha;
o_I_C_HN_beta  <= r_I_C_HN_beta;
--o_I_HN_1 <= r_I_HN_1;
--o_I_HN_2 <= r_I_HN_2;
--o_I_HN_3 <= r_I_HN_3;
o_I_HN_alpha <= r_I_HN_alpha;
o_I_HN_beta  <= r_I_HN_beta;
o_U_HN_alpha <= r_U_HN_alpha;
o_U_HN_beta  <= r_U_HN_beta;
o_U_ZK <= i_U_ZK;
o_I_WR_UN_alpha <= r_I_WR_UN_alpha;
o_I_WR_UN_beta  <= r_I_WR_UN_beta;
o_I_C_UN_alpha <= r_I_C_UN_alpha;
o_I_C_UN_beta  <= r_I_C_UN_beta;
--o_I_UN_1 <= r_I_UN_1;
--o_I_UN_2 <= r_I_UN_2;
--o_I_UN_3 <= r_I_UN_3;
o_I_UN_alpha <= r_I_UN_alpha;
o_I_UN_beta  <= r_I_UN_beta;
o_U_UN_alpha <= r_U_UN_alpha;
o_U_UN_beta  <= r_U_UN_beta;
o_I_C_HN_12 <= r_I_C_HN_12;
o_I_C_HN_23 <= r_I_C_HN_23;
o_I_C_HN_31 <= r_I_C_HN_31;
o_I_C_UN_12 <= r_I_C_UN_12;
o_I_C_UN_23 <= r_I_C_UN_23;
o_I_C_UN_31 <= r_I_C_UN_31;

o_U_HN_1 <= r_U_HN_1;
o_U_HN_2 <= r_U_HN_2;
o_U_HN_3 <= r_U_HN_3;
o_U_UN_1 <= r_U_UN_1;
o_U_UN_2 <= r_U_UN_2;
o_U_UN_3 <= r_U_UN_3;

-- to do: alle fertig-Signale sammeln, auf SR-geben, Ausgänge ver-UND-en. Oder feststellen, wann sicher alle Komponenten fertig sind

--# PROZESSE #

end Structural;
