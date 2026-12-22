----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05.12.2021 14:21:13
-- Design Name: 
-- Module Name: ANF - Behavioral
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
use ieee.fixed_pkg.all;
use work.EigeneTypen_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ANF is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- z.B. 10 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- z.B. 20us = 50kHz
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_Ts            : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_w             : in  sfixed (10 downto -7);
    i_cos_d         : in  sfixed (2 downto -21);
    i_sin_d         : in  sfixed (2 downto -21);
    i_k_ANF         : in  integer range 0 to 511;
    o_epsilon       : out sfixed (11 downto -7);
    o_U             : out sfixed (10 downto -7);
    o_jU            : out sfixed (10 downto -7);
    o_Fertig_eps    : out STD_LOGIC;
    o_Fertig        : out STD_LOGIC
  );
end ANF;

architecture Structural of ANF is

COMPONENT Zustandsautomat_ANF is
  Port ( 
    i_Clk               : in  STD_LOGIC;
    i_Reset             : in  STD_LOGIC;
    i_Start_ANF         : in  STD_LOGIC;
    o_Fertig_ANF        : out STD_LOGIC;
    o_Start_Differenz   : out STD_LOGIC;
    i_Fertig_Differenz  : in  STD_LOGIC;
    o_Start_Mischer     : out STD_LOGIC;
    i_Fertig_Mischer    : in  STD_LOGIC;
    o_Start_DI          : out STD_LOGIC;
    i_Fertig_DI         : in  STD_LOGIC;
    o_Start_AUS         : out STD_LOGIC;
    i_Fertig_AUS        : in  STD_LOGIC 
  );
end COMPONENT;

COMPONENT konvertiere_k_ANF is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_k_ANF : in integer range 0 to 511;
    o_k_ANF : out sfixed (11 downto 0)
  );
end COMPONENT;

COMPONENT Differenz_ANF is
  Port ( 
    i_Clk     : in STD_LOGIC;
    i_Reset   : in STD_LOGIC;
    i_Start   : in STD_LOGIC;
    i_A       : in sfixed (10 downto -7);
    i_B       : in sfixed (10 downto -7);
    o_Y       : out sfixed (11 downto -7);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

COMPONENT Mischer_ANF is
  Port ( 
    i_Clk     : in STD_LOGIC;
    i_Reset   : in STD_LOGIC;
    i_Start   : in STD_LOGIC;
    i_e_ANF   : in sfixed (11 downto -7);
    i_cos_d   : in sfixed (2 downto -21);
    i_k_ANF   : in sfixed (11 downto 0);
    o_Mischer : out sfixed (22 downto -7);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

COMPONENT DI_Trapez_24_24_48 is
  Generic(
    L_I : integer; -- max. 24 Vorkommastellen 
    R_I : integer;
    L_O : integer; -- max. L_O bis R_O 48-bit Wort
    R_O : integer
  );
  Port ( 
    i_Clk       : in  STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_Ts        : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_Argument  : in  sfixed (L_I downto R_I);
    o_Integral  : out sfixed (L_O downto R_O);
    o_Fertig    : out STD_LOGIC
  );
end COMPONENT;

COMPONENT Bestimme_ANF_Ausgang is
  Port ( 
    i_Clk       : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_U_ANF     : in  sfixed (11 downto -7);
    i_cos_d     : in  sfixed (2 downto -21);
    i_sin_d     : in  sfixed (2 downto -21);
    o_U         : out sfixed (10 downto -7);
    o_jU        : out sfixed (10 downto -7);
    o_Fertig    : out STD_LOGIC
  );
end COMPONENT;

COMPONENT Rueckkopplung_ANF is
  Port ( 
    i_Clk       : in  STD_LOGIC;
    i_Speichern : in  STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_U         : in  sfixed (10 downto -7); 
    o_U_d       : out sfixed (10 downto -7)
  );
end COMPONENT;

--# Signale #
signal Fertig_ANF : STD_LOGIC := '0';

-- Eingangsdifferenz mit Subtracter DSP berechnen:
signal Start_Differenz, Fertig_Differenz : STD_LOGIC := '0';
signal U_d : sfixed (10 downto -7) := to_sfixed(0,10,-7); -- Dummy Stimulus Signal für Delay des Ausgangs w'
signal e_ANF : sfixed (11 downto -7) := to_sfixed(0,11,-7);
signal U  : sfixed (10 downto -7) := to_sfixed(0,10,-7);
signal jU : sfixed (10 downto -7) := to_sfixed(0,10,-7);

-- Erste Mischerstufe im ANF:
signal Start_Mischer, Fertig_Mischer : STD_LOGIC := '0';
signal k_ANF_sf  : sfixed (11 downto  0) := to_sfixed(0,11,0);
signal y_Mischer : sfixed (22 downto -7) := to_sfixed(0,22,-7);

-- Diskreter Integrator:
signal Start_DI, Fertig_DI : STD_LOGIC := '0';
signal U_ANF : sfixed (11 downto -7) := to_sfixed(0,11,-7);

-- Ausgang U und jU berechnen:
signal Start_AUS, Fertig_AUS : STD_LOGIC := '0';

begin

--# Instanzen
Zustandsautomat : Zustandsautomat_ANF
  Port map( 
    i_Clk               => i_Clk,
    i_Reset             => i_Reset,
    i_Start_ANF         => i_Start,
    o_Fertig_ANF        => Fertig_ANF,
    o_Start_Differenz   => Start_Differenz,
    i_Fertig_Differenz  => Fertig_Differenz,
    o_Start_Mischer     => Start_Mischer,
    i_Fertig_Mischer    => Fertig_Mischer,
    o_Start_DI          => Start_DI,
    i_Fertig_DI         => Fertig_DI,
    o_Start_AUS         => Start_AUS,
    i_Fertig_AUS        => Fertig_AUS
  );

Konversion : konvertiere_k_ANF
  Port map( 
    i_Clk   => i_Clk,
    i_k_ANF => i_k_ANF,
    o_k_ANF => k_ANF_sf
  );
  
Eingangsdifferenz : Differenz_ANF
  port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => Start_Differenz,
    i_A       => i_w,
    i_B       => U_d,
    o_Y       => e_ANF,
    o_Fertig  => Fertig_Differenz
  );

Mischer : Mischer_ANF
  port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => Start_Mischer,
    i_e_ANF   => e_ANF,
    i_cos_d   => i_cos_d,
    i_k_ANF   => k_ANF_sf,
    o_Mischer => y_Mischer,
    o_Fertig  => Fertig_Mischer
  );
  
Integrator : DI_Trapez_24_24_48 -- DI_Trapez
  Generic map(
    L_I => y_Mischer'LEFT, R_I => y_Mischer'RIGHT, 
    L_O => U_ANF'LEFT, R_O => U_ANF'RIGHT
  )
  Port map( 
    i_Clk       => i_Clk,
    i_Reset     => i_Reset,
    i_Start     => Start_DI,
    i_Ts        => i_Ts, --to_sfixed(0.00001,0,-23),
    i_Argument  => y_Mischer,
    o_Integral  => U_ANF,
    o_Fertig    => Fertig_DI
  );
  
Ausgang_U_jU : Bestimme_ANF_Ausgang
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => Start_AUS,
    i_U_ANF   => U_ANF,
    i_cos_d   => i_cos_d,
    i_sin_d   => i_sin_d,
    o_U       =>  U,
    o_jU      => jU,
    o_Fertig  => Fertig_AUS
  );

Verzoegere_U : Rueckkopplung_ANF
  Port map( 
    i_Clk       => i_Clk,
    i_Speichern => Fertig_AUS,
    i_Reset     => i_Reset,
    i_U         => U, 
    o_U_d       => U_d
  );

--# Kombinatorik
o_Fertig <= Fertig_ANF;
o_epsilon <= e_ANF;
o_U  <=  U;
o_jU <= jU;
o_Fertig_eps <= Fertig_Differenz;

end Structural;
