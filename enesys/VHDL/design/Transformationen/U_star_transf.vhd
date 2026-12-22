----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 04.02.2022 11:34:17
-- Design Name: 
-- Module Name: U_star_transf - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Verkettete Spannungen in Strangspannungen umwandeln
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

entity U_star_transf is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    o_Fertig  : out STD_LOGIC;
    i_U_AB : in  sfixed (10 downto -13);
    i_U_BC : in  sfixed (10 downto -13);
    o_U_A  : out sfixed (10 downto -13);
    o_U_B  : out sfixed (10 downto -13);
    o_U_C  : out sfixed (10 downto -13)
  );
end U_star_transf;

architecture Behavioral of U_star_transf is

--# COMPONENT #


--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
                     S_BERECHNUNGEN_2,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start, r_Fertig : STD_LOGIC := '0';
signal r_U_AB : sfixed (10 downto -13) := (others=>'0');
signal r_U_BC : sfixed (10 downto -13) := (others=>'0');
signal r_U_A_Summe  : sfixed (10 downto -13) := (others=>'0');
signal r_U_B_Summe  : sfixed (10 downto -13) := (others=>'0');
signal r_U_C_Summe  : sfixed (10 downto -13) := (others=>'0');
signal r_U_A  : sfixed (10 downto -13) := (others=>'0');
signal r_U_B  : sfixed (10 downto -13) := (others=>'0');
signal r_U_C  : sfixed (10 downto -13) := (others=>'0');

begin --# BEGIN #

--# INSTANZEN #

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_U_A <= r_U_A;
o_U_B <= r_U_B;
o_U_C <= r_U_C;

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
      next_state <= S_BERECHNUNGEN_2;
      
    when S_BERECHNUNGEN_2 => -- hier vermutlich nicht erforderlich aber es sind ja auch nur 10 ns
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
        r_U_AB <= i_U_AB;
        r_U_BC <= i_U_BC;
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
        r_U_A_Summe <= resize( r_U_AB + r_U_AB + r_U_BC , 10, -13);
        r_U_B_Summe <= resize( -r_U_AB + r_U_BC , 10, -13);
        r_U_C_Summe <= resize( -r_U_AB - (r_U_BC + r_U_BC), 10, -13);
      
      when S_BERECHNUNGEN_2 =>
        r_U_A <= resize( to_sfixed(0.3333333,0,-13)*r_U_A_Summe , 10, -13);
        r_U_B <= resize( to_sfixed(0.3333333,0,-13)*r_U_B_Summe , 10, -13);
        r_U_C <= resize( to_sfixed(0.3333333,0,-13)*r_U_C_Summe , 10, -13);
      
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
