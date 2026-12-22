----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 07.12.2021 22:08:05
-- Design Name: 
-- Module Name: SVEPLL - Structural
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
    -- Revision 0.01 - File Created
    -- Revision 1.00 - Debug Cores wurden hinzugefuegt
    -- Revision 1.01 - Komponenten angepasst (Auslagerung in synchronisierte Prozesse)
    -- Revision 1.02 - c_Ts Range in allen Entitaeten angepasst auf sf(0,-23)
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

entity SVEPLL is
Generic(
c_Ts : sfixed (0 downto -23)
);
  Port ( 
    i_Clk     : in  STD_LOGIC; -- 100 MHz, da Regelungszyklus mit 20 us festgelegt ist!
    i_Reset   : in  STD_LOGIC; 
    i_Start   : in  STD_LOGIC;
    i_w_alpha : in  sfixed (10 downto -7);
    i_w_beta  : in  sfixed (10 downto -7);
    --i_Wahl_Spannung : in std_logic_vector(2 downto 0);
    o_theta   : out sfixed (2 downto -21);
	o_U       : out sfixed (10 downto -7);
    o_jU      : out sfixed (10 downto -7);
	o_U_PSE_db	:out sfixed (10 downto -7);								   							  				   
    o_Fertig  : out STD_LOGIC
  );
end SVEPLL;

architecture Structural of SVEPLL is

--# DEBUG COMPONENT # -- nicht vergessen, nach dem Debug auch die Instanz (s.u.) zu entfernen!

--COMPONENT dbg_SVEPLL is
--  Port ( 
--    i_Clk               : in STD_LOGIC;
--    i_Fertig_PLL_alpha  : in STD_LOGIC;
--    i_Fertig_PLL_beta   : in STD_LOGIC;
--    i_Starte_PSE        : in STD_LOGIC;
--    i_Fertig_SVEPLL     : in STD_LOGIC;
--    i_Eingangsspg_alpha : in sfixed (10 downto  -7);
--    i_U_PSE             : in sfixed (10 downto  -7);
--    i_theta             : in sfixed ( 2 downto -21)
--  );
--end COMPONENT;


--# COMPONENT #

COMPONENT Zustandsautomat_SVEPLL is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- 100 MHz
    i_Reset         : in  STD_LOGIC;
    i_Starte_TOP    : in  STD_LOGIC;
    -- Steuersignale für Komponenten der SVEPLL:
    o_Starte_S1     : out STD_LOGIC;
    i_Fertig_S1_a   : in  STD_LOGIC;
    i_Fertig_S1_b   : in  STD_LOGIC;
    o_Starte_S2     : out STD_LOGIC; -- sowohl PSE, als auch alle nachgelagerten Komponenten
    i_Fertig_S2     : in  STD_LOGIC;
    -- Fertig-Signal für SVEPLL (TOP-Modul)
    o_Fertig_TOP    : out STD_LOGIC
  );
end COMPONENT;

COMPONENT EPLL is
  Port ( 
    i_Clk           : in STD_LOGIC; -- 100 MHz
    i_Clk_Regelung  : in STD_LOGIC; -- aktuell keine Funktion dahinter implementiert
    i_Reset         : in STD_LOGIC;
    i_Start         : in STD_LOGIC;
    i_Ts            : in sfixed (-10 downto -33); -- 24 bit mit 2^-10 ~= 976 us, d.h. Ts muss < 976 us sein.
    i_w             : in sfixed (10 downto -7);
    --i_Wahl_Spannung : in std_logic_vector(2 downto 0);
    o_theta         : out sfixed (2 downto -21);
    o_U             : out sfixed (10 downto -7);
    o_jU            : out sfixed (10 downto -7);
    o_Fertig        : out STD_LOGIC
  );
end COMPONENT;

COMPONENT Pos_Seq_Extraction is
  Port ( 
    i_Clk           : in STD_LOGIC; -- 100 MHz
    i_Clk_Regelung  : in STD_LOGIC; -- aktuell keine Funktion dahinter implementiert
    i_Reset         : in STD_LOGIC;
    i_Start         : in STD_LOGIC;
    i_U_alpha       : in sfixed (10 downto -7);
    i_jU_beta       : in sfixed (10 downto -7);
    o_U_PSE         : out sfixed (10 downto -7);
    o_Fertig        : out STD_LOGIC
  );
end COMPONENT;

COMPONENT KS_Orientierung is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- 100 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- aktuell keine Funktion dahinter implementiert
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_Phasenoffset  : in  sfixed (2 downto -21);
    i_theta_PSE     : in  sfixed (2 downto -21);
    o_Phasenwinkel  : out sfixed (2 downto -21);
    o_Fertig        : out STD_LOGIC
  );
end COMPONENT;


--# SIGNALE #

-- Regelungszyklus auf dieser Ebene fest definieren
--constant c_Ts : sfixed (0 downto -23) := to_sfixed(0.00000100,0,-23); -- muss 24 bit sein!
                                                     -- 1 us (!)
-- Stufe 1: EPLL parallel bearbeiten
signal r_Starte_PLL_Stufe_1: STD_LOGIC := '0';
signal r_Fertig_PLL_alpha  : STD_LOGIC := '0';
signal r_Fertig_PLL_beta   : STD_LOGIC := '0';
-- EPLL Stufe 1:
signal r_U_alpha, r_jU_beta : sfixed (10 downto -7) := (others=>'0');
-- PSE
signal r_Starte_PSE : STD_LOGIC := '0';
signal r_Fertig_PSE : STD_LOGIC := '0';
signal r_U_PSE : sfixed (10 downto -7) := (others=>'0');
signal r_theta_PSE : sfixed (2 downto -21) := (others=>'0');
signal r_U, r_jU : sfixed (10 downto -7) := (others=>'0');														  
-- Stufe 2: Ausgangs-EPLL auf PSE-Spannung
signal r_Starte_PLL_Stufe_2: STD_LOGIC := '0';
signal r_Fertig_PLL_PSE    : STD_LOGIC := '0';
-- KS-Orientierung
signal r_Starte_KSO : STD_LOGIC := '0';
signal r_Fertig_KSO : STD_LOGIC := '0';
constant c_pi       : sfixed (2 downto -21) := to_sfixed( 3.141592653589793,2,-21);
constant c_minus_pi : sfixed (2 downto -21) := to_sfixed(-3.141592653589793,2,-21);

-- Zustandsautomat

-- Entity Signale
signal r_Fertig : STD_LOGIC := '0';
signal r_theta : sfixed (2 downto -21) := (others=>'0');

--attribute mark_debug : string;
--attribute mark_debug of i_start : signal is "true";
--attribute mark_debug of o_fertig : signal is "true";

begin

--# INSTANZEN #

Zustandsautomat : Zustandsautomat_SVEPLL
  Port map( 
    i_Clk           => i_Clk,
    i_Reset         => i_Reset,
    i_Starte_TOP    => i_Start,
    -- Steuersignale fuer Komponenten der SVEPLL:
    o_Starte_S1     => r_Starte_PLL_Stufe_1,
    i_Fertig_S1_a   => r_Fertig_PLL_alpha,
    i_Fertig_S1_b   => r_Fertig_PLL_beta,
    o_Starte_S2     => r_Starte_PSE, -- Achtung: Starte eine "Kaskade" von Komponenten
    i_Fertig_S2     => r_Fertig_KSO,
    -- Fertig-Signal fuer SVEPLL (TOP-Modul)
    o_Fertig_TOP    => r_Fertig
  );

PLL_alpha : EPLL 
  Port map ( 
    i_Clk           => i_Clk, 
    i_Clk_Regelung  => '0', -- aktuell nicht erforderlich
    i_Reset         => i_Reset,
    i_Start         => r_Starte_PLL_Stufe_1,
    i_Ts            => c_Ts,
    i_w             => i_w_alpha,
    --i_Wahl_Spannung => i_Wahl_Spannung,
    o_theta         => open,
    o_U             => r_U_alpha,
    o_jU            => open,
    o_Fertig        => r_Fertig_PLL_alpha
  );
  
PLL_beta : EPLL 
  Port map ( 
    i_Clk           => i_Clk,
    i_Clk_Regelung  => '0', -- aktuell nicht erforderlich
    i_Reset         => i_Reset,
    i_Start         => r_Starte_PLL_Stufe_1,
    i_Ts            => c_Ts,
    i_w             => i_w_beta,
   -- i_Wahl_Spannung => i_Wahl_Spannung,
    o_theta         => open,
    o_U             => open,
    o_jU            => r_jU_beta,
    o_Fertig        => r_Fertig_PLL_beta
  );

PSE_inst : Pos_Seq_Extraction 
  Port map( 
    i_Clk           => i_Clk,
    i_Clk_Regelung  => '0', -- aktuell nicht erforderlich
    i_Reset         => i_Reset,
    i_Start         => r_Starte_PSE,
    i_U_alpha       => r_U_alpha,
    i_jU_beta       => r_jU_beta,
    o_U_PSE         => r_U_PSE,
    o_Fertig        => r_Fertig_PSE
  );
  
PLL_PSE : EPLL 
  Port map ( 
    i_Clk           => i_Clk,
    i_Clk_Regelung  => '0', -- aktuell nicht erforderlich
    i_Reset         => i_Reset,
    i_Start         => r_Starte_PLL_Stufe_2,
    i_Ts            => c_Ts,
    i_w             => r_U_PSE,
   -- i_Wahl_Spannung => i_Wahl_Spannung,
    o_theta         => r_theta_PSE,
    o_U             => r_U,
    o_jU            => r_jU,
    o_Fertig        => r_Fertig_PLL_PSE
  );

Bestimme_Phasenwinkel : KS_Orientierung
  Port map( 
    i_Clk           => i_Clk,
    i_Clk_Regelung  => '0', -- aktuell nicht erforderlich
    i_Reset         => i_Reset,
    i_Start         => r_Starte_KSO,
    i_Phasenoffset  => c_minus_pi, -- Achtung, intern wird addiert!
    i_theta_PSE     => r_theta_PSE,
    o_Phasenwinkel  => r_theta,
    o_Fertig        => r_Fertig_KSO
  );

--# DEBUG Instanz #
--dbg_PLL : dbg_SVEPLL
--  Port map( 
--    i_Clk               => i_Clk, -- quasi die Debug Clock Domain
--    i_Fertig_PLL_alpha  => r_Fertig_PLL_alpha,
--    i_Fertig_PLL_beta   => r_Fertig_PLL_beta,
--    i_Starte_PSE        => r_Starte_PSE,
--    i_Fertig_SVEPLL     => r_Fertig,
--    i_Eingangsspg_alpha => i_w_alpha,
--    i_U_PSE             => r_U_PSE,
--    i_theta             => r_theta
--  );


--# KOMBINATORIK #
o_theta  <= r_theta;
o_Fertig <= r_Fertig;
o_U     <= r_U;
o_jU    <= r_jU;
o_U_PSE_db <= r_U_PSE; 
r_Starte_PLL_Stufe_2 <= r_Fertig_PSE;
r_Starte_KSO         <= r_Fertig_PLL_PSE;

--# PROZESSE #
--  keine, da es sich hierbei um eine Strukturentitaet handelt!

end Structural;
