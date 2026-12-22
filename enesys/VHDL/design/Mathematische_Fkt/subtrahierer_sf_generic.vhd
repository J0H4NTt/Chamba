----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer 
-- 
-- Create Date: 31.08.2026 14:18:12
-- Design Name: 
-- Module Name: subtrahierer_sf_generic - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
--   Subtrahierer fuer sfixed-Werte. Minuend, Subtrahend und Differenz
--   koennen ueber die Generic Map jeweils UNABHAENGIGE Wertebereiche
--   erhalten (in_from1/in_downto1, in_from2/in_downto2, out_from/out_downto).
--   Hinweis: *_downto Generics werden hier bereits als (i.d.R. negativer)
--   Low-Index uebergeben, z.B. downto = -13, und NICHT negiert im Port.
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - Unabhaengige Ranges fuer Minuend/Subtrahend/Differenz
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

entity subtrahierer_sf_generic is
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
    i_Minuend       : in  sfixed (in_from1 downto in_downto1);
    i_Subtrahend    : in  sfixed (in_from2 downto in_downto2);
    o_Differenz     : out sfixed (out_from downto out_downto)
     );
end subtrahierer_sf_generic;

architecture Behavioral of subtrahierer_sf_generic is

--# HILFSFUNKTIONEN #
-- werden benoetigt, um aus den (ggf. unterschiedlichen) Generics von
-- Minuend und Subtrahend den ueberlaufsicheren Zwischen-Wertebereich
-- fuer das Rohergebnis der Subtraktion zu bestimmen.
function max(a, b : integer) return integer is
begin
  if a > b then
    return a;
  else
    return b;
  end if;
end function;

function min(a, b : integer) return integer is
begin
  if a < b then
    return a;
  else
    return b;
  end if;
end function;

-- Ueberlaufsicherer Wertebereich des Rohergebnisses:
-- MSB: groesster der beiden From-Werte + 1 Ueberlaufbit
-- LSB: kleinster (negativster) der beiden Downto-Werte (= feinste Aufloesung)
constant c_raw_from   : integer := max(in_from1, in_from2) + 1;
constant c_raw_downto : integer := min(in_downto1, in_downto2);

--# COMPONENT #

--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
                     S_RESIZING,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start, r_Fertig : STD_LOGIC := '0';
signal r_Minuend    : sfixed (in_from1 downto in_downto1) := (others=>'0');
signal r_Subtrahend : sfixed (in_from2 downto in_downto2) := (others=>'0');
signal r_out_raw    : sfixed (c_raw_from downto c_raw_downto) := (others=>'0');
signal r_Differenz  : sfixed (out_from downto out_downto) := (others=>'0');


begin --# BEGIN #

--# INSTANZEN #

--# KOMBINATORIK #
o_Fertig    <= r_Fertig;
o_Differenz <= r_Differenz;


--# PROZESSE #
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Start <= '0';
    else
      state <= next_state;
      r_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Start = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_BERECHNUNGEN;
      
    when S_STARTE_BERECHNUNGEN =>
      next_state <= S_RESIZING;
      
    when S_RESIZING =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_Minuend    <= i_Minuend;
        r_Subtrahend <= i_Subtrahend;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

BERECHNUNGEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_BERECHNUNGEN =>
        -- r_Minuend und r_Subtrahend koennen unterschiedliche Ranges haben;
        -- der "-"-Operator von sfixed richtet sich automatisch nach beiden
        -- Operanden. r_out_raw ist bewusst so dimensioniert (c_raw_from/c_raw_downto),
        -- dass dabei kein Ueberlauf entsteht.
        r_out_raw <= r_Minuend - r_Subtrahend;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

RESIZING : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_RESIZING =>
        r_Differenz <= resize(r_out_raw, out_from, out_downto);
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;