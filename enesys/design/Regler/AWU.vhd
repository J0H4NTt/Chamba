----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.02.2022 09:06:42
-- Design Name: 
-- Module Name: AWU - Behavioral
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



entity AWU is
Generic(
    ks_is_pos   : STD_LOGIC := '1'; -- positive Streckenverstaerkung 
	e_from		: integer	:= 10;
	e_downto	: integer	:= -13;
	u_from		: integer	:= 10;
	u_downto	: integer	:= -13
);
Port(
	i_clk		: in STD_LOGIC;
	i_Reset		: in STD_LOGIC;
	i_Start		: in STD_LOGIC;
	
	i_e			: in sfixed (e_from downto e_downto);
	i_u			: in sfixed (u_from downto u_downto);
	i_lim_flag	: in STD_LOGIC;
	
	o_e_AWU		: out sfixed(e_from downto e_downto);
	o_Fertig	: out STD_LOGIC
);
end AWU;

architecture Behavioral of AWU is

-- Zustandsautomat
type state_type is (
					S_WARTE_START,
					S_LOKALE_SPEICHERUNG_EINGAENGE, 
					S_STARTE_BERECHNUNGEN,
					S_WARTE,
					S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start, r_Fertig	: STD_LOGIC							:= '0';
signal r_lim_flag			: STD_LOGIC							:= '0';
signal r_e					: sfixed (e_from downto e_downto)	:= (others => '0');
signal r_u					: sfixed (u_from downto u_downto)	:= (others => '0');
signal r_e_AWU				: sfixed (e_from downto e_downto)	:= (others => '0');

begin

--# KOMBINATORIK #
o_Fertig	<= r_Fertig;
o_e_AWU		<= r_e_AWU;


--# PROZESSE #
SYNC_PROZESS : process (i_Clk)
begin
	if rising_edge(i_Clk) then
		if i_Reset = '1' then
			state	<= S_WARTE_START;
			r_Start	<= '0';
		else
			state	<= next_state;
			r_Start	<= i_Start;
		end if;
	end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start)
begin
	case (state) is
		when S_WARTE_START =>
			if r_Start = '1' then
				next_state	<= S_LOKALE_SPEICHERUNG_EINGAENGE;
			else
				next_state	<= S_WARTE_START;
			end if;
			
		when S_LOKALE_SPEICHERUNG_EINGAENGE =>
				next_state	<= S_STARTE_BERECHNUNGEN;
			
		when S_STARTE_BERECHNUNGEN =>
				next_state	<= S_WARTE;
			
		when S_WARTE =>
				next_state	<= S_FERTIG;
		
		when S_FERTIG =>
			if r_Start = '0' then
				next_state	<= S_WARTE_START; 
			else
				next_state	<= S_FERTIG;
			end if;
	end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_LOKALE_SPEICHERUNG_EINGAENGE =>
				r_e			<= i_e;
				r_u			<= i_u;
				r_lim_flag	<= i_lim_flag;
			when others =>
			-- tue nichts;
		end case;
	end if;
end process;

BERECHNUNGEN : process (i_Clk)
begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_STARTE_BERECHNUNGEN =>
				if (ks_is_pos = '1') then
					if (r_lim_flag = '0') or		-- kein lim_flag
						(r_e > 0 and r_u < 0) or	-- unterschiedliches Vorzeichen
						(r_e < 0 and r_u > 0) then	-- unterschiedliches Vorzeichen
							r_e_AWU <= r_e;			-- gleiche range: kein resize nötig
					else							-- lim_flag und gleiches Vorzeichen 
							r_e_AWU	<= to_sfixed(0, r_e_AWU);
					end if;
				else -- ks is negativ
					if (r_lim_flag = '0') or		-- kein lim_flag
						(r_e > 0 and r_u > 0) or	-- gleiches Vorzeichen
						(r_e < 0 and r_u < 0) then	-- gleiches Vorzeichen
							r_e_AWU <= r_e;			-- gleiche range: kein resize nötig
					else							-- lim_flag und unterschiedliches Vorzeichen 
							r_e_AWU	<= to_sfixed(0, r_e_AWU);
					end if;
				end if;
			when others =>
			-- tue nichts;
		end case;
	end if;
end process;

OUTPUT_FERTIG : process (i_clk)
begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_FERTIG =>
				r_fertig <= '1';
	       	       
			when others =>
				r_fertig <= '0';
		end case;
	end if;
end process;


end Behavioral;
