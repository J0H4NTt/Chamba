----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Niklas John
-- 
-- Create Date: 31.03.2022 18:20:48
-- Design Name: 
-- Module Name: invertierung_sf_generic - Behavioral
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

entity invertierung_sf_generic is
  Generic(
    sig_range_from         : integer;
    sig_range_downto       : integer
  );
  Port (
    i_clk           : in STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_in            : in  sfixed (sig_range_from downto -sig_range_downto);
    o_out           : out sfixed (sig_range_from downto -sig_range_downto)
  );
end invertierung_sf_generic;

architecture Behavioral of invertierung_sf_generic is

--# COMPONENT #

--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
                     S_WARTE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start, r_Fertig : STD_LOGIC := '0';
signal r_in : sfixed (sig_range_from downto -sig_range_downto) := (others=>'0');
signal r_out  : sfixed (sig_range_from downto -sig_range_downto) := (others=>'0');

begin --# BEGIN #

--# INSTANZEN #

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_out <= r_out;


--# PROZESSE #
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Start <= '0';
    else
      state <= next_state;
      r_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start)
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
      next_state <= S_WARTE;
      
    when S_WARTE => -- hier vermutlich nicht erforderlich aber es sind ja auch nur 10 ns (siehe addierer_sfixed.vhd)
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_in <= i_in;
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
        r_out <= resize(-r_in, sig_range_from, -sig_range_downto);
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


end Behavioral;
