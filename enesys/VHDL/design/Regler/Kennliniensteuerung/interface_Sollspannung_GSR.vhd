----------------------------------------------------------------------------------
-- Company: EneSys
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 20.05.2026 13:43:01

-- Generierung einer Sollspannung in Frequenz und Amplitude
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

use ieee.fixed_pkg.all;

use IEEE.NUMERIC_STD.ALL;

entity interface_Sollspannung_GSR is
    Port ( 
        i_Clk					 : in  STD_LOGIC; 
        i_Start                  : in  STD_LOGIC; 
        o_U_soll_alpha           : out sfixed (10 downto -13);
        o_U_soll_beta            : out sfixed(10 downto -13)
);
end interface_Sollspannung_GSR;

architecture Structure of interface_Sollspannung_GSR is

--# COMPONENT #
component VIO_interface_Sollspannung_GSR is
    Port (  
        i_Clk_10kHz              : in  STD_LOGIC; 
        o_Amplitude	             : out sfixed (10 downto -13);
        o_Frequenz	             : out sfixed(7 downto -7);
        o_Amplitude_Offset       : out sfixed( 10 downto -13)

);
end component;

component Frequenz_zu_Phase is
  Port ( 
    i_Clk    : in  STD_LOGIC;
    i_Reset  : in  STD_LOGIC;
    i_Start  : in  STD_LOGIC;
    i_Ts     : in  sfixed (0 downto -23);  -- Abtastzeit, wie gehabt
    i_Freq   : in  sfixed (7 downto -7);   -- Frequenz in Hz, 0 .. 100 Hz
                                             -- Aufloesung ca. 0.0078 Hz
    o_theta  : out sfixed (2 downto -21);  -- Phase, -pi .. +pi
    o_Fertig : out STD_LOGIC
  );
end component;

component cos_sin_CO is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_theta   : in  sfixed (2 downto -21);
    o_cos_phi : out sfixed (2 downto -21);
    o_sin_phi : out sfixed (2 downto -21);
    o_Fertig  : out STD_LOGIC
  );
end component;

component multiplizierer_of2_sf_generic is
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
    i_Faktor1		: in  sfixed (in_from1 downto in_downto1);
    i_Faktor2	  	: in  sfixed (in_from2 downto in_downto2);
    o_Produkt       : out sfixed (out_from downto out_downto)
     );
end component;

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

component rate_Limiter_generic is 
generic (
    in_from     : integer:=  10;
    in_downto   : integer:= -13;
    out_from    : integer:=  10;
    out_downto  : integer:= -13;
    i_Normierung: sfixed (10 downto 0)  := to_sfixed(63, 10, 0);
    i_T         : sfixed (8 downto -32) := to_sfixed(0.00079577472, 8, -32);
    i_T_sampling  : sfixed (0 downto -32) := to_sfixed(0.0001, 0, -32)-- Periodendauer der Samplingrate. 10 kHz ==> 100us = 0.0001; 5 us = 0.000005 => 200 kHz
);
Port ( 
    i_clk       : in STD_LOGIC;
    i_Start     : in STD_LOGIC;
    i_Reset     : in STD_LOGIC;
    i_sig       : in sfixed (in_from downto in_downto);
    o_limited    : out sfixed (out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
);
end component;

--# SIGNALE #

signal clk_ramp                 : STD_LOGIC;
signal fertig_U_norm            : STD_LOGIC;
signal fertig_Phase             : STD_LOGIC;  
signal fertig_Limiter           : STD_LOGIC;
signal fertig_Kennlinie         : STD_LOGIC;
--vio Reglerparameter   

signal r_Amplitude_sf           : sfixed (10 downto -13); -- Doppelte Verwendung: Wenn Kennliniensteuerung Aktiv -> Steigung der Kennlinie 380V/50Hz = 7.6 V/Hz
signal r_Amplitude_sf_Kennlinie : sfixed (10 downto -13);
signal r_Amplitude_sf_Kennlinie_Offset : sfixed (10 downto -13); -- Mit OFFSET
signal r_Offset_Spannung        : sfixed (10 downto -13);
signal r_Frequenz_sf            : sfixed (7 downto -7);

signal r_Frequenz_sf_Limited    : sfixed (7 downto -7);

-- Phasen Spannung 
signal r_theta_alpha            : sfixed(2 downto -21); 


-- Sinus Signal e

signal r_U_alpha_norm           : sfixed (2 downto -21);
signal r_U_beta_norm            : sfixed (2 downto -21);


begin

--# INSTANZEN #

Eingabewert : VIO_interface_Sollspannung_GSR
	Port map(  
        i_Clk_10kHz              => i_Clk,
        o_Amplitude	             => r_Amplitude_sf, 
        o_Frequenz	             => r_Frequenz_sf,
        o_Amplitude_Offset       => r_Offset_Spannung
);

Limitierung_Rate : rate_Limiter_generic  
generic map(
    in_from      => 7,
    in_downto    => -7,
    out_from     => 7,
    out_downto   => -7,
    i_Normierung =>  to_sfixed(50, 10, 0),
    i_T          =>  to_sfixed(100, 8, -32), -- Zeitkonstante T = 1/(2*pi*f_eck). f= 200 Hz ==> 0.00079577472    
    i_T_sampling =>  to_sfixed(0.000005, 0, -32)-- Periodendauer der Samplingrate. 10 kHz ==> 100us = 0.0001; 5 us = 0.000005 => 200 kHz
)
Port map( 
    i_clk       => i_Clk,
    i_Start     => i_Start,
    i_Reset     => '0',
    i_sig       => r_Frequenz_sf,
    o_limited   => r_Frequenz_sf_Limited,
    o_Fertig    => fertig_Limiter
);

-- Phasenwinkel Erstellung

theta_UN :  Frequenz_zu_Phase 
  Port map( 
    i_Clk    => i_clk, 
    i_Reset  => '0', 
    i_Start  => fertig_Limiter, 
    i_Ts     => to_sfixed(0.000005, 0, -23),  
    i_Freq   => r_Frequenz_sf_Limited, 
                                             -- Aufloesung ca. 0.0078 Hz
    o_theta  => r_theta_alpha, -- Phase, -pi .. +pi
    o_Fertig => fertig_Phase
  );
    
U_ref_Gen : cos_sin_CO 
  Port map ( 
    i_Clk           => i_Clk, 
    i_Reset         => '0', 
    i_Start         => fertig_Phase, 
    i_theta         => r_theta_alpha, 
    o_cos_phi       => r_U_alpha_norm, 
    o_sin_phi       => r_U_beta_norm, 
    o_Fertig        => fertig_U_norm 
  );   

Kennliniensteuerung : multiplizierer_of2_sf_generic 
Generic map (
    in_from1        => 7, 
    in_downto1      => -7, 
    in_from2        => 10, 
    in_downto2      => -13, 
    out_from        => 10, 
    out_downto      => -13 
)
    Port map (
    i_Clk           => i_Clk, 
    i_Reset         => '0', 
    i_Start         => fertig_Limiter, 
    o_Fertig        => fertig_Kennlinie, 
    i_Faktor1       => r_Frequenz_sf_Limited, 
    i_Faktor2       => r_Amplitude_sf, 
    o_Produkt       => r_Amplitude_sf_Kennlinie 
); 

OffsetAddierer : addierer_sf_generic 
    Port  map(
    i_Clk           => i_Clk,
    i_Reset         => '0',
    i_Start         => fertig_Kennlinie,
    o_Fertig        => open,
    i_Summand_1     => r_Amplitude_sf_Kennlinie,
    i_Summand_2     => r_Offset_Spannung,
    o_Summe         => r_Amplitude_sf_Kennlinie_Offset
);


  
Gen_U_ref_alpha_absolute : multiplizierer_of2_sf_generic 
Generic map (
    in_from1        => 2, 
    in_downto1      => -21, 
    in_from2        => 10, 
    in_downto2      => -13, 
    out_from        => 10, 
    out_downto      => -13 
)
    Port map (
    i_Clk           => i_Clk, 
    i_Reset         => '0', 
    i_Start         => fertig_U_norm, 
    o_Fertig        => open, 
    i_Faktor1       => r_U_alpha_norm, 
    i_Faktor2       => r_Amplitude_sf_Kennlinie_Offset, 
    o_Produkt       => o_U_soll_alpha 
); 

Gen_U_ref_beta_absolute : multiplizierer_of2_sf_generic 
Generic map (
    in_from1        => 2, 
    in_downto1      => -21, 
    in_from2        => 10, 
    in_downto2      => -13, 
    out_from        => 10, 
    out_downto      => -13 
)
    Port map (
    i_Clk           => i_Clk, 
    i_Reset         => '0', 
    i_Start         => fertig_U_norm, 
    o_Fertig        => open, 
    i_Faktor1       => r_U_beta_norm, 
    i_Faktor2       => r_Amplitude_sf_Kennlinie_Offset, 
    o_Produkt       => o_U_soll_beta 
); 
--# KOMBINATORIK #
end Structure;

