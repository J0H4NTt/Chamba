----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 17.12.2021 12:28:52
-- Design Name: 
-- Module Name: signal_conversion_3ph_3inputs - Behavioral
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

entity signal_conversion_3ph_3inputs is
        Generic (
        in_sig_range_from       : integer;
        in_sig_range_to         : integer;
        in_sig_width            : integer;
        in_factor_digits_left   : integer;
        in_factor_digits_right  : integer;
        out_sig_digits_left     : integer;
        out_sig_digits_right    : integer
    );
    Port ( 
        i_clk                   : in STD_LOGIC;
        i_signal1_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 1
        i_signal2_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 2
        i_signal3_int           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 3
        i_factor_sf             : in sfixed (in_factor_digits_left downto in_factor_digits_right);      --Multiplikator
        o_absolute_value1_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value2_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value3_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right)
        );
end signal_conversion_3ph_3inputs;

architecture Behavioral of signal_conversion_3ph_3inputs is

signal r_absolute_value1_sf, r_absolute_value2_sf, r_absolute_value3_sf, r_absolute_value3_calc_sf : sfixed (out_sig_digits_left downto out_sig_digits_right) := to_sfixed(0.0,10,-13);

begin

o_absolute_value1_sf        <= r_absolute_value1_sf;
o_absolute_value2_sf        <= r_absolute_value2_sf;
o_absolute_value3_sf        <= r_absolute_value3_sf;
--o_absolute_value3_calc_sf   <= r_absolute_value3_calc_sf;

calculation : process(i_clk) is 
begin
    if rising_edge(i_clk) then  
    -- 1) Eingang zu sfixed. ACHTUNG: nicht in range des Zielwerts (z.B. 10,-13), da der INT-Einang z.B. bis 8191 gehen kann. Sollte to_sfixed(i_signal_int,10,-13) durchgeführt werden, wird automatisch bei 2^10=1024 gekappt!
    -- 2) mit Faktor multiplizieren
    -- 3) resize    
        r_absolute_value1_sf <= resize( to_sfixed(i_signal1_int, in_sig_width, 0) *  i_factor_sf, out_sig_digits_left, out_sig_digits_right); 
        r_absolute_value2_sf <= resize( to_sfixed(i_signal2_int, in_sig_width, 0) *  i_factor_sf, out_sig_digits_left, out_sig_digits_right); 
        r_absolute_value3_sf <= resize( to_sfixed(i_signal3_int, in_sig_width, 0) *  i_factor_sf, out_sig_digits_left, out_sig_digits_right); 
    end if;
end process calculation;

end Behavioral;
