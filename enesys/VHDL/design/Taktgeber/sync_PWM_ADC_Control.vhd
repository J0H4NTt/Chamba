----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 04.07.2017 21:10:55
-- Design Name: 
-- Module Name: sync_PWM_ADC_Control - Behavioral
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

entity sync_PWM_ADC_Control is
    Port (
        i_clk : in STD_LOGIC;
        i_ADC_Status : in STD_LOGIC;
        i_PWM_Rampe_HL_Wert : in STD_LOGIC;
        
        o_Start_Calculation : out STD_LOGIC
    );
end sync_PWM_ADC_Control;

architecture Behavioral of sync_PWM_ADC_Control is

-- ################################################################################################
-- signal declaration

                    
signal r_PWM_Rampe_HL_Wert : STD_LOGIC;
signal r_PWM_Startsignal : STD_LOGIC := '0';
signal r_Start_Calculation : STD_LOGIC := '0'; 


begin                 

r_PWM_Rampe_HL_Wert <= i_PWM_Rampe_HL_Wert;

 -- ################################################################################################
 -- process

-- Prozess zur Synchronisierung der Eingaben und des Zustandsautomats
Dreieckrefsignal_Change : process (i_Clk)
variable PWM_Signal_Zuvor : STD_LOGIC := '0';
begin

--  if rising_edge(r_PWM_Rampe_HL_Wert) or falling_edge(r_PWM_Rampe_HL_Wert) then
--      --r_Start_Calculation <= not r_Start_Calculation;
--      r_PWM_Startsignal <= '1';
--  elsif (r_Start_Calculation = '1') then
--      r_PWM_Startsignal <= '0';
--  end if;
--  r_Start_Calculation <= r_PWM_Startsignal and i_ADC_Status;

  if rising_edge(i_clk) then
      if (r_PWM_Rampe_HL_Wert = not PWM_Signal_Zuvor) then --Steigende oder fallende Flanke detektiert
        r_PWM_Startsignal <= '1';
        PWM_Signal_Zuvor := not PWM_Signal_Zuvor;
      elsif (r_Start_Calculation = '1') then
        r_PWM_Startsignal <= '0';
      end if;
      
      r_Start_Calculation <= r_PWM_Startsignal and i_ADC_Status;
  end if;


end process;

o_Start_Calculation <= r_Start_Calculation;






 
end Behavioral;
