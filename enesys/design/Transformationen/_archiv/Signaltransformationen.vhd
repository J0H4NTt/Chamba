----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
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

entity Signaltransformationen is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    -- INPUT sf
    i_I_WR_Netz_1     : in sfixed (10 downto -13); -- Wechselrichterstrom Netz
    i_I_WR_Netz_2     : in sfixed (10 downto -13);
    i_I_WR_Netz_3     : in sfixed (10 downto -13);
    i_I_C_1      : in sfixed (10 downto -13); -- (Filter-) Kondensatorstroeme Netz. Ströme im Strang!
    i_I_C_2      : in sfixed (10 downto -13);
    i_I_C_3      : in sfixed (10 downto -13);
    i_I_WR_Gen_1     : in sfixed (10 downto -13); -- Wechselrichterstrom Generator
    i_I_WR_Gen_2     : in sfixed (10 downto -13);
    i_I_WR_Gen_3     : in sfixed (10 downto -13);
    i_U_Netz_12    : in sfixed (10 downto -13); -- Sternspannungen Netz
    i_U_Netz_23    : in sfixed (10 downto -13);
    i_U_Netz_31    : in sfixed (10 downto -13);
    i_U_Gen_12    : in sfixed (10 downto -13); -- Sternspannungen Generator
    i_U_Gen_23    : in sfixed (10 downto -13);
    i_U_Gen_31    : in sfixed (10 downto -13);
    i_U_ZK     : in sfixed (10 downto -13); -- ZK Spannung
    
    -- OUTPUT sf     
    o_I_WR_Netz_alpha : out sfixed (10 downto -13); -- stationäre alpha-beta Koordinatensystem
    o_I_WR_Netz_beta  : out sfixed (10 downto -13);
    o_I_C_alpha  : out sfixed (10 downto -13);
    o_I_C_beta   : out sfixed (10 downto -13);
    o_I_Netz_1     : out sfixed (10 downto -13); -- Wechselrichterstrom Netz
    o_I_Netz_2     : out sfixed (10 downto -13);
    o_I_Netz_3     : out sfixed (10 downto -13);
    o_I_Netz_alpha : out sfixed (10 downto -13); -- stationäre alpha-beta Koordinatensystem
    o_I_Netz_beta  : out sfixed (10 downto -13);
    o_U_Netz_alpha : out sfixed (10 downto -13);
    o_U_Netz_beta  : out sfixed (10 downto -13);
    o_U_ZK   : out sfixed (10 downto -13); -- gesamte Zwischenkreisspannung
    o_I_WR_Gen_alpha : out sfixed (10 downto -13);
    o_I_WR_Gen_beta : out sfixed (10 downto -13);
    o_U_Gen_alpha : out sfixed (10 downto -13);
    o_U_Gen_beta  : out sfixed (10 downto -13);
    o_I_C_12     : out sfixed (10 downto -13); -- Strom durch je einen Kondensator für Stromüberwachung
    o_I_C_23     : out sfixed (10 downto -13);
    o_I_C_31     : out sfixed (10 downto -13);
    o_U_Netz_1    : out sfixed (10 downto -13); -- Sternspannungen Netz
    o_U_Netz_2    : out sfixed (10 downto -13);
    o_U_Netz_3    : out sfixed (10 downto -13);
    o_U_Gen_1    : out sfixed (10 downto -13); -- Sternspannungen Generator
    o_U_Gen_2    : out sfixed (10 downto -13);
    o_U_Gen_3    : out sfixed (10 downto -13)
  );
end Signaltransformationen;

architecture Structural of Signaltransformationen is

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

COMPONENT Addierer_sfixed is
Generic(
    sig_range_from       : integer;
    sig_range_downto     : integer
);
    Port (
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    i_in_1    : in  sfixed (sig_range_from downto -sig_range_downto);
    i_in_2    : in  sfixed (sig_range_from downto -sig_range_downto);
    o_out_1   : out sfixed (sig_range_from downto -sig_range_downto)
     );
end COMPONENT;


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

component RS_Latch_Summe is
  Port ( 
    i_Clk     : in  STD_LOGIC;
	i_In_1 : in STD_LOGIC;
	i_In_2 : in STD_LOGIC;
	i_In_3 : in STD_LOGIC;
	i_In_4 : in STD_LOGIC;
	i_In_5 : in STD_LOGIC;
	i_In_6 : in STD_LOGIC;
	i_In_7 : in STD_LOGIC;
	i_In_8 : in STD_LOGIC;
	i_In_9 : in STD_LOGIC;
	i_In_10 : in STD_LOGIC;

	o_Fertig_ges : out STD_LOGIC
  );
end component;

--component RS_latch is
--  Port ( 
--  i_clk : in std_logic;
--  i_S   : in std_logic;
--  i_R   : in std_logic;
--  o_Q   : out std_logic
--  );
--end component;

--# SIGNALE #

-- I_Dreieck_transf Signale
signal r_Fertig_I_transf : STD_LOGIC := '0';


-- Clarke Timing Signale
signal r_Fertig_Clarke_I_WR_Netz : STD_LOGIC := '0';
signal r_Fertig_Clarke_I_C : STD_LOGIC := '0';
signal r_Fertig_Clarke_U_Netz : STD_LOGIC := '0';
signal r_Fertig_Clarke_I_WR_Gen : STD_LOGIC := '0';
signal r_Fertig_Clarke_U_Gen : STD_LOGIC := '0';

--Sterntrafo Spannung Timing
signal r_Fertig_U_Netz_transf : STD_LOGIC := '0';
signal r_Fertig_U_Gen_transf : STD_LOGIC := '0';

--Berechnung Netzstrom Timing Signale
signal r_Fertig_Calc_I_Netz_1 : STD_LOGIC := '0';
signal r_Fertig_Calc_I_Netz_2 : STD_LOGIC := '0';
signal r_Fertig_Calc_I_Netz_3 : STD_LOGIC := '0';

-- Alpha Beta Netzstrom Timing
signal r_Fertig_I_Netz_alpha : STD_LOGIC := '0';
signal r_Fertig_I_Netz_beta : STD_LOGIC := '0';

-- Timing Gespeicherte Signale
--signal r_Fertig_1 : STD_LOGIC := '0';
--signal r_Fertig_2 : STD_LOGIC := '0';
--signal r_Fertig_3 : STD_LOGIC := '0';
--signal r_Fertig_4 : STD_LOGIC := '0';
--signal r_Fertig_5 : STD_LOGIC := '0';
--signal r_Fertig_6 : STD_LOGIC := '0';
--signal r_Fertig_7 : STD_LOGIC := '0';
--signal r_Fertig_8 : STD_LOGIC := '0';
--signal r_Fertig_9 : STD_LOGIC := '0';
--signal r_Fertig_10 : STD_LOGIC := '0';
--signal r_Fertig_11 : STD_LOGIC := '0';

-- Gesamttiming
signal r_Fertig_ges : STD_LOGIC := '0';

-- Entity Signale
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

-- Output Signale
-- alpha-beta
signal r_I_WR_Netz_alpha : sfixed (10 downto -13) := (others=>'0'); -- Initialisierung mit "Messwert 0".
signal r_I_WR_Netz_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_I_C_alpha  : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_beta   : sfixed (10 downto -13) := (others=>'0');

signal r_U_Netz_alpha : sfixed (10 downto -13) := (others=>'0');
signal r_U_Netz_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_I_WR_Gen_alpha : sfixed (10 downto -13) := (others=>'0'); -- Initialisierung mit "Messwert 0".
signal r_I_WR_Gen_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_U_Gen_alpha : sfixed (10 downto -13) := (others=>'0');
signal r_U_Gen_beta  : sfixed (10 downto -13) := (others=>'0');

signal r_I_Netz_alpha : sfixed (10 downto -13) := (others=>'0'); -- Initialisierung mit "Messwert 0".
signal r_I_Netz_beta  : sfixed (10 downto -13) := (others=>'0');



---- a-b-c
signal r_U_Netz_1     : sfixed (10 downto -13) := (others=>'0');
signal r_U_Netz_2     : sfixed (10 downto -13) := (others=>'0');
signal r_U_Netz_3     : sfixed (10 downto -13) := (others=>'0');

signal r_U_Gen_1     : sfixed (10 downto -13) := (others=>'0');
signal r_U_Gen_2     : sfixed (10 downto -13) := (others=>'0');
signal r_U_Gen_3     : sfixed (10 downto -13) := (others=>'0');
---- U_ZK
--signal r_U_ZK_ges   : sfixed (10 downto -13) := (others=>'0');
---- I_C
signal r_I_C_12     : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_23     : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_31     : sfixed (10 downto -13) := (others=>'0');
-- I_Netz  
signal r_I_Netz_1      : sfixed (10 downto -13) := (others=>'0');
signal r_I_Netz_2      : sfixed (10 downto -13) := (others=>'0');
signal r_I_Netz_3      : sfixed (10 downto -13) := (others=>'0');

--signal r_Fertig_I_N_alpha : STD_LOGIC := '0';
--signal r_Fertig_I_N_beta  : STD_LOGIC := '0';



begin --# BEGIN #

--# INSTANZEN #
U_transf_Netz : U_star_transf
  Port map( 
    i_Clk    => i_Clk,
    i_Reset  => i_Reset,
    i_Start  => i_Start,
    o_Fertig => r_Fertig_U_Netz_transf,
    i_U_AB   => i_U_Netz_12,
    i_U_BC   => i_U_Netz_23,
    o_U_A    => r_U_Netz_1,
    o_U_B    => r_U_Netz_2,
    o_U_C    => r_U_Netz_3
  );
  
U_transf_Gen : U_star_transf
  Port map( 
    i_Clk    => i_Clk,
    i_Reset  => i_Reset,
    i_Start  => i_Start,
    o_Fertig => r_Fertig_U_Gen_transf,
    i_U_AB   => i_U_Gen_12,
    i_U_BC   => i_U_Gen_23,
    o_U_A    => r_U_Gen_1,
    o_U_B    => r_U_Gen_2,
    o_U_C    => r_U_Gen_3
  );
  
I_Dreieck_transf_1 : I_Dreieck_transf
  Port map( 
    i_Clk       => i_Clk,            
    i_Reset     => i_Reset,          
    i_Start     => i_Start,          
    o_Fertig    => r_Fertig_I_transf,
    i_I_1       => i_I_C_1,
    i_I_2       => i_I_C_2,
    i_I_3       => i_I_C_3,
    o_I_12      => r_I_C_12,
    o_I_23      => r_I_C_23,
    o_I_31      => r_I_C_31
  );

-- Clarce Transformations

Clarke_I_WR_Netz : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_X_A     => i_I_WR_Netz_1,
    i_X_B     => i_I_WR_Netz_2,
    i_X_C     => i_I_WR_Netz_3,
    o_X_alpha => r_I_WR_Netz_alpha,
    o_X_beta  => r_I_WR_Netz_beta,
    o_Fertig  => r_Fertig_Clarke_I_WR_Netz
  );
  
Clarke_I_C : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_X_A     => i_I_C_1,
    i_X_B     => i_I_C_2,
    i_X_C     => i_I_C_3,
    o_X_alpha => r_I_C_alpha,
    o_X_beta  => r_I_C_beta,
    o_Fertig  => r_Fertig_Clarke_I_C
  );
  
Clarke_U_Netz : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => r_Fertig_U_Netz_transf,
    i_X_A     => r_U_Netz_1,
    i_X_B     => r_U_Netz_2,
    i_X_C     => r_U_Netz_3,
    o_X_alpha => r_U_Netz_alpha,
    o_X_beta  => r_U_Netz_beta,
    o_Fertig  => r_Fertig_Clarke_U_Netz
  );
  
  Clarke_I_WR_Gen : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_X_A     => i_I_WR_Gen_1,
    i_X_B     => i_I_WR_Gen_2,
    i_X_C     => i_I_WR_Gen_3,
    o_X_alpha => r_I_WR_Gen_alpha,
    o_X_beta  => r_I_WR_Gen_beta,
    o_Fertig  => r_Fertig_Clarke_I_WR_Gen
  );
  
  Clarke_U_Gen : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => r_Fertig_U_Gen_transf,
    i_X_A     => r_U_Gen_1,
    i_X_B     => r_U_Gen_2,
    i_X_C     => r_U_Gen_3,
    o_X_alpha => r_U_Gen_alpha,
    o_X_beta  => r_U_Gen_beta,
    o_Fertig  => r_Fertig_Clarke_U_Gen
  );


Berechnung_I_Netz_1 : Subtrahierer_sfixed
Generic map(
    sig_range_from      => 10,
    sig_range_downto    => 13
)
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => i_Start, 
    o_Fertig            => r_Fertig_Calc_I_Netz_1,    
    i_minuend           => i_I_WR_Netz_1,
    i_subtrahent        => i_I_C_1,
    o_out_1             => r_I_Netz_1
);

Berechnung_I_Netz_2 : Subtrahierer_sfixed
Generic map(
    sig_range_from      => 10,
    sig_range_downto    => 13
)
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => i_Start, 
    o_Fertig            => r_Fertig_Calc_I_Netz_2,    
    i_minuend           => i_I_WR_Netz_2,
    i_subtrahent        => i_I_C_2,
    o_out_1             => r_I_Netz_2
);

Berechnung_I_Netz_3 : Subtrahierer_sfixed
Generic map(
    sig_range_from      => 10,
    sig_range_downto    => 13
)
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => i_Start, 
    o_Fertig            => r_Fertig_Calc_I_Netz_3,    
    i_minuend           => i_I_WR_Netz_3,
    i_subtrahent        => i_I_C_3,
    o_out_1             => r_I_Netz_3
);



I_Netz_alpha : Subtrahierer_sfixed
Generic map(
    sig_range_from      => 10,
    sig_range_downto    => 13
)
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => r_Fertig_Clarke_I_WR_Netz, 
    o_Fertig            => r_Fertig_I_Netz_alpha,    
    i_minuend           => r_I_WR_Netz_alpha,
    i_subtrahent        => r_I_C_alpha,
    o_out_1             => r_I_Netz_alpha
);


I_Netz_beta : Subtrahierer_sfixed
Generic map(
    sig_range_from      => 10,
    sig_range_downto    => 13
)
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => r_Fertig_Clarke_I_WR_Netz, 
    o_Fertig            => r_Fertig_I_Netz_beta,    
    i_minuend           => r_I_WR_Netz_beta,
    i_subtrahent        => r_I_C_beta,
    o_out_1             => r_I_Netz_beta
);

--Pipelining Gesamtergebnis
--RS_latch_1 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_I_transf,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_1
--);
  
--RS_latch_2 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_Clarke_I_WR_Netz,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_2
--);

--RS_latch_3 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_Clarke_I_C,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_3
--);

--RS_latch_4 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_Clarke_U_Netz,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_4
--);

--RS_latch_5 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_Clarke_I_WR_Gen,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_5
--);

--RS_latch_6 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_Clarke_U_Gen,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_6
--);

--RS_latch_7 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_Calc_I_Netz_1,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_7
--);

--RS_latch_8 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_Calc_I_Netz_2,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_8
--);

--RS_latch_9 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_Calc_I_Netz_3,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_9
--);

--RS_latch_10 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_I_Netz_alpha,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_10
--);

--RS_latch_11 : RS_latch
--Port map( 
--i_clk => i_Clk,
--i_S   => r_Fertig_I_Netz_beta,
--i_R   => r_Fertig_ges,
--o_Q   => r_Fertig_11
--);


--r_Fertig_ges <= r_Fertig_1 and r_Fertig_2 and r_Fertig_3 and r_Fertig_4 and r_Fertig_5 and r_Fertig_6 and r_Fertig_7 and r_Fertig_8 and r_Fertig_9 and r_Fertig_10 and r_Fertig_11;

Sammlung_Fertig_Signale : RS_Latch_Summe
  Port map ( 
    i_Clk => i_Clk,
	i_In_1 => r_Fertig_I_transf,
	i_In_2 => r_Fertig_Clarke_I_C,
	i_In_3 => r_Fertig_Clarke_U_Netz,
	i_In_4 => r_Fertig_Clarke_I_WR_Gen,
	i_In_5 => r_Fertig_Clarke_U_Gen,
	i_In_6 => r_Fertig_Calc_I_Netz_1,
	i_In_7 => r_Fertig_Calc_I_Netz_2,
	i_In_8 => r_Fertig_Calc_I_Netz_3,
	i_In_9 => r_Fertig_I_Netz_alpha,
	i_In_10 => r_Fertig_I_Netz_beta,
	o_Fertig_ges => r_Fertig_ges
  );
 
--# KOMBINATORIK #
o_Fertig <= r_Fertig_ges;--r_Fertig_I_Netz_alpha; -- Fertig-Signale von U_Netz zaehlt, braucht am längsten (noch prüfen)

o_I_WR_Netz_alpha <= r_I_WR_Netz_alpha;
o_I_WR_Netz_beta <= r_I_WR_Netz_beta;
o_I_C_alpha <= r_I_C_alpha;
o_I_C_beta <= r_I_C_beta;
o_I_Netz_1 <= r_I_Netz_1;
o_I_Netz_2 <= r_I_Netz_2;
o_I_Netz_3 <= r_I_Netz_3;
o_I_Netz_alpha <= r_I_Netz_alpha;
o_I_Netz_beta <= r_I_Netz_beta;
o_U_Netz_alpha <= r_U_Netz_alpha;
o_U_Netz_beta <= r_U_Netz_beta;
o_U_ZK <= i_U_ZK;
o_I_WR_Gen_alpha <= r_I_WR_Gen_alpha;
o_I_WR_Gen_beta <= r_I_WR_Gen_beta;
o_U_Gen_alpha <= r_U_Gen_alpha;
o_U_Gen_beta <= r_U_Gen_beta;
o_I_C_12 <= r_I_C_12;
o_I_C_23 <= r_I_C_23;
o_I_C_31 <= r_I_C_31;

o_U_Netz_1 <= r_U_Netz_1;
o_U_Netz_2 <= r_U_Netz_2;
o_U_Netz_3 <= r_U_Netz_3;
o_U_Gen_1 <= r_U_Gen_1;
o_U_Gen_2 <= r_U_Gen_2;
o_U_Gen_3 <= r_U_Gen_3;

-- to do: alle fertig-Signale sammeln, auf SR-geben, Ausgänge ver-UND-en. Oder feststellen, wann sicher alle Komponenten fertig sind

--# PROZESSE #

end Structural;
