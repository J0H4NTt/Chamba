----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.05.2026 10:09:45
-- Design Name: 
-- Module Name: debug_Watchdog - Behavioral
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

entity debug_Watchdog is
    Port ( sig_1 : in STD_LOGIC;
           sig_2 : in STD_LOGIC;
           sig_3 : in STD_LOGIC;
           debug_CLK : in STD_LOGIC);
end debug_Watchdog;

architecture Behavioral of debug_Watchdog is

signal Watchdogbit_Input : STD_Logic; 
signal Watchdogbit_Output : STD_Logic; 
signal Fehler_Watchdog   : STD_LOgic; 

attribute mark_debug : string;
attribute mark_debug of Watchdogbit_Input : signal is "true";
attribute mark_debug of Watchdogbit_Output : signal is "true";
attribute mark_debug of Fehler_Watchdog : signal is "true";



begin
    -- Prozess für das Auslesen der Signale an jeder Flanke des debug_clk
    process(debug_clk)
    begin
        if rising_edge(debug_clk) then
        Watchdogbit_Input <= sig_1;
        Watchdogbit_Output <= sig_2;
        Fehler_Watchdog <= sig_3; 
        end if;
    end process;

    -- Attribut mark_debug für die Eingabesignale

end Behavioral;
