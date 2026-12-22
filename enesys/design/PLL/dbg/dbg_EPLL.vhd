----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 02.03.2022 21:26:09
-- Design Name: 
-- Module Name: dbg_EPLL - Debug
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
    -- Debugsignale fuer die einphasige EPLL
    -- am besten beim Debuggen die dreiphasige Raumzeiger-EPLL (SVEPLL.vhd) auskommentieren!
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

entity dbg_EPLL is
  Port ( 
    i_Clk               : in STD_LOGIC;
    -- sry, ich verzichte aus Gruenden der Uebersichtlichkeit i_ weil alle Signale Inputs sind !
    Fertig              : in STD_LOGIC; -- I/O des Zustandsautomaten 
    Start_ANF_Struktur  : in STD_LOGIC; -- "
    Fertig_ANF_Struktur : in STD_LOGIC; -- "
    Fertig_eps          : in STD_LOGIC; -- "
    Starte_PD_Struktur  : in STD_LOGIC; -- "
    Fertig_PD_Struktur  : in STD_LOGIC; -- "
    Starte_LF_Struktur  : in STD_LOGIC; -- "
    Fertig_LF_Struktur  : in STD_LOGIC; -- "
    Starte_CO_Struktur  : in STD_LOGIC; -- "
    Fertig_CO_Struktur  : in STD_LOGIC; -- "
    i_Starte_PLL : in STD_LOGIC; -- "
    i_w          : in sfixed (10 downto -7);
    cos_d   : in sfixed (  2 downto -21 ); -- I/O des akiven Kerbfilters (ANF)
    sin_d   : in sfixed (  2 downto -21 ); -- "
    U       : in sfixed ( 10 downto  -7 ); -- "
    jU      : in sfixed ( 10 downto  -7 ); -- "
    epsilon : in sfixed ( 11 downto  -7 ); -- I des Phasendetektors (PD)
    e_PD    : in sfixed ( 11 downto  -7 ); -- I/O des Schleifenfilters (LF)
    u_LF    : in sfixed ( 20 downto -27 ); -- "
    theta   : in sfixed (  2 downto -21 ); -- O des gesteuerten Oszillators (CO)
    cos_phi : in sfixed (  2 downto -21 ); -- "
    sin_phi : in sfixed (  2 downto -21 )  -- "
  );
end dbg_EPLL;

architecture Debug of dbg_EPLL is

--# COMPONENT #

--# SIGNALE #

--# DEBUG SIGNALS AND MARKERS # 
signal d_Fertig              : STD_LOGIC := '0';
signal d_Start_ANF_Struktur  : STD_LOGIC := '0';
signal d_Fertig_ANF_Struktur : STD_LOGIC := '0';
signal d_Fertig_eps          : STD_LOGIC := '0';
signal d_Starte_PD_Struktur  : STD_LOGIC := '0';
signal d_Fertig_PD_Struktur  : STD_LOGIC := '0';
signal d_Starte_LF_Struktur  : STD_LOGIC := '0';
signal d_Fertig_LF_Struktur  : STD_LOGIC := '0';
signal d_Starte_CO_Struktur  : STD_LOGIC := '0';
signal d_Fertig_CO_Struktur  : STD_LOGIC := '0';
signal d_Starte_PLL   : STD_LOGIC := '0';
signal d_w : integer range -131072 to 131071; -- siehe oben: sfixed ( 10 downto  -7 )
signal d_cos_d               : integer range -2048 to 2048; -- siehe oben: sfixed (  2 downto -21 )
signal d_sin_d               : integer range -2048 to 2048; -- siehe oben: sfixed (  2 downto -21 )
signal d_U                   : integer range -131072 to 131071; -- siehe oben: sfixed ( 10 downto  -7 )
signal d_jU                  : integer range -131072 to 131071; -- siehe oben: sfixed ( 10 downto  -7 )
signal d_epsilon             : integer range -262144 to 262143; -- siehe oben: sfixed ( 11 downto  -7 )
signal d_e_PD                : integer range -262144 to 262143; -- siehe oben: sfixed ( 11 downto  -7 )
signal d_u_LF                : integer range -134217728 to 134217727; -- siehe oben: sfixed ( 20 downto -27 )
signal d_theta               : integer range -2048 to 2047; -- siehe oben: sfixed (  2 downto -21 )
signal d_cos_phi             : integer range -2048 to 2047; -- siehe oben: sfixed (  2 downto -21 )
signal d_sin_phi             : integer range -2048 to 2047; -- siehe oben: sfixed (  2 downto -21 )


attribute mark_debug : string;
attribute mark_debug of d_Fertig              : signal is "true";
attribute mark_debug of d_Start_ANF_Struktur  : signal is "true";
attribute mark_debug of d_Fertig_ANF_Struktur : signal is "true";
attribute mark_debug of d_Fertig_eps          : signal is "true";
attribute mark_debug of d_Starte_PD_Struktur  : signal is "true";
attribute mark_debug of d_Fertig_PD_Struktur  : signal is "true";
attribute mark_debug of d_Starte_LF_Struktur  : signal is "true";
attribute mark_debug of d_Fertig_LF_Struktur  : signal is "true";
attribute mark_debug of d_Starte_CO_Struktur  : signal is "true";
attribute mark_debug of d_Fertig_CO_Struktur  : signal is "true";
attribute mark_debug of d_Starte_PLL          : signal is "true";
attribute mark_debug of d_w                   : signal is "true";
attribute mark_debug of d_cos_d               : signal is "true";
attribute mark_debug of d_sin_d               : signal is "true";
attribute mark_debug of d_U                   : signal is "true";
attribute mark_debug of d_jU                  : signal is "true";
attribute mark_debug of d_epsilon             : signal is "true";
attribute mark_debug of d_e_PD                : signal is "true";
attribute mark_debug of d_u_LF                : signal is "true";
attribute mark_debug of d_theta               : signal is "true";
attribute mark_debug of d_cos_phi             : signal is "true";
attribute mark_debug of d_sin_phi             : signal is "true";



begin

--# INSTANZEN #

--# KOMBINATORIK #

--# PROZESSE #
DBG_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    d_Fertig              <= Fertig             ;
    d_Start_ANF_Struktur  <= Start_ANF_Struktur ;
    d_Fertig_ANF_Struktur <= Fertig_ANF_Struktur;
    d_Fertig_eps          <= Fertig_eps         ;
    d_Starte_PD_Struktur  <= Starte_PD_Struktur ;
    d_Fertig_PD_Struktur  <= Fertig_PD_Struktur ;
    d_Starte_LF_Struktur  <= Starte_LF_Struktur ;
    d_Fertig_LF_Struktur  <= Fertig_LF_Struktur ;
    d_Starte_CO_Struktur  <= Starte_CO_Struktur ;
    d_Fertig_CO_Struktur  <= Fertig_CO_Struktur ;
    d_Starte_PLL  <= i_Starte_PLL ;
    d_w <= to_integer( resize( (to_sfixed(100,7,0) * i_w       ) , 17, 0) ); -- siehe oben : sfixed ( 10 downto  -7 )
    d_cos_d   <= to_integer( resize( (to_sfixed(100,7,0) * cos_d   ) , 11, 0) ); -- siehe oben : sfixed (  2 downto -21 )
    d_sin_d   <= to_integer( resize( (to_sfixed(100,7,0) * sin_d   ) , 11, 0) ); -- siehe oben : sfixed (  2 downto -21 )
    d_U       <= to_integer( resize( (to_sfixed(100,7,0) * U       ) , 17, 0) ); -- siehe oben : sfixed ( 10 downto  -7 )
    d_jU      <= to_integer( resize( (to_sfixed(100,7,0) * jU      ) , 17, 0) ); -- siehe oben : sfixed ( 10 downto  -7 )
    d_epsilon <= to_integer( resize( (to_sfixed(100,7,0) * epsilon ) , 18, 0) ); -- siehe oben : sfixed ( 11 downto  -7 )
    d_e_PD    <= to_integer( resize( (to_sfixed(100,7,0) * e_PD    ) , 18, 0) ); -- siehe oben : sfixed ( 11 downto  -7 )
    d_u_LF    <= to_integer( resize( (to_sfixed(100,7,0) * u_LF    ) , 27, 0) ); -- siehe oben : sfixed ( 20 downto -27 )
    d_theta   <= to_integer( resize( (to_sfixed(100,7,0) * theta   ) , 11, 0) ); -- siehe oben : sfixed (  2 downto -21 )
    d_cos_phi <= to_integer( resize( (to_sfixed(100,7,0) * cos_phi ) , 11, 0) ); -- siehe oben : sfixed (  2 downto -21 )
    d_sin_phi <= to_integer( resize( (to_sfixed(100,7,0) * sin_phi ) , 11, 0) ); -- siehe oben : sfixed (  2 downto -21 )
  end if;
end process;


end Debug;
