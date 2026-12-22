----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 17:04:46
-- Design Name: 
-- Module Name: EPLL - Structural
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity EPLL is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- z.B. 10 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- AKTUELL FUER 20us = 50kHz AUSGELEGT !!!
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_Ts            : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_w             : in  sfixed (10 downto -7);
    --i_Wahl_Spannung : in std_logic_vector(2 downto 0);
    o_theta         : out sfixed (2 downto -21);
    o_U             : out sfixed (10 downto -7);
    o_jU            : out sfixed (10 downto -7);
    o_Fertig        : out STD_LOGIC
  );
end EPLL;

architecture Structural of EPLL is

COMPONENT Zustandsautomat_EPLL is
  Port ( 
    i_Clk         : in  STD_LOGIC;
    i_Reset       : in  STD_LOGIC;
    i_Starte_PLL  : in  STD_LOGIC;
    o_Fertig_PLL  : out STD_LOGIC;
    -- Steuersignale
    o_Starte_ANF  : out STD_LOGIC;
    i_Fertig_ANF  : in  STD_LOGIC;
    i_Fertig_EPS  : in  STD_LOGIC;
    o_Starte_PD   : out STD_LOGIC;
    i_Fertig_PD   : in  STD_LOGIC;
    o_Starte_LF   : out STD_LOGIC;
    i_Fertig_LF   : in  STD_LOGIC;
    o_Starte_CO   : out STD_LOGIC;
    i_Fertig_CO   : in  STD_LOGIC
  );
end COMPONENT;

COMPONENT ANF is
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
end COMPONENT;

COMPONENT PD is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- z.B. 10 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- z.B. 20us = 50kHz
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_epsilon       : in  sfixed (11 downto -7);
    i_sin_d         : in  sfixed (2 downto -21);
    i_k_PD          : in  integer range 0 to 255; -- Dummy, da bei dieser Auslegung k_PD = 1 ist!
    o_e_PD          : out sfixed (11 downto -7);
    o_Fertig        : out STD_LOGIC
  );
end COMPONENT;

COMPONENT LF is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- z.B. 10 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- z.B. 20us = 50kHz
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_Ts            : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_e_PD          : in  sfixed (11 downto -7);
    o_u_LF          : out sfixed (20 downto -27);
    o_Fertig        : out STD_LOGIC
  );
end COMPONENT;

COMPONENT CO is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- z.B. 10 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- z.B. 20us = 50kHz
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_Ts            : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_u_LF          : in  sfixed (20 downto -27);
   -- i_Wahl_Spannung : in std_logic_vector(2 downto 0);
    o_theta         : out sfixed (2 downto -21);
    o_cos           : out sfixed (2 downto -21); -- ohne _d !!
    o_sin           : out sfixed (2 downto -21);
    o_Fertig        : out STD_LOGIC
  );
end COMPONENT;

COMPONENT Rueckkopplung_cos_sin is
  Port ( 
    i_Clk       : in  STD_LOGIC;
    i_Speichern : in  STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_cos       : in  sfixed (2 downto -21);
    i_sin       : in  sfixed (2 downto -21);
    o_cos_d     : out sfixed (2 downto -21);
    o_sin_d     : out sfixed (2 downto -21)
  );
end COMPONENT;

--COMPONENT dbg_EPLL is
--  Port ( 
--    i_Clk               : in STD_LOGIC;
--    -- sry, ich verzichte aus Gruenden der Uebersichtlichkeit i_ weil alle Signale Inputs sind !
--    Fertig              : in STD_LOGIC; -- I/O des Zustandsautomaten 
--    Start_ANF_Struktur  : in STD_LOGIC; -- "
--    Fertig_ANF_Struktur : in STD_LOGIC; -- "
--    Fertig_eps          : in STD_LOGIC; -- "
--    Starte_PD_Struktur  : in STD_LOGIC; -- "
--    Fertig_PD_Struktur  : in STD_LOGIC; -- "
--    Starte_LF_Struktur  : in STD_LOGIC; -- "
--    Fertig_LF_Struktur  : in STD_LOGIC; -- "
--    Starte_CO_Struktur  : in STD_LOGIC; -- "
--    Fertig_CO_Struktur  : in STD_LOGIC; -- "
--    i_Starte_PLL : in STD_LOGIC; -- "
--    i_w          : in sfixed (10 downto -7);
--    cos_d   : in sfixed (  2 downto -21 ); -- I/O des akiven Kerbfilters (ANF)
--    sin_d   : in sfixed (  2 downto -21 ); -- "
--    U       : in sfixed ( 10 downto  -7 ); -- "
--    jU      : in sfixed ( 10 downto  -7 ); -- "
--    epsilon : in sfixed ( 11 downto  -7 ); -- I des Phasendetektors (PD)
--    e_PD    : in sfixed ( 11 downto  -7 ); -- I/O des Schleifenfilters (LF)
--    u_LF    : in sfixed ( 20 downto -27 ); -- "
--    theta   : in sfixed (  2 downto -21 ); -- O des gesteuerten Oszillators (CO)
--    cos_phi : in sfixed (  2 downto -21 ); -- "
--    sin_phi : in sfixed (  2 downto -21 )  -- "
--  );
--end COMPONENT;

--# Signale
-- PLL Entity Signale
signal Fertig : STD_LOGIC := '0';

-- ANF Signale
signal Start_ANF_Struktur, Fertig_ANF_Struktur, Fertig_eps : STD_LOGIC := '0';
signal U  : sfixed (10 downto -7) := (others => '0');
signal jU : sfixed (10 downto -7) := (others => '0');
signal epsilon : sfixed (11 downto -7) := (others => '0');

-- PD Signale
signal Starte_PD_Struktur, Fertig_PD_Struktur : STD_LOGIC := '0';
signal e_PD : sfixed (11 downto -7) := (others => '0');

-- LF Signale
signal Starte_LF_Struktur, Fertig_LF_Struktur : STD_LOGIC := '0';
signal u_LF : sfixed (20 downto -27) := (others => '0'); 

-- CO Signale
signal Starte_CO_Struktur, Fertig_CO_Struktur : STD_LOGIC := '0';
signal theta : sfixed (2 downto -21) := (others => '0');
signal cos_phi, sin_phi : sfixed (2 downto -21) := (others => '0');

-- Verzoegerte Signale
signal cos_phi_d, sin_phi_d : sfixed (2 downto -21) := (others => '0');
signal cos_d, sin_d : sfixed (2 downto -21) := (others => '0'); -- Feedback der verzoegerten Signale

begin

--# Instanz #
Zustandsautomat : Zustandsautomat_EPLL
  Port map( 
    i_Clk         => i_Clk,
    i_Reset       => i_Reset,
    i_Starte_PLL  => i_Start,
    o_Fertig_PLL  => Fertig,
    -- Steuersignale
    o_Starte_ANF  => Start_ANF_Struktur,
    i_Fertig_ANF  => Fertig_ANF_Struktur,
    i_Fertig_EPS  => Fertig_eps,
    o_Starte_PD   => Starte_PD_Struktur,
    i_Fertig_PD   => Fertig_PD_Struktur,
    o_Starte_LF   => Starte_LF_Struktur,
    i_Fertig_LF   => Fertig_LF_Struktur,
    o_Starte_CO   => Starte_CO_Struktur,
    i_Fertig_CO   => Fertig_CO_Struktur
  );

ANF_inst: ANF 
  Port map( 
    i_Clk           => i_Clk,
    i_Clk_Regelung  => i_Clk_Regelung,
    i_Reset         => i_Reset,
    i_Start         => Start_ANF_Struktur,
    i_Ts            => i_Ts,
    i_w             => i_w,
    i_cos_d         => cos_d,
    i_sin_d         => sin_d,
    i_k_ANF         => integer(300),
    o_epsilon       => epsilon,
    o_U             => U,
    o_jU            => jU,
    o_Fertig_eps    => Fertig_eps,
    o_Fertig        => Fertig_ANF_Struktur
  );

PD_inst: PD
  Port map( 
    i_Clk           => i_Clk,
    i_Clk_Regelung  => i_Clk_Regelung,
    i_Reset         => i_Reset,
    i_Start         => Starte_PD_Struktur,
    i_epsilon       => epsilon,
    i_sin_d         => sin_d,
    i_k_PD          => integer(1), -- Dummy
    o_e_PD          => e_PD,
    o_Fertig        => Fertig_PD_Struktur
  );

LF_inst: LF 
  Port map( 
    i_Clk           => i_Clk,
    i_Clk_Regelung  => i_Clk_Regelung,
    i_Reset         => i_Reset,
    i_Start         => Starte_LF_Struktur,
    i_Ts            => i_Ts,
    i_e_PD          => e_PD,
    o_u_LF          => u_LF,
    o_Fertig        => Fertig_LF_Struktur
  );

CO_inst: CO
  Port map( 
    i_Clk           => i_Clk,
    i_Clk_Regelung  => i_Clk_Regelung,
    i_Reset         => i_Reset,
    i_Start         => Starte_CO_Struktur,
    i_Ts            => i_Ts,
    i_u_LF          => u_LF,
    --i_Wahl_Spannung => i_Wahl_Spannung,
    o_theta         => theta,
    o_cos           => cos_phi,
    o_sin           => sin_phi,
    o_Fertig        => Fertig_CO_Struktur
  );

Verzoegere_cos_sin : Rueckkopplung_cos_sin 
  Port map( 
    i_Clk       => i_Clk,
    i_Speichern => Fertig_CO_Struktur, -- speichert, wenn CO fertig ist, fuer naechsten Zyklus
    i_Reset     => i_Reset,
    i_cos       => cos_phi,
    i_sin       => sin_phi,
    o_cos_d     => cos_phi_d,
    o_sin_d     => sin_phi_d
  );
  
--d_EPLL : dbg_EPLL
--  Port map( 
--    -- sry, ich verzichte aus Gruenden der Uebersichtlichkeit i_ weil alle Signale Inputs sind !
--    i_Clk               => i_Clk,
--    Fertig              => Fertig             ,
--    Start_ANF_Struktur  => Start_ANF_Struktur ,
--    Fertig_ANF_Struktur => Fertig_ANF_Struktur,
--    Fertig_eps          => Fertig_eps         ,
--    Starte_PD_Struktur  => Starte_PD_Struktur ,
--    Fertig_PD_Struktur  => Fertig_PD_Struktur ,
--    Starte_LF_Struktur  => Starte_LF_Struktur ,
--    Fertig_LF_Struktur  => Fertig_LF_Struktur ,
--    Starte_CO_Struktur  => Starte_CO_Struktur ,
--    Fertig_CO_Struktur  => Fertig_CO_Struktur ,
--    i_Starte_PLL => i_Start, -- "
--    i_w => i_w,
--    cos_d               => cos_d  ,
--    sin_d               => sin_d  ,
--    U                   => U      ,
--    jU                  => jU     ,
--    epsilon             => epsilon,
--    e_PD                => e_PD   ,
--    u_LF                => u_LF   ,
--    theta               => theta  ,
--    cos_phi             => cos_phi,
--    sin_phi             => sin_phi
--  );

--# Kombinatorik #
o_Fertig <= Fertig;
o_theta  <= theta;
o_U      <= U ;
o_jU     <= jU;

cos_d <= cos_phi_d; -- (ggf. redundant, aber sicher ist sicher)
sin_d <= sin_phi_d;

end Structural;
