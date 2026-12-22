----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 19.08.2022 10:03:17
-- Design Name: 
-- Module Name: stretchPulse - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Beim Übergang von Signalen in andere clock domains müssen kurze Signale künstlich verlängert werden, wenn
-- die Quell-ClockDomain einen höhereh Takt hat als die Ziel-Domain
-- https://nandland.com/lesson-14-crossing-clock-domains/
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

entity stretchPulse is
Port ( 
    i_clk_100MHz       : in STD_LOGIC; -- 100 MHz clock
    i_delay_counts     : in integer range 0 to 2047; -- Anzahl der Verzögerungen bezogen auf i_clk_100MHz
    i_signal           : in STD_LOGIC; -- Eingangssignal
    o_signal_streched  : out STD_LOGIC  -- Ausgangssignal
);
end stretchPulse;

architecture Behavioral of stretchPulse is

signal r_old_signal           : STD_LOGIC := '0';
signal r_rising_edge          : STD_LOGIC := '0';
signal r_delay_in_progress    : STD_LOGIC := '0';
--signal r_delay_complete       : STD_LOGIC := '0';
signal r_delay_counter        : integer range 0 to 2047 := 0;
signal r_output               : STD_LOGIC := '0';

begin

o_signal_streched <= r_output;

stretch : process (i_clk_100MHz)
begin
    if rising_edge (i_clk_100MHz) then
    
        r_old_signal <= i_signal; -- am Ende neues Signal einlesen für nächsten Zyklus
        
        -- steigende Flanke
        if (r_old_signal = '0' and i_signal = '1') then 
            r_rising_edge <= '1';
        else
            r_rising_edge <= '0';
        end if;

        -- Zustand speichern
        if (r_rising_edge = '1') then
            r_delay_in_progress <= '1';
        end if;
        
        if (r_delay_in_progress = '1' or r_rising_edge = '1') then
            r_delay_counter <= r_delay_counter + 1; -- so lange zählen, bis Zählerstand erreicht ist
            r_output <= '1'; -- so lange Ausgang auf HIGH halten, bis Zählerstand erreicht ist
        else
            r_delay_counter <= 0; -- wenn außerhalb des Warteprozesses
            r_output <= i_signal; -- wenn außerhalb des Warteprozesses: Eingangssignal direkt weiterleiten
        end if;
        
        
        -- Wartezeit vollständig abgelaufen, Wechsel zu HIGH umsetzen
        if (r_delay_counter >= i_delay_counts-2) then
            r_delay_in_progress <= '0'; -- Warteprozess beenden
--            r_delay_complete <= '1'; -- Fertig-Flag
            r_delay_counter <= 0; -- zurücksetzen
        end if;
     
     end if;
end process stretch;
        
end Behavioral;
