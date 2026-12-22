----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 08.04.2022 16:08:29
-- Design Name: 
-- Module Name: Watchdog - Behavioral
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

entity Watchdog is
Generic(
    counter_maximalwert : integer --Maximal Einstellbarer Wert i_counter_max
);
Port(
    i_clk : in STD_LOGIC; -- Clk
    i_Starttakt : in STD_LOGIC; -- Takt mit dem Eingabe Zielhardware abgefragt wird
    i_Reset : in STD_LOGIC; --Reset-Anweisung
    i_Watchdogbit_Zielhardware : in STD_LOGIC; --Antwort der Zielhardware
    i_counter_max : in integer range 0 to counter_maximalwert; --Zeit die Zielhardware bis zur naechsten Antwort brauchen darf: i_counter_max = Vielfaches von Abtastzeit in i_Starttakt
    o_Watchdogbit_FPGA : out STD_LOGIC; --Ausgabebit Antwort FPGA
    o_failure_Watchdog : out STD_LOGIC; --Fehler = 1: Zielhardware antwortet nicht, Fehler = 0: Ziehlhardware erreichbar
    o_Fertig  : out STD_LOGIC --Fertig-Signal
    
    --o_counter_test : out integer range 0 to counter_maximalwert
    );
end Watchdog;

architecture Behavioral of Watchdog is

type state_type is ( 
                     S_RESET,
                     S_WARTE_NAECHSTER_TAKT,
                     S_LESE_WATCHDOGBIT,
                     S_AUSWERTUNG_1,
                     S_AUSWERTUNG_2,
                     S_FERTIG
                      );
signal state, next_state : state_type := S_WARTE_NAECHSTER_TAKT;

signal r_Starttakt : STD_LOGIC := '0';
signal r_Watchdogbit_Zielhardware : STD_LOGIC := '0';
signal r_counter : integer range 0 to counter_maximalwert;
signal r_counter_alt : integer range 0 to counter_maximalwert;
signal r_counter_max : integer range 0 to counter_maximalwert;

signal r_Watchdogbit_FPGA : STD_LOGIC := '0';
signal r_failure_Watchdog : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

begin

o_Watchdogbit_FPGA <= r_Watchdogbit_FPGA;
o_failure_Watchdog <= r_failure_Watchdog;
o_Fertig <= r_Fertig;

--o_counter_test <= r_counter;

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_RESET;
      r_Starttakt <= '0';
    else
      state <= next_state;
      r_Starttakt <= i_Starttakt;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Starttakt)
begin
  case (state) is
    when S_RESET =>
      next_state <= S_WARTE_NAECHSTER_TAKT;
  
    when S_WARTE_NAECHSTER_TAKT =>
      if r_Starttakt = '1' then
        next_state <= S_LESE_WATCHDOGBIT;
      else
        next_state <= S_WARTE_NAECHSTER_TAKT;
      end if;
      
    when S_LESE_WATCHDOGBIT =>
      next_state <= S_AUSWERTUNG_1;
      
    when S_AUSWERTUNG_1 =>
      next_state <= S_AUSWERTUNG_2;
      
    when S_AUSWERTUNG_2 =>
      next_state <= S_FERTIG;


    when S_FERTIG =>
      if r_Starttakt = '0' then
        next_state <= S_WARTE_NAECHSTER_TAKT; 
      else
        next_state <= S_FERTIG;
      end if;
  end case;
end process;

WATCHDOG_ABLAUF : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_RESET =>
        r_counter <= 0;
      
      when S_LESE_WATCHDOGBIT =>
        r_Watchdogbit_Zielhardware <= i_Watchdogbit_Zielhardware;
        r_counter_max <= i_counter_max;
        
        r_counter_alt <= r_counter;
        
      when S_AUSWERTUNG_1 =>
        if ((not r_Watchdogbit_Zielhardware) = r_Watchdogbit_FPGA) then --Antwortanforderung von uC erhalten
            r_counter <= 0; --Setze den Counter zurueck, da Antwort von uC erhalten
            r_counter_alt <= 0;
            r_failure_Watchdog <= '0'; --Kein Fehler
            r_Watchdogbit_FPGA <= r_Watchdogbit_Zielhardware; --Setze Ausgabe des FPGA auf angefordertes Signal des uC
        end if;
        
      when S_AUSWERTUNG_2 =>
        if (r_counter < r_counter_max) then --Innerhalb der Wartezeit auf den uC
            r_counter <= r_counter_alt + 1;
        else --Counter hat den maximalen Wert zum Warten ueberschritten
            r_counter <= r_counter_alt;
            r_failure_Watchdog <= '1'; --Fehler
        end if;

      when others =>
         --tue nichts;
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
