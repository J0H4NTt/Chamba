----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.03.2022 12:54:21
-- Design Name: 
-- Module Name: addierer_sf_generic - Behavioral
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

entity addierer_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
    out_from        : integer:=  10;
    out_downto      : integer:= -13
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Summand_1     : in  sfixed (in_from1 downto in_downto1);
    i_Summand_2     : in  sfixed (in_from2 downto in_downto2);
    o_Summe         : out sfixed (out_from downto out_downto)
     );
end addierer_sf_generic;

architecture Behavioral of addierer_sf_generic is

--# COMPONENT #


--# FUNKTIONEN #
function max(
    a : integer; b : integer
) return 
    integer 
is
    begin
        if a > b then
            return a;
        else
            return b;
        end if;
end function;

constant MAX_FROM : integer :=max(in_from1, in_from2);
constant MAX_DWNTO : integer :=max(-in_downto1, -in_downto2);  

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
                     S_RESIZING,
                     S_FERTIG,
					 S_RESET
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start, r_Fertig : STD_LOGIC := '0';
signal r_Summand_1 : sfixed (in_from1 downto in_downto1) := (others=>'0');
signal r_Summand_2 : sfixed (in_from2 downto in_downto2) := (others=>'0');
signal r_Summe_raw : sfixed (MAX_FROM+1 downto -MAX_DWNTO):= (others=>'0'); 
signal r_Summe  : sfixed (out_from downto out_downto) := (others=>'0');


begin --# BEGIN #

--# INSTANZEN #

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_Summe  <= r_Summe;


--# PROZESSE #
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_RESET;
      --r_Summe <= to_sfixed(0, out_from, out_downto);
    else
      state <= next_state;
      r_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(i_clk)
begin
	case (state) is
		when S_WARTE_START =>
			if r_Start = '1' then
				next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
			else
				next_state <= S_WARTE_START;
			end if;
			
		when S_LOKALE_SPEICHERUNG_EINGAENGE =>
				next_state <= S_STARTE_BERECHNUNGEN;
      
		when S_STARTE_BERECHNUNGEN =>
      		next_state <= S_RESIZING;
      
    	when S_RESIZING =>
      		next_state <= S_FERTIG;
		
		when S_FERTIG =>
			if r_Start = '0' then
				next_state <= S_WARTE_START; 
			else
				next_state <= S_FERTIG;
			end if;
		
		when S_RESET =>
				next_state <= S_WARTE_START;
     		 
	end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_LOKALE_SPEICHERUNG_EINGAENGE =>
				r_Summand_1 <= i_Summand_1;
				r_Summand_2 <= i_Summand_2;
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
				r_Summe_raw <= r_Summand_1 + r_Summand_2;
			--when S_RESET => 
                --r_Summe <= to_sfixed(0, out_from, out_downto);
			when others =>
				-- tue nichts;
		end case;
	end if;
end process;

RESIZING : process (i_CLK)
begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_RESIZING =>
				r_Summe <= resize(r_Summe_raw, out_from, out_downto);
			when others =>
				-- tue nichts;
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

--RESET : process (i_CLK)
--begin
--	if rising_edge(i_Clk) then
--		case (state) is
--			when S_RESET => 
--                r_Summe <= to_sfixed(0, out_from, out_downto);
--                r_Summe_raw <= to_sfixed(0,MAX_FROM+1, -MAX_DWNTO); 
--                r_Summand_1 <= to_sfixed(0, in_From1, in_Downto1); 
--                r_Summand_2 <= to_sfixed(0, in_From2, in_Downto2);
--                r_Fertig <= '0';
--                r_Start <= '0'; 
--			when others =>
--				-- tue nichts;
--		end case;
--	end if;
--end process;


end Behavioral;
