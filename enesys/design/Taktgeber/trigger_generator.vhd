----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 03.02.2022 01:55:18
-- Design Name: 
-- Module Name: trigger_generator - Behavioral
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

entity trigger_generator is
Port (
    i_clk_100MHz                : in STD_LOGIC; -- 100 MHz
    o_ADC_Sample_Trigger        : out STD_LOGIC;
    o_Regelungszyklus_Trigger   : out STD_LOGIC
     );
end trigger_generator;

architecture Behavioral of trigger_generator is

signal r_ADC_Sample_Trigger                 : std_logic := '0';
signal r_ADC_Trigger_counter                : integer range 0 to 512 := 0;

signal r_Regelungszyklus_Trigger            : STD_LOGIC := '0';
signal r_Regelungszyklus_Trigger_counter    : integer range 0 to 16383 := 0;

--r_Regelungszyklus_Trigger ist Debug-Trigger
attribute mark_debug : string;
attribute mark_debug of r_Regelungszyklus_Trigger : signal is "true";

begin

o_ADC_Sample_Trigger        <= r_ADC_Sample_Trigger;
o_Regelungszyklus_Trigger   <= r_Regelungszyklus_Trigger;

p_trigger : process(i_clk_100MHz)
begin
    if rising_edge(i_clk_100MHz) then
    
        --ADC Einlesen mit 5us
        r_ADC_Trigger_counter <= r_ADC_Trigger_counter + 1; -- hochzählen
        if (r_ADC_Trigger_counter = 500) then -- 500 bei 100MHz ==> 5us
            r_ADC_Sample_Trigger <= '1'; -- ADC starten
            r_ADC_Trigger_counter <= 1;
        else
            r_ADC_Sample_Trigger <= '0';
        end if;        
        
        -- r_start_regelungszyklus passend zur Schaltfrquenz setzen. fs=5kHz => 200us Periode => 100us Regelungszyklus
        r_Regelungszyklus_Trigger_counter <= r_Regelungszyklus_Trigger_counter + 1; -- hochzählen
        if (r_Regelungszyklus_Trigger_counter = 10000) then -- 10000 bei 100MHz ==> 100us
            r_Regelungszyklus_Trigger <= '1'; -- ADC starten
            r_Regelungszyklus_Trigger_counter <= 1;
        else
            r_Regelungszyklus_Trigger <= '0';
        end if;

    end if;    
end process;

end Behavioral;
