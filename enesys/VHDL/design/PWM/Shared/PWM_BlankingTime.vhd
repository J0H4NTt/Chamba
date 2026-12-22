----------------------------------------------------------------------------------
-- Company: Ruhr Universitaet Bochum
-- Engineer: Lars Siepelmeyer 
-- 
-- Create Date: 14.10.2026 11:07:47
-- Design Name: 
-- Module Name: PWM_BlankingTime - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Ueberarbeitet Version, da potentielle Fehler in der Wechselsperrzeit auftreten. 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------

----------------------------------------------------------------------------------
-- Module Name: PWM_BlankingTime - Behavioral
--
-- Wechselsperrzeit (Blanking Time) nur fuer die STEIGENDE Flanke:
--   * Einschalten: wird um G_DELAY_COUNTS Takte verzoegert
--   * Ausschalten: wird ohne Verzoegerung weitergegeben (1 Takt = 10 ns Register)
--
-- Voraussetzung: i_IGBT_signal ist synchron zu i_clk_100MHz
-- (z. B. direkt aus dem PWM-Generator im selben Takt erzeugt).
--
-- Beispiel: 100 MHz => 1 Takt = 10 ns, G_DELAY_COUNTS = 100 => 1 us Sperrzeit
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity PWM_BlankingTime is
  Generic (
    G_DELAY_COUNTS   : integer range 0 to 1023 := 100       -- Wechselsperrzeit in Takten
  );
  Port (
    i_clk_100MHz     : in  STD_LOGIC;                       -- 100 MHz clock
    i_IGBT_signal    : in  STD_LOGIC;                       -- Schaltsignal fuer IGBT
    o_IGBT_signal_BT : out STD_LOGIC                        -- Schaltsignal mit Blanking Time
  );
end PWM_BlankingTime;

architecture Behavioral of PWM_BlankingTime is
  signal r_delay_counter : integer range 0 to 1023 := 0;
  signal r_out           : STD_LOGIC := '0';
begin

  o_IGBT_signal_BT <= r_out;

  process (i_clk_100MHz)
  begin
    if rising_edge(i_clk_100MHz) then
      if i_IGBT_signal = '0' then
        -- Ausschalten: sofort (naechste Taktflanke), Zaehler zuruecksetzen
        r_out           <= '0';
        r_delay_counter <= 0;
      elsif r_out = '0' then
        -- Einschalten: erst nach Ablauf der Wartezeit
        if r_delay_counter >= G_DELAY_COUNTS then
          r_out <= '1';
        else
          r_delay_counter <= r_delay_counter + 1;
        end if;
      end if;
    end if;
  end process;

end Behavioral;