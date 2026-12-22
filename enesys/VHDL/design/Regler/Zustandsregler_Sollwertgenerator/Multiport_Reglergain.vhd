----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 29.04.2022 14:21:21
-- Design Name: 
-- Module Name: Multiport_Switch_2_Werte - Behavioral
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

entity Multiport_Reglergain is
Generic (
	signal_from		: integer	:=  10;
	signal_downto	: integer	:= -13
);
Port ( 
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Auswahl : in std_logic_vector(2 downto 0); --Wert 0 -> Signal 1 durchleiten, Wert 1 -> Signal 2 durchleiten, 
    i_signal_in_1 : in sfixed (signal_from downto signal_downto);
    i_signal_in_2 : in sfixed (signal_from downto signal_downto);
    o_signal_out : out sfixed (signal_from downto signal_downto);
    o_Fertig  : out STD_LOGIC
);
end Multiport_Reglergain;

architecture Behavioral of Multiport_Reglergain is

type state_type is ( S_WARTE_START,
                     S_LESE_WERTE,
                     S_AUSWAHL,
                     S_FERTIG 
                    );

signal state, next_state : state_type := S_WARTE_START;
signal r_Start : STD_LOGIC := '0';
signal r_Fertig : std_logic := '0';

signal r_Auswahl       : std_logic_vector(2 downto 0 ) := (others => '0'); 
signal r_signal_in_1   : sfixed (signal_from downto signal_downto) := (others => '0'); -- ist Standardmäßig aktiv 
signal r_signal_in_2   : sfixed (signal_from downto signal_downto) := (others => '0'); -- Wird nach 7 Sekunden aktiv 
signal r_signal_Gain_3 : sfixed (signal_from downto signal_downto) := to_sfixed(3, signal_from, signal_downto); -- Verstärkung nach 1 Sekunde
signal r_signal_Gain_4 : sfixed (signal_from downto signal_downto) := to_sfixed(1, signal_from, signal_downto); -- Verstärkung nach 2 Sekunden 
signal r_signal_Gain_5 : sfixed (signal_from downto signal_downto) := to_sfixed(0.5, signal_from, signal_downto);  -- Verstärkung nach 3 Sekunden 
signal r_signal_Gain_6 : sfixed (signal_from downto signal_downto) := to_sfixed(0.1, signal_from, signal_downto);  -- Verstärkung nach 4 Sekunden
signal r_signal_Gain_7 : sfixed (signal_from downto signal_downto) := to_sfixed(0.05, signal_from, signal_downto);  -- Verstärkung nach 5 Sekunden
signal r_signal_Gain_8 : sfixed (signal_from downto signal_downto) := to_sfixed(0.025, signal_from, signal_downto);  -- Verstärkung nach 6 Sekunden

signal r_signal_out : sfixed (signal_from downto signal_downto) := (others => '0');

begin

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
      state <= next_state;
      r_Start <= i_Start;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Start = '1' then
        next_state <= S_LESE_WERTE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LESE_WERTE =>
      next_state <= S_AUSWAHL;

    when S_AUSWAHL =>
        next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

ABLAUF_ZUSTAENDE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LESE_WERTE =>
        r_signal_in_1 <= i_signal_in_1;
        r_signal_in_2 <= i_signal_in_2;
        r_Auswahl <= i_Auswahl;
      
      when S_AUSWAHL =>
        case r_Auswahl is 
            when "000" => 
                r_signal_out <= r_signal_in_1;
            when "001" => 
                r_signal_out <= r_signal_Gain_3; 
            when "010" => 
                r_signal_out <= r_signal_Gain_4; 
            when "011" => 
                r_signal_out <= r_signal_Gain_5; 
            when "100" => 
                r_signal_out <= r_signal_Gain_6;
            when "101" => 
                r_signal_out <= r_signal_Gain_7; 
            when "110" =>
                r_signal_out <= r_signal_Gain_8; 
            when "111" => 
                r_signal_out <= r_signal_in_2;  
            when others => 
                r_signal_out <= r_signal_in_1; 
        end case;
      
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

o_signal_out <= r_signal_out;
o_Fertig <= r_Fertig;

end Behavioral;
