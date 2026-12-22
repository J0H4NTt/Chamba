----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.05.2024 09:11:21
-- Design Name: 
-- Module Name: sync_PWM_zu_Freigabe - Behavioral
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

entity sync_PWM_zu_Freigabe is
  Port ( 
   i_clk : in std_logic;
   i_adc_fertig : in std_logic;
   i_edge_impulse : in std_logic;
   o_trigger_reset_trig : out std_logic;
   o_adc_fertig : out std_logic
 );
end sync_PWM_zu_Freigabe;

architecture Behavioral of sync_PWM_zu_Freigabe is

signal r_adc_fertig : std_logic := '0';
signal r_edge_impulse :  std_logic := '0';
signal r_trigger_reset_trig :  std_logic := '0';

begin

r_adc_fertig <= i_adc_fertig;
r_edge_impulse <= i_edge_impulse;
o_trigger_reset_trig <= r_trigger_reset_trig;
o_adc_fertig <= i_adc_fertig;

sync : process (i_clk)

variable r_counter : integer range 0 to 4095 := 1;
variable temp : std_logic :='0';
variable old_temp : std_logic :='0';
variable start_calc : std_logic :='0';
variable edge_pwm : std_logic :='0';

begin

if rising_edge (i_clk) then

temp := r_edge_impulse;

if temp = '1' and old_temp = '0' then
r_counter := 1;
edge_pwm := '1';
old_temp := temp;
else
old_temp := temp;
end if;

if edge_pwm = '1' and r_adc_fertig = '1' then
start_calc := '1';
edge_pwm := '0';
end if;

if start_calc = '1' then
    if r_counter = 1 then
       r_counter := r_counter + 1;
        r_trigger_reset_trig <= '1';
        elsif r_counter = 250 then
        r_counter := r_counter + 1;
        r_trigger_reset_trig <= '0';
    elsif r_counter = 500 then
       r_counter := r_counter + 1;
        r_trigger_reset_trig <= '1';
    elsif r_counter = 750 then
    r_counter := r_counter + 1;
        r_trigger_reset_trig <= '0';
    elsif r_counter = 1000 then
   r_counter := r_counter + 1;
        r_trigger_reset_trig <= '1';
    elsif r_counter = 1250 then
    r_counter := r_counter + 1;
        r_trigger_reset_trig <= '0';
   elsif r_counter = 1500 then
   r_counter := r_counter + 1;
        r_trigger_reset_trig <= '1';
    elsif r_counter = 1750 then
    r_counter := r_counter + 1;
        r_trigger_reset_trig <= '0';
   elsif r_counter = 2000 then
    r_counter := r_counter + 1;
        r_trigger_reset_trig <= '1';
    elsif r_counter = 2250 then
    r_counter := r_counter + 1;
        r_trigger_reset_trig <= '0';  
            start_calc := '0'; 
    else
        r_counter := r_counter + 1;
       -- r_trigger_pll <= '0';
    end if;
end if;

end if;

end process sync;
end Behavioral;
