----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 15.11.2022 10:14:12
-- Design Name: 
-- Module Name: signal_offsetfrei - Behavioral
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

entity signal_offsetfrei is
Generic (
        in_sig_range_from       : integer:= -8192;
        in_sig_range_to         : integer:= 8191
);


Port ( 
        i_clk                   : in STD_LOGIC;
		i_start					: in STD_LOGIC;
        i_signal           : in integer range in_sig_range_from to in_sig_range_to;     --Eingangswert 1
        i_offset           : in integer range in_sig_range_from to in_sig_range_to;     --Offset (Additiv)
        
        o_signal           : out integer range in_sig_range_from to in_sig_range_to;     --Ausgangswert 1
		o_fertig				: out STD_LOGIC
);


end signal_offsetfrei;


architecture Behavioral of signal_offsetfrei is

type state_type is (
					S_WARTE_START,
					S_LESE_BITS,
					S_RECHNE,
					S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;


signal r_start : std_logic;
signal r_signal :       integer range in_sig_range_from to in_sig_range_to;
signal r_offset :       integer range in_sig_range_from to in_sig_range_to;
signal r_signal_osf :   integer range in_sig_range_from to in_sig_range_to;

begin

-- __________________________________________________________________________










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
			r_signal <= i_signal;
			r_offset <= i_offset;
				
		when S_RECHNE =>
			r_signal_osf <= r_signal + r_offset; 
		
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










-- ___________________________________________________________________________


o_signal <= r_signal_osf;

end Behavioral;
