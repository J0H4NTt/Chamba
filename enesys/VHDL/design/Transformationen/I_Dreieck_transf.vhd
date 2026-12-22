----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 04.02.2022 11:34:17
-- Design Name: 
-- Module Name: I_Dreieck_transf - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Strangströme in Dreiecksströme umrechnen (insb. für Filterkondensatoren)
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- in Simulink getestet, aber nich in Vivado simuliert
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

entity I_Dreieck_transf is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    i_I_1  : in  sfixed (10 downto -13);
    i_I_2  : in  sfixed (10 downto -13);
    i_I_3  : in  sfixed (10 downto -13);
    o_I_12 : out sfixed (10 downto -13);
    o_I_23 : out sfixed (10 downto -13);
    o_I_31 : out sfixed (10 downto -13)
  );
end I_Dreieck_transf;

architecture Behavioral of I_Dreieck_transf is

--# COMPONENT #


--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
                     S_BERECHNUNG_2,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start, r_Fertig : STD_LOGIC := '0';
signal r_I_12_Summe : sfixed (10 downto -13) := (others=>'0');
signal r_I_23_Summe : sfixed (10 downto -13) := (others=>'0');
signal r_I_31_Summe : sfixed (10 downto -13) := (others=>'0');
signal r_I_12 : sfixed (10 downto -13) := (others=>'0');
signal r_I_23 : sfixed (10 downto -13) := (others=>'0');
signal r_I_31 : sfixed (10 downto -13) := (others=>'0');
signal r_I_1  : sfixed (10 downto -13) := (others=>'0');
signal r_I_2  : sfixed (10 downto -13) := (others=>'0');
signal r_I_3  : sfixed (10 downto -13) := (others=>'0');

begin --# BEGIN #

--# INSTANZEN #

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_I_12 <= r_I_12;
o_I_23 <= r_I_23;
o_I_31 <= r_I_31;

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
      next_state <= S_BERECHNUNG_2;
      
    when S_BERECHNUNG_2 =>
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
        r_I_1 <= i_I_1;
        r_I_2 <= i_I_2;
        r_I_3 <= i_I_3;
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
        r_I_12_Summe <= resize(r_I_1 + r_I_1 + r_I_2, 10, -13);
        r_I_23_Summe <= resize(-r_I_1 + r_I_2, 10, -13);
        r_I_31_Summe <= resize(-r_I_1 - (r_I_2 + r_I_2), 10, -13);
      when S_BERECHNUNG_2 =>
        r_I_12 <= resize( to_sfixed(0.3333333,0,-13)*r_I_12_Summe, 10, -13);
        r_I_23 <= resize( to_sfixed(0.3333333,0,-13)*r_I_23_Summe, 10, -13);
        r_I_31 <= resize( to_sfixed(0.3333333,0,-13)*r_I_31_Summe, 10, -13);
        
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
