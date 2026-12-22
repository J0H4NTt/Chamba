----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 02.11.2022 12:28:52
-- Design Name: 
-- Module Name: signal_conversion_3ph_3inputs_startFertig - Behavioral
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

entity signal_conversion_3ph_3inputs_startFertig is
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
		i_start					: in STD_LOGIC;
        o_absolute_value1_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value2_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
        o_absolute_value3_sf    : out sfixed (out_sig_digits_left downto out_sig_digits_right);
		o_fertig				: out STD_LOGIC
        );
end signal_conversion_3ph_3inputs_startFertig;

architecture Behavioral of signal_conversion_3ph_3inputs_startFertig is

type state_type is (
					S_WARTE_START,
					S_LESE_BITS,
					S_RECHNE,
					S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

signal r_absolute_value1_sf, r_absolute_value2_sf, r_absolute_value3_sf, r_absolute_value3_calc_sf : sfixed (out_sig_digits_left downto out_sig_digits_right);
signal r_signal1_int           : integer range in_sig_range_from to in_sig_range_to := 0;     --Eingangswert 1
signal r_signal2_int           : integer range in_sig_range_from to in_sig_range_to := 0;     --Eingangswert 2
signal r_signal3_int           : integer range in_sig_range_from to in_sig_range_to := 0;     --Eingangswert 2
signal r_factor_sf             : sfixed (in_factor_digits_left downto in_factor_digits_right);      --Multiplikator
signal r_start : std_logic := '0';


begin

SYNC_PROZESS : process (i_clk)
begin
	if rising_edge(i_clk) then
		state	<= next_state;
        r_Start <= i_Start;
	end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start)
begin
	case (state) is
		when S_WARTE_START =>
			if r_Start = '1' then
				next_state	<= S_LESE_BITS;
			else
				next_state	<= S_WARTE_START;
			end if;
		
		when S_LESE_BITS =>
				next_state	<= S_RECHNE;
		
		when S_RECHNE =>
				next_state	<= S_FERTIG;
		
		when S_FERTIG =>
			if r_Start = '0' then
				next_state	<= S_WARTE_START; 
			else
				next_state	<= S_FERTIG;
			end if;
	end case;
end process;

CALCULATIONS : process(i_clk)
begin
	case (state) is
		when S_WARTE_START =>
			--do nothing
		
		when S_LESE_BITS =>
			r_signal1_int <= i_signal1_int;
			r_signal2_int <= i_signal2_int;
			r_signal3_int <= i_signal3_int;
			r_factor_sf <= i_factor_sf;
				
		when S_RECHNE =>
			r_absolute_value1_sf <= resize( to_sfixed(i_signal1_int, in_sig_width, 0) *  i_factor_sf, r_absolute_value1_sf); 
			r_absolute_value2_sf <= resize( to_sfixed(i_signal2_int, in_sig_width, 0) *  i_factor_sf, r_absolute_value2_sf); 
			r_absolute_value3_sf <= resize( to_sfixed(i_signal3_int, in_sig_width, 0) *  i_factor_sf, r_absolute_value3_sf); 
		
		when others =>
			--do nothing
			
	end case;
end process;

OUTPUT_FERTIG : process (i_clk)
begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_FERTIG =>
				o_fertig <= '1';
	       	       
			when others =>
				o_fertig <= '0';
		end case;
	end if;
end process;


o_absolute_value1_sf        <= r_absolute_value1_sf;
o_absolute_value2_sf        <= r_absolute_value2_sf;
o_absolute_value3_sf        <= r_absolute_value3_sf;

end Behavioral;
