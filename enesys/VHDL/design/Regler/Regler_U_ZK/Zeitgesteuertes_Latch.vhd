----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.04.2022 11:22:32
-- Design Name: 
-- Module Name: Zeitgesteuertes_Latch - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Zeitgesteuertes_Latch is
Generic(
    Anzahl_Takte_Rampe_max : integer := 10000 --Maximalwert fuer Zeit die Latch 1 sein kann -> 10000*0,1 ms = 1 s
);
Port(
  i_clk     : in std_logic;
  i_Anzahl_Takte_Rampe : in integer range 0 to Anzahl_Takte_Rampe_max; -- Zeit die Latch nach Aktivierung aktiv ist i_Anzahl_Takte_Rampe*0,1 ms (5kHz Taktfrequenz)
  i_Start   : in std_logic; --Frequenz von i_Start legt fest wie schnell die Rampe hochgezahlt wird (5kHz Taktfrequenz -> Alle 1/(2*5000)=0,1 ms ein Wert
  i_Start_Latch : in std_logic;
  o_Latch_Aktiv : out std_logic; -- 1 waehrend Rampe hochzaehlt, Null sonst
  o_Fertig   : out std_logic
);
end Zeitgesteuertes_Latch;

architecture Behavioral of Zeitgesteuertes_Latch is

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LESE_WERTE,
                     S_STARTE_RAMPE,
                     S_HOCHZAEHLEN_RAMPE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;
signal r_Start : STD_LOGIC := '0';
signal r_Start_Latch : STD_LOGIC := '0';
signal r_Rampe_Zaehlt : STD_LOGIC := '0';
signal r_Anzahl_Takte_Rampe : integer range 0 to Anzahl_Takte_Rampe_max := 0;
signal wert_rampe : integer range 0 to Anzahl_Takte_Rampe_max := Anzahl_Takte_Rampe_max;
signal wert_rampe_Neu : integer range 0 to Anzahl_Takte_Rampe_max := Anzahl_Takte_Rampe_max;
signal r_Fertig : std_logic := '0';

begin

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
      state <= next_state;
      r_Start <= i_Start;
      r_Start_Latch <= i_Start_Latch;
      wert_rampe <= wert_rampe_Neu;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start, r_Start_Latch, r_Rampe_Zaehlt)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Start = '1' then
        next_state <= S_LESE_WERTE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LESE_WERTE =>
      if r_Start_Latch = '1' and r_Rampe_Zaehlt = '0' then
        next_state <= S_STARTE_RAMPE;
      else
        next_state <= S_HOCHZAEHLEN_RAMPE;
      end if;
      
    when S_STARTE_RAMPE =>
        next_state <= S_FERTIG;
        
    when S_HOCHZAEHLEN_RAMPE =>
        next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

ABLAUF_ZUSTAENDE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LESE_WERTE =>
        r_Anzahl_Takte_Rampe <= i_Anzahl_Takte_Rampe;
      
      when S_STARTE_RAMPE =>
        r_Rampe_Zaehlt <= '1';
        wert_rampe_Neu <= 0;
      
      when S_HOCHZAEHLEN_RAMPE =>
        if wert_rampe < r_Anzahl_Takte_Rampe then
            wert_rampe_Neu <= wert_rampe + 1;
            r_Rampe_Zaehlt <= '1';
        else
            wert_rampe_Neu <= wert_rampe;
            r_Rampe_Zaehlt <= '0';
        end if; 
      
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

o_Latch_Aktiv <= r_Rampe_Zaehlt;
o_Fertig <= r_Fertig;


end Behavioral;
