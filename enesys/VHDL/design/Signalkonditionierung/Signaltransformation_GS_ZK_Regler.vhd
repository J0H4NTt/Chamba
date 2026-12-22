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

entity Signaltransformationen_GS_ZK_Regler is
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
end Signaltransformationen_GS_ZK_Regler;

architecture Structural of Signaltransformationen_GS_ZK_Regler is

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

--COMPONENT Addierer_sfixed is
--Generic(
--    sig_range_from       : integer;
--    sig_range_downto     : integer
--);
--    Port (
--    i_Clk     : in  STD_LOGIC;
--    i_Reset   : in  STD_LOGIC;
--    i_Start   : in  STD_LOGIC;
--    o_Fertig  : out STD_LOGIC;
--    i_in_1    : in  sfixed (sig_range_from downto -sig_range_downto);
--    i_in_2    : in  sfixed (sig_range_from downto -sig_range_downto);
--    o_out_1   : out sfixed (sig_range_from downto -sig_range_downto)
--     );
--end COMPONENT;


--COMPONENT Subtrahierer_sfixed is
--Generic(
--    sig_range_from       : integer;
--    sig_range_downto     : integer
--);
--    Port (
--    i_Clk     : in  STD_LOGIC;
--    i_Reset   : in  STD_LOGIC;
--    i_Start   : in  STD_LOGIC;
--    o_Fertig  : out STD_LOGIC;
--    i_minuend    : in  sfixed (sig_range_from downto -sig_range_downto);
--    i_subtrahent    : in  sfixed (sig_range_from downto -sig_range_downto);
--    o_out_1   : out sfixed (sig_range_from downto -sig_range_downto)
--     );
--end COMPONENT;


--component addierer_sf_generic is
--Generic(
--    in_from1        : integer;
--    in_downto1      : integer;
--    in_from2        : integer;
--    in_downto2      : integer;
--    out_from        : integer;
--    out_downto      : integer
--);
--    Port (
--    i_Clk           : in  STD_LOGIC;
--    i_Reset         : in  STD_LOGIC;
--    i_Start         : in  STD_LOGIC;
--    o_Fertig        : out STD_LOGIC;
--    i_Summand_1     : in  sfixed (in_from1 downto in_downto1);
--    i_Summand_2     : in  sfixed (in_from2 downto in_downto2);
--    o_Summe         : out sfixed (out_from downto out_downto)
--     );
--end component;

component subtrahierer_sf_generic is
Generic(
    in_from1        : integer;
    in_downto1      : integer;
    in_from2        : integer;
    in_downto2      : integer;
    out_from        : integer;
    out_downto      : integer
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Minuend       : in  sfixed (in_from1 downto in_downto1);
    i_Subtrahend    : in  sfixed (in_from2 downto in_downto2);
    o_Differenz     : out sfixed (out_from downto out_downto)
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
  i_in_10  : in std_logic;
  i_in_11  : in std_logic;

  o_Q   : out std_logic
  );
end component;


-- ##################################################################################
--# SIGNALE #

-- Entity Signale
--signal r_Start          : STD_LOGIC := '0';
signal r_Fertig         : STD_LOGIC := '0';


-- U_star_transf Signale
signal r_Fertig_U_transf : STD_LOGIC := '0';
signal r_U_UN_1         : sfixed (10 downto -13) := (others=>'0');
signal r_U_UN_2         : sfixed (10 downto -13) := (others=>'0');
signal r_U_UN_3         : sfixed (10 downto -13) := (others=>'0');


-- I_Dreieck_transf Signale
signal r_Fertig_I_transf : STD_LOGIC := '0';
signal r_I_C_12         : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_23         : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_31         : sfixed (10 downto -13) := (others=>'0');



-- I_WR alpha-beta
signal r_I_WR_alpha     : sfixed (10 downto -13) := (others=>'0'); -- Initialisierung mit "Messwert 0".
signal r_I_WR_beta      : sfixed (10 downto -13) := (others=>'0');
signal r_Fertig_Clarke_I_WR : STD_LOGIC := '0';
signal r_Fertig_Clarke_I_WR_Speicher : STD_LOGIC := '0';

-- I_C alpha-beta
signal r_I_C_alpha      : sfixed (10 downto -13) := (others=>'0');
signal r_I_C_beta       : sfixed (10 downto -13) := (others=>'0');
signal r_Fertig_Clarke_I_C  : STD_LOGIC := '0';
signal r_Fertig_Clarke_I_C_Speicher  : STD_LOGIC := '0';

-- Zwischenspeicher
--signal r_Fertig_Clarke_I_WR_und_I_C  : STD_LOGIC := '0';

-- UN
signal r_U_UN_alpha     : sfixed (10 downto -13) := (others=>'0');
signal r_U_UN_beta      : sfixed (10 downto -13) := (others=>'0');
signal r_Fertig_Clarke_U_N  : STD_LOGIC := '0';
signal r_Fertig_Clarke_Stroeme : STD_LOGIC := '0'; 

-- U_ZK
--signal r_U_ZK_ges       : sfixed (10 downto -13) := (others=>'0');
--signal r_Fertig_UZK_gesamt  : STD_LOGIC := '0';

-- I_N  abc
signal r_I_N_1          : sfixed (10 downto -13) := (others=>'0');
signal r_I_N_2          : sfixed (10 downto -13) := (others=>'0');
signal r_I_N_3          : sfixed (10 downto -13) := (others=>'0');
signal r_Fertig_I_N_1   : STD_LOGIC := '0';
signal r_Fertig_I_N_2   : STD_LOGIC := '0';
signal r_Fertig_I_N_3   : STD_LOGIC := '0';

-- I_N alpha-beta
signal r_I_N_alpha      : sfixed (10 downto -13) := (others=>'0');
signal r_I_N_beta       : sfixed (10 downto -13) := (others=>'0');
signal r_Fertig_I_N_alpha : STD_LOGIC := '0';
signal r_Fertig_I_N_beta  : STD_LOGIC := '0';



--attribute mark_debug : string;
--attribute mark_debug of i_Start                                 : signal is "true";
--attribute mark_debug of r_Fertig_U_transf                       : signal is "true";
--attribute mark_debug of r_Fertig_I_transf                       : signal is "true";
--attribute mark_debug of r_Fertig_Clarke_I_WR                    : signal is "true";
--attribute mark_debug of r_Fertig_Clarke_I_WR_Speicher           : signal is "true";
--attribute mark_debug of r_Fertig_Clarke_I_C                     : signal is "true";
--attribute mark_debug of r_Fertig_Clarke_I_C_Speicher            : signal is "true";
--attribute mark_debug of r_Fertig_Clarke_I_WR_und_I_C            : signal is "true";
--attribute mark_debug of r_Fertig_Clarke_U_N                     : signal is "true";
--attribute mark_debug of r_Fertig_UZK_gesamt                     : signal is "true";
--attribute mark_debug of r_Fertig_I_N_1                          : signal is "true";
--attribute mark_debug of r_Fertig_I_N_2                          : signal is "true";
--attribute mark_debug of r_Fertig_I_N_3                          : signal is "true";
--attribute mark_debug of r_Fertig_I_N_alpha                      : signal is "true";
--attribute mark_debug of r_Fertig_I_N_beta                       : signal is "true";
--attribute mark_debug of r_Fertig                                : signal is "true";

-- ##################################################################################

begin --# BEGIN #

--# INSTANZEN #
U_transf : U_star_transf
  Port map( 
    i_Clk    => i_Clk,
    i_Reset  => i_Reset,
    i_Start  => i_Start, -- startet sofort, Leiter-Leiter-Spannungen liegen als Messwerte vor
    o_Fertig => r_Fertig_U_transf,
    i_U_AB   => i_U_UN_12,
    i_U_BC   => i_U_UN_23,
    o_U_A    => r_U_UN_1,
    o_U_B    => r_U_UN_2,
    o_U_C    => r_U_UN_3
  );
  
I_Dreieck_transf_1 : I_Dreieck_transf
  Port map( 
    i_Clk       => i_Clk,            
    i_Reset     => i_Reset,          
    i_Start     => i_Start, -- startet sofort, Ströme liegen als Messwerte vor         
    o_Fertig    => r_Fertig_I_transf,
    i_I_1       => i_I_C_1,
    i_I_2       => i_I_C_2,
    i_I_3       => i_I_C_3,
    o_I_12      => r_I_C_12,
    o_I_23      => r_I_C_23,
    o_I_31      => r_I_C_31
  );


-- Wechselrichterströme
Clarke_I_1 : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,  -- startet sofort, Ströme liegen als Messwerte vor      
    i_X_A     => i_I_RN_1,
    i_X_B     => i_I_RN_2,
    i_X_C     => i_I_RN_3,
    o_X_alpha => r_I_WR_alpha,
    o_X_beta  => r_I_WR_beta,
    o_Fertig  => r_Fertig_Clarke_I_WR -- wird eigentlich nicht benoetigt, da I_N_alpha laenger dauert
  );
  
--RS_latch_Clarke_I_WR : RS_latch
--  Port map( 
--  i_clk => i_Clk,
--  i_S   => r_Fertig_Clarke_I_WR,
--  i_R   => r_Fertig_Clarke_I_WR_und_I_C,
--  o_Q   => r_Fertig_Clarke_I_WR_Speicher
--);
  
  
-- Kondensatorströme
Clarke_I_2 : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,  -- startet sofort, Ströme liegen als Messwerte vor   
    i_X_A     => i_I_C_1,
    i_X_B     => i_I_C_2,
    i_X_C     => i_I_C_3,
    o_X_alpha => r_I_C_alpha,
    o_X_beta  => r_I_C_beta,
    o_Fertig  => r_Fertig_Clarke_I_C -- wird eigentlich nicht benoetigt, da I_N_alpha laenger dauert
  );
  
--RS_latch_Clarke_I_C : RS_latch
--  Port map( 
--  i_clk => i_Clk,
--  i_S   => r_Fertig_Clarke_I_C,
--  i_R   => r_Fertig_Clarke_I_WR_und_I_C,
--  o_Q   => r_Fertig_Clarke_I_C_Speicher
--);


-- Netzspannungen
Clarke_U : Clarke
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => r_Fertig_U_transf, -- erst wenn Strangspannungen berechnet wurden
    i_X_A     => r_U_UN_1,
    i_X_B     => r_U_UN_2,
    i_X_C     => r_U_UN_3,
    o_X_alpha => r_U_UN_alpha,
    o_X_beta  => r_U_UN_beta,
    o_Fertig  => r_Fertig_Clarke_U_N
  );


---- Gesamtspannung der Zwischenkreiskondensatoren
--U_ZK_ges :  addierer_sf_generic
--Generic map(
--    in_from1        => 10,
--    in_downto1      => -13,
--    in_from2        => 10,
--    in_downto2      => -13,
--    out_from        => 10,
--    out_downto      => -13
--)
--    Port map(
--    i_Clk           => i_Clk,       
--    i_Reset         => i_Reset,     
--    i_Start         => i_Start,  -- startet sofort, Spannungen liegen als Messwerte vor         
--    o_Fertig        => r_Fertig_UZK_gesamt,         
--    i_Summand_1     => i_U_ZK_1,         
--    i_Summand_2     => i_U_ZK_2,         
--    o_Summe         => r_U_ZK_ges          
--     );

-- Netzströme berechnen
I_N_1 : subtrahierer_sf_generic
Generic map(
    in_from1        => 10, 
    in_downto1      => -13,
    in_from2        => 10, 
    in_downto2      => -13,
    out_from        => 10, 
    out_downto      => -13 
)
    Port map(
    i_Clk           => i_Clk,     
    i_Reset         => i_Reset,   
    i_Start         => i_Start,   
    o_Fertig        => r_Fertig_I_N_1,      
    i_Minuend       => i_I_RN_1,  
    i_Subtrahend    => i_I_C_1,   
    o_Differenz     => r_I_N_1    
);


I_N_2 : subtrahierer_sf_generic
Generic map(
    in_from1        => 10, 
    in_downto1      => -13,
    in_from2        => 10, 
    in_downto2      => -13,
    out_from        => 10, 
    out_downto      => -13 
)
    Port map(
    i_Clk           => i_Clk,     
    i_Reset         => i_Reset,   
    i_Start         => i_Start,   
    o_Fertig        => r_Fertig_I_N_2,      
    i_Minuend       => i_I_RN_2,  
    i_Subtrahend    => i_I_C_2,   
    o_Differenz     => r_I_N_2    
);



I_N_3 : subtrahierer_sf_generic
Generic map(
    in_from1        => 10, 
    in_downto1      => -13,
    in_from2        => 10, 
    in_downto2      => -13,
    out_from        => 10, 
    out_downto      => -13 
)
    Port map(
    i_Clk           => i_Clk,     
    i_Reset         => i_Reset,   
    i_Start         => i_Start,   
    o_Fertig        => r_Fertig_I_N_3,      
    i_Minuend       => i_I_RN_3,  
    i_Subtrahend    => i_I_C_3,   
    o_Differenz     => r_I_N_3    
);

-- I Netz alpha beta berechnen
I_N_alpha : subtrahierer_sf_generic
Generic map(
    in_from1        => 10, 
    in_downto1      => -13,
    in_from2        => 10, 
    in_downto2      => -13,
    out_from        => 10, 
    out_downto      => -13 
)
    Port map(
    i_Clk           => i_Clk,                 
    i_Reset         => i_Reset,               
    i_Start         => r_Fertig_Clarke_Stroeme,     
    o_Fertig        => r_Fertig_I_N_alpha,    
    i_Minuend       => r_I_WR_alpha,          
    i_Subtrahend    => r_I_C_alpha,           
    o_Differenz     => r_I_N_alpha            
);



I_N_beta : subtrahierer_sf_generic
Generic map(
    in_from1        => 10, 
    in_downto1      => -13,
    in_from2        => 10, 
    in_downto2      => -13,
    out_from        => 10, 
    out_downto      => -13 
)
    Port map(
    i_Clk           => i_Clk,                  
    i_Reset         => i_Reset,                
    i_Start         => r_Fertig_Clarke_Stroeme,      
    o_Fertig        => r_Fertig_I_N_beta,      
    i_Minuend       => r_I_WR_beta,            
    i_Subtrahend    => r_I_C_beta,             
    o_Differenz     => r_I_N_beta              
);

Fertig_Clarke_Stroeme : SR_latch_sum_2 
Port map(
  i_clk     => i_clk,
  i_S1      => r_Fertig_Clarke_I_C, 
  i_S2      => r_Fertig_Clarke_I_WR,
  o_Q       => r_Fertig_Clarke_Stroeme

); 

Fertig_gesamt : SR_latch_sum_11
  Port map( 
  i_clk => i_Clk,
  i_in_1  => r_Fertig_U_transf,
  i_in_2  => r_Fertig_I_transf,
  i_in_3  => r_Fertig_Clarke_I_WR,
  i_in_4  => r_Fertig_Clarke_I_C,
  i_in_5  => r_Fertig_Clarke_U_N,
  i_in_6  => r_Fertig_Clarke_U_N,
--  i_S6  => r_Fertig_UZK_gesamt,
  i_in_7  => r_Fertig_I_N_1,
  i_in_8  => r_Fertig_I_N_2,
  i_in_9  => r_Fertig_I_N_3,
  i_in_10 => r_Fertig_I_N_alpha,
  i_in_11 => r_Fertig_I_N_beta,
  o_Q   => r_Fertig
  );
     
-- ##################################################################################

--# KOMBINATORIK #
--r_Fertig <= r_Fertig_I_N_alpha;
o_Fertig <= r_Fertig;
o_I_WR_alpha <= r_I_WR_alpha;
o_I_WR_beta  <= r_I_WR_beta ;
o_I_C_alpha  <= r_I_C_alpha;
o_I_C_beta   <= r_I_C_beta ;
o_U_UN_alpha <= r_U_UN_alpha;
o_U_UN_beta  <= r_U_UN_beta ;
o_U_UN_1     <= r_U_UN_1    ;
o_U_UN_2     <= r_U_UN_2    ;
o_U_UN_3     <= r_U_UN_3    ;
--o_U_ZK_ges   <= r_U_ZK_ges;
o_I_C_12     <= r_I_C_12  ;
o_I_C_23     <= r_I_C_23  ;
o_I_C_31     <= r_I_C_31  ;
o_I_N_1      <= r_I_N_1   ;
o_I_N_2      <= r_I_N_2   ;
o_I_N_3      <= r_I_N_3   ;
o_I_N_alpha  <= r_I_N_alpha;
o_I_N_beta   <= r_I_N_beta ;
-- to do: alle fertig-Signale sammeln, auf SR-geben, Ausgänge ver-UND-en. Oder feststellen, wann sicher alle Komponenten fertig sind
--# PROZESSE #

end Structural;
